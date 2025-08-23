/**
* @description Test class for kcsRelationshipRelatedList class
* @Author (Ness Digital Engineering)
* @CreatedDate: 14 April 2025 
*/
@isTest
public with sharing class kcsRelationshipRelatedListTest {

    /**
	* @description Test apex method for retrieve data from KKR relationship 
	*/
    @isTest
    static void getRelationshipRecordsTest(){
        
        Id contactrecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Internal_Contact').getRecordTypeId();
        Id mailingrecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Mailing_Only_Contact').getRecordTypeId();
        
        Account account = TestDataFactory.createAccount(1, false)[0];
        account.CPGC_Institution_Type__c = '8'; // KS1-4535 - Changing CPGC_Institution_Type__c value from 9 to 8.
        insert account;
        
        Contact contact = TestDataFactory.createContact(account, false);
        contact.RecordTypeId = contactrecordTypeId;
        contact.Email = 'kkrcontact_9@kkr.com';
        insert contact;
        
        Contact kkrcontact = TestDataFactory.createContact(account, false);
        kkrcontact.RecordTypeId = mailingrecordTypeId;
        kkrcontact.Email = 'testcontact_9@kkr.com';
        insert kkrcontact;
        
        List<KKR_Relationship__c> lstKKR;
        KKR_Relationship__c kkrCompanyRelationship = TestDataFactory.createKKRRelationship(account, contact);
        kkrCompanyRelationship.KCS_Notes__c = 'Add comment to notes';
        update kkrCompanyRelationship;
        
        list<KKR_Relationship__c> kkrAccountRelationship;
        list<KKR_Relationship__c> kkrContactRelationship;
        
        Test.startTest();
        	kkrAccountRelationship = kcsRelationshipRelatedList.getRelationshipRecords(account.Id);
        	kkrContactRelationship = kcsRelationshipRelatedList.getRelationshipRecords(contact.Id);
        Test.stopTest();
        
        // Verify the result
        System.assertEquals(1,kkrAccountRelationship.size(),'Expected same Value');
        System.assertEquals(1,kkrContactRelationship.size(),'Expected same Value');
    }
    
    @isTest
    static void test_NegativeRelationshipRecords(){
        
        Id contactrecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('FA_Contact').getRecordTypeId();
        Id mailingrecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Mailing_Only_Contact').getRecordTypeId();
        
        Account account = TestDataFactory.createAccount(1, false)[0];
        account.CPGC_Institution_Type__c = '8'; // KS1-4535 - Changing CPGC_Institution_Type__c value from 9 to 8.
        insert account;
        
        Contact contact = TestDataFactory.createContact(account, false);
        contact.RecordTypeId = contactrecordTypeId;
        contact.Email = 'kkrcontact_9@kkr.com';
        insert contact;
        
        List<KKR_Relationship__c> lstKKR;
        KKR_Relationship__c kkrCompanyRelationship = TestDataFactory.createKKRRelationship(account, contact);
        kkrCompanyRelationship.KCS_Notes__c = 'Add comment to notes';
        update kkrCompanyRelationship;
        
        contact.RecordTypeId = mailingrecordTypeId;
        update contact;
        
        list<KKR_Relationship__c> kkrRelationship;
        
        Test.startTest();
        	kkrRelationship = kcsRelationshipRelatedList.getRelationshipRecords(account.Id);
        Test.stopTest();
        
        // Verify the result
        System.assertEquals(0,kkrRelationship.size(),'Expected same Value');
    }
    
}