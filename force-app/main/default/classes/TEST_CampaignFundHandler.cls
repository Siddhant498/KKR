@IsTest
private class TEST_CampaignFundHandler {
    private static Campaign objCampaign;
    private static CT_PE__Fund_Vehicle__c objFund;

    @TestSetup
    static void setupData() {
        objCampaign = new Campaign(Name='Test Campaign');
        insert objCampaign;
        objFund = new CT_PE__Fund_Vehicle__c(Name='Test Fund');
        insert objFund;
    }

    @IsTest
    static void test_updateCampaignGenerateContactStatus() {
        getData();
        Campaign_Fund__c objCampaignFund = new Campaign_Fund__c(
                Campaign__c=objCampaign.Id,
                Fund__c=objFund.Id
        );
        System.assertEquals(Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_NOT_RUN, objCampaign.Generate_Contact_Status__c);
        Test.startTest();
        insert objCampaignFund;
        objCampaign = getCampaignById(objCampaign.Id);
        System.assertEquals(Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_CHANGED_NOT_RUN, objCampaign.Generate_Contact_Status__c);
        objCampaign.Generate_Contact_Status__c = Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_NOT_RUN;
        update objCampaign;
        update objCampaignFund;
        objCampaign = getCampaignById(objCampaign.Id);
        System.assertEquals(Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_CHANGED_NOT_RUN, objCampaign.Generate_Contact_Status__c);
        objCampaign.Generate_Contact_Status__c = Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_NOT_RUN;
        update objCampaign;
        delete objCampaignFund;
        Test.stopTest();
        objCampaign = getCampaignById(objCampaign.Id);
        System.assertEquals(Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_CHANGED_NOT_RUN, objCampaign.Generate_Contact_Status__c);
    }

    static Campaign getCampaignById(Id idCampaign) {
        return [SELECT Id, Generate_Contact_Status__c FROM Campaign WHERE Id=:idCampaign];
    }

    static void getData() {
        objCampaign = [SELECT Id, Generate_Contact_Status__c FROM Campaign LIMIT 1];
        objFund = [SELECT Id FROM CT_PE__Fund_Vehicle__c LIMIT 1];
    }
}