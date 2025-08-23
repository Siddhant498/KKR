@isTest
public with sharing class TEST_BatchApex_AccountSyncBatch {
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

    static testMethod void testBatchApexAccountSyncBatch(){   
        Id RecordTypeIdAccount = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Company').getRecordTypeId();
        List<Account> lstAccount= new List<Account>();
        
        Account acc = new Account();
        acc.Name ='Jack6';
        acc.CT_PE__Website_Domain_Name__c = 'google.com';
        acc.RecordTypeId  = RecordTypeIdAccount;
        acc.EXT_Unlink__c = false;
        lstAccount.add(acc);
        
        acc = new Account();
        acc.Name ='Jack7';
        acc.HQ_Country__c = 'United States';
        acc.RecordTypeId  = RecordTypeIdAccount;
        acc.EXT_Unlink__c = false;
        lstAccount.add(acc);
        
        acc = new Account();
        acc.Name ='Jack8';
        acc.RecordTypeId  = RecordTypeIdAccount;
        acc.EXT_Unlink__c = false;
        lstAccount.add(acc);      
        
        insert lstAccount;

        ExternalObjectQuery.setMock(new xObjectMock(TestDataFactory.createExAccountBatch()));
        //ExternalObjectQuery.records(TestDataFactory.createExAccountBatch());
        CT_PE__System_Batch_Job__c objBatchSetting = new CT_PE__System_Batch_Job__c();
        objBatchSetting.Name = 'testAccountSyncBatch';
        objBatchSetting.CT_PE__Active__c = true;
        objBatchSetting.CT_PE__Job_Parameters__c = '{"Hours Back":"-2"}';
        objBatchSetting.CT_PE__Apex_Class__c = 'BatchApex_AccountSyncBatch';
        objBatchSetting.CT_PE__Frequency_Minutes__c = 1440;
        objBatchSetting.CT_PE__Batch_Iterator_Type__c = 'Query Locator';
        insert objBatchSetting;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        //ExternalObjectService.getExternalRecords();
        BatchApex_AccountSyncBatch obj = new BatchApex_AccountSyncBatch();
        obj.systemBatchJobName = 'testAccountSyncBatch';
        Database.executeBatch(obj);
        Test.stopTest();
    }
}