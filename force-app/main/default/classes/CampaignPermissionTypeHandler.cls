public with sharing class CampaignPermissionTypeHandler {
    public void updateCampaignGenerateContactStatus(List<Campaign_Permission_Type__c> lstCampaignPermissionType) {
        Map<Id, Campaign> mapCampaignToUpdate = new Map<Id, Campaign>();
        for(Campaign_Permission_Type__c objCPT : lstCampaignPermissionType) {
            mapCampaignToUpdate.put(objCPT.Campaign__c, new Campaign(
                    Id = objCPT.Campaign__c,
                    Generate_Contact_Status__c = Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_CHANGED_NOT_RUN
            ));
        }
        update mapCampaignToUpdate.values();
    }
}