@isTest(seeAllData = false)
private class TEST_BatchApex_AggregateAll_Analysis {
	@IsTest
    static void test_runBatchJob_Basic() {
        List<Account> testAccounts = new List<Account>();
        for (Integer i = 0; i < 5; i++) {
            testAccounts.add(new Account(
            	Name = 'TestAccount' + i
            ));
        }
        insert testAccounts;
        
        List<Contact> testContacts = new List<Contact>();
        for (Account a : testAccounts) {
            testContacts.add(new Contact(
                FirstName = 'TestFN',
                LastName = a.Name + 'LN',
                AccountId = a.Id
            ));
        }
        insert testContacts;
        
        CT_PE__System_Batch_Job__c testSBJ = new CT_PE__System_Batch_Job__c(
            Name = 'TEST_BatchApex_AggregateAll_Analysis',
            CT_PE__Apex_Class__c = 'BatchApex_AggregateAll_Analysis',
            CT_PE__Job_Parameters__c = 'testContactAccount',
            CT_PE__Frequency_Minutes__c = 1440,
            CT_PE__Active__c = true,
            CT_PE__Scope_Size__c = '2000',
            CT_PE__Query_Where_Clause__c = 'Name LIKE \'%TestAccount%\''
        );
        insert testSBJ;
        
        CT_PE__Batch_Aggregate__c testBA = new CT_PE__Batch_Aggregate__c(
        	Name = 'Test_Batch_Aggregate',
            CT_PE__Target_Field__c = 'Description',
            CT_PE__Source_Object__c = 'Contact',
            CT_PE__Filter_Field__c = 'LastName',
            CT_PE__Target_Object__c = 'Account',
            CT_PE__Rollup_Type__c = 'DelimitedList',
            CT_PE__Relationship_Field__c = 'AccountId',
            CT_PE__Source_Query_Group__c = 'testContactAccount'
        );
        insert testBA;
        
        Test.startTest();
        BatchApex_AggregateAll_Analysis testBatchJob = new BatchApex_AggregateAll_Analysis();
        testBatchJob.SystemBatchJobName = 'TEST_BatchApex_AggregateAll_Analysis';
        Database.executeBatch(testBatchJob);
        Test.stopTest();
        
        Account resultAccount = [SELECT Description FROM Account WHERE Name LIKE '%TestAccount%' LIMIT 1];
        System.assert(resultAccount.Description != null);
    }
}