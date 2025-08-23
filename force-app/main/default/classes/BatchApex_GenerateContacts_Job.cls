@JsonAccess(serializable='always' deserializable='always')
public with sharing class BatchApex_GenerateContacts_Job implements Database.Batchable<SObject>, Database.Stateful {
    private Id campaignId;
    private Set<String> setAddedEmails;

    public BatchApex_GenerateContacts_Job (Id cId) {
        campaignId = cId;
    }

    public Database.QueryLocator start(Database.BatchableContext BC) {
        setAddedEmails = new Set<String>();
        Mailing_Setting__mdt mailingSetting = Mailing_Setting__mdt.getInstance('Bounced_Email_Inclusion');
        String sQuery = 'SELECT Id, Campaign__c, Contact__c, Contact__r.Portal_Email__c, Contact__r.Email, Fund__c, Investor__c, Campaign_Fund__c, Campaign_Investor__c FROM Mailing_Recipient__c WHERE Campaign__c = :campaignId';
        if (!mailingSetting.Enabled__c) {
            sQuery += ' AND Contact__r.Has_hard_bounced__c = false';
        }
        return Database.getQueryLocator(sQuery);
    }

    public void execute(Database.BatchableContext info, List<SObject> scope) {
        List<Mailing_Recipient__c> lstMailingRecipients = (List<Mailing_Recipient__c>) scope;
        List<CampaignMember> lstCampaignMembersToInsert = new List<CampaignMember>();

        for (Mailing_Recipient__c mr : lstMailingRecipients) {
            if (setAddedEmails.add(mr.Contact__r.Email)) {
                CampaignMember newCampaignMember = new CampaignMember(
                        CampaignId = mr.Campaign__c,
                        Status = 'Sent',
                        Fund__c = mr.Fund__c,
                        Investor__c = mr.Investor__c,
                        Mailing_Recipient__c = mr.Id,
                        Campaign_Fund__c = mr.Campaign_Fund__c,
                        Campaign_Investor__c = mr.Campaign_Investor__c,
                        ContactId = mr.Contact__c
                );
                lstCampaignMembersToInsert.add(newCampaignMember);
            }
        }

        if (lstCampaignMembersToInsert.size() > 0) {
            insert lstCampaignMembersToInsert;
        }
    }

    public void finish(Database.BatchableContext BC) {
        List<Campaign> lstCampaignsToUpdate = new List<Campaign>();
        lstCampaignsToUpdate.add(
                new Campaign(Id = campaignId, Generate_Contact_Status__c=Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_COUNTING_CAMPAIGN_MEMBERS)
        );
        Database.update(lstCampaignsToUpdate, false);
    }
}