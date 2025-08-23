@JsonAccess(serializable='always' deserializable='always')
global with sharing class BatchApex_NGTSyncBatch extends CT_PE.BatchApex_Base_Job_Iterable implements Database.AllowsCallouts {
    
    global override Iterable<Object> start(Database.BatchableContext bc){
        initialize();

        Integer batchHours = -4;
        if (jobParameters != null && jobParameters.get('Hours Back') != null) {
            batchHours = Integer.valueOf(jobParameters.get('Hours Back'));
        }

        //Adding for logging purposes
        DateTime LAST_N_HOUR = DateTime.now().addHours(batchHours);
        String sQuery = 'SELECT Id,ExternalId,Polaris_Company__c,CT_PE_Website_Domain_Match_Name_c__c,Name__c,BillingCountry__c FROM Account__x WHERE (CreatedDate__c>=' + LAST_N_HOUR +
                ' OR LastModifiedDate__c>=' + LAST_N_HOUR + ') AND RT_Name__c=\'Company\' AND Polaris_Company__c=null';
        log.addMessage('Running with query: ' + sQuery);
		
        return new Batch_NGTCustomIterable(batchHours);
    }

    global override void execute(Database.BatchableContext bc, List<Object> scope){
        statistics.SourceSize += scope.size();
        List<Account> accountsToUpdate = new List<Account>();
        List<Account__x> newScopeNandC = new List<Account__x>();
        List<Account__x> newScopeN = new List<Account__x>();
        List<Account__x> scopeRecords = (List<Account__x>)scope;
        //Get the company match with Website
        map<Id,Account> lstAccWeb = ExternalObjectIntegration.getNGTAccountWithWebsite(scopeRecords);
        System.debug('lstAccWeb: '+ lstAccWeb);
        System.debug('scope---'+scope);
        Set<Id> setDuplicateAccountIds = new Set<Id>();
        for(Account__x ngtRecord: scopeRecords){
            System.debug('NGT Record ID: '+ ngtRecord.Id);
            System.debug('NGT External ID: '+ ngtRecord.ExternalId);
            System.debug('Keys: ' + lstAccWeb.keySet());
            if(lstAccWeb.containsKey(ngtRecord.Id)){
                System.debug('Info about the record lstAccWeb: '+ lstAccWeb.get(ngtRecord.Id));
                if (setDuplicateAccountIds.add(lstAccWeb.get(ngtRecord.Id).Id)) {
                    accountsToUpdate.add(new Account(Id = lstAccWeb.get(ngtRecord.Id).Id, NGT_Company__c = ngtRecord.ExternalId));
                }
            }else{
                newScopeNandC.add(ngtRecord);
            }
        }
        System.debug('accountsToUpdate1---'+accountsToUpdate);
        System.debug('newScopeNandC---'+newScopeNandC);
        //Get the company match with name and billingcountry
        map<Id,Account> listAccNmAndCon = ExternalObjectIntegration.getNGTAccountWithNameAndCountry(newScopeNandC);
        System.debug('listAccNmAndCon: '+ listAccNmAndCon);
        for(Account__x ngtRecord: newScopeNandC){
            if(listAccNmAndCon.containsKey(ngtRecord.Id)){
                System.debug('Info about the record listAccNmAndCon: '+ listAccNmAndCon.get(ngtRecord.Id));
                if (setDuplicateAccountIds.add(listAccNmAndCon.get(ngtRecord.Id).Id)) {
                    accountsToUpdate.add(new Account(Id = listAccNmAndCon.get(ngtRecord.Id).Id, NGT_Company__c = ngtRecord.ExternalId));
                }
            }else{
                newScopeN.add(ngtRecord);
            }
        }
        System.debug('accountsToUpdate2---'+accountsToUpdate);
        System.debug('newScopeN---'+newScopeN);
        //Get the company name with name
        map<Id,Account> listAccNm = ExternalObjectIntegration.getNGTAccountWithName(newScopeN);
        System.debug('listAccNm: '+ listAccNm);
        for(Account__x ngtRecord: newScopeN){
            if(listAccNm.containsKey(ngtRecord.Id)){
                System.debug('Info about the record listAccNm: '+ listAccNm.get(ngtRecord.Id));
                if (setDuplicateAccountIds.add(listAccNm.get(ngtRecord.Id).Id)) {
                    accountsToUpdate.add(new Account(Id = listAccNm.get(ngtRecord.Id).Id, NGT_Company__c = ngtRecord.ExternalId));
                }
            }
        }
        System.debug('accountsToUpdate3---'+accountsToUpdate);
        if(!accountsToUpdate.isEmpty()){
            String jsonBody = ExternalObjectIntegration.jsonGeneratorForAccount(accountsToUpdate);
            System.debug('jsonBody ---'+jsonBody );
            ExternalObjectIntegration.compositeCalloutToExternalSource(jsonBody);
            try{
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
                                    'BatchApex_NGTSyncBatch',
                                    'execute'
                            );
                        }
                    }
                }
            }catch(Exception ex){
                System.debug('Error message occured: '+ ex.getMessage());
            }

        }
        
    }
    global override void finish(Database.BatchableContext bc){
        try {
            statistics.EndTime = Datetime.now();
        } catch (Exception e) {
            log.addError('Exception: ' + e.getMessage() + ' [ line ' + e.getLineNumber()  + ' ]\r\n', 'Alert', 'BatchApex_NGTSyncBatch', 'finish');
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
}