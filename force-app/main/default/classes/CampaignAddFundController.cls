public with sharing class CampaignAddFundController {
    public CampaignAddFundController(ApexPages.StandardController stdCtrl) {
    }

    @RemoteAction
    public static Set<CT_PE__Fund_Vehicle__c> getPromptFunds(List<String> fundIds) {
        System.debug(LoggingLevel.DEBUG, 'Fund Ids: ' + fundIds);
        Set<CT_PE__Fund_Vehicle__c> setPromptFund = new Set<CT_PE__Fund_Vehicle__c>();
        for (FoF_Control__c fofControl : [
            SELECT Id, Prompt_Fund__c, Prompt_Fund__r.Name
            FROM FoF_Control__c
            WHERE Post_to_Fund__c IN :fundIds
        ]) {
            setPromptFund.add(fofControl.Prompt_Fund__r);
        }
        return setPromptFund;
    }
}