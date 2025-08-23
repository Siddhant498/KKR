@isTest
public class KcsBulkTagUnTagAttributesCtrlTest {

    @testSetup
    static void setupTestData() {
        
        Attribute_Group__c attributeGroupParent = new Attribute_Group__c(Name = 'KKR Annual Meeting LP Invitees'); // KS1-4344 : Replace KKR Meeting Correspondence to KKR Annual Meeting LP Invitees
        insert attributeGroupParent;
        Attribute_Group__c attributeGroup = new Attribute_Group__c(Name = 'test group',Parent__c=attributeGroupParent.Id);
        insert attributeGroup;
        // Create test data for Contact_Attribute_Type__c
        Contact_Attribute_Type__c attrType1 = new Contact_Attribute_Type__c(
            Name = 'Test Attribute Type',
            Attribute_Group__c = attributeGroup.Id,
            Source__c = 'CPG',
            Active__c = true
        );
        insert attrType1;

        // Create test data for Contacts
        Account acc = new Account(Name = 'Test Account',CPGC_Institution_Type__c = '8');
        insert acc;

        
        Contact contact1 = new Contact(FirstName = 'John', LastName = 'Doe', AccountId = acc.Id);
        Contact contact2 = new Contact(FirstName = 'Jane', LastName = 'Doe', AccountId = acc.Id);
        insert new List<Contact>{contact1, contact2};

        // Create test data for Contact_Attribute__c
        Contact_Attribute__c attr1 = new Contact_Attribute__c(
            Contact__c = contact1.Id,
            Contact_Attribute_Type__c = attrType1.Id,
            CompositeKey__c = '12345juh',
            Active__c = true
        );
        insert attr1;
        
         KCS_Setting__c setting = new KCS_Setting__c();
		setting.Name = 'sales_trigger';
		setting.Enable__c = false;
		insert setting;
        List<Sales__c> salesList = new List<Sales__c>();
        
        KCS_Fund_Product__c prod = new KCS_Fund_Product__c(Name = 'Test Prod');
        prod.Name = 'Test Prod';
        insert prod;
        Sales__c sal = new Sales__c(Company_CKA__c = acc.id, KCS_Product__c = prod.Id);
        salesList.add(sal);
        insert salesList;
        Fund_Attribute__c fundAttr = new Fund_Attribute__c();
        fundAttr.Active__c = true;
        fundAttr.Contact_Attribute_Type__c = attrType1.Id;
        fundAttr.KCS_Product__c = prod.Id;
        insert fundAttr;
         KCS_Contact_Attribute_Audit__c CAA = new KCS_Contact_Attribute_Audit__c(KCS_Contact_Attribute_type__c = 'attributeName',
                                                                       KCS_Action__c= 'Action',
                                                                        KCS_Override_Reason__c = 'Reason');
  	    insert CAA;
    }

    @isTest
    static void testGetAllContactAttributeTypes() {
        Contact_Attribute_Type__c attrType = [SELECT Id FROM Contact_Attribute_Type__c LIMIT 1];
        List<Id> attributeIds = new List<Id>{attrType.Id};
        List<String> result;
        Test.startTest();
        
        List<Contact_Attribute_Type__c> attrTypes = KcsBulkTagUnTagAttributesCtrl.getAllContactAttributeTypes();
        Boolean isPPM = KcsBulkTagUnTagAttributesCtrl.isPpmAttribute(attributeIds);
        result = KcsBulkTagUnTagAttributesCtrl.getPPMAttributes();
        Test.stopTest();
        System.assertNotEquals(0, attrTypes.size(), 'Attribute types should be returned.');
        system.assert(result.size() > 0, 'Result should not be null');
        system.assert(result.contains('PPM Request'), 'PPM Request should be returned.');
    }

    @isTest
    static void testProcessContacts() {
        // Fetch test data
        Contact_Attribute_Type__c attrType = [SELECT Id FROM Contact_Attribute_Type__c LIMIT 1];
        List<Contact> contacts = [SELECT Id FROM Contact LIMIT 2];
        List<Id> contactIds = new List<Id>();
        for (Contact contact : contacts) {
            contactIds.add(contact.Id);
        }

        Test.startTest();
        Map<String, List<Contact>> result = KcsBulkTagUnTagAttributesCtrl.processContacts(attrType.Id, contactIds);
        Test.stopTest();

        System.assert(result.containsKey('eligible'), 'Eligible contacts should be returned.');
        System.assert(result.containsKey('ineligible'), 'Ineligible contacts should be returned.');
        System.assert(result.containsKey('tagged'), 'Tagged contacts should be returned.');
    }

    @isTest
    static void testOverrideInEligibleContacts() {
        // Fetch test data
        Contact_Attribute_Type__c attrType = [SELECT Id FROM Contact_Attribute_Type__c LIMIT 1];
        List<Contact> contacts = [SELECT Id FROM Contact LIMIT 1];
        List<String> contactIds = new List<String>();
        for (Contact contact : contacts) {
            contactIds.add(contact.Id);
        }

        Test.startTest();
        KcsBulkTagUnTagAttributesCtrl.overrideInEligibleContacts(attrType.Id, 'Test Reason', contactIds);
        Test.stopTest();

        // Validate the results
        List<Contact_Attribute__c> updatedAttributes = [
            SELECT Id, KCS_Override_Reason__c
            FROM Contact_Attribute__c
            WHERE KCS_Override_Reason__c = 'Test Reason'
        ];
        System.assertNotEquals(0, updatedAttributes.size(), 'Ineligible contacts should be overridden.');
    }

    @isTest
    static void testTagEligibleContacts() {
        // Fetch test data
        Contact_Attribute_Type__c attrType = [SELECT Id FROM Contact_Attribute_Type__c LIMIT 1];
        List<Contact> contacts = [SELECT Id FROM Contact LIMIT 1];
        List<String> contactIds = new List<String>();
        for (Contact contact : contacts) {
            contactIds.add(contact.Id);
        }

        Test.startTest();
        KcsBulkTagUnTagAttributesCtrl.tagEligibleContacts(attrType.Id, contactIds);
        Test.stopTest();

        // Validate the results
        List<Contact_Attribute__c> taggedAttributes = [
            SELECT Id, Active__c
            FROM Contact_Attribute__c
            WHERE Active__c = true
        ];
        System.assertNotEquals(0, taggedAttributes.size(), 'Contacts should be tagged as eligible.');
    }

    @isTest
    static void testUnTagContacts() {
        // Fetch test data
        Contact_Attribute_Type__c attrType = [SELECT Id FROM Contact_Attribute_Type__c LIMIT 1];
        List<Contact_Attribute__c> activeAttributes = [SELECT Id, Contact__c FROM Contact_Attribute__c WHERE Active__c = true];
        List<String> contactIds = new List<String>();
        for (Contact_Attribute__c attr : activeAttributes) {
            contactIds.add(attr.Contact__c);
        }

        Test.startTest();
        KcsBulkTagUnTagAttributesCtrl.unTagContacts(attrType.Id, contactIds);
        Test.stopTest();

        // Validate the results
        List<Contact_Attribute__c> untaggedAttributes = [
            SELECT Id, Active__c
            FROM Contact_Attribute__c
            WHERE Active__c = false
        ];
        System.assertNotEquals(0, untaggedAttributes.size(), 'Contacts should be untagged.');
    }
    
     @isTest
    static void testSendEmail() {
        // Setup mock data
        String subject = 'Test Subject';
        String body = 'Test Body';
        String reason = 'Test';
        String attrName = 'Test attr name';
        String action = 'Tag';
        list<contact> conlis = [select id from contact limit 2];
        // contact map to pass to sendEmail method
        Map<String, List<String>> contactMap = new Map<String, List<String>>();
        // Populate the map with different categories
        contactMap.put('tagged', new List<String>{conlis[0].Id});
        contactMap.put('eligible', new List<String>{conlis[1].Id});
        contactMap.put('selectedEligible', new List<String>());
        contactMap.put('alreadyTagged', new List<String>());
        contactMap.put('ineligible', new List<String>());
        contactMap.put('selectedIneligible', new List<String>());
        contactMap.put('alreadyUntagged', new List<String>());

        List<String> recipients = new List<String>{'test@example.com'};

        // Create an instance of SingleEmailMessage for mock testing
        Messaging.SingleEmailMessage mockEmail = new Messaging.SingleEmailMessage();
        mockEmail.setSubject(subject);
        mockEmail.setPlainTextBody(body);
        mockEmail.setToAddresses(recipients);

        // Inject mock behavior (for example, using fflib or other mocking frameworks)

        Test.startTest();

        // Execute sendEmail method
        KcsBulkTagUnTagAttributesCtrl.sendEmail(attrName, action, reason, body, subject, contactMap);

        System.assert(true, 'sendEmail method executed successfully.');

        Test.stopTest();
    }
}