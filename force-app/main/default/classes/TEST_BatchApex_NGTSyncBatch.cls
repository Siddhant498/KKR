@isTest
public with sharing class TEST_BatchApex_NGTSyncBatch {
    public class xObjectMock extends ExternalObjectQuery{
        final List<Account__x> externalRecords;

        xObjectMock(List<Account__x> externalRecords){
            this.externalRecords = externalRecords;
        }

        protected override List<sObject> passThrough(List<sObject> records){
            super.passThrough(records);
            return externalRecords;
        }
    }

    static testMethod void testBatchApexNGTSyncBatch(){
        ExternalObjectQuery.setMock(new xObjectMock(TestDataFactory.createExAccountBatch()));
        CT_PE__System_Batch_Job__c objBatchSetting = new CT_PE__System_Batch_Job__c();
        objBatchSetting.Name = 'testNGTSyncBatch';
        objBatchSetting.CT_PE__Active__c = true;
        objBatchSetting.CT_PE__Job_Parameters__c = '{"Hours Back":"-1"}';
        objBatchSetting.CT_PE__Apex_Class__c = 'BatchApex_NGTSyncBatch';
        objBatchSetting.CT_PE__Frequency_Minutes__c = 1440;
        objBatchSetting.CT_PE__Batch_Iterator_Type__c = 'Iterable';
        insert objBatchSetting;

        List<Account> lstAccounts = new List<Account>();
        
        Account acc = new Account();
        acc.Name = 'Jack6';
        acc.CT_PE__Website_Domain_Name__c = 'google.com';
        lstAccounts.add(acc);

        acc = new Account();
        acc.Name = 'Jack7';
        acc.HQ_Country__c = 'United States';
        lstAccounts.add(acc);

        acc = new Account();
        acc.Name ='Jack8';
        lstAccounts.add(acc);

        insert lstAccounts;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        BatchApex_NGTSyncBatch obj = new BatchApex_NGTSyncBatch();
        obj.systemBatchJobName = 'testNGTSyncBatch';
        Database.executeBatch(obj);
        Test.stopTest();
    }
}