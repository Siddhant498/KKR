public with sharing class AddPromptFundsCTRL {
    @AuraEnabled
    public static List<Campaign_Fund__c> addPromptFunds(Id recordId) {
        if (recordId.getSobjectType() != Campaign.getSobjectType()) {
            throw new AuraHandledException(
                recordId.getSobjectType().getDescribe().getLabel() + ' is not supported for this functionality.'
            );
        }
        List<Campaign_Fund__c> lstCampaignFundToInsert = new List<Campaign_Fund__c>();
        for (FoF_Control__c fofControl : [
            SELECT Id, Prompt_Fund__c, Prompt_Fund__r.Name
            FROM FoF_Control__c
            WHERE
                Post_to_Fund__c IN (SELECT Fund__c FROM Campaign_Fund__c WHERE Campaign__c = :recordId)
                AND Prompt_Fund__c NOT IN (SELECT Fund__c FROM Campaign_Fund__c WHERE Campaign__c = :recordId)
        ]) {
            lstCampaignFundToInsert.add(
                new Campaign_Fund__c(
                    Campaign__c = recordId,
                    Fund__c = fofControl.Prompt_Fund__c,
                    Fund__r = fofControl.Prompt_Fund__r
                )
            );
        }
        insert lstCampaignFundToInsert;
        return lstCampaignFundToInsert;
    }
}