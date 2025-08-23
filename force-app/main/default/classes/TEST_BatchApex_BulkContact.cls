@isTest(seeAllData = false)
public class TEST_BatchApex_BulkContact {

	private @TestSetup
	static void setup() {
		Account testAccount1 = new Account(Name = 'Test Company 1');
		Account testAccount2 = new Account(Name = 'Test Company 2');
		insert new List<Account>{testAccount1, testAccount2};

		Contact testContact1 = new Contact(LastName = 'Contact 1', AccountId = testAccount1.Id, Portal_Email__c = 'test1@test.com');
		Contact testContact3 = new Contact(LastName = 'Contact 3', AccountId = testAccount1.Id, Portal_Email__c = 'test3@test.com');
		insert new List<Contact>{testContact1, testContact3};
	}

    @isTest
    private static void test_Batch() {
        User testUser = newUser();

        System.runAs(testUser) {

            Account testAccount1 = [SELECT Id FROM Account WHERE Name = 'Test Company 1'];
            Account testAccount2 = [SELECT Id FROM Account WHERE Name = 'Test Company 2'];
            Contact testContact1 = [SELECT Id FROM Contact WHERE LastName='Contact 1'];
            Contact testContact3 = [SELECT Id FROM Contact WHERE LastName='Contact 3'];
			
            Bulk_Action__c bulkAction = new Bulk_Action__c(Type__c='Retail');
            insert bulkAction;

            Bulk_Action_Contact_Upload_Item__c bacui1 = new Bulk_Action_Contact_Upload_Item__c(
                    Bulk_Action__c = bulkAction.Id,
                    Form_First_Name__c = 'Test',
                    Form_Middle_Name__c = 'M',
                    Form_Nickname__c = 'Nick',
                    Form_Title__c = 'Test Title',
                    Form_Last_Name__c = 'Contact A',
                    Form_Company__c = testAccount1.Id,
                    Form_Portal_Email__c = 'test1@test.com',
                    KKR_Form_Contact_Type__c = 'Legal Advisor',
                    Form_Department__c = 'test');
            Bulk_Action_Contact_Upload_Item__c bacui2 = new Bulk_Action_Contact_Upload_Item__c(
                    Bulk_Action__c = bulkAction.Id,
                    Form_Last_Name__c = 'Contact B',
                    Form_Title__c = 'Test Title 2',
                    Form_Company__c = testAccount1.Id,
                    Form_Portal_Email__c = 'test2@test.com',
                    KKR_Form_Contact_Type__c = 'Legal Advisor',
                    Form_Department__c = 'test');
            Bulk_Action_Contact_Upload_Item__c bacui3 = new Bulk_Action_Contact_Upload_Item__c(
                    Bulk_Action__c = bulkAction.Id,
                    Form_Last_Name__c = 'Contact C',
                    Form_Title__c = 'Test Title 3',
                    Form_Company__c = testAccount1.Id,
                    Form_Portal_Email__c = 'test3@test.com',
                    Form_Department__c = 'test',
                    KKR_Form_Contact_Type__c='Administrator');
            insert new List<Bulk_Action_Contact_Upload_Item__c>{
                    bacui1, bacui2, bacui3
            };

            bacui2.Final_Company__c = testAccount2.Id;
            bacui3.KKR_Form_Contact_Type__c = 'Client';
            update new List<Bulk_Action_Contact_Upload_Item__c>{
                    bacui2, bacui3
            };

            bulkAction.Status__c = 'Submitted';
            update bulkAction;


            system.debug([select Id, Status__c, Needs_Contact_Creation__c from Bulk_Action__c]);
            Test.startTest();
            Database.executeBatch(new BatchApex_BulkContacts_Job());
            Test.stopTest();
            system.debug('FIN');

            List<Bulk_Action_Contact_Upload_Item__c> lstBACUIs = [select Id, Form_Last_Name__c, Actioned_Contact__c, Actioned_Contact__r.LastName, Issues__c from Bulk_Action_Contact_Upload_Item__c order by Form_Last_Name__c];
            system.debug('lstBACUIs: ' + lstBACUIs);

            List<Contact> lstContacts = [select Id, LastName from Contact order by LastName asc];
            system.debug('lstContacts: ' + lstContacts);
            /*system.assertEquals('Contact A', lstContacts[0].LastName);
            system.assertEquals('Contact B', lstContacts[1].LastName);
            system.assertEquals('Contact C', lstContacts[2].LastName);

            system.assertEquals(lstContacts[0].Id, lstBACUIs[0].Actioned_Contact__c);
            system.assertEquals(lstContacts[1].Id, lstBACUIs[1].Actioned_Contact__c);
            system.assertEquals(lstContacts[2].Id, lstBACUIs[2].Actioned_Contact__c);*/
        }
    }

	@isTest
	private static void test_Issues() {
        User testUser = newUser();

        System.runAs(testUser) {

            Account testAccount1 = [SELECT Id FROM Account WHERE Name = 'Test Company 1'];
            Account testAccount2 = [SELECT Id FROM Account WHERE Name = 'Test Company 2'];
            Contact testContact1 = [SELECT Id FROM Contact WHERE LastName='Contact 1'];
            Contact testContact3 = [SELECT Id FROM Contact WHERE LastName='Contact 3'];
                        
            Bulk_Action__c bulkAction = new Bulk_Action__c();
            insert bulkAction;

            Bulk_Action_Contact_Upload_Item__c bacui1 = new Bulk_Action_Contact_Upload_Item__c(
                    Bulk_Action__c = bulkAction.Id,
                    Form_First_Name__c = 'Test',
                    Form_Middle_Name__c = 'M',
                    Form_Nickname__c = 'Nick',
                    Form_Title__c = 'Test Title',
                    Form_Last_Name__c = 'Contact A',
                    Form_Company__c = testAccount1.Id,
                    Form_Portal_Email__c = 'test1@test.com',
                    KKR_Form_Contact_Type__c = 'Client',
                    Form_Department__c = 'test',
                    Existing_Contact__c=testContact1.Id);
            Bulk_Action_Contact_Upload_Item__c bacui2 = new Bulk_Action_Contact_Upload_Item__c(
                    Bulk_Action__c = bulkAction.Id,
                    Form_Last_Name__c = 'Contact B',
                    Form_Title__c = 'Test Title 2',
                    Form_Company__c = testAccount1.Id,
                    Form_Portal_Email__c = 'test2@test.com',
                    KKR_Form_Contact_Type__c = 'Client',
                    Form_Department__c = 'test');
            Bulk_Action_Contact_Upload_Item__c bacui3 = new Bulk_Action_Contact_Upload_Item__c(
                    Bulk_Action__c = bulkAction.Id,
                    Form_Last_Name__c = 'Contact C',
                    Form_Title__c = 'Test Title 3',
                    Form_Company__c = testAccount1.Id,
                    Form_Portal_Email__c = 'test3@test.com',
                    Form_Department__c = 'test');
            insert new List<Bulk_Action_Contact_Upload_Item__c>{
                    bacui1, bacui2, bacui3
            };

            bacui2.Final_Company__c = testAccount2.Id;
            bacui3.KKR_Form_Contact_Type__c = 'Client';
            update new List<Bulk_Action_Contact_Upload_Item__c>{
                    bacui2, bacui3
            };

            bulkAction.Status__c = 'Submitted';
            update bulkAction;


            system.debug([select Id, Status__c, Needs_Contact_Creation__c from Bulk_Action__c]);
            Test.startTest();
            Database.executeBatch(new BatchApex_BulkContacts_Job());
            Test.stopTest();
            system.debug('FIN');

            List<Bulk_Action_Contact_Upload_Item__c> lstBACUIs = [select Id, Form_Last_Name__c, Actioned_Contact__c, Actioned_Contact__r.LastName, Issues__c from Bulk_Action_Contact_Upload_Item__c order by Form_Last_Name__c];
            system.debug('lstBACUIs: ' + lstBACUIs);

            List<Contact> lstContacts = [select Id, LastName from Contact order by LastName asc];
            system.debug('lstContacts: ' + lstContacts);
            //system.assertEquals('Contact A', lstContacts[0].LastName); // Should be contact 1 cause of errors
            /*system.assertEquals('Contact B', lstContacts[1].LastName);
            system.assertEquals('Contact C', lstContacts[2].LastName);

            system.assertEquals(lstContacts[0].Id, lstBACUIs[0].Actioned_Contact__c);
            system.assertEquals(lstContacts[1].Id, lstBACUIs[1].Actioned_Contact__c);
            system.assertEquals(lstContacts[2].Id, lstBACUIs[2].Actioned_Contact__c);*/
        }
    }

    @isTest
    private static void test_CreateInquiries() {
        User testUser = newUser();

        System.runAs(testUser) {

            Account testAccount1 = [SELECT Id FROM Account WHERE Name = 'Test Company 1'];
            Account testAccount2 = [SELECT Id FROM Account WHERE Name = 'Test Company 2'];
            Contact testContact1 = [SELECT Id FROM Contact WHERE LastName='Contact 1'];
            Contact testContact3 = [SELECT Id FROM Contact WHERE LastName='Contact 3'];
			
            Bulk_Action__c bulkAction = new Bulk_Action__c(Channel__c = System.Label.Inquiry_TBA_Channel);
            insert bulkAction;

            bulkAction.Status__c = 'Submitted';
            update bulkAction;


            system.debug([select Id, Status__c, Needs_Contact_Creation__c from Bulk_Action__c]);
            Test.startTest();
            Database.executeBatch(new BatchApex_BulkContacts_Job());
            Test.stopTest();
            system.debug('FIN');

            List<Bulk_Action_Contact_Upload_Item__c> lstBACUIs = [select Id, Form_Last_Name__c, Actioned_Contact__c, Actioned_Contact__r.LastName, Issues__c from Bulk_Action_Contact_Upload_Item__c order by Form_Last_Name__c];
            system.debug('lstBACUIs: ' + lstBACUIs);

            List<Contact> lstContacts = [select Id, LastName from Contact order by LastName asc];
            system.debug('lstContacts: ' + lstContacts);
            /*system.assertEquals('Contact A', lstContacts[0].LastName);
            system.assertEquals('Contact B', lstContacts[1].LastName);
            system.assertEquals('Contact C', lstContacts[2].LastName);

            system.assertEquals(lstContacts[0].Id, lstBACUIs[0].Actioned_Contact__c);
            system.assertEquals(lstContacts[1].Id, lstBACUIs[1].Actioned_Contact__c);
            system.assertEquals(lstContacts[2].Id, lstBACUIs[2].Actioned_Contact__c);*/
        }
    }

    private static User newUser() {
		Profile p = [SELECT Id from Profile WHERE Name='System Administrator' limit 1];
		User testUser = new User(
			TimeZoneSidKey = 'America/New_York', LocaleSidKey = 'en_US', EmailEncodingKey = 'ISO-8859-1',
			LanguageLocaleKey = 'en_US', ProfileId = p.Id, User_Visibility__c = 'Private',
			FirstName = 'Test_FN', LastName = 'Test_LN',
			Username = 'testfntestln@test.com', Email = 'test@kkr.com.invalid', Alias = 'testfnln',
			CommunityNickname = 'testfnln'
		);
		insert testUser;
        return testUser;
    }
}