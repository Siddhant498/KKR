@IsTest
private class TEST_CampaignPermissionTypeHandler {
    private static Campaign objCampaign;
    private static CT_PE__Permission_Type__c objPermissionType;

    @TestSetup
    static void setupData() {
        objCampaign = new Campaign(Name='Test Campaign');
        insert objCampaign;
        objPermissionType = new CT_PE__Permission_Type__c(Name='Test Permission Type');
        insert objPermissionType;
    }

    @IsTest
    static void test_updateCampaignGenerateContactStatus() {
        getData();
        Campaign_Permission_Type__c objCPT = new Campaign_Permission_Type__c(
                Campaign__c=objCampaign.Id,
                Permission_Type__c=objPermissionType.Id
        );
        System.assertEquals(Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_NOT_RUN, objCampaign.Generate_Contact_Status__c);
        Test.startTest();
        insert objCPT;
        objCampaign = getCampaignById(objCampaign.Id);
        System.assertEquals(Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_CHANGED_NOT_RUN, objCampaign.Generate_Contact_Status__c);
        objCampaign.Generate_Contact_Status__c = Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_NOT_RUN;
        update objCampaign;
        update objCPT;
        objCampaign = getCampaignById(objCampaign.Id);
        System.assertEquals(Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_CHANGED_NOT_RUN, objCampaign.Generate_Contact_Status__c);
        objCampaign.Generate_Contact_Status__c = Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_NOT_RUN;
        update objCampaign;
        delete objCPT;
        Test.stopTest();
        objCampaign = getCampaignById(objCampaign.Id);
        System.assertEquals(Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_CHANGED_NOT_RUN, objCampaign.Generate_Contact_Status__c);
    }

    static Campaign getCampaignById(Id idCampaign) {
        return [SELECT Id, Generate_Contact_Status__c FROM Campaign WHERE Id=:idCampaign];
    }

    static void getData() {
        objCampaign = [SELECT Id, Generate_Contact_Status__c FROM Campaign LIMIT 1];
        objPermissionType = [SELECT Id FROM CT_PE__Permission_Type__c LIMIT 1];
    }
}