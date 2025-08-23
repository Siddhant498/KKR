public with sharing class CampaignFundHandler {

    public void updateCampaignGenerateContactStatus(List<Campaign_Fund__c> lstCampaignFund) {
        Map<Id, Campaign> mapCampaignToUpdate = new Map<Id, Campaign>();
        for(Campaign_Fund__c objCampaignFund : lstCampaignFund) {
            if(!mapCampaignToUpdate.containsKey(objCampaignFund.Campaign__c)){
                mapCampaignToUpdate.put(objCampaignFund.Campaign__c, new Campaign(
                        Id = objCampaignFund.Campaign__c,
                        Generate_Contact_Status__c = Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_CHANGED_NOT_RUN
                ));
            }
        }
        update mapCampaignToUpdate.values();
    }
}