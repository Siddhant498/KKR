@IsTest
public class Test_contactBounceUpdateBatch {

    @TestSetup
    static void setupTestData() {
    String exRecTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('External Contact').getRecordTypeId();
        et4ae5__SendDefinition__c testSendDef = new et4ae5__SendDefinition__c(
            et4ae5__EmailName__c = 'Test Send Definition'
        );
        insert testSendDef;
        
        Account testAccount = new Account(Name = 'Test Account', RecordTypeId=Schema.SObjectType.Account.getRecordTypeInfosByName().get('CKA').getRecordTypeId());
        insert testAccount;
        
        List<Contact> testContacts = new List<Contact>();
        for (Integer i = 0; i < 1; i++) {
            Contact con = new Contact(
                LastName = 'Test Contact ' + i,
                Email = 'testcontact' + i + '@example.com',
                recordTypeId = exRecTypeId,
                AccountId = testAccount.Id,
                RIO_Override__c = True,
                Contact_Bounce__c = false
            );
            testContacts.add(con);
        }
        insert testContacts;

        List<et4ae5__IndividualEmailResult__c> testEmailResults = new List<et4ae5__IndividualEmailResult__c>();
        for (Integer i = 0; i < 3; i++) {
            Boolean hardBounceValue = false;
            Boolean softBounceValue = false;

            if (i == 0) { 
                hardBounceValue = true;
                softBounceValue = true;
            } else if (Math.mod(i, 2) == 0) {
                hardBounceValue = true;
            } else {
                softBounceValue = true;
            }
            
            et4ae5__IndividualEmailResult__c emailRes = new et4ae5__IndividualEmailResult__c(
                et4ae5__Contact__c = testContacts[0].Id,
                et4ae5__HardBounce__c = hardBounceValue,
                et4ae5__SoftBounce__c = softBounceValue,
                Contact_Bounce__c = false,
                et4ae5__SendDefinition__c = testSendDef.Id 
            );
            testEmailResults.add(emailRes);
        }
        insert testEmailResults;
        
        for (et4ae5__IndividualEmailResult__c emailRes : testEmailResults) {
            Test.setCreatedDate(emailRes.Id, Date.today().addMonths(-1));
        }

        for(Integer j=1;j<=3;j++){
            et4ae5__IndividualEmailResult__c extraEmailRes = new et4ae5__IndividualEmailResult__c(
                et4ae5__Contact__c = testContacts[0].Id,
                et4ae5__HardBounce__c = true,
                 et4ae5__SoftBounce__c = true,
                    Contact_Bounce__c = false,
                    et4ae5__SendDefinition__c = testSendDef.Id 
            );
            insert extraEmailRes;
        }
        
        Contact con123 = new Contact(
                LastName = 'Test Contact123 ',
                Email = 'testcontact123' + '@example.com',
                recordTypeId = exRecTypeId,
                AccountId = testAccount.Id,
                RIO_Override__c = True,
                Contact_Bounce__c = true
            );
        insert con123;
        
        for(Integer k=1;k<=3;k++){
            et4ae5__IndividualEmailResult__c extraEmailRes123 = new et4ae5__IndividualEmailResult__c(
                et4ae5__Contact__c = con123.Id,
                et4ae5__HardBounce__c = false,
                 et4ae5__SoftBounce__c = false,
                    Contact_Bounce__c = false,
                    et4ae5__SendDefinition__c = testSendDef.Id 
            );
            insert extraEmailRes123;
        }
    }

    @IsTest
    static void testContactBounceUpdateBatch() {

        Test.startTest();
        contactBounceUpdateBatch batchInstance = new contactBounceUpdateBatch();
        Database.executeBatch(batchInstance, 200);
        Test.stopTest();

        List<Contact> updatedContacts = [SELECT Id, Contact_Bounce__c FROM Contact];

        List<et4ae5__IndividualEmailResult__c> updatedEmailResults = [SELECT Id, Contact_Bounce__c FROM et4ae5__IndividualEmailResult__c];

    }

    @IsTest
    static void testNoBounceRecords() {
        Test.startTest();
        contactBounceUpdateBatch batchInstance = new contactBounceUpdateBatch();
        Database.executeBatch(batchInstance, 200);
        Test.stopTest();
        
        List<Contact> updatedContacts = [SELECT Id, Contact_Bounce__c FROM Contact WHERE Contact_Bounce__c = true];
        System.debug('Updated Email Result Records updatedContacts: ' + updatedContacts);
    }

    @IsTest
    static void testBatchWithError() {
        try {
            Test.startTest();
            List<et4ae5__IndividualEmailResult__c> invalidEmailResults = new List<et4ae5__IndividualEmailResult__c>();
            invalidEmailResults.add(new et4ae5__IndividualEmailResult__c()); // Incomplete data to trigger error

            contactBounceUpdateBatch batchInstance = new contactBounceUpdateBatch();
            Database.executeBatch(batchInstance, 200);
            Test.stopTest();
        } catch (Exception e) {
            System.debug('Caught expected exception: ' + e.getMessage());
        }
    }
    
     @IsTest
    static void testFinishMethod() {
        Test.startTest();
        contactBounceUpdateBatch batchInstance = new contactBounceUpdateBatch();
        Database.executeBatch(batchInstance, 200);
        Test.stopTest();
        
    }
}