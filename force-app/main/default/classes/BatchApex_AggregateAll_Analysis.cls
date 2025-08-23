@JsonAccess(serializable='always' deserializable='always')
global with sharing class BatchApex_AggregateAll_Analysis extends CT_PE.BatchApex_Base_Job implements Database.Stateful {
    private CT_PE__System_Batch_Job__c  jobDefinition;
    private Map<String,Object> jobParameters;
    private CT_PE__Batch_Aggregate__c aggregateSetting;

    private List<CT_PE__Batch_Aggregate__c> aggregateSettings;
    private CT_PE__System_Event_Log__c log;
    private Integer updateCounter;
    private Integer updateLimit;
    private Integer parentQueryCount;

    private String parentObjName;
    private Id currentParentId;
    private Map<String,Set<String>> currentUpdateData;
    private Map<String,Integer> maxLengthMap;
    private Map<String,Integer> charCountMap;
    //private List<sObject> parentList;
    private Map<Id,sObject> parentMap;
    private Set<Id> updatedParentIds;

    public BatchApex_AggregateAll_Analysis() {}

    global override Database.QueryLocator start(Database.BatchableContext BC) {
        setup();

        aggregateSetting = CT_PE__Batch_Aggregate__c.getAll().get(jobDefinition.CT_PE__Job_Parameters__c);

        //we're given a group to run, rather than one record
        if (aggregateSetting == null) {
            aggregateSettings =
                [Select Name, CT_PE__Filter_Field__c, CT_PE__Filter_Criteria__c, CT_PE__Last_Query_Date__c, CT_PE__Relationship_Field__c,
                    CT_PE__Rollup_Type__c, CT_PE__Source_Object__c, CT_PE__Target_Field__c, CT_PE__Target_Object__c, CT_PE__Exclude_Nulls__c
                From CT_PE__Batch_Aggregate__c
                Where CT_PE__Source_Query_Group__c =: jobDefinition.CT_PE__Job_Parameters__c];

            aggregateSetting = aggregateSettings[0];
            addLogEvent('Found '+aggregateSettings.size()+' settings to process.');
        } else {
            aggregateSettings = new List<CT_PE__Batch_Aggregate__c>();
            aggregateSettings.add(aggregateSetting);
            addLogEvent('Found setting: '+aggregateSetting.Name);
        }

        //parentList = new List<sObject>();
        parentMap = new Map<Id,sObject>();
        updatedParentIds = new Set<Id>();
        maxLengthMap = new Map<String,Integer>();
        charCountMap = new Map<String,Integer>();
        currentUpdateData = new Map<String,Set<String>>();
        currentParentId = null;
        updateLimit = 200;
        parentQueryCount = 0;

        parentObjName = CT_UI.Common_Schema.getReferenceObjectName(aggregateSetting.CT_PE__Source_Object__c, aggregateSetting.CT_PE__Relationship_Field__c);

        CT_UI.Common_QueryBuilder qb = new CT_UI.Common_QueryBuilder(aggregateSetting.CT_PE__Source_Object__c);
        qb.addQueryField('Id');
        qb.addQueryField(aggregateSetting.CT_PE__Relationship_Field__c);

        for (CT_PE__Batch_Aggregate__c ba: aggregateSettings) {
            qb.addQueryField(ba.CT_PE__Filter_Field__c);

            maxLengthMap.put(ba.CT_PE__Target_Field__c, CT_UI.Common_Schema.getDescribeField(parentObjName, ba.CT_PE__Target_Field__c).getLength());
            charCountMap.put(ba.CT_PE__Target_Field__c, -2);
        }

        if (!String.isBlank(jobDefinition.CT_PE__Query_Where_Clause__c)) {
            qb.addWhereFilter(jobDefinition.CT_PE__Query_Where_Clause__c);
        }
        qb.addOrderField(aggregateSetting.CT_PE__Relationship_Field__c + ', Id');

        addLogEvent('Running with query: '+qb.toString());
        addLogEvent('Batch started at '+system.now());

        return Database.getQueryLocator(qb.toString());
    }

    global override void execute(Database.BatchableContext BC, List<sObject> scope) {
        for (sObject child : scope) {
            Id parentId = (Id)(child.get(aggregateSetting.CT_PE__Relationship_Field__c));
            if (currentParentId != parentId) {
                if (currentParentId != null) {
                    //parentList.add(parentRecord);
                    parentMap.put(currentParentId, generateParentRecord());
                    if (parentMap.size() >= updateLimit) {
                        updateRecords();
                    }
                }
                currentParentId = null;
                currentParentId = parentId;
                currentUpdateData = new Map<String,Set<String>>();
                charCountMap = new Map<String,Integer>();
            }
            parentId = null;

            for (CT_PE__Batch_Aggregate__c ba: aggregateSettings) {
                String fn = ba.CT_PE__Target_Field__c;
                if (charCountMap.get(fn) == null || charCountMap.get(fn) < maxLengthMap.get(fn)) {
                    if (currentUpdateData.get(fn) == null) {
                        currentUpdateData.put(fn, new Set<String>());
                        charCountMap.put(fn, -2);
                    }
                    Object aggValue = CT_UI.Common_SObject.getSObjectFieldValue(child, ba.CT_PE__Filter_Field__c);
                    if (aggValue == null && ba.CT_PE__Exclude_Nulls__c) {
                        continue;
                    }
                    String fieldValue = String.valueOf(aggValue);
                    charCountMap.put(fn, (charCountMap.get(fn) + fieldValue.length() + 2));
                    if (charCountMap.get(fn) <= maxLengthMap.get(fn)) {
                        currentUpdateData.get(fn).add(fieldValue);
                    }
                }
            }
        }

        addLogMessage(' ' + parentMap.size() + '_ ');
    }

    global override void finish(Database.BatchableContext BC){
        if (currentParentId == null) {
            if (parentMap.size() > 0) {
                updateRecords();
            }
        } else {
            parentMap.put(currentParentId, generateParentRecord());
            updateRecords();
        }

        addLogEvent('END.');
        if (!log.CT_PE__Exception_Occured__c){
            addLogEvent('Completed successfully at '+system.now());
        }
        addLogEvent('Updated '+updateCounter+' records.');
        addLogEvent('Parent Query count: ' + parentQueryCount);
        insert log;

        for(CT_PE__Batch_Aggregate__c ba: aggregateSettings){
            ba.CT_PE__Last_Query_Date__c = system.now();
        }
        update aggregateSettings;
    }

    private void setup(){
        updateCounter = 0;

        log = new CT_PE__System_Event_Log__c();
        log.CT_PE__Source_Name__c = 'BatchApex_AggregateAll_Analysis';
        log.CT_PE__Source_Type__c = 'Batch Apex';

        List<CT_PE__System_Batch_Job__c> systemBatchJob = [
                SELECT Id, Name, CT_PE__Job_Parameters__c, CT_PE__Active__c, CT_PE__Apex_Class__c, CT_PE__Last_Query_Date_Time__c, CT_PE__Frequency_Minutes__c, CT_PE__Next_Run__c,
                        CT_PE__Last_Trigger_Id__c, CT_PE__Query_Where_Clause__c, CT_PE__Related_Query_Where_Clause__c, CT_PE__Batch_Iterator_Type__c, CT_PE__Scope_Size__c
                FROM CT_PE__System_Batch_Job__c
                WHERE CT_PE__Active__c = true AND Name =: SystemBatchJobName
                LIMIT 1
        ];
        if (systemBatchJob.size() > 0) {
            jobDefinition = systemBatchJob.get(0);
            log.CT_PE__Source_Parameters__c = jobDefinition.CT_PE__Job_Parameters__c;
            log.CT_PE__System_Batch_Job__c = jobDefinition.Id;
            log.CT_PE__Event_Description__c = '';
            log.CT_PE__Exception_Description__c = '';
        } else {
            system.debug('No System Batch Job Found');
            log.CT_PE__Event_Description__c = 'Failed to locate job with name: '+SystemBatchJobName;
            log.CT_PE__Exception_Occured__c = true;
        }
    }

    private void updateRecords() {
        update parentMap.values();
        updatedParentIds.addAll(parentMap.keySet());
        updateCounter += parentMap.size();
        addLogMessage('(' + parentMap.size() + ') ');
        parentMap = new Map<Id, sObject>();
        //parentList = new List<sObject>();
    }

    private sObject generateParentRecord() {
        sObject parentRecord;
        if (parentMap.get(currentParentId) == null) {
            if (updatedParentIds.contains(currentParentId)) {
                String parentQuery = 'SELECT Id, '
                    + String.join(new List<String>(currentUpdateData.keySet()),', ')
                    + ' FROM ' + parentObjName
                    + ' WHERE Id = \'' + currentParentId + '\' LIMIT 1';
                parentRecord = Database.query(parentQuery);
                parentQueryCount++;
            } else {
                parentRecord = currentParentId.getSobjectType().newSObject();
                parentRecord.put('Id', currentParentId);
            }
        } else {
            parentRecord = parentMap.get(currentParentId);
        }

        for (String fn : currentUpdateData.keySet()) {
            String fieldData = String.join(new List<String>(currentUpdateData.get(fn)),', ');
            if (parentRecord.get(fn) != null) {
                String existingValue = String.valueOf(parentRecord.get(fn));
                if (!String.isBlank(existingValue)) {
                    if (existingValue.length() + 2 < maxLengthMap.get(fn)) {
                        fieldData = existingValue + ', ' + fieldData;
                        if (fieldData.length() > maxLengthMap.get(fn)) {
                            fieldData = fieldData.left(maxLengthMap.get(fn));
                        }
                    }
                }
            }
            parentRecord.put(fn, fieldData);
        }
        return parentRecord;
    }

    private void addLogMessage(String message){
        log.CT_PE__Event_Description__c += message;
    }

    private void addLogEvent(String message){
        log.CT_PE__Event_Description__c += message +'\n';
    }

    private void addLogException(String message){
        if(log.CT_PE__Exception_Description__c.length()<=30000){
            log.CT_PE__Exception_Description__c += message +'\n';
        }

        log.CT_PE__Exception_Occured__c = true;
    }
}