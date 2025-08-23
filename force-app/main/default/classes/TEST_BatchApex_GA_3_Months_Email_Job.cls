@IsTest
private class TEST_BatchApex_GA_3_Months_Email_Job {

    private static testMethod void testBatch() {
        Account a = new Account(Name='Test Account');
        insert a;

        Contact c = new Contact(LastName='Test Contact', Email='test1@test.com', AccountId=a.Id);
        insert c;

        CT_PE__System_Batch_Job__c objSystemJob = new CT_PE__System_Batch_Job__c();
        objSystemJob.Name = 'Email Alert for Portfolio Deals after 3 Months';
        objSystemJob.CT_PE__Active__c = true;
        objSystemJob.CT_PE__Apex_Class__c = 'BatchApex_GA_3_Months_Email_Job';
        objSystemJob.CT_PE__Frequency_Minutes__c = 5;
        objSystemJob.CT_PE__Job_Parameters__c = '{'+
            '"Emails": "test@test.com",'+
            '"Target Id": "' + c.Id + '"'+
        '}';
        insert objSystemJob;

        CT_PE__Project__c testDeal = new CT_PE__Project__c(
                Date_Closed__c = System.today().addDays(-100),
                Allocation_Account_1__c = 'GA',
                IT_REC__c = 'Stabilized Senior Loan',
                REC_Status__c = '7. Portfolio'
        );
        insert testDeal;

        Deal_Aux__c dealAux = new Deal_Aux__c(
                Deal__c = testDeal.Id,
                GA_3_Months_Email_Sent__c = false
        );
        insert dealAux;


        Test.startTest();
        BatchApex_GA_3_Months_Email_Job batchJob = new BatchApex_GA_3_Months_Email_Job();
        batchJob.SystemBatchJobName = 'Email Alert for Portfolio Deals after 3 Months';
        Database.executeBatch(batchJob);
        Test.stopTest();
    }
}