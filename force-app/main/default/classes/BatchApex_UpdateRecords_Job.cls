public with sharing class BatchApex_UpdateRecords_Job implements Database.Batchable<SObject> {
    private List<SObject> queue;
    public BatchApex_UpdateRecords_Job(List<SObject> lstRecords) {
        queue = lstRecords;
    }
    public List<SObject> start(Database.BatchableContext BC) {
        return queue;
    }

    public void execute(Database.BatchableContext info, List<SObject> scope) {
        update scope;
    }

    public void finish(Database.BatchableContext BC) {}
}