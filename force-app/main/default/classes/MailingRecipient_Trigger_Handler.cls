public with sharing class MailingRecipient_Trigger_Handler {

    /*public void updateCampaignListCounts(List<Mailing_Recipient__c> lstMailingRecipients) {
        Set<Id> setCampaignIds = new Set<Id>();
        for (Mailing_Recipient__c mailingRecipient : lstMailingRecipients) {
            setCampaignIds.add(mailingRecipient.Campaign__c);
        }
        List<Mailing_Recipient__c> lstCampaignMailingRecipients = [select Id, Campaign__c, Campaign__r.ParentId, Fund__c, Investor__c, Permission_Type__c from Mailing_Recipient__c where Campaign__c in :setCampaignIds];

        Map<String, Integer> mapCampaign_Funds = new Map<String, Integer>();
        Map<String, Integer> mapCampaign_Investors = new Map<String, Integer>();
        Map<String, Integer> mapCampaign_Permissions = new Map<String, Integer>();
        Map<Id, List<Id>> mapParent_Campaign = new Map<Id, List<Id>>();
        for (Mailing_Recipient__c mailingRecipient : lstCampaignMailingRecipients) {
            system.debug('mailingRecipient: ' + mailingRecipient);
            if (mailingRecipient.Fund__c != null) {
                if (mapCampaign_Funds.get(mailingRecipient.Campaign__c + '|' + mailingRecipient.Fund__c) == null)
                    mapCampaign_Funds.put(mailingRecipient.Campaign__c + '|' + mailingRecipient.Fund__c, 0);

                mapCampaign_Funds.put(mailingRecipient.Campaign__c + '|' + mailingRecipient.Fund__c, mapCampaign_Funds.get(mailingRecipient.Campaign__c + '|' + mailingRecipient.Fund__c)+1);
            }

            if (mailingRecipient.Investor__c != null) {
                if (mapCampaign_Investors.get(mailingRecipient.Campaign__c + '|' + mailingRecipient.Investor__c) == null)
                    mapCampaign_Investors.put(mailingRecipient.Campaign__c + '|' + mailingRecipient.Investor__c, 0);

                mapCampaign_Investors.put(mailingRecipient.Campaign__c + '|' + mailingRecipient.Investor__c, mapCampaign_Investors.get(mailingRecipient.Campaign__c + '|' + mailingRecipient.Investor__c)+1);
            }

            if (mailingRecipient.Permission_Type__c != null) {
                if (mapCampaign_Permissions.get(mailingRecipient.Campaign__c + '|' + mailingRecipient.Permission_Type__c) == null)
                    mapCampaign_Permissions.put(mailingRecipient.Campaign__c + '|' + mailingRecipient.Permission_Type__c, 0);

                mapCampaign_Permissions.put(mailingRecipient.Campaign__c + '|' + mailingRecipient.Permission_Type__c, mapCampaign_Permissions.get(mailingRecipient.Campaign__c + '|' + mailingRecipient.Permission_Type__c)+1);
            }
        }

        system.debug('mapCampaign_Investors: ' + mapCampaign_Investors);

        List<Campaign_Fund__c> lstCampaignFundsToUpdate = new List<Campaign_Fund__c>();
        List<Campaign_Investor__c> lstCampaignInvestorsToUpdate = new List<Campaign_Investor__c>();
        List<Campaign_Permission_Type__c> lstCampaignPermissionTypesToUpdate = new List<Campaign_Permission_Type__c>();
        for (Campaign c : [select Id,   (select Id, Fund__c, of_Contacts__c from Campaign_Funds__r),
                                        (select Id, Investor__c, of_Contacts__c from Campaign_Investors__r),
                                        (select Id, Permission_Type__c, of_Contacts__c from Campaign_Permission_Types__r) from Campaign where Id in :setCampaignIds]) {
            for (Campaign_Fund__c cFund : c.Campaign_Funds__r) {
                if (mapCampaign_Funds.get(c.Id + '|' + cFund.Fund__c) != null) {
                    Integer fundCount = mapCampaign_Funds.get(c.Id + '|' + cFund.Fund__c);
                    if (cFund.of_Contacts__c != fundCount) {
                        lstCampaignFundsToUpdate.add(new Campaign_Fund__c(Id = cFund.Id, of_Contacts__c = fundCount));
                    }
                }
            }
            for (Campaign_Investor__c cInvestor : c.Campaign_Investors__r) {
                if (mapCampaign_Investors.get(c.Id + '|' + cInvestor.Investor__c) != null) {
                    Integer investorCount = mapCampaign_Investors.get(c.Id + '|' + cInvestor.Investor__c);
                    if (cInvestor.of_Contacts__c != investorCount) {
                        lstCampaignInvestorsToUpdate.add(new Campaign_Investor__c(Id = cInvestor.Id, of_Contacts__c = investorCount));
                    }
                }
            }
            for (Campaign_Permission_Type__c cPermissionType : c.Campaign_Permission_Types__r) {
                if (mapCampaign_Permissions.get(c.Id + '|' + cPermissionType.Permission_Type__c) != null) {
                    Integer permissionTypeCount = mapCampaign_Permissions.get(c.Id + '|' + cPermissionType.Permission_Type__c);
                    if (cPermissionType.of_Contacts__c != permissionTypeCount) {
                        lstCampaignPermissionTypesToUpdate.add(new Campaign_Permission_Type__c(Id = cPermissionType.Id, of_Contacts__c = permissionTypeCount));
                    }
                }
            }
        }

        Database.executeBatch(new BatchApex_UpdateRecords_Job(lstCampaignFundsToUpdate), 2000);
        Database.executeBatch(new BatchApex_UpdateRecords_Job(lstCampaignInvestorsToUpdate), 2000);
        Database.executeBatch(new BatchApex_UpdateRecords_Job(lstCampaignPermissionTypesToUpdate), 2000);
    }*/
}