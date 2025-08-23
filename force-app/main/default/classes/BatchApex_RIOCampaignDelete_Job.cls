public with sharing class BatchApex_RIOCampaignDelete_Job implements Database.Batchable<sObject>, Database.Stateful {
    private static final string ADHOCMAILING = 'Ad Hoc Mailing';
    List<CampaignMember> lstCampaignMembersToDelete;
    List<Mailing_Recipient__c> lstMailingRecipientsToDelete;
    public Database.QueryLocator start(Database.BatchableContext BC) {
        lstCampaignMembersToDelete = new List<CampaignMember>();
        lstMailingRecipientsToDelete = new List<Mailing_Recipient__c>();
        String query = 'select Id, To_Active_Investors_Only__c, Fund__c, Investor__c, Doc_Type_1__c from Campaign where RIO_Campaign_Delete_Fired__c = false and Disable_Member_Generation__c=false';

        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext info, List<Campaign> scope) {
        Set<Id> setCampaignIds = new Set<Id>();
        for (Campaign c : scope) {
            setCampaignIds.add(c.Id);
        }

        lstCampaignMembersToDelete.addAll([select Id from CampaignMember where CampaignId in :setCampaignIds]);
        lstMailingRecipientsToDelete.addAll([select Id from Mailing_Recipient__c where Campaign__c in :setCampaignIds]);

        List<Campaign> lstCampaignsToUpdate = new List<Campaign>();
        for (Campaign c : scope) {
            lstCampaignsToUpdate.add(new Campaign(Id=c.Id, RIO_Campaign_Delete_Fired__c=true, Member_Status__c='Submitted'));
        }
        Database.update(lstCampaignsToUpdate,false);
    }
    public void finish(Database.BatchableContext BC) {
        system.debug('lstMailingRecipientsToDelete: ' +lstMailingRecipientsToDelete);
        Database.executeBatch(new BatchApex_DeleteCampaignMembers_Job(lstCampaignMembersToDelete, lstMailingRecipientsToDelete), 2000);
    }
}