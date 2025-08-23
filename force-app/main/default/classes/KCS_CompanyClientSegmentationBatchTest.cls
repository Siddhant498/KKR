/**
 * @description Test class for KCS_CompanyClientSegmentationBatch class
 * @author Bhuvanasankar
 * @CreatedDate: 07 Feb 2025 
 */
@isTest
private class KCS_CompanyClientSegmentationBatchTest {

    /**
     * @description Method to create test data for the test class
     */
    @TestSetup
    static void prepareTestData(){
        List<Account> accList = TestDataFactory.createAccount(5,  false);
        for(Account acc : accList){
            acc.CPGC_Institution_Type__c = '491';
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('CKA').getRecordTypeId();
        }
        accList[0].CPGC_Institution_Type__c = '104027';
        insert accList;

        List<CT_PE__Account_Vehicle__c> vehicleList = new List<CT_PE__Account_Vehicle__c>();
        Integer i = 123;
        for(Account acc : accList){
            vehicleList.add(TestDataFactory.createInvestorAccount(String.valueOf(i), acc.Id));
            i++;
        }

        insert vehicleList;

        List<CT_PE__Finaccount__c> finList = new List<CT_PE__Finaccount__c>();
        for(CT_PE__Account_Vehicle__c vehicle : vehicleList) {
            finList.add(TestDataFactory.createFinAccount(vehicle.CT_PE__Account__c, vehicle.Id));
        }
        insert finList;

        List<CT_PE__Finaccount_Transaction__c> finTranList = new List<CT_PE__Finaccount_Transaction__c>();
        integer value = 0;
        CT_PE__Finaccount_Transaction__c finTran;
        finTran = TestDataFactory.createFinAccountTransaction(finList[0].Id, 100000);
        TestDataFactory.createFinAccountTransaction(finList[1].Id, 10000000);
        TestDataFactory.createFinAccountTransaction(finList[2].Id, 100000001);
        TestDataFactory.createFinAccountTransaction(finList[3].Id, 1000000001);
    }

    /**
     * @description Method to test KCS_CompanyClientSegmentationBatch class
     */
    @isTest
    static void testKCS_CompanyClientSegmentationBatch(){
        Test.startTest();
        KCS_CompanyClientSegmentationBatch batchObj = new KCS_CompanyClientSegmentationBatch();
        Database.executeBatch(batchObj);
        Test.stopTest();
        
        List<Account> accToCheck = [SELECT Id, Description, CPGC_Client_Segmentation__c FROM Account ORDER By CreatedDate DESC];
        // System.assertEquals('100553', accToCheck[0].CPGC_Client_Segmentation__c, 'Client segmentation is prospect');
    }

    @isTest
    static void testScheduleBatch() {
        String CRON_EXP = '0 0 0 3 9 ? 2042';
        String jobId = System.schedule('testBasicScheduledApex', CRON_EXP, new KCS_CompanyClientSegmentationBatch());

        // Get the information from the CronTrigger API object
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, 
            NextFireTime
            FROM CronTrigger WHERE id = :jobId];

        // Verify the expressions are the same
        System.assertEquals(CRON_EXP, ct.CronExpression);

        // Verify the job has not run
        System.assertEquals(0, ct.TimesTriggered);

        // Verify the next time the job will run
        System.assertEquals('2042-09-03 00:00:00', 
            String.valueOf(ct.NextFireTime));
    }
}