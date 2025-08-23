@IsTest
private class TEST_RIOCampaignAction_Controller {
    static Account objAccount;
    static Fund_Group__c objFundGroup;

    @TestSetup
    static void setupData() {
        objAccount = new Account(Name = 'Test Account');
        insert objAccount;
        objFundGroup = new Fund_Group__c(Name = 'Test Fund Group');
        insert objFundGroup;
        CT_PE__Fund_Vehicle__c objFund = new CT_PE__Fund_Vehicle__c(Name = 'Test Fund');
        insert objFund;
        Fund_Grouping__c objFundGrouping = new Fund_Grouping__c(Fund_Group__c = objFundGroup.Id, Fund__c = objFund.Id);
        insert objFundGrouping;
        CT_PE__Account_Vehicle__c objInvestor = new CT_PE__Account_Vehicle__c(
            Name = 'Test Investor',
            CT_PE__Account__c = objAccount.Id
        );
        insert objInvestor;
        CT_PE__Finaccount__c objInvestment = new CT_PE__Finaccount__c(
            Active_Investor__c = true,
            CT_PE__Account_Vehicle__c = objInvestor.Id,
            CT_PE__Fund_Vehicle__c = objFund.Id,
            CT_PE__Account__c = objAccount.Id
        );
        insert objInvestment;
        CT_PE__Permission_Type__c objPermissionType = new CT_PE__Permission_Type__c(Name = 'Reporting');
        insert objPermissionType;
    }

    @IsTest
    static void testFireBatch() {
        Campaign objCampaign = new Campaign(Name = 'Test Campaign');
        insert objCampaign;
        Test.startTest();
        RIOCampaignAction_Controller.fireBatch(objCampaign.Id);
        Test.stopTest();
    }

    @IsTest
    static void testCreateAdHocCampaign() {
        getData();
        Test.startTest();
        RIOCampaignAction_Controller.createAdHocCampaign(objFundGroup.Id);
        Test.stopTest();
        Campaign objCampaign = [SELECT Id, Template_Type__c FROM Campaign LIMIT 1];
        System.assertEquals('General (Ext)', objCampaign.Template_Type__c);
    }

    @IsTest
    static void testCreateReportingCampaign() {
        getData();
        Test.startTest();
        RIOCampaignAction_Controller.createReportingCampaign(objFundGroup.Id);
        Test.stopTest();
        Campaign objCampaign = [SELECT Id, Template_Type__c FROM Campaign LIMIT 1];
        System.assertEquals('Quarterly Valuations (Ext)', objCampaign.Template_Type__c);
    }

    private static void getData() {
        objAccount = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        objFundGroup = [SELECT Id FROM Fund_Group__c WHERE Name = 'Test Fund Group' LIMIT 1];
    }
}