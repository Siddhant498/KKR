@JsonAccess(serializable='always' deserializable='always')
public with sharing class BatchApex_GenerateLeads_Job implements Database.Batchable<SObject>, Database.Stateful {
    private Id campaignId;
    private static final string ADHOCMAILING = 'Ad Hoc Mailing';
    private Map<String, Mailing_Recipient__c> mapKey_MailingRecipient;

    public BatchApex_GenerateLeads_Job (Id cId) {
        campaignId = cId;
    }

    public Database.QueryLocator start(Database.BatchableContext BC) {
        mapKey_MailingRecipient = new Map<String, Mailing_Recipient__c>();
        Mailing_Setting__mdt mailingSetting = Mailing_Setting__mdt.getInstance('Bounced_Email_Inclusion');
        String mrQuery = 'SELECT Id, Campaign__c, Contact__c, Contact__r.FirstName, Contact__r.LastName, Contact__r.Email, ' +
                'Contact__r.Account.Name, Contact__r.Portal_Email__c, Fund__c, Investor__c, Campaign_Fund__c, ' +
                'Campaign__r.Contact_Details__c, Campaign__r.Conference_Call_Details__c, Campaign__r.Explanation_Description__c, ' +
                'Campaign__r.Description, Campaign_Investor__c, Campaign__r.Deduplicate_By__c ' +
                'FROM Mailing_Recipient__c ' +
                'WHERE Campaign__c = :campaignId ';
        if (!mailingSetting.Enabled__c) {
            mrQuery += ' AND Contact__r.Has_hard_bounced__c = false';
        }

        return Database.getQueryLocator(mrQuery);
    }

    public void execute(Database.BatchableContext info, List<Mailing_Recipient__c> lstMailingRecipients) {
        Map<Id, Mailing_Recipient__c> mapMailingRecipientsByIds = new Map<Id, Mailing_Recipient__c>();
        Set<String> mrKeys = new Set<String>();
        for (Mailing_Recipient__c mr : lstMailingRecipients) {
            String key;
            if (mr.Campaign__r.Deduplicate_By__c == 'Fund + Email') {
                key = mr.Contact__r.Email + '|' + mr.Fund__c;
            } else {
                key = mr.Contact__r.Email;
            }
            if (!mapKey_MailingRecipient.containsKey(key)) {
                mapKey_MailingRecipient.put(key, mr);
                mrKeys.add(key);
            }
            mapMailingRecipientsByIds.put(mr.Id, mr);
        }

        List<Lead> lstLeadsToInsert = new List<Lead>();
        List<String> lstMRKEYS = new List<String>(mrKeys);
        for (String key : lstMRKEYS) {
            Mailing_Recipient__c mr = mapKey_MailingRecipient.get(key);
            Lead l = new Lead(
                    Campaign__c = campaignId,
                    RIO_Contact__c = mr.Contact__c,
                    FirstName = mr.Contact__r.FirstName,
                    LastName = mr.Contact__r.LastName,
                    Company = mr.Contact__r.Account.Name,
                    Email = mr.Contact__r.Email,
                    Contact_Details_DM__c = mr.Campaign__r.Contact_Details__c,
                    Conference_Call_Details_DM__c = mr.Campaign__r.Conference_Call_Details__c,
                    Explanation_Description_DM__c = mr.Campaign__r.Explanation_Description__c,
                    Description = mr.Campaign__r.Description,
                    Mailing_Recipient__c = mr.Id,
                    Fund__c = mr.Fund__c,
                    Investor__c = mr.Investor__c,
                    Campaign_Fund__c = mr.Campaign_Fund__c,
                    Campaign_Investor__c = mr.Campaign_Investor__c
            );
            lstLeadsToInsert.add(l);
        }

        insert lstLeadsToInsert;

        List<CampaignMember> lstCampaignMembersToInsert = new List<CampaignMember>();
        List<Mailing_Recipient__c> lstMailingRecipientsToUpdate = new List<Mailing_Recipient__c>();
        for (Lead l : lstLeadsToInsert) {
            Mailing_Recipient__c mr = mapMailingRecipientsByIds.get(l.Mailing_Recipient__c);
            mr.Lead__c = l.Id;
            lstMailingRecipientsToUpdate.add(mr);

            CampaignMember newCampaignMember = new CampaignMember(
                    CampaignId = mr.Campaign__c,
                    Status = 'Sent',
                    Fund__c = mr.Fund__c,
                    Investor__c = mr.Investor__c,
                    Mailing_Recipient__c = mr.Id,
                    Campaign_Fund__c = mr.Campaign_Fund__c,
                    Campaign_Investor__c = mr.Campaign_Investor__c
            );

            newCampaignMember.LeadId = l.Id;
            lstCampaignMembersToInsert.add(newCampaignMember);
        }

        if (lstMailingRecipientsToUpdate.size() > 0) {
            update lstMailingRecipientsToUpdate;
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