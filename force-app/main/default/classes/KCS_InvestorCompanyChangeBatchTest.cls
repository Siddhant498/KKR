/**
 * @description Test class for KCS_InvestorCompanyChangeBatch class
* @author       Ness Digital Engineering
 * @since       12-Feb-2025
 */
@isTest
private with sharing class KCS_InvestorCompanyChangeBatchTest {

    /**
     * @description Method to create test data for the test class
     */
    @TestSetup
    static void prepareTestData(){
        List<Account> accList = TestDataFactory.createAccount(1,  false);
        for(Account acc : accList){
            acc.CPGC_Institution_Type__c = '491';
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('CKA').getRecordTypeId();
        }
        accList[0].CPGC_Institution_Type__c = '104027';
        insert accList;

        KCS_Account_Vehicle__c investor = TestDataFactory.createInvestor(accList[0].Id);
        KCS_Investment__c investment = TestDataFactory.createInvesment(investor.Id, accList[0].id);
        // added below two lines of code for KS1-3207
        KCS_Finaccount_Transaction__c holding = new KCS_Finaccount_Transaction__c(KCS_Investment__c = investment.Id);
        insert holding;
    }

    /**
     * @description Method to test KCS_InvestorCompanyChangeBatch class
     */
    @isTest
    static void testExecute() {
        List<Account> accList = TestDataFactory.createAccount(1,  false);
        accList[0].Name = 'Test Investor Company';
        insert accList;

        KCS_Account_Vehicle__c accnt = [SELECT Id, Name, KCS_Company__c FROM KCS_Account_Vehicle__c LIMIT 1];
        accnt.KCS_Company__c = accList[0].Id;
        update accnt;
        // Run the batch
        Test.startTest();
        KCS_InvestorCompanyChangeBatch batchJob = new KCS_InvestorCompanyChangeBatch();
        Database.executeBatch(batchJob);
        Test.stopTest();

        // Verify that the KCS_Investment__c records have been updated with the new KCS_Company__c value
        KCS_Investment__c invest1 = [SELECT Id, KCS_Company__c FROM KCS_Investment__c LIMIT 1];
        System.assertEquals(accList[0].Id, invest1.KCS_Company__c, 'KCS_Company__c should match');

        // added below Comment and two lines of code for KS1-3207
        // Verify that the KCS_Finaccount_Transaction__c records have been updated with the new KCS_Company__c value
        KCS_Finaccount_Transaction__c invest2 = [SELECT Id, KCS_Company__c FROM KCS_Finaccount_Transaction__c LIMIT 1];
        System.assertEquals(accList[0].Id, invest2.KCS_Company__c, 'KCS_Company__c should match');
    }

    /**
     * @description Method to test KCS_InvestorCompanyChangeBatch class scheduler
     */
    @isTest
    static void testScheduleBatch() {
        String CRON_EXP = '0 0 0 3 9 ? 2042';
        String jobId = System.schedule('testBasicScheduledApex', CRON_EXP, new KCS_InvestorCompanyChangeBatch());

        // Get the information from the CronTrigger API object
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, 
            NextFireTime
            FROM CronTrigger WHERE id = :jobId];

        // Verify the expressions are the same
        System.assertEquals(CRON_EXP, ct.CronExpression);

        // Verify the job has not run
        System.assertEquals(0, ct.TimesTriggered);

        // Verify the next time the job will run
        System.assertEquals('2042-09-03 00:00:00', String.valueOf(ct.NextFireTime));
    }
}