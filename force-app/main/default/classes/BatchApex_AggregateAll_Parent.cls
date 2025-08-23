global with sharing class BatchApex_AggregateAll_Parent extends CT_PE.BatchApex_Base_Job implements Database.Stateful {

    //private CT_PE__System_Batch_Job__c  jobDefinition;
    private Map<String,Object> jobParameters;
    private CT_PE__Batch_Aggregate__c aggregateSetting;

    private List<CT_PE__Batch_Aggregate__c> aggregateSettings;
    //private CT_PE__System_Event_Log__c log;
    private Integer updateCounter;

    public BatchApex_AggregateAll_Parent(){}

    global override Database.QueryLocator start(Database.BatchableContext BC) {
        super.initialize();
        updateCounter = 0;
        aggregateSetting = CT_PE__Batch_Aggregate__c.getAll().get(systemBatchJob.CT_PE__Job_Parameters__c);

        //we're given a group to run, rather than one record
        if(aggregateSetting == null){
            aggregateSettings =
                [Select Name, CT_PE__Filter_Field__c, CT_PE__Filter_Criteria__c, CT_PE__Last_Query_Date__c, CT_PE__Relationship_Field__c,
                    CT_PE__Rollup_Type__c, CT_PE__Source_Object__c, CT_PE__Target_Field__c, CT_PE__Target_Object__c, CT_PE__Exclude_Nulls__c
                From CT_PE__Batch_Aggregate__c
                Where CT_PE__Source_Query_Group__c =: systemBatchJob.CT_PE__Job_Parameters__c];

            aggregateSetting = aggregateSettings[0];
            log.addMessage('Found '+aggregateSettings.size()+' settings to process.');
        } else {
            log.addMessage('Found setting: '+aggregateSetting.Name);
        }

        CT_UI.Common_QueryBuilder qb = new CT_UI.Common_QueryBuilder(aggregateSetting.CT_PE__Target_Object__c);
        qb.addQueryField('Id');

        if(aggregateSettings == null){
            qb.addQueryField(aggregateSetting.CT_PE__Target_Field__c);
        } else {
            for(CT_PE__Batch_Aggregate__c ba: aggregateSettings){
                qb.addQueryField(ba.CT_PE__Target_Field__c);
            }
        }


        if (!String.isBlank(systemBatchJob.CT_PE__Query_Where_Clause__c)){
            qb.addWhereFilter(systemBatchJob.CT_PE__Query_Where_Clause__c);
        }

        //qb.setRowLimit(100);

        log.addMessage('Running with query: '+qb.toString());
        log.addMessage('Batch started at '+system.now());

        return Database.getQueryLocator(qb.toString());
    }

    global override void execute(Database.BatchableContext BC, List<sObject> scope){
        Set<ID> parentIds = (new Map<Id, sobject>(scope)).keySet();
        //addLogEvent(JSON.serializePretty(parentIds));
        system.debug(parentIds);

        DateTime lastRuntime = aggregateSetting.CT_PE__Last_Query_Date__c;

        CT_UI.Common_QueryBuilder qb = new CT_UI.Common_QueryBuilder(aggregateSetting.CT_PE__Source_Object__c);

        if(aggregateSettings == null){
            qb.addQueryField(aggregateSetting.CT_PE__Filter_Field__c);
            qb.addQueryField(aggregateSetting.CT_PE__Relationship_Field__c);
        } else {
            qb.addQueryField(aggregateSetting.CT_PE__Relationship_Field__c);

            for(CT_PE__Batch_Aggregate__c ba: aggregateSettings){
                qb.addQueryField(ba.CT_PE__Filter_Field__c);
            }
        }

        qb.addWhereFilter(aggregateSetting.CT_PE__Relationship_Field__c+ ' IN: parentIds');

        if(!String.isBlank(aggregateSetting.CT_PE__Filter_Criteria__c)){
            qb.extendWhereFilter(aggregateSetting.CT_PE__Filter_Criteria__c);
        }

        qb.setRowLimit(40000);

        Map<Id, Map<Id, Set<String>>> parentUpdateData = new Map<Id, Map<Id, Set<String>>>();
        system.debug(qb.toString());
        for(sObject record:Database.query(qb.toString())){
            if(Limits.getHeapSize() > Limits.getLimitHeapSize()*.95){
                log.addMessage('Stopping processing of data due to heap size limit.');
                log.addMessage('Failed Rows: '+JSON.serializePretty(parentIds));
                break;
            }

            String parentId = String.valueOf(CT_UI.Common_SObject.getSObjectFieldValue(record, aggregateSetting.CT_PE__Relationship_Field__c));
            Map<Id, Set<String>> recordData = parentUpdateData.get(parentId);
            if(recordData == null){
                recordData = new Map<Id, Set<String>>();
            }

            if(aggregateSettings == null){
                Object aggValue = CT_UI.Common_SObject.getSObjectFieldValue(record, aggregateSetting.CT_PE__Filter_Field__c);
                if(aggValue == null && aggregateSetting.CT_PE__Exclude_Nulls__c){
                    continue;
                }
                String aggString = String.valueOf(aggValue);
                if(!recordData.containsKey(aggregateSetting.Id)){
                    recordData.put(aggregateSetting.Id, new Set<String>{aggString});
                } else {
                    recordData.get(aggregateSetting.Id).add(aggString);
                }
            } else {
                for(CT_PE__Batch_Aggregate__c ba: aggregateSettings){
                    Object aggValue = CT_UI.Common_SObject.getSObjectFieldValue(record, ba.CT_PE__Filter_Field__c);
                    if(aggValue == null && ba.CT_PE__Exclude_Nulls__c){
                        continue;
                    }
                    String aggString = String.valueOf(aggValue);
                    if(!recordData.containsKey(ba.Id)){
                        recordData.put(ba.Id, new Set<String>{aggString});
                    } else {
                        recordData.get(ba.Id).add(aggString);
                    }
                }
            }

            system.debug(recordData);



            parentUpdateData.put(parentId,recordData);
        }

        system.debug(parentUpdateData);

        List<sObject> parentsToUpdate = new List<sObject>();
        for(ID parentId:parentIds){
            if(!parentUpdateData.containsKey(parentId)){
                continue;
            }

            sObject parentRecord = parentId.getSobjectType().newSObject();
            String parentObjectName = CT_UI.Common_Schema.getDescribe(parentId).getName();
            parentRecord.put('Id',parentId);
            if(aggregateSettings == null){
                DescribeFieldResult dfr = CT_UI.Common_Schema.getDescribeField(parentObjectName,aggregateSetting.CT_PE__Target_Field__c);
                String fieldData = String.join(new List<String>(parentUpdateData.get(parentId).get(aggregateSetting.Id)),', ');
                if(fieldData.length()>dfr.getLength()){
                    fieldData = fieldData.left(dfr.getLength());
                }
                parentRecord.put(aggregateSetting.CT_PE__Target_Field__c, fieldData);
            } else {
                for(CT_PE__Batch_Aggregate__c ba: aggregateSettings){
                    if(parentUpdateData.get(parentId).containsKey(ba.Id)){
                        DescribeFieldResult dfr = CT_UI.Common_Schema.getDescribeField(parentObjectName,ba.CT_PE__Target_Field__c);
                        String fieldData = String.join(new List<String>(parentUpdateData.get(parentId).get(ba.Id)),', ');
                        if(fieldData.length()>dfr.getLength()){
                            system.debug('cutting length to '+(dfr.getLength()));
                            fieldData = fieldData.left(dfr.getLength());
                        }

                        system.debug('fieldData:'+ fieldData);
                        parentRecord.put(ba.CT_PE__Target_Field__c, fieldData);
                    }
                }
            }

            parentsToUpdate.add(parentRecord);
        }

        try{
            update parentsToUpdate;
            updateCounter += parentsToUpdate.size();
        } catch(Exception e){
            system.debug(e.getMessage()+':'+e.getStackTraceString());
            log.addMessage('Error updating parents: '+e.getMessage());
            log.addMessage('Failed Rows: '+JSON.serializePretty(parentIds));
        }
    }

    global override void finish(Database.BatchableContext BC){
        try {
            if(!log.hasException()){
                log.addMessage('Completed successfully at '+system.now());
            }
            log.addMessage('Updated '+updateCounter+' records.');
            //insert log;

            if(aggregateSettings == null){
                aggregateSetting.CT_PE__Last_Query_Date__c = system.now();
                update aggregateSetting;
            } else {
                for(CT_PE__Batch_Aggregate__c ba: aggregateSettings){
                    ba.CT_PE__Last_Query_Date__c = system.now();
                }

                update aggregateSettings;
            }
        } catch (Exception e) {
            //<Any error handling desired for this process
        } finally {
            log.writeLog();

            runNextInSequence();
        }
    }
}