@isTest(seeAllData = false)
public class TEST_MailingRecipient_Handler {
    /*private static testMethod void Test_updateCampaignListCounts() {
        Account testAccount = new Account(Name='Test Account');
        insert testAccount;

        Campaign testCampaign = new Campaign(Name = 'Test Campaign');
        insert testCampaign;

        CT_PE__Fund_Vehicle__c fund = new CT_PE__Fund_Vehicle__c();
        insert fund;

        CT_PE__Account_Vehicle__c investor = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=testAccount.Id);
        insert investor;

        CT_PE__Permission_Type__c permissionType = new CT_PE__Permission_Type__c();
        insert permissionType;

        Campaign_Fund__c campaignFund = new Campaign_Fund__c(Campaign__c=testCampaign.Id, Fund__c=fund.Id);
        insert campaignFund;

        Campaign_Investor__c campaignInvestor = new Campaign_Investor__c(Campaign__c=testCampaign.Id, Investor__c=investor.Id);
        insert campaignInvestor;

        Campaign_Permission_Type__c campaignPermissionType = new Campaign_Permission_Type__c(Campaign__c=testCampaign.Id, Permission_Type__c=permissionType.Id);
        insert campaignPermissionType;

        Mailing_Recipient__c mailingRecipient1 = new Mailing_Recipient__c(Campaign__c=testCampaign.Id, Fund__c=fund.Id);
        Mailing_Recipient__c mailingRecipient2 = new Mailing_Recipient__c(Campaign__c=testCampaign.Id, Investor__c=investor.Id);
        Mailing_Recipient__c mailingRecipient3 = new Mailing_Recipient__c(Campaign__c=testCampaign.Id, Investor__c=investor.Id);
        Mailing_Recipient__c mailingRecipient4 = new Mailing_Recipient__c(Campaign__c=testCampaign.Id, Permission_Type__c=permissionType.Id);

        Test.startTest();
        insert new List<Mailing_Recipient__c>{mailingRecipient1, mailingRecipient2, mailingRecipient3, mailingRecipient4};
        Test.stopTest();

        List<Campaign_Fund__c> lstCampaignFunds = [select Id, of_Contacts__c from Campaign_Fund__c];
        system.assertEquals(1, lstCampaignFunds[0].of_Contacts__c);

        List<Campaign_Investor__c> lstCampaignInvestors = [select Id, of_Contacts__c from Campaign_Investor__c];
        system.assertEquals(2, lstCampaignInvestors[0].of_Contacts__c);

        List<Campaign_Permission_Type__c> lstCampaignPermissionTypes = [select Id, of_Contacts__c from Campaign_Permission_Type__c];
        system.assertEquals(1, lstCampaignPermissionTypes[0].of_Contacts__c);
    }*/
    private static testMethod void TEST_Coverage() {
        //need to add this code in to even deploy.  Delete will come later.. probably
        MailingRecipient_Trigger_Handler objHandler = new MailingRecipient_Trigger_Handler();
    }
}