public with sharing class BatchApex_DeleteContactPermissions_Job implements Database.Batchable<SObject> {
    private Set<Id> setContactIds;
    public BatchApex_DeleteContactPermissions_Job(Set<Id> cIds) {
        setContactIds = cIds;
    }
    public Database.QueryLocator start(Database.BatchableContext BC) {
        String sQuery = 'select Id from CT_PE__Permission__c where CT_PE__Contact__c in :setContactIds';
        return Database.getQueryLocator(sQuery);
    }

    public void execute(Database.BatchableContext info, List<SObject> scope) {
        CT_UI.Common_Database.secureDelete2(scope, false);
    }

    public void finish(Database.BatchableContext BC) {
    }
}