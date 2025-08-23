@isTest(SeeAllData=false)
public with sharing class TEST_Contact_Handler {
    private static testMethod void TEST_deleteCPGContactPermissions() {
        Account a = new Account(Name='Test Account');
        insert a;


        Map<String, Schema.RecordTypeInfo> mapContactRecordTypes = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName();
        Contact c = new Contact(LastName='Test Contact', AccountId=a.Id, RecordTypeId=mapContactRecordTypes.get('Mailing_Only_Contact').getRecordTypeId());
        insert c;

        c.RecordTypeId = mapContactRecordTypes.get('CPG_Contact').getRecordTypeId();
        update c;
        
        
       
    }
    
    @isTest
    static void test_disableWSNonRIO() {
     Account a = new Account(Name='Test Account');
       Map<String, Schema.RecordTypeInfo> mapContactRecordTypes = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName();
      
        insert a;
        Contact c1 = new Contact(LastName='Test Contact', AccountId=a.Id, RecordTypeId=mapContactRecordTypes.get('Mailing_Only_Contact').getRecordTypeId());
        insert c1;
        c1.RecordTypeId = mapContactRecordTypes.get('FA_Contact').getRecordTypeId();
        c1.RIO_Override__c = true;
        c1.Web_Access__c = true;
        update c1;
        
         c1.RIO_Override__c = false;
         update c1;
        List<Contact> actualResult = [SELECT Id, Web_Access__c  FROM Contact WHERE id=: c1.id];
        System.assertEquals(false, actualResult[0].Web_Access__c  );
    }

    @isTest
    static void test_clone() {
        Account a = new Account(Name='Test Account');
        Map<String, Schema.RecordTypeInfo> mapContactRecordTypes = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName();

        insert a;
        Contact c1 = new Contact(LastName='Test Contact', AccountId=a.Id, RecordTypeId=mapContactRecordTypes.get('Mailing_Only_Contact').getRecordTypeId());
        Contact clonedContact = c1.clone(false, false, false, false); // Just doing a blind clone for test coverage
        insert clonedContact;
    }
    
    @isTest
    static void test_clearFieldsOnClone() {
        Account a = new Account(Name='Test Account');
        Map<String, Schema.RecordTypeInfo> mapContactRecordTypes = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName();

        insert a;
        Contact originalContact  = new Contact(LastName='Test Contact', AccountId=a.Id, RecordTypeId=mapContactRecordTypes.get('Mailing_Only_Contact').getRecordTypeId());
        Contact clonedContact = originalContact.clone(); // Just doing a blind clone for test coverage
        insert originalContact;
        
        List<Contact> lstContacts = new List<Contact>();
        lstContacts.add(clonedContact);
        Contact_Handler handler = new Contact_Handler();
        handler.clearFieldsOnClone(lstContacts);
    }
    
    /*@isTest
    static void test_isRIOContact() {
        Map<Id, String> mapContactRecordTypes = new Map<Id, String>();
        Map<String, Schema.RecordTypeInfo> contactRecordTypeInfos = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName();
        
        for (String developerName : contactRecordTypeInfos.keySet()) {
            Schema.RecordTypeInfo recordTypeInfo = contactRecordTypeInfos.get(developerName);
            mapContactRecordTypes.put(recordTypeInfo.getRecordTypeId(), developerName);
        }
        
        
        Account accountRecord = new Account(Name='Test Account',
                                            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('CKA').getRecordTypeId());
        insert accountRecord;
        Map<Id, Account> mapAccounts = new Map<Id, Account> ([ SELECT ID, RecordTypeId FROM ACCOUNT ]);
        Contact contactRecord  = new Contact(LastName='Test Contact', AccountId= accountRecord.Id
                                             , RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Internal_Contact').getRecordTypeId());
        insert contactRecord;
        Contact_Handler handler = new Contact_Handler();
        handler.isRIOContact(contactRecord, mapContactRecordTypes , mapAccounts);
    }*/

    static testMethod void TEST_deletePermissionsOnRIOContactChange() {
        RecordType rioRecordType = [select Id from RecordType where SobjectType='Account' and Name='CKA'];
        Account testAccount = new Account(Name='Test Account', RecordTypeId=rioRecordType.Id);
        insert testAccount;
        Account testAccount2 = new Account(Name='Test Account 2');
        insert testAccount2;

        List<Contact> lstContactsToInsert = new List<Contact>();
        for (Integer i=0; i < 60; i++) {
            lstContactsToInsert.add(new Contact(FirstName = 'Test', LastName='Contact ' + i, AccountId=testAccount.Id));
        }
        insert lstContactsToInsert;

        List<CT_PE__Permission__c> lstPermissions = new List<CT_PE__Permission__c>();
        for (Contact testContact : lstContactsToInsert) {
            lstPermissions.add(new CT_PE__Permission__c(CT_PE__Contact__c=testContact.Id));
        }
        insert lstPermissions;

        for (Contact testContact : lstContactsToInsert) {
            testContact.AccountId = testAccount2.Id;
        }

        Test.startTest();
        update lstContactsToInsert;
        Test.stopTest();

        // Added to fail if RIO_Contact__c is TRUE, since it needs to be false to test this properly
        system.assertEquals(false, [SELECT Id, RIO_Contact__c FROM Contact WHERE Id = :lstContactsToInsert[0].Id LIMIT 1].RIO_Contact__c);

        // Should've fired and created 2 Bulk Actions since there are > 50 Contacts and since Contact is RIO Contact=false
        List<CT_PE__Bulk_Action__c> testBA = [SELECT Id, Name from CT_PE__Bulk_Action__c];
        List<CT_PE__Bulk_Action_Item__c> testBAI = [SELECT Id, Name, CT_PE__Unique_Key_Labels__c, CT_PE__Unique_Key_Fields__c, CT_PE__Unique_Key_Values__c FROM CT_PE__Bulk_Action_Item__c];
        system.debug(testBA);
        system.assertEquals(2, testBA.size());
        system.debug('testBA: ' + testBA);
        system.debug('testBAI: ' + testBAI);
    }

    @isTest
    static void TEST_fieldEditabilityValidation() {
        Id standardUserProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id;
        system.debug('standardUserProfileId: ' + standardUserProfileId);
        
        User testUser = new User(
            FirstName = 'test',
            LastName = 'test',
            Username = 'sfausertest@consultant.kkr.com', // Set a unique username
            Email = 'sfausertest@consultant.kkr.com',
            Alias = 'tuser', // Set a unique alias
            CommunityNickname = 'testuser51', // Set a unique community nickname
            TimeZoneSidKey = 'America/New_York', // Set the desired time zone
            LocaleSidKey = 'en_US',
            ProfileId = standardUserProfileId,
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            Employee_ID__c = '100051'
        );
        insert testUser;

        //Before Insert
        Contact testContact = new Contact(LastName='Test Contact', RIO_OVerride__c=true, LPAC_Member_Flag__c=true);

        System.runAs(testUser) {
            Test.startTest();
            try {
                insert testContact;
            } catch (exception e) {
                system.assertEquals(true, e.getMessage().contains('You do not'), 'Wrong error message: ' + e.getMessage());
            }
            Test.stopTest();
        }

    }

    @isTest
    static void TEST_createEmploymentHistory() {
        Map<String, Schema.RecordTypeInfo> mapContactRecordTypes = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName();
        Map<String, Schema.RecordTypeInfo> mapAccountRecordTypes = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName();
        
        Account testAccount = new Account(Name='Test Account', RecordTypeId=mapAccountRecordTypes.get('CKA').getRecordTypeId());
        insert testAccount;
        
        Contact contact  = new Contact(LastName='Test Contact', AccountId=testAccount.Id, RecordTypeId=mapContactRecordTypes.get('Mailing_Only_Contact').getRecordTypeId());
        insert contact;

        List<Employment_History__c> lstEmploymentHistory = [SELECT Id, Advisor__c, Company_Platform__c FROM Employment_History__c];
        System.assertEquals(1, lstEmploymentHistory.size());
        System.assertEquals(contact.Id, lstEmploymentHistory[0].Advisor__c);
        System.assertEquals(testAccount.Id, lstEmploymentHistory[0].Company_Platform__c);
        
        Account testAccount2 = new Account(Name='Test Account 2', RecordTypeId=mapAccountRecordTypes.get('CKA').getRecordTypeId());
        insert testAccount2;

        contact.AccountId = testAccount2.Id;
        update contact;

        lstEmploymentHistory = [SELECT Id, Advisor__c, Company_Platform__c 
                FROM Employment_History__c ORDER BY CreatedDate DESC LIMIT 1];

        System.assertEquals(contact.Id, lstEmploymentHistory[0].Advisor__c);
        System.assertEquals(testAccount2.Id, lstEmploymentHistory[0].Company_Platform__c);

    }

    @isTest
    static void TEST_updateMainPointOfContact() {
        List<Account> testAccounts = new List<Account>();
        testAccounts.add(new Account(Name = 'Test Account IBD', GWS_Account__c = 'IBD'));
        testAccounts.add(new Account(Name = 'Test Account RIA', GWS_Account__c = 'RIA'));
        insert testAccounts;

        // Create Wealth Team
        Wealth_Team__c wt = new Wealth_Team__c(Name = 'Test Wealth Team');
        insert wt;

        // Create Contacts
        Map<String, Schema.RecordTypeInfo> mapContactRecordTypes = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName();
        List<Contact> testContacts = new List<Contact>();
        Contact testContact1 = new Contact(
            LastName = 'Test1',
            AccountId = testAccounts[0].Id,
            Wealth_Team__c = wt.Id
        );
        testContacts.add(testContact1);

        Contact testContact2 = new Contact(
            LastName = 'Test2',
            AccountId = testAccounts[1].Id,
            RecordTypeId=mapContactRecordTypes.get('Internal_Contact').getRecordTypeId()
        );
        testContacts.add(testContact2);

        insert testContacts;

        // Create a Trade record
        Trade__c trade = new Trade__c(
            Advisor__c = testContact1.Id,
            CreatedDate = System.today()
        );
        insert trade;

        // Set contact as main point of contact
        wt.Main_Point_of_Contact__c = testContact1.Id;
        update wt;

        testContact1.Wealth_Team__c = null;
        testContact1.Generalist_RM__c = testContact2.Id;
        update testContact1;

        Wealth_Team__c updatedWealthTeam = [SELECT Id, Main_Point_of_Contact__c FROM Wealth_Team__c WHERE Id = :wt.Id];
        System.assertEquals(null, updatedWealthTeam.Main_Point_of_Contact__c, 'Main Point of Contact should be updated to the null');

        Trade__c updatedTrade = [SELECT Id, Credit_RM__c FROM Trade__c WHERE Id = :trade.Id];
        System.assertEquals(testContact2.Id, updatedTrade.Credit_RM__c, 'Credit RM should be updated to testContact2');
    }
}