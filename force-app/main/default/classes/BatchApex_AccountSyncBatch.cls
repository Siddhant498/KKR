@JsonAccess(serializable='always' deserializable='always')
global with sharing class BatchApex_AccountSyncBatch extends CT_PE.BatchApex_Base_Job implements Database.AllowsCallouts {
    
    global override Database.QueryLocator start(Database.BatchableContext bc){
        initialize();
        if(log == null) {
            log = new CT_PE.EventLogger('BatchApex_AccountSyncBatch','Batch Apex');
            statistics = new BatchApex_Statistics();
            statistics.StartTime = Datetime.now();
            log.addMessage('Started job at ' + statistics.StartTime);
        }
        log.addMessage('Job Id: '+ bc.getJobId());

        Integer batchHours = -4;
        if (jobParameters != null && jobParameters.get('Hours Back') != null) {
            batchHours = Integer.valueOf(jobParameters.get('Hours Back'));
        }

        DateTime currentTime = DateTime.now();
        DateTime LAST_N_HOUR = currentTime.addHours(batchHours);
        string recordTypeName = 'Company';

        String sQuery = 'SELECT Id,NGT_Company__c,Name,CT_PE__Website_Domain_Match_Name__c,HQ_Country__c,billingcountry FROM Account WHERE (CreatedDate>=' + LAST_N_HOUR +
                ' OR LastModifiedDate>=' + LAST_N_HOUR + ') AND RecordType.Name=\'Company\' and NGT_Company__c=null AND EXT_Unlink__c=false';
        log.addMessage('Running with query: ' + sQuery);
        
        return Database.getQueryLocator([SELECT Id,NGT_Company__c,Name,CT_PE__Website_Domain_Match_Name__c,HQ_Country__c,billingcountry FROM Account WHERE (CreatedDate>=:LAST_N_HOUR OR LastModifiedDate>=:LAST_N_HOUR) AND RecordType.Name=:recordTypeName and NGT_Company__c=null AND EXT_Unlink__c=false]);
    }
    
    global override void execute(Database.BatchableContext bc, List<SObject> scope){
        statistics.SourceSize += scope.size();
        List<Account> accountsToUpdate = new List<Account>();
        List<Account> newScopeNandC = new List<Account>();
        List<Account> newScopeN = new List<Account>();
        List<Account> scopeRecords = (List<Account>)scope;
        Set<Id> setDuplicateAccountIds = new Set<Id>();
        System.debug('scope---'+scopeRecords);
        //get external account match with Website
        map<Id,Account__x> lstExternalAccWeb = ExternalObjectIntegration.getAccountWithWebsite(scope);
        System.debug('lstExternalAccWeb: '+ lstExternalAccWeb);
        for(Account lstA : scopeRecords){
            if(lstExternalAccWeb.containsKey(lstA.Id)){
                System.debug('Info about the record lstExternalAccWeb: '+ lstExternalAccWeb.get(lstA.Id));
                if (setDuplicateAccountIds.add(lstExternalAccWeb.get(lstA.Id).Id)){
                    accountsToUpdate.add(new Account(Id=lstA.Id,NGT_Company__c=lstExternalAccWeb.get(lstA.id).ExternalId));
                }
            }else{
                newScopeNandC.add(lstA);
            }
        }
        //Search using ExternalObjectQuery.records
        map<Id,Account__x> lstExternalAccWebNew = BatchApex_AccountSyncBatch.getAccountWithWebsite(scope);
        for(Account lstA : scopeRecords){
            if(lstExternalAccWebNew.containsKey(lstA.Id)){
                System.debug('Info about the record lstExternalAccWebNew: '+ lstExternalAccWebNew.get(lstA.Id));
                if (setDuplicateAccountIds.add(lstExternalAccWebNew.get(lstA.Id).Id)){
                    accountsToUpdate.add(new Account(Id=lstA.Id,NGT_Company__c=lstExternalAccWebNew.get(lstA.id).ExternalId));
                }
            }else{
                newScopeNandC.add(lstA);
            }
        }
        System.debug('accountsToUpdate1---'+accountsToUpdate);
        System.debug('newScopeNandC---'+newScopeNandC);
        //get external accounts match with name and hq country
        map<Id,Account__x> lstExternalAccNmAndCon = ExternalObjectIntegration.getAccountWithNameAndCountry(newScopeNandC);
        for(Account lstA : newScopeNandC){
            if(lstExternalAccNmAndCon.containsKey(lstA.Id)){
                System.debug('Info about the record lstExternalAccNmAndCon: '+ lstExternalAccNmAndCon.get(lstA.Id));
                if (setDuplicateAccountIds.add(lstExternalAccNmAndCon.get(lstA.Id).Id)){
                    accountsToUpdate.add(new Account(Id=lstA.Id,NGT_Company__c=lstExternalAccNmAndCon.get(lstA.id).ExternalId));
                }
            }else{
                newScopeN.add(lstA);
            }
        }
        System.debug('accountsToUpdate2---'+accountsToUpdate);
        System.debug('newScopeN---'+newScopeN);
        //get external account match with name
        map<Id,Account__x> lstExternalAccNm = ExternalObjectIntegration.getAccountWithName(newScopeN);
        for(Account lstA : newScopeN){
            if(lstExternalAccNm.containsKey(lstA.Id)){
                System.debug('Info about the record lstExternalAccNm: '+ lstExternalAccNm.get(lstA.Id));
                if (setDuplicateAccountIds.add(lstExternalAccNm.get(lstA.Id).Id)){
                    accountsToUpdate.add(new Account(Id=lstA.id,NGT_Company__c=lstExternalAccNm.get(lstA.id).ExternalId));
                }
            }
        }
        
        if(!accountsToUpdate.isEmpty()){
            String jsonBody = ExternalObjectIntegration.jsonGeneratorForAccount(accountsToUpdate);
            System.debug('jsonBody ---'+jsonBody );
            ExternalObjectIntegration.compositeCalloutToExternalSource(jsonBody);
            List<Database.SaveResult> results = Database.update(accountsToUpdate,false) ;

            statistics.UpdatedRecords = 0;
            for (Database.SaveResult sr : results) {
                if (sr.isSuccess()) {
                    statistics.UpdatedRecords++;
                } else {
                    for(Database.Error err : sr.getErrors()) {
                        log.addError(
                                'Error updating record with Id: ' + sr.getId() + '\n' + err.getMessage(),
                                'Warning',
                                'BatchApex_AccountSyncBatch',
                                'execute'
                        );
                    }
                }
            }
        }
        System.debug('accountsToUpdate3---'+accountsToUpdate);
    
    }
    global override void finish(Database.BatchableContext bc){
        try {
            statistics.EndTime = Datetime.now();
        } catch (Exception e) {
            log.addError('Exception: ' + e.getMessage() + ' [ line ' + e.getLineNumber()  + ' ]\r\n', 'Alert', 'BatchApex_AccountSyncBatch', 'finish');
        } finally {
            log.addMessage('Total Records queried : [ ' + statistics.SourceSize + ' ]');
            log.addMessage('Accounts Updated : [ ' + statistics.UpdatedRecords + ' ]');
            log.addMessage('Finished job at ' + statistics.EndTime);
            log.writeLog();

            runNextInSequence();
        }
    }

    global override void initialize(){
        //load all custom fields and Id in org for the batch job
        List<String> batchJobFields = new List<String>();
        for(String fieldName:CT_UI.Common_Schema.getSobjectFields('CT_PE__System_Batch_Job__c').keyset()){
            if(fieldName.contains('__c') || fieldName.equalsIgnoreCase('Id')){
                batchJobFields.add(fieldName);
            }
        }

        List<CT_PE__System_Batch_Job__c> SystemBatchJobSettings = [
                SELECT Id, Name, CT_PE__Job_Parameters__c, CT_PE__Active__c, CT_PE__Apex_Class__c, CT_PE__Last_Query_Date_Time__c, CT_PE__Frequency_Minutes__c,
                        CT_PE__Next_Run__c, CT_PE__Last_Trigger_Id__c, CT_PE__Query_Where_Clause__c, CT_PE__Related_Query_Where_Clause__c,
                        CT_PE__Batch_Iterator_Type__c, CT_PE__Scope_Size__c
                FROM CT_PE__System_Batch_Job__c
                WHERE CT_PE__Active__c = TRUE AND NAME =: SystemBatchJobName
                LIMIT 1
        ];

        if (SystemBatchJobSettings.size() > 0) {
            systemBatchJob = SystemBatchJobSettings.get(0);

            // SETUP EVENT LOG
            log = new CT_PE.EventLogger(systemBatchJob.CT_PE__Job_Parameters__c, 'Batch Apex');

            // SETUP STATISTICS
            statistics = new BatchApex_Statistics();
            log.log.CT_PE__System_Batch_Job__c = systemBatchJob.Id;
            log.addMessage('Starting run of '+systemBatchJobName+' at '+statistics.startTime.format('MM/dd/yyyy HH:mm:ss', UserInfo.getTimeZone().toString()));

            if(!String.isBlank(systemBatchJob.CT_PE__Job_Parameters__c)){
                log.addMessage('Job Parameters: '+systemBatchJob.CT_PE__Job_Parameters__c);
                try {
                    jobParameters = (Map<String, Object>) JSON.deserializeUntyped(systemBatchJob.CT_PE__Job_Parameters__c);
                } catch (Exception e) {
                    System.debug('Failed to parse job prams: ' + e);
                    jobParameters = new Map<String, Object>();
                }
            } else {
                log.addMessage('Job ran with no parameters.');
            }

            //log.writeLog();
        } else {
            System.debug('No System Batch Job Found');
        }
    }
    public static map<Id,Account__x> getAccountWithWebsite(List<Account> lstAcc){
        String recordTypeName = 'Company';
        map<Id,Account__x> mapExternalAcc = new map<Id,Account__x>();
        map<String,Id> mapAccWeb = new map<String,Id>();
        for(Account objAcc : lstAcc){
            if(String.isNotEmpty(objAcc.CT_PE__Website_Domain_Match_Name__c)){
                mapAccWeb.put(ExternalObjectIntegration.getExactMatchWebsite(objAcc.CT_PE__Website_Domain_Match_Name__c),objAcc.id);
            }
        }
        
        System.debug('mapAccWeb: '+ mapAccWeb);
        
        if(!mapAccWeb.isEmpty()){
            System.debug('Searching inside mapAccWeb');
            System.debug('mapAccWeb.keySet(): '+ mapAccWeb.keySet());
            List<Account__x> records = ExternalObjectQuery.records([SELECT Id,ExternalId,CT_PE_Website_Domain_Match_Name_c__c FROM Account__x WHERE RT_Name__c =:recordTypeName AND CT_PE_Website_Domain_Match_Name_c__c IN:mapAccWeb.keySet()]);
            for(Account__x objX: records){
                System.debug('objX: ' + objX);
                if(mapAccWeb.containsKey(objX.CT_PE_Website_Domain_Match_Name_c__c)){
                    mapExternalAcc.put(mapAccWeb.get(objX.CT_PE_Website_Domain_Match_Name_c__c),objX);
                }
            }
        }
        return mapExternalAcc;
    }
}