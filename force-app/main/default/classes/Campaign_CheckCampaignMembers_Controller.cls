public with sharing class Campaign_CheckCampaignMembers_Controller {
    @AuraEnabled
    public static Map<String,String> checkCampaignMembers(Id campaignId) {
        Campaign batchCampaign = [SELECT Id, Deduplicate_By__c FROM Campaign WHERE Id = :campaignId];
        Boolean isEmailFund = false;
        if (batchCampaign.Deduplicate_By__c == 'Fund + Email') {
            isEmailFund = true;
        }

        Set<String> mrContactEmails = new Set<String>();
        for (Mailing_Recipient__c mr : [
                SELECT Id, Contact__c, Contact__r.Email, Fund__c
                FROM Mailing_Recipient__c
                WHERE Campaign__c = :campaignId
        ]) {
            if (isEmailFund) {
                mrContactEmails.add(mr.Contact__r.Email + '|' + mr.Fund__c);
            } else {
                mrContactEmails.add(mr.Contact__r.Email);
            }
        }

        Set<String> setCampaignMemberEmails = new Set<String>();
        for (CampaignMember cm : [
                SELECT Id, ContactId, Contact.Email, LeadId, Lead.Email, Fund__c
                FROM CampaignMember
                WHERE CampaignId = :campaignId
        ]) {
            if (isEmailFund) {
                if (cm.LeadId != null && cm.Lead.Email != null) {
                    setCampaignMemberEmails.add(cm.Lead.Email + '|' + cm.Fund__c);
                } else {
                    setCampaignMemberEmails.add(cm.Contact.Email + '|' + cm.Fund__c);
                }
            } else {
                if (cm.LeadId != null && cm.Lead.Email != null) {
                    setCampaignMemberEmails.add(cm.Lead.Email);
                } else {
                    setCampaignMemberEmails.add(cm.Contact.Email);
                }
            }
        }
        system.debug('mrContactEmails: ' + mrContactEmails);
        system.debug('setCampaignMemberEmails: ' + setCampaignMemberEmails);

        List<String> lstContactEmailsNoCampaignMember = new List<String>();

        for (String mrContact : mrContactEmails) {
            if (!setCampaignMemberEmails.contains(mrContact)) {
                lstContactEmailsNoCampaignMember.add(mrContact);
            }
        }

        System.debug(String.join(lstContactEmailsNoCampaignMember, ', '));
        System.debug('Num Records: ' + lstContactEmailsNoCampaignMember.size());

        Map<String,String> response = new Map<String,String>();
        response.put('expected', JSON.serialize(mrContactEmails.size()));
        response.put('actual', JSON.serialize(setCampaignMemberEmails.size()));
        response.put('emails', JSON.serialize(String.join(lstContactEmailsNoCampaignMember, ', ')));
        return response;

    }
}