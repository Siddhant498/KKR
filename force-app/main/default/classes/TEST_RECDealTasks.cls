@IsTest(SeeAllData=false)
private class TEST_RECDealTasks{
    @TestSetup
    static void setupData(){
        Account objAccount = new Account(Name='Test Account');
        insert objAccount;
        CT_PE__Project__c objDeal = new CT_PE__Project__c(
            CT_PE__Account__c = objAccount.Id,
            Name = 'Test Project'
        );
        insert objDeal;
    }
    @IsTest
    static void test_KCOREmessage() {
        Test.startTest();
        CT_PE__Project__c deal =[SELECT id FROM CT_PE__Project__c LIMIT 1];
        deal.JPB_Error_Message__c  = 'welp';
        update deal;
        REC_DealTasks_Banner.findJPBStatus(deal.Id);
        Test.stopTest();
        System.assertEquals('welp', REC_DealTasks_Banner.findJPBStatus(deal.Id));
    }
}