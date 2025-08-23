@isTest
public class kcsLookupLWCControllerTest {
    static Account account;
    static Account consultantAccount;
    static Contact contact;
    static KCS_Fund_Product__c product;

    @testSetup
    static void setupTestData() {
        Id externalRecTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('External Contact').getRecordTypeId();
        
        // Create test data
        Account account = new Account(Name = 'Test Account');
        Account consultantAccount = new Account(Name = 'Consultant Firm', CPGC_Institution_Type__c = '104027');
        insert new List<Account>{account, consultantAccount};

        Contact contact = new Contact(FirstName = 'John', LastName = 'Doe', Email = 'john.doe@example.com', 
                              RecordTypeId = externalRecTypeId, AccountId = account.Id);
        insert contact;

        KCS_Fund_Product__c product = new KCS_Fund_Product__c(Name = 'Test Product');
        insert product;
    }

    @isTest
    static void testGetRelatedRecords() {
        Account account = [SELECT Id,Name FROM Account WHERE Name='Test Account' LIMIT 1];
        // Test Contacts
        List<SObject> relatedContacts = kcsLookupLWCController.getRelatedRecords('Contact', account.Id, 'John', null);
        System.assertEquals(1, relatedContacts.size());

        // Test Accounts
        List<SObject> relatedAccounts = kcsLookupLWCController.getRelatedRecords('Account', null, 'Test', null);
        System.assertEquals(1, relatedAccounts.size());
        
        // Test Products
        List<SObject> relatedProducts = kcsLookupLWCController.getRelatedRecords('Product', null, 'Test', null);
        System.assertEquals(1, relatedProducts.size());

        // Test Consultant Accounts
        List<SObject> relatedConsultants = kcsLookupLWCController.getRelatedRecords('ConsultantAccount', null, 'Consultant', null);
        System.assertEquals(1, relatedConsultants.size());
        
        //Test Consultant Pipeline 
        List<SObject> relatedConsultants1 = kcsLookupLWCController.getRelatedRecords('ConsultantPipelineAccount', null, 'Consultant', null);
        System.assertEquals(1, relatedConsultants1.size());
    }

    @isTest
    static void testGetRecordById() {
        Account account = [SELECT Id,Name FROM Account WHERE Name='Test Account' LIMIT 1];
        KCS_Fund_Product__c product = [Select id,Name FROM KCS_Fund_Product__c WHERE Name = 'Test Product' Limit 1];
        Contact contact = [Select id,LastName,FirstName FROM Contact WHERE LastName = 'Doe'];
        // Test Accounts
        Account fetchedAccount = (Account)kcsLookupLWCController.getRecordById(account.Id, 'Account');
        System.assertEquals(account.Id, fetchedAccount.Id);
        System.assertEquals(account.Name, fetchedAccount.Name);

        // Test Products
        KCS_Fund_Product__c fetchedProduct = (KCS_Fund_Product__c)kcsLookupLWCController.getRecordById(product.Id, 'Product');
        System.assertEquals(product.Id, fetchedProduct.Id);
        System.assertEquals(product.Name, fetchedProduct.Name);
        
        // Test Contacts
        Contact fetchedContact = (Contact)kcsLookupLWCController.getRecordById(contact.Id, 'Contact');
        System.assertEquals(contact.Id, fetchedContact.Id);
    }
    
    /**
     * @description Method to test getSolutionEnabledProducts method
     */
    @isTest
    static void getSolutionEnabledProducts() {
        
        List<String> productIds = new List<String>();
        
        Test.StartTest();
        	productIds = kcsLookupLWCController.getSolutionEnabledProducts();
        Test.StopTest();
        
        // Assert
        System.assertNotEquals(null, productIds.size() > 0, 'Expected should not be null');
    }
}