global with sharing class BatchApex_DeferredUpdate_Job extends CT_PE.BatchApex_Base_Job {
    global override Database.QueryLocator start(Database.BatchableContext BC) {
        Set<String> setIds = new Set<String>();
        for (CT_PE__System_Deferred_Batch_Job__c deferredBatchJob : [select Id, Id_List__c from CT_PE__System_Deferred_Batch_Job__c where CT_PE__Status__c='Pending']) {
            if (String.isNotBlank(deferredBatchJob.Id_List__c)) {
                setIds.addAll(deferredBatchJob.Id_List__c.split(';'));
            }
        }
        List<String> lstIds = new List<String>();
        lstIds.addAll(setIds);

        if (lstIds.size() > 0) {
            String sObjectName = CT_UI.Common_Schema.getObjectNameFromId(lstIds[0]);
            String sQuery = 'SELECT Id from ' + sObjectName + ' WHERE Id in :lstIds';
            return Database.getQueryLocator(sQuery);
        }
        return null;
    }

    global override void execute(Database.BatchableContext info, List<SObject> scope) {
        update scope;
    }

    global override void finish(Database.BatchableContext BC) {
        List<CT_PE__System_Deferred_Batch_Job__c> lstDeferredBatchJobsToUpdate = [select Id, Id_List__c from CT_PE__System_Deferred_Batch_Job__c where CT_PE__Status__c='Pending'];
        if (lstDeferredBatchJobsToUpdate != null && lstDeferredBatchJobsToUpdate.size() > 0) {
            for (CT_PE__System_Deferred_Batch_Job__c deferredBatchJob : lstDeferredBatchJobsToUpdate) {
                deferredBatchJob.CT_PE__Status__c = 'Processed';
            }
            update lstDeferredBatchJobsToUpdate;
        }
    }
}