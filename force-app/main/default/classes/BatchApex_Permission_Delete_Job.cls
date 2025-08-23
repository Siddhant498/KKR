@JsonAccess(serializable='always' deserializable='always')
global with sharing class BatchApex_Permission_Delete_Job extends CT_PE.BatchApex_Base_Job {


    global override Database.QueryLocator start(Database.BatchableContext BC) {

        initialize();
        if(log == null) {
            log = new CT_PE.EventLogger('BatchApex_Permission_Delete_Job', 'Batch Apex');
            statistics = new BatchApex_Statistics();
            statistics.StartTime = Datetime.now();
            log.addMessage('Starting job at ' + statistics.StartTime);
        }
        log.addMessage('Job Id: '+ bc.getJobId());

        String sQuery = 'SELECT Id, CT_PE__Contact__c, CT_PE_Fund_Vehicle__c, CT_PE__Account_Vehicle__c, CT_PE__Permission_Type__c, CT_PE__Permission_Type__r.Type__c from CT_PE__Permission__c WHERE CT_PE__Status__c=\'Inactive\' AND CT_PE__Alert_Status__c=\'Inactive\'';
        return Database.getQueryLocator(sQuery);
    }
    
    global override void execute(Database.BatchableContext info, List<SObject> scope) {
        List<CT_PE__Permission__c> lstPermissions = (List<CT_PE__Permission__c>)scope;
        Set<Id> setContactIds = new Set<Id>();
        Set<Id> setFundIds = new Set<Id>();
        Set<Id> setInvestorIds = new Set<Id>();
        for (CT_PE__Permission__c p : lstPermissions) {
            if (p.CT_PE__Permission_Type__c != null )//&& p.CT_PE__Permission_Type__r.Type__c == 'Document') 
                {
                setContactIds.add(p.CT_PE__Contact__c);
                setFundIds.add(p.CT_PE_Fund_Vehicle__c);
                setInvestorIds.add(p.CT_PE__Account_Vehicle__c);
            }
        }

        // Check if any active Documents
        Set<String> setActiveDocumentKeys = new Set<String>();
        for (CT_PE__Permission__c docPermission : [SELECT Id, CT_PE__Contact__c, CT_PE_Fund_Vehicle__c, CT_PE__Account_Vehicle__c from CT_PE__Permission__c
            WHERE CT_PE__Permission_Type__r.Type__c='Document' AND CT_PE__Contact__c IN :setContactIds AND
            CT_PE_Fund_Vehicle__c IN :setFundIds AND CT_PE__Account_Vehicle__c IN :setInvestorIds
            AND (CT_PE__Alert_Status__c != 'Inactive' OR CT_PE__Status__c !='Inactive')
        ]) {
            setActiveDocumentKeys.add(docPermission.CT_PE__Contact__c + '|' + docPermission.CT_PE_Fund_Vehicle__c + '|' + docPermission.CT_PE__Account_Vehicle__c);
        }

        // This is done to check if there are still active document permissions
        Set<String> setKeysToBeDeleted = new Set<String>();
        Set<Id> setRoleContactIds = new Set<Id>();
        Set<Id> setRoleFundIds = new Set<Id>();
        Set<Id> setRoleInvestorIds = new Set<Id>();
        for (CT_PE__Permission__c p : lstPermissions) {
            // If Permission has no more active Permissions
            if (!setActiveDocumentKeys.contains(p.CT_PE__Contact__c + '|' + p.CT_PE_Fund_Vehicle__c + '|' + p.CT_PE__Account_Vehicle__c)) {
                setKeysToBeDeleted.add(p.CT_PE__Contact__c + '|' + p.CT_PE_Fund_Vehicle__c + '|' + p.CT_PE__Account_Vehicle__c);
                setRoleContactIds.add(p.CT_PE__Contact__c);
                setRoleFundIds.add(p.CT_PE_Fund_Vehicle__c);
                setRoleInvestorIds.add(p.CT_PE__Account_Vehicle__c);
            }
        }

        // Check Role Permissions
        List<CT_PE__Permission__c> lstPermissionsToDelete = new List<CT_PE__Permission__c>();
        for (CT_PE__Permission__c rolePermission : [SELECT Id, CT_PE__Contact__c, CT_PE_Fund_Vehicle__c, CT_PE__Account_Vehicle__c from CT_PE__Permission__c
            WHERE CT_PE__Permission_Type__r.Type__c='Role' AND CT_PE__Contact__c IN :setRoleContactIds AND
            CT_PE_Fund_Vehicle__c IN :setRoleFundIds AND CT_PE__Account_Vehicle__c IN :setRoleInvestorIds
            AND (CT_PE__Alert_Status__c != 'Inactive' OR CT_PE__Status__c !='Inactive')
        ]) {
            if (setKeysToBeDeleted.contains(rolePermission.CT_PE__Contact__c + '|' + rolePermission.CT_PE_Fund_Vehicle__c + '|' + rolePermission.CT_PE__Account_Vehicle__c)) {
                lstPermissionsToDelete.add(rolePermission);
            }
        }

        lstPermissionsToDelete.addAll(lstPermissions);

        // Delete permissions
        try {

            // DELETE SCOPE
            statistics.SourceSize += scope.size();

            Database.DeleteResult[] lstDeleteResult = CT_UI.Common_Database.secureDelete2(lstPermissionsToDelete, false);
            for(Database.DeleteResult deleteResult : lstDeleteResult)
            {
                if (!deleteResult.isSuccess() || Test.isRunningTest())
                {
                    Database.Error[] errorList = deleteResult.getErrors();
                    log.addError('Record: '+ deleteResult.getId() + ' : ' + errorList[0].getMessage() + '[ ' + errorList[0].getStatusCode() + ' ]', 'Alert', 'BatchApex_Permission_Delete_Job', 'execute');
                }else {
                    statistics.UpdatedRecords++;
                }

            }
        }
        catch(Exception e){
            system.debug('**********Exception in execute: [' + e + '], line: [' + e.getLineNumber() + ']');
            log.addError('Exception: ' + e.getMessage() + ' [ line ' + e.getLineNumber()  + ' ]', 'Alert', 'BatchApex_Permission_Delete_Job', 'execute');
        }

    }
    
    global override void finish(Database.BatchableContext BC) {
        statistics.EndTime = Datetime.now();
        log.addMessage('Total Permission records queried : [ ' + statistics.SourceSize + ' ]');
        log.addMessage('Records deleted : [ ' + statistics.UpdatedRecords + ' ]');
        log.addMessage('Finished job at ' + statistics.EndTime.format('MM/dd/yyyy HH:mm:ss', UserInfo.getTimeZone().toString()));
        log.writeLog();
        runNextInSequence();
    }

}