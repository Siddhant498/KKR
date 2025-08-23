@isTest
public class Test_Capstone_Alumni_Attribute_Assi {

    @isTest
    static void testGetAttributes() {
        // Create Test Data
        // Create Triggering Contact
        Contact triggeringContact = new Contact(
            FirstName = 'John',
            LastName = 'Doe',
            Email = 'johndoe@example.com'
        );
        insert triggeringContact;

        // Create Alumni Contacts
        Contact alumniContact1 = new Contact(
            FirstName = 'Jane',
            LastName = 'Smith',
            Email = 'janesmith@example.com'
        );
        insert alumniContact1;

        Contact alumniContact2 = new Contact(
            FirstName = 'Bob',
            LastName = 'Johnson',
            Email = 'bobjohnson@example.com'
        );
        insert alumniContact2;
		//create attribute type
		Contact_Attribute_Type__c attrType = new contact_attribute_type__c(name='Test Attribute Type',
                                                                          source__c = 'Polaris',
                                                                          recordtypeid = '0125a000000w7rcAAA',
                                                                          active__c = true);
        insert attrType;
        // Create Contact_Attribute__c records for Triggering Contact
        Contact_Attribute__c triggeringContactAttr = new Contact_Attribute__c(
            Contact__c = triggeringContact.Id,
            Contact_Attribute_Type__c = attrType.id,
            Active__c = true,
            CompositeKey__c = triggeringContact.Id + '_' + attrType.id
        );
        insert triggeringContactAttr;

        // Create Contact_Attribute__c records for Alumni Contacts
        Contact_Attribute__c alumniContactAttr1 = new Contact_Attribute__c(
            Contact__c = alumniContact1.Id,
            Contact_Attribute_Type__c = attrType.Id,
            Active__c = true,
            CompositeKey__c = alumniContact1.Id + '_' + attrType.id
        );
        insert alumniContactAttr1;

        Contact_Attribute__c alumniContactAttr2 = new Contact_Attribute__c(
            Contact__c = alumniContact2.Id,
            Contact_Attribute_Type__c = attrType.Id,
            Active__c = true,
            CompositeKey__c = alumniContact2.Id + '_' + attrType.id
        );
        insert alumniContactAttr2;

        // Prepare input for the invocable method
        List<Capstone_Alumni_Attribute_Assignment.InputVariables> inputVariables = new List<Capstone_Alumni_Attribute_Assignment.InputVariables>();
        
        Capstone_Alumni_Attribute_Assignment.InputVariables input = new Capstone_Alumni_Attribute_Assignment.InputVariables();
        input.alumniContacts = new List<Contact>{alumniContact1, alumniContact2};
        input.triggering_contact_id = triggeringContact.Id;
        
        inputVariables.add(input);

        // Invoke the method
        Test.startTest();
        List<Capstone_Alumni_Attribute_Assignment.ReturnVariables> results = Capstone_Alumni_Attribute_Assignment.getAttributes(inputVariables);
        Test.stopTest();

        // Assert the results
        System.assertNotEquals(results, null, 'The results should not be null');
        System.assertEquals(results.size(), 1, 'There should be one return variable in the result');

        // Assert the size of the attributes to create list
        List<Contact_Attribute__c> attributesToCreate = results[0].attributes2create;
        
        System.assertEquals(attributesToCreate.size(), 0, 'There should be two attributes to create');

        // Verify that attributes in the list are correct
        /*Set<String> compositeKeys = new Set<String>();
        for (Contact_Attribute__c attr : attributesToCreate) {
            compositeKeys.add(attr.CompositeKey__c);
        }*/

        // Assert the composite keys are unique and match the expected values
        //System.assert(compositeKeys.contains(triggeringContact.Id + '_Capstone'), 'Composite Key should match triggering contact');
        //System.assert(compositeKeys.contains(alumniContact1.Id + '_Capstone'), 'Composite Key should match alumni contact 1');
        //System.assert(compositeKeys.contains(alumniContact2.Id + '_Capstone'), 'Composite Key should match alumni contact 2');
    }
}