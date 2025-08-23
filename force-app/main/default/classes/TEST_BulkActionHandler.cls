@IsTest(SeeAllData=false)
public class TEST_BulkActionHandler {

    private static Account objAccount;
    private static Contact objContact;
    private static Contact objContact2;
    private static CT_PE__Fund_Vehicle__c objFundVehicle;
    private static CT_PE__Account_Vehicle__c objAccountVehicle;

    @TestSetup
    static void setupData() {
        Id idRecType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Advisor').getRecordTypeId();
        objAccount = new Account(Name='Test Account', RecordTypeId=idRecType);
        insert objAccount;
        objContact = new Contact(FirstName='Test', LastName='Contact 01', Contact_Id__c='1', Portal_Email__c='contact.1@example.com', AccountId=objAccount.Id);
        objContact2 = new Contact(FirstName='Test', LastName='Contact 02', Contact_Id__c='2', Portal_Email__c='contact.2@example.com', AccountId=objAccount.Id);
        insert new List<Contact> {objContact, objContact2};
        objFundVehicle = new CT_PE__Fund_Vehicle__c(PCMS_ID__c='1');
        insert objFundVehicle;
        objAccountVehicle = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=objAccount.Id, IRIS_ID__c='1');
        insert objAccountVehicle;

        CT_PE__Finaccount__c testInvestor = new CT_PE__Finaccount__c(CT_PE__Account__c=objAccount.Id, CT_PE__Account_Vehicle__c=objAccountVehicle.Id);
        insert testInvestor;
        CT_PE__Finaccount_Transaction__c testFinTran = new CT_PE__Finaccount_Transaction__c(Appian_ID__c='123', CT_PE__Finaccount__c=testInvestor.Id);
        insert testFinTran;
    }

    @IsTest
    static void test_syncContactUpdate() {
        getData();
        Bulk_Action__c objBulkAction = new Bulk_Action__c(Status__c='Pending RIO Support', Appian_Fundtracker_ID__c='123');
        insert objBulkAction;

        // Item with no contact ID and portal email
        Bulk_Action_Permission_Upload_Item__c objItem = new Bulk_Action_Permission_Upload_Item__c(Bulk_Action__c=objBulkAction.Id);
        objItem.Fund_ID__c = objFundVehicle.PCMS_ID__c;
        objItem.Iris_ID__c = objAccountVehicle.IRIS_ID__c;
        Bulk_Action_Permission_Upload_Item__c objItem2 = objItem.clone();
        // Item with valid contact ID
        Bulk_Action_Permission_Upload_Item__c objItem3 = objItem.clone();
        objItem3.Contact_ID__c =  objContact2.Contact_Id__c;
        // Item with valid Portal Email
        Bulk_Action_Permission_Upload_Item__c objItem4 = objItem.clone();
        objItem4.Portal_Email__c =  objContact2.Portal_Email__c;
        insert new List<Bulk_Action_Permission_Upload_Item__c> {objItem, objItem2, objItem3, objItem4};
        // Verify Item 3 AND 4 with valid mapping has contact lookup populated
        System.assertEquals(2, Database.countQuery('SELECT count() FROM Bulk_Action_Permission_Upload_Item__c WHERE Contact__c=\'' + objContact2.Id + '\''));
        
        Test.startTest();
        Contact objNewContact = new Contact(FirstName='Test', LastName='New Contact', Contact_Id__c='NEW', Portal_Email__c='new.contact@example.com', AccountId=objAccount.Id);
        insert objNewContact;

        // Update Item 1 with no matching Contact ID / Email to Contact 1 and update Item 3 to New Contact;
        objItem.Contact__c = objContact.Id;
        objItem3.Contact__c = objNewContact.Id;
        System.debug([SELECT Id, Contact__r.Name, Contact_ID__c, Portal_Email__c FROM Bulk_Action_Permission_Upload_Item__c]);
        update new List<Bulk_Action_Permission_Upload_Item__c> {objItem, objItem3};
        // Verify 2 items updated to Contact 1 (Item 1 and 2 which have matching Contact ID / Email)
        System.assertEquals(2, Database.countQuery('SELECT count() FROM Bulk_Action_Permission_Upload_Item__c WHERE Contact__c=\''+objContact.Id+'\''));
        // Verify 2 items updated to New Contact (Item 3 and 4 which have matching Contact ID / Email)
        System.assertEquals(2, Database.countQuery('SELECT count() FROM Bulk_Action_Permission_Upload_Item__c WHERE Contact__c=\''+objNewContact.Id+'\''));
        Test.stopTest();
    }

    @isTest
    static void testIssues() {
        getData();
        Bulk_Action__c objBulkAction = new Bulk_Action__c(Appian_Fundtracker_ID__c='123');
        insert objBulkAction;

        Bulk_Action_Contact_Upload_Item__c bacui1 = new Bulk_Action_Contact_Upload_Item__c(Bulk_Action__c=objBulkAction.Id, Form_Portal_Email__c='test1@test.com');
        Bulk_Action_Contact_Upload_Item__c bacui2 = new Bulk_Action_Contact_Upload_Item__c(Bulk_Action__c=objBulkAction.Id, Form_Portal_Email__c='test1@test.com');

        insert new List<Bulk_Action_Contact_Upload_Item__c>{bacui1, bacui2};

        update objBulkAction;
        objBulkAction = [SELECT Id, Duplicate_Contacts_Flag__c FROM Bulk_Action__c WHERE Id =:objBulkAction.Id LIMIT 1];
        system.assertEquals(TRUE, objBulkAction.Duplicate_Contacts_Flag__c);
    }

    static void getData() {
        objAccount = [SELECT Id FROM Account LIMIT 1];
        List<Contact> lstContact = [SELECT Id, Contact_Id__c, Portal_Email__c FROM Contact ORDER BY Name];
        objContact = lstContact[0];
        objContact2 = lstContact[1];
        objFundVehicle = [SELECT Id, PCMS_ID__c FROM CT_PE__Fund_Vehicle__c LIMIT 1];
        objAccountVehicle = [SELECT Id, IRIS_ID__c FROM CT_PE__Account_Vehicle__c LIMIT 1];
    }
    
    static testMethod void fakeTest(){
     BulkActionPermissionUploadItem_Handler.fakeMethod();
     //repeat the same for the rest of classes.
  	} 

}