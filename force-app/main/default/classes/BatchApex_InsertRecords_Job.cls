public with sharing class BatchApex_InsertRecords_Job implements Database.Batchable<SObject> {
    //Class is being repurposed to be more specific to RIO Campaign Job
    private List<SObject> queue;
    private Set<Id> setCampaignIds;
    public BatchApex_InsertRecords_Job(List<SObject> lstRecords, Set<Id> setIds) {
        queue = lstRecords;
        setCampaignIds = setIds;
    }
    public List<SObject> start(Database.BatchableContext BC) {
        return queue;
    }

    public void execute(Database.BatchableContext info, List<SObject> scope) {
        insert scope;
    }

    public void finish(Database.BatchableContext BC) {
        if (setCampaignIds != null) {
            List<Campaign> lstCampaignsToUpdate = new List<Campaign>();
            for (Id cId : setCampaignIds) {
                lstCampaignsToUpdate.add(new Campaign(Id=cId, Member_Status__c='Completed', Rollup_Status__c='Submitted'));
            }
            system.debug('Updating Campaign: ' + lstCampaignsToUpdate);
            update lstCampaignsToUpdate;

            //Database.executeBatch(new BatchApex_MailingRecipientCount_Job(), 2000);
        }
    }
}