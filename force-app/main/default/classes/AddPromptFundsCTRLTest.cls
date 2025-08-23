@IsTest
public with sharing class AddPromptFundsCTRLTest {
    @TestSetup
    static void setupData() {
        Account objAccount = new Account(Name = 'Test', BillingState = 'New York', BillingCountry = 'United States');
        insert objAccount;
        Campaign objCampaign = new Campaign(Name = 'Test');
        insert objCampaign;
        CT_PE__Fund_Vehicle__c objFund = new CT_PE__Fund_Vehicle__c(Name = 'Test Fund');
        CT_PE__Fund_Vehicle__c objPromptFund = new CT_PE__Fund_Vehicle__c(Name = 'Test Prompt Fund');
        insert new List<CT_PE__Fund_Vehicle__c>{ objFund, objPromptFund };
        FoF_Control__c objFoFControl = new FoF_Control__c(
            Post_to_Fund__c = objFund.Id,
            Prompt_Fund__c = objPromptFund.Id
        );
        insert objFoFControl;
        Campaign_Fund__c objCampaignFund = new Campaign_Fund__c(Campaign__c = objCampaign.Id, Fund__c = objFund.Id);
        insert objCampaignFund;
    }

    @IsTest
    public static void testAddPromptFunds() {
        Campaign objCampaign = [SELECT Id FROM Campaign];
        Test.startTest();
        List<Campaign_Fund__c> lstCampaignFund = AddPromptFundsCTRL.addPromptFunds(objCampaign.Id);
        Test.stopTest();
        System.assert(!lstCampaignFund.isEmpty());
    }
}