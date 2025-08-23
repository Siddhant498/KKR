@IsTest(SeeAllData=false)
public class TEST_Campaign_Add_Active_Investors {


    @IsTest
    static void test_syncContactUpdate() {
        Campaign testCampaign = new Campaign(Name='Test Campaign');
        insert testCampaign;

        CT_PE__Fund_Vehicle__c fund = new CT_PE__Fund_Vehicle__c();
        insert fund;

        Campaign_Fund__c campaignFund = new Campaign_Fund__c(Campaign__c=testCampaign.Id, Fund__c=fund.Id);
        insert campaignFund;

        Account testAccount = new Account(Name='Test Account');
        insert testAccount;

        CT_PE__Account_Vehicle__c investor = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=testAccount.Id);
        insert investor;

        CT_PE__Finaccount__c investment = new CT_PE__Finaccount__c(Active_Investor__c=true, CT_PE__Fund_Vehicle__c=fund.Id, CT_PE__Account_Vehicle__c=investor.Id, CT_PE__Account__c=testAccount.Id);
        insert investment;

        Campaign_Add_Active_Investors_Controller.addActiveInvestors(testCampaign.Id);

        testCampaign = [select Id, To_Active_Investors_Only__c from Campaign where Id =:testCampaign.Id];
        system.assertEquals(true, testCampaign.To_Active_Investors_Only__c);

        List<Campaign_Investor__c> lstCampaignInvestors = [select Id from Campaign_Investor__c where Campaign__c = :testCampaign.Id];
        system.assertEquals(1, lstCampaignInvestors.size());

    }

}