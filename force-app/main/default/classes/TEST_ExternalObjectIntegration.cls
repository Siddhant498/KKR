@isTest
public with sharing class TEST_ExternalObjectIntegration {
    class xObjectMock extends ExternalObjectQuery{
        final List<Account__x> externalRecords;
        xObjectMock(List<Account__x> externalRecords){
            this.externalRecords = externalRecords;
        }

        protected override List<SObject> passThrough(List<SObject> records){
            //ExternalObjectQuery obj = new ExternalObjectQuery 
            super.passThrough(records);
            return externalRecords;
        }
    }

    @IsTest
    public static void testGetRecordsForSearchComponent() {
        ExternalObjectQuery.setMock(new xObjectMock(TestDataFactory.createExAccount()));
        Test.startTest();
        ExternalObjectQuery.records(ExternalObjectIntegration.getRecordsForSearchComponent('Jackson2',null,'USA'));
        ExternalObjectIntegration.getRecordsForSearchComponent('Jackson5','','');
        ExternalObjectIntegration.getRecordsForSearchComponent('','google.com','');
        // ExternalObjectIntegration.getRecordsForSearchComponent('','','USA');
        ExternalObjectIntegration.getRecordsForSearchComponent('','google.com','USA');
        ExternalObjectIntegration.getRecordsForSearchComponent('Jackson3','google.com','');
        ExternalObjectIntegration.getRecordsForSearchComponent('Jackson2','','USA');
        ExternalObjectIntegration.getRecordsForSearchComponent('Jackson','google.com','USA');
        Test.stopTest();
    }
    
    @IsTest
    public static void testSearchForExternalRecords() {
        
        ExternalObjectQuery.setMock(new xObjectMock(TestDataFactory.createExAccount()));
        Id accRecordId = TestDataFactory.createAccount(1,true)[0].Id;
        Test.startTest();
        ExternalObjectIntegration.searchForExternalRecords('Jack5',null,null,accRecordId);
        ExternalObjectIntegration.searchForExternalRecords(null,'google.com',null,accRecordId);
        ExternalObjectIntegration.searchForExternalRecords(null,null,'USA',accRecordId);
        ExternalObjectIntegration.searchForExternalRecords(null,'google.com','USA',accRecordId);
        ExternalObjectIntegration.searchForExternalRecords('Jack3','google.com',null,accRecordId);
        ExternalObjectIntegration.searchForExternalRecords('Jack2',null,'USA',accRecordId);
        Account__x exAccount = ExternalObjectIntegration.searchForExternalRecords('Jack','google.com','USA',accRecordId);
        System.debug('Id--'+exAccount.ExternalId);
        System.debug('Id--'+exAccount.Id);
        System.debug('Accountx--'+ExternalObjectQuery.records([select id,Name__c,ExternalId,Website__c,BillingCountry__c from Account__x]));
        ExternalObjectIntegration.unlinkExternalRecord(accRecordId);
        ExternalObjectIntegration.updateExternalRecord(accRecordId,accRecordId);
        try{
            ExternalObjectIntegration.getTheNewExternalRecordInfo(accRecordId); 
        }catch(Exception ex){
        }
        try{
            ExternalObjectIntegration.getExternalObjectInfo(accRecordId);  
        }catch(Exception ex){
        }
        Test.stopTest();
    }
    
    @isTest
    static void testBatchApexAccountSyncBatch(){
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
        CT_PE__System_Batch_Job__c objBatchSetting = new CT_PE__System_Batch_Job__c();
        objBatchSetting.Name = 'testAccountSyncBatch';
        objBatchSetting.CT_PE__Active__c = true;
        objBatchSetting.CT_PE__Job_Parameters__c = '{"Hours Back":"-1"}';
        objBatchSetting.CT_PE__Apex_Class__c = 'BatchApex_AccountSyncBatch';
        objBatchSetting.CT_PE__Frequency_Minutes__c = 1440;
        objBatchSetting.CT_PE__Batch_Iterator_Type__c = 'Query Locator';
        insert objBatchSetting;
		
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        BatchApex_AccountSyncBatch obj = new BatchApex_AccountSyncBatch();
        obj.systemBatchJobName = 'testAccountSyncBatch';
        Database.executeBatch(obj);
        Test.stopTest();
    }
	
    @isTest
    static void testBatchApexNGTSyncBatch(){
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