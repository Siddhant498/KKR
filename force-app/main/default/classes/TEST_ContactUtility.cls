@isTest(SeeAllData=false)
public with sharing class TEST_ContactUtility {

    @isTest
    static void TEST_createGAContacts() {
        Account a = new Account(Name='Test Account');
        insert a;

        Map<String, Schema.RecordTypeInfo> mapContactRecordTypes = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName();
        Contact c = new Contact(LastName='Test Contact', AccountId=a.Id, RecordTypeId=mapContactRecordTypes.get('External_Contact').getRecordTypeId(), GA_IC_Meeting_Invitee__c = true);
        insert c;

        Test.startTest();
        // Call the method under test
        List<Contact> result = ContactUtility.initializeGAContacts();
        Test.stopTest();

        // Verify the results
        System.assertEquals(1, result.size(), 'Number of contacts returned should be 1');
        
    }
    
    
}