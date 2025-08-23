@isTest
private class GWS_ContactTriggerHandlerTest {
    
    @testSetup
    static void setup() {
        Account acc = new Account(Name = 'Consultant Firm', CPGC_Institution_Type__c = 'Endowment'); // KS1-4535 - Changing CPGC_Institution_Type__c from Institutional to Endowment.
        insert acc;
        CT_PE__Office__c ofc = new CT_PE__Office__c(Name = 'Office', CT_PE__Account__c = acc.Id);
        insert ofc;
        Contact testContact = new Contact(LastName = 'Test Contact', AccountId = acc.Id, Phone = '7897897899', MailingCountry = 'Korea (South)', CT_PE__Office__c = ofc.Id);
        insert testContact;
    }
        
    @isTest
    static void testupdateKeyContacts() {
        Contact con = [Select Id, Name, CT_PE__Office__c, Key_Contact__c, Phone, LastName, FirstName, CT_PE__Email_3__c, CT_PE__Nickname__c, Portal_Email__c from Contact where LastName = 'Test Contact' limit 1];
        Map<Id, Contact> contactsMap = new Map<Id, Contact> ();
        contactsMap.put(con.Id, con);
        CT_PE__Office__c ofc = [Select Id from CT_PE__Office__c where Name = 'Office' limit 1];
        con.key_contact__c = true;
        con.Phone = '7897897897';
        update con;
        Map<Id, Contact> oldContactsMap = new Map<Id, Contact> ();
        oldContactsMap.put(con.Id, con);
        test.startTest();
        GWS_ContactTriggerHandler.updateKeyContacts(contactsMap, oldContactsMap);
       // GWS_Field_Audit_controller.createAuditRecords('Contact', contactsMap, oldContactsMap);
        test.stopTest();
        CT_PE__Office__c ofc1 = [Select Id, Key_Contacts_RTF__c, Key_Contacts__c from CT_PE__Office__c where Id=:ofc.Id limit 1];
        system.assertEquals(true, con.key_contact__c);
        system.assertEquals(con.Name, ofc1.Key_Contacts__c);
    }
    
    @isTest
    static void testupdateKeyContactsInvalid() {
        Contact con = [Select Id, Name, CT_PE__Office__c, Key_Contact__c, Phone, LastName, FirstName, CT_PE__Email_3__c, CT_PE__Nickname__c, Portal_Email__c from Contact where LastName = 'Test Contact' limit 1];
        Map<Id, Contact> contactsMap = new Map<Id, Contact> ();
        Map<Id, Contact> contactsMap1 = new Map<Id, Contact> ();
        contactsMap.put(con.Id, con);
        CT_PE__Office__c ofc = [Select Id from CT_PE__Office__c where Name = 'Office' limit 1];
        con.key_contact__c = true;
        con.Phone = '7897897897';
        update con;
        Map<Id, Contact> oldContactsMap = new Map<Id, Contact> ();
        oldContactsMap.put(con.Id, con);
        test.startTest();
        GWS_ContactTriggerHandler.updateKeyContacts(contactsMap, oldContactsMap);
       // GWS_Field_Audit_controller.createAuditRecords('Contact', contactsMap1, oldContactsMap);
        test.stopTest();
        CT_PE__Office__c ofc1 = [Select Id, Key_Contacts_RTF__c, Key_Contacts__c from CT_PE__Office__c where Id=:ofc.Id limit 1];
        system.assertEquals(true, con.key_contact__c);
        system.assertEquals(con.Name, ofc1.Key_Contacts__c);
    }
    
}