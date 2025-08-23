@IsTest(SeeAllData=false)
private class TEST_BatchApex_Permission_Delete_Job {

    @testSetup
    private static void setup() {
        Id companyRecordType = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('CKA').getRecordTypeId();
        Account company1 = new Account(Name='Test Company 1', RecordTypeId=companyRecordType, CKA_ID__c='1');
        Account company2 = new Account(Name='Test Company 2', RecordTypeId=companyRecordType, CKA_ID__c='2');
        insert new List<Account>{company1, company2};

        Contact testContact = new Contact(LastName='Test Contact', AccountId=company1.Id);
        insert testContact;

        CT_PE__Permission_Type__c documentType = new CT_PE__Permission_Type__c(Type__c='Document');
        CT_PE__Permission_Type__c roleType = new CT_PE__Permission_Type__c(Type__c='Role');
        insert new List<CT_PE__Permission_Type__c>{documentType, roleType};

        CT_PE__Fund_Vehicle__c testFund1 = new CT_PE__Fund_Vehicle__c();
        insert new List<CT_PE__Fund_Vehicle__c>{testFund1};

        CT_PE__Permission__c documentPermission1 = new CT_PE__Permission__c(CT_PE__Contact__c=testContact.Id, CT_PE_Fund_Vehicle__c=testFund1.Id, CT_PE__Permission_Type__c=documentType.Id, CT_PE__Account__c=company1.Id, CT_PE__Status__c='Active', CT_PE__Alert_Status__c='Active');
        CT_PE__Permission__c rolePermission1 = new CT_PE__Permission__c(CT_PE__Contact__c=testContact.Id, CT_PE_Fund_Vehicle__c=testFund1.Id, CT_PE__Permission_Type__c=roleType.Id, CT_PE__Account__c=company2.Id, CT_PE__Status__c='Active', CT_PE__Alert_Status__c='Active');

        insert new List<CT_PE__Permission__c>{documentPermission1, rolePermission1};
    }

    private static testMethod void testJob() {
        CT_PE__Permission__c documentPermission1 = [SELECT Id from CT_PE__Permission__c where CT_PE__Permission_Type__r.Type__c='Document'];
        documentPermission1.CT_PE__Status__c='Inactive';
        documentPermission1.CT_PE__Alert_Status__c='Inactive';
        update documentPermission1;

        BatchApex_Permission_Delete_Job batchApex = new BatchApex_Permission_Delete_Job();

        Test.startTest();
        Database.executeBatch(batchApex);
        Test.stopTest();

        List<CT_PE__Permission__c> lstPermissions = [SELECT Id from CT_PE__Permission__c];
        system.assertEquals(0, lstPermissions.size());
    }

}