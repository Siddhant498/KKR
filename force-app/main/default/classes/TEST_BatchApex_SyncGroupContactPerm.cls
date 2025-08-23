@isTest(seeAllData = false)
public class TEST_BatchApex_SyncGroupContactPerm {

    public static testMethod void TEST_Batch() {
        Id recordTypeId =
                Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
                        .get('CKA').getRecordTypeId();
        Account testAccount = new Account(Name='KKR', RecordTypeId=recordTypeId);
        insert testAccount;

        Contact groupContact = new Contact(LastName='Group Contact', Group_Contact__c=true, AccountId=testAccount.Id);
        insert groupContact;

        Contact individualContact = new Contact(LastName='Individual Contact', AccountId=testAccount.Id);
        insert individualContact;

        Contact_Association__c ca1 = new Contact_Association__c(Group_Contact__c=groupContact.Id, Individual_Contact__c=individualContact.Id);
        insert ca1;

        CT_PE__Permission__c groupPermission1 = new CT_PE__Permission__c(CT_PE__Contact__c=groupContact.Id);
        insert groupPermission1;

        Test.startTest();
        Database.executeBatch(new BatchApex_SyncGroupContactPermissions(groupContact.Id));
        Test.stopTest();
    }
}