@IsTest
private class TEST_CampaignInvestorHandler {
    private static Campaign objCampaign;
    private static CT_PE__Account_Vehicle__c objInvestor;

    @TestSetup
    static void setupData() {
        Id idRecType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Advisor').getRecordTypeId();
        Account objAccount = new Account(Name='Test Account', RecordTypeId=idRecType);
        insert objAccount;
        objCampaign = new Campaign(Name='Test Campaign');
        insert objCampaign;
        objInvestor = new CT_PE__Account_Vehicle__c(Name='Test Investor', CT_PE__Account__c=objAccount.Id);
        insert objInvestor;
    }

    @IsTest
    static void test_updateCampaignGenerateContactStatus() {
        getData();
        Campaign_Investor__c objCampaignInvestor = new Campaign_Investor__c(
                Campaign__c=objCampaign.Id,
                Investor__c=objInvestor.Id
        );
        System.assertEquals(Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_NOT_RUN, objCampaign.Generate_Contact_Status__c);
        Test.startTest();
        insert objCampaignInvestor;
        objCampaign = getCampaignById(objCampaign.Id);
        System.assertEquals(Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_CHANGED_NOT_RUN, objCampaign.Generate_Contact_Status__c);
        objCampaign.Generate_Contact_Status__c = Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_NOT_RUN;
        update objCampaign;
        update objCampaignInvestor;
        objCampaign = getCampaignById(objCampaign.Id);
        System.assertEquals(Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_CHANGED_NOT_RUN, objCampaign.Generate_Contact_Status__c);
        objCampaign.Generate_Contact_Status__c = Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_NOT_RUN;
        update objCampaign;
        delete objCampaignInvestor;
        Test.stopTest();
        objCampaign = getCampaignById(objCampaign.Id);
        System.assertEquals(Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_CHANGED_NOT_RUN, objCampaign.Generate_Contact_Status__c);
    }

    static Campaign getCampaignById(Id idCampaign) {
        return [SELECT Id, Generate_Contact_Status__c FROM Campaign WHERE Id=:idCampaign];
    }

    static void getData() {
        objCampaign = [SELECT Id, Generate_Contact_Status__c FROM Campaign LIMIT 1];
        objInvestor = [SELECT Id FROM CT_PE__Account_Vehicle__c LIMIT 1];
    }
}