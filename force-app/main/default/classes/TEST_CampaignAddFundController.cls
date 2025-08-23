@IsTest
private class TEST_CampaignAddFundController {
    @IsTest
    static void testPromptFund() {
        CT_PE__Fund_Vehicle__c objFund = new CT_PE__Fund_Vehicle__c(Name = 'Test Fund');
        CT_PE__Fund_Vehicle__c objPromptFund = new CT_PE__Fund_Vehicle__c(Name = 'Test Prompt Fund');
        insert new List<CT_PE__Fund_Vehicle__c>{ objFund, objPromptFund };
        FoF_Control__c objFoFControl = new FoF_Control__c(
            Post_to_Fund__c = objFund.Id,
            Prompt_Fund__c = objPromptFund.Id
        );
        insert objFoFControl;
        Test.startTest();
        CampaignAddFundController ctrl = new CampaignAddFundController(null);
        Set<CT_PE__Fund_Vehicle__c> setPromptFund = CampaignAddFundController.getPromptFunds(
            new List<String>{ objFund.Id }
        );
        Test.stopTest();
        System.assert(!setPromptFund.isEmpty());
    }
}