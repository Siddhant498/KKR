public with sharing class CampaignInvestorHandler {
    public void updateCampaignGenerateContactStatus(List<Campaign_Investor__c> lstCampaignInvestor) {
        Map<Id, Campaign> mapCampaignToUpdate = new Map<Id, Campaign>();
        for(Campaign_Investor__c objCampaignInvestor : lstCampaignInvestor) {
            mapCampaignToUpdate.put(objCampaignInvestor.Campaign__c, new Campaign(
                    Id = objCampaignInvestor.Campaign__c,
                    Generate_Contact_Status__c = Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_CHANGED_NOT_RUN
            ));
        }
        update mapCampaignToUpdate.values();
    }
}