@isTest
public class KcsDatatabeForCAA_CtrlTest {
    
    @testSetup
    static void setupTestData() {
        // Create an Account for Contacts
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        // Create Contacts
        Contact contact1 = new Contact(FirstName = 'John', LastName = 'Doe', AccountId = testAccount.Id, Portal_Email__c = 'john.doe@example.com');
        Contact contact2 = new Contact(FirstName = 'Jane', LastName = 'Smith', AccountId = testAccount.Id, Portal_Email__c = 'jane.smith@example.com');
        Contact contact3 = new Contact(FirstName = 'Alice', LastName = 'Johnson', AccountId = testAccount.Id, Portal_Email__c = 'alice.johnson@example.com');
        insert new List<Contact>{ contact1, contact2, contact3 };

        // Create KCS_Contact_Attribute_Audit__c record
        KCS_Contact_Attribute_Audit__c caaRecord = new KCS_Contact_Attribute_Audit__c(
            KCS_Action__c = 'Tag',
            Kcs_Eligible_Ids__c = contact1.Id + ',' + contact2.Id,
            Kcs_Selected_Eligible_Ids__c = contact1.Id,
            Kcs_already_tagged_Ids__c = contact3.Id // Already processed
        );
        KCS_Contact_Attribute_Audit__c caaRecord1 = new KCS_Contact_Attribute_Audit__c(
            KCS_Action__c = 'Untag',
            Kcs_Eligible_Ids__c = contact1.Id + ',' + contact2.Id,
            Kcs_Selected_Eligible_Ids__c = contact1.Id,
            Kcs_already_tagged_Ids__c = contact3.Id // Already processed
        );
        insert new List<KCS_Contact_Attribute_Audit__c>{ caaRecord, caaRecord1};
    }

    @isTest
    static void testFetchEligibleContacts_Tag() {
        // Get the test record
        List<KCS_Contact_Attribute_Audit__c> caaRecordLis = [SELECT Id, Kcs_Selected_Eligible_Ids__c, Kcs_already_tagged_Ids__c FROM KCS_Contact_Attribute_Audit__c LIMIT 2];

        // Call the method
        Test.startTest();
        List<KcsDatatabeForCAA_Ctrl.ContactWrapper> results = KcsDatatabeForCAA_Ctrl.fetchTableData('Eligible Contacts', caaRecordLis[0].Id);
        List<KcsDatatabeForCAA_Ctrl.ContactWrapper> results1 = KcsDatatabeForCAA_Ctrl.fetchTableData('Eligible Contacts', caaRecordLis[1].Id);
        Test.stopTest();

        // Assertions
        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(3, results.size(), 'There should be 3 contacts in the response');
        
        // Validate selection logic
        for (KcsDatatabeForCAA_Ctrl.ContactWrapper wrapper : results) {
            if (wrapper.contactId == caaRecordLis[0].Kcs_Selected_Eligible_Ids__c) {
                System.assert(wrapper.isSelected, 'Selected contact should have isSelected=true');
            } else if (wrapper.contactId == caaRecordLis[0].Kcs_already_tagged_Ids__c) {
                System.assert(wrapper.isSelected, 'Already processed contact should have isSelected=true');
            } else {
                System.assert(!wrapper.isSelected, 'Other contacts should not be selected');
            }
        }
    }

    @isTest
    static void testFetchIneligibleContacts() {
        // Get the test record
        KCS_Contact_Attribute_Audit__c caaRecord = [SELECT Id, Kcs_Eligible_Ids__c, Kcs_Selected_Eligible_Ids__c FROM KCS_Contact_Attribute_Audit__c LIMIT 1];

        // Update it for Ineligible contacts
        caaRecord.Kcs_InEligible_Ids__c = caaRecord.Kcs_Eligible_Ids__c;
        caaRecord.Kcs_Selected_InEligible_Ids__c = caaRecord.Kcs_Selected_Eligible_Ids__c;
        update caaRecord;

        // Call the method
        Test.startTest();
        List<KcsDatatabeForCAA_Ctrl.ContactWrapper> results = KcsDatatabeForCAA_Ctrl.fetchTableData('Ineligible Contacts', caaRecord.Id);
        Test.stopTest();

        // Assertions
        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(2, results.size(), 'There should be 2 ineligible contacts');

        for (KcsDatatabeForCAA_Ctrl.ContactWrapper wrapper : results) {
            if (wrapper.contactId == caaRecord.Kcs_Selected_InEligible_Ids__c) {
                System.assert(wrapper.isSelected, 'Selected ineligible contact should have isSelected=true');
            } else {
                System.assert(!wrapper.isSelected, 'Other contacts should not be selected');
            }
        }
    }
}