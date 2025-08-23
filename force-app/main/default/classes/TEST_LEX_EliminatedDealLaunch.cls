@IsTest(SeeAllData=false)
private class TEST_LEX_EliminatedDealLaunch {
    @TestSetup
    static void setupData() {
        Account objAccount = new Account(Name = 'Test Account');
        insert objAccount;
		
        CT_PE__Project__c objDeal = new CT_PE__Project__c(
            CT_PE__Account__c = objAccount.Id,
            Status_REE__c = 'Preview',
            Name = 'Test Project'
        );
        insert objDeal;
    }

    @IsTest
    static void test_getDealStatus() {
        Test.startTest();
        String dealId = [SELECT id FROM CT_PE__Project__c LIMIT 1].id;
        String dealStatus = LEX_EliminatedDealLaunch.getDealStatus(dealId);
        Test.stopTest();

        System.assertEquals('Preview', dealStatus);
    }
}