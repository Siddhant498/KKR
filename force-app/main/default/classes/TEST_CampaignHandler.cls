@IsTest
public class TEST_CampaignHandler {

    private static Campaign objCampaign;

    @TestSetup
    static void setupData() {
        Id idRecType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('CKA').getRecordTypeId();
        Account objAccount = new Account(Name = 'Test Account', RecordTypeId=idRecType);
        insert objAccount;

        objCampaign = new Campaign(Name='Test Campaign', Fund_s_Investor_Count__c=0);
        insert objCampaign;

        CT_PE__Account_Vehicle__c objInvestor = new CT_PE__Account_Vehicle__c(Name='Test Investor', CT_PE__Account__c=objAccount.Id);
        insert objInvestor;

        CT_PE__Fund_Vehicle__c objFund = new CT_PE__Fund_Vehicle__c(Name='Test Fund');
        insert objFund;

        insert new Campaign_Fund__c(Campaign__c=objCampaign.Id, Fund__c=objFund.Id);
        insert new CT_PE__Finaccount__c(
                CT_PE__Account__c=objAccount.Id,
                CT_PE__Fund_Vehicle__c=objFund.Id,
                CT_PE__Account_Vehicle__c=objInvestor.Id,
                Active_Investor__c=true
        );
    }

    @IsTest
    static void testCountFundActiveInvestor() {
        getData();
        System.assertEquals(0, objCampaign.Fund_s_Investor_Count__c);
        Test.startTest();
        update objCampaign;
        Test.stopTest();
        getData();
        System.assertEquals(1, objCampaign.Fund_s_Investor_Count__c);
    }

    public static testMethod void test_GenerateContactStatus() {
        Campaign parentCampaign = new Campaign(Name='Parent Campaign', RecordTypeId=Schema.SObjectType.Campaign.getRecordTypeInfosByDeveloperName().get('Parent_Campaign').getRecordTypeId());
        insert parentCampaign;

        Campaign childCampaign1 = new Campaign(Name='Child Campaign 1', ParentId=parentCampaign.Id, Generate_Contact_Status__c=Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_COMPLETE);
        Campaign childCampaign2 = new Campaign(Name='Child Campaign 2', ParentId=parentCampaign.Id, Generate_Contact_Status__c=Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_IN_PROGRESS);
        insert new List<Campaign>{childCampaign1, childCampaign2};

        parentCampaign = [select Id, Generate_Contact_Status__c from Campaign where Id = :parentCampaign.Id];
        system.assertEquals(Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_IN_PROGRESS, parentCampaign.Generate_Contact_Status__c);

        childCampaign2.Generate_Contact_Status__c=Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_COMPLETE;
        update childCampaign2;

        parentCampaign = [select Id, Generate_Contact_Status__c from Campaign where Id = :parentCampaign.Id];
        system.assertEquals(Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_COMPLETE, parentCampaign.Generate_Contact_Status__c);

    }

    private static void getData() {
        objCampaign = [SELECT Id, Fund_s_Investor_Count__c FROM Campaign LIMIT 1];
    }
}