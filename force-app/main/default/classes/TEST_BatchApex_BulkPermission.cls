@isTest(seeAllData = false)
public class TEST_BatchApex_BulkPermission {

	@TestSetup
	static void testSetup() {
		Account testAccount = new Account(Name='KKR', 
                                          RecordTypeId=Schema.SObjectType.Account.getRecordTypeInfosByName().get('Company').getRecordTypeId(),
                                         CKA_ID__c='2603');
		insert testAccount;   
        
		CT_PE__Fund_Vehicle__c testFundVehicle = new CT_PE__Fund_Vehicle__c(PCMS_ID__c='fundvehicle1');
		insert testFundVehicle;

		CT_PE__Account_Vehicle__c testInvestor = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=testAccount.Id,IRIS_ID__c='9999');
        insert testInvestor;

		Contact testContact1 = new Contact(LastName='Contact 1', AccountId=testAccount.Id, Portal_Email__c='test1@test.com', Contact_Id__c='12345');
        Contact testContact3 = new Contact(LastName='Contact 3', AccountId=testAccount.Id, Portal_Email__c='test3@test.com', Contact_Id__c='67890');
        insert new List<Contact>{testContact1, testContact3};
		
        CT_PE__Permission_Type__c permissionType1 = new CT_PE__Permission_Type__c(Permission_Upload_Field__c='Cap_Calls__c', Permission_Upload_Column_Header__c='Cap Calls');
        CT_PE__Permission_Type__c permissionType2 = new CT_PE__Permission_Type__c(Permission_Upload_Field__c='Tax__c', Permission_Upload_Column_Header__c='Tax');
        CT_PE__Permission_Type__c permissionType3 = new CT_PE__Permission_Type__c(Permission_Upload_Field__c='FATCA__c', Permission_Upload_Column_Header__c='FATCA');
        insert new List<CT_PE__Permission_Type__c>{permissionType1, permissionType2, permissionType3};
		
        CT_PE__Permission__c permission1 = new CT_PE__Permission__c(
            CT_PE__Permission_Type__c = permissionType1.Id,
            CT_PE__Contact__c = testContact1.Id,
            CT_PE__Account__c = testAccount.Id,
            CT_PE_Fund_Vehicle__c = testFundVehicle.Id,
            CT_PE__Account_Vehicle__c = testInvestor.Id
        );
        insert permission1;
     
        Bulk_Action__c bulkAction = new Bulk_Action__c(
            Holding_Fund__c = testFundVehicle.Id,
            Holding_Investor__c = testInvestor.Id,
            Needs_Contact_Creation__c = false,
            Needs_Permission_Creation__c = true);
        insert bulkAction;
    }

	@isTest
    private static void testGeneratingPermissions() {
		Test.startTest();
        Account testAccount = [SELECT Id,CKA_ID__c FROM Account WHERE Name='KKR' LIMIT 1];
        
        Contact testContact1;
        Contact testContact3;
        for (Contact testContact : [SELECT Id, LastName,Contact_Id__c FROM Contact]) {
            if (testContact.LastName == 'Contact 1') {
                testContact1 = testContact;
            } else if (testContact.LastName == 'Contact 3') {
                testContact3 = testContact;
            }
        }
        
        CT_PE__Fund_Vehicle__c testFundVehicle = [SELECT Id,PCMS_ID__c FROM CT_PE__Fund_Vehicle__c WHERE PCMS_ID__c='fundvehicle1' LIMIT 1];
        CT_PE__Account_Vehicle__c testInvestor =  [SELECT Id,CT_PE__Account__c,IRIS_ID__c FROM CT_PE__Account_Vehicle__c WHERE IRIS_ID__c='9999' LIMIT 1];   
        Bulk_Action__c bulkAction = [SELECT Id, Holding_Fund__c,Holding_Investor__c FROM Bulk_Action__c LIMIT 1];
        CT_PE__Permission_Type__c permissionType1 = [SELECT Id FROM CT_PE__Permission_Type__c WHERE Permission_Upload_Field__c = 'Cap_Calls__c' LIMIT 1];
       // CT_PE__Permission_Type__c permissionType2 = [SELECT Id FROM CT_PE__Permission_Type__c WHERE Permission_Upload_Field__c = 'FATCA__c' LIMIT 1];

        Bulk_Action_Contact_Upload_Item__c bacui1 = new Bulk_Action_Contact_Upload_Item__c(
                Bulk_Action__c=bulkAction.Id,
                Form_First_Name__c = 'Test',
                Form_Middle_Name__c = 'M',
                Form_Nickname__c = 'Nick',
                Form_Title__c = 'Test Title',
                Form_Last_Name__c='Contact A',
                Form_Company__c=testAccount.Id,
                Form_Portal_Email__c='test1@test.com',
                KKR_Form_Contact_Type__c='test',
                Actioned_Contact__c=testContact1.id);
        Bulk_Action_Contact_Upload_Item__c bacui2 = new Bulk_Action_Contact_Upload_Item__c(
                Bulk_Action__c=bulkAction.Id,
                Form_Last_Name__c='Contact B',
                Form_Company__c=testAccount.Id,
                Form_Portal_Email__c='test2@test.com',
                KKR_Form_Contact_Type__c='Client');
        Bulk_Action_Contact_Upload_Item__c bacui3 = new Bulk_Action_Contact_Upload_Item__c(
                Bulk_Action__c=bulkAction.Id,
                Form_Last_Name__c='Contact C',
                Form_Company__c=testAccount.Id,
                Form_Portal_Email__c='test3@test.com');
        insert new List<Bulk_Action_Contact_Upload_Item__c>{bacui1, bacui2, bacui3};

        //bacui1.Final_Contact_Type__c = 'Client';
        //update bacui1;
        CT_PE__Permission__c Permission1 = [SELECT Id, CT_PE__Permission_Type__c,CT_PE__Contact__c,CT_PE__Contact__r.Contact_Id__c,
                                           CT_PE__Account__c,CT_PE__Account__r.CKA_ID__c,CT_PE_Fund_Vehicle__c,CT_PE_Fund_Vehicle__r.PCMS_ID__c,
                                           CT_PE__Account_Vehicle__r.IRIS_ID__c,
                                           CT_PE__Account_Vehicle__c FROM CT_PE__Permission__c where  
                                           CT_PE__Permission_Type__c =: permissionType1.Id and 
                                           CT_PE__Contact__c =: testContact1.id and 
                                           CT_PE_Fund_Vehicle__c =: testFundVehicle.id and
                                           CT_PE__Account_Vehicle__c =: testInvestor.id and 
                                           CT_PE__Account__c =: testAccount.id limit 1];
        
        Bulk_Action_Permission_Upload_Item__c bapui1 = new Bulk_Action_Permission_Upload_Item__c(Bulk_Action__c=bulkAction.Id,
                Contact_ID__c='12345',
                Fund_ID__c='fundvehicle1',
                Tax__c='P+M',
                Contact__c=testContact1.Id,
                Related_BACUI__c = bacui1.Id,
                Decision_Maker__c = 'P+M',
                FATCA__c = 'P+M',
                Reporting__c = 'P+M',
                General__c='P+M',
                Authorized_Signatory__c = 'P+M',
                Regulatory_Legal__c = 'P+M',
                Wire_Instructions__c = 'P+M');
        Bulk_Action_Permission_Upload_Item__c bapui2 = new Bulk_Action_Permission_Upload_Item__c(Bulk_Action__c=bulkAction.Id,
                Contact_ID__c='12345',
                Fund__c=bulkAction.Holding_Fund__c,
                Investor__c=bulkAction.Holding_Investor__c,
                Cap_Calls__c='X',
                General__c='X',
                Contact__c=testContact3.Id,
                Related_BACUI__c = bacui2.Id,
                Decision_Maker__c = 'X',
                FATCA__c = 'M',
                Reporting__c = 'X',
                Authorized_Signatory__c = 'X',
                Regulatory_Legal__c = 'X');
        Bulk_Action_Permission_Upload_Item__c bapui3 = new Bulk_Action_Permission_Upload_Item__c(Bulk_Action__c=bulkAction.Id,
                Contact_ID__c='67890',
                Contact__c=testContact3.Id,
                Related_BACUI__c = bacui3.Id,
                Decision_Maker__c = 'M',
                Reporting__c = 'M',                                                                                                 
               	Cap_Calls__c = 'M',
                Regulatory_Legal__c = 'M',
                General__c='M',
                Tax__c='M',
                Reporting_PortCo_Documents__c='M',
                Authorized_Signatory__c = 'M',
                Wire_Instructions__c ='M',
                FATCA__c = 'M');
        
        insert new List<Bulk_Action_Permission_Upload_Item__c>{bapui1, bapui2, bapui3};


        List<CT_PE__System_Batch_Job__c> sbjList = new List<CT_PE__System_Batch_Job__c>();
        sbjList.add(new CT_PE__System_Batch_Job__c(
                Name = 'Batch Apex - Bulk Permissions',
                CT_PE__Apex_Class__c = 'BatchApex_BulkPermissions_Job',
                CT_PE__Job_Parameters__c = '',
                CT_PE__Frequency_Minutes__c = 100,
                CT_PE__Active__c = true
        ));
        insert sbjList;        

        bulkAction.Needs_Contact_Creation__c = false;
        bulkAction.Status__c='Submitted';
        bulkAction.Bypass_Issues__c = true;
        update bulkAction;

        system.debug('bacui1: ' + bacui1.Issues__c);
        system.debug('bacui2: ' + bacui2.Issues__c);
        system.debug('bacui3: ' + bacui3.Issues__c);
        BatchApex_BulkPermissions_Job job = new BatchApex_BulkPermissions_Job();
        job.systemBatchJobName = 'Batch Apex - Bulk Permissions';
        Database.executeBatch(job);
        Test.stopTest();
    }

	@isTest
    private static void testGeneratingErrors() {
      Test.startTest();
        Account testAccount = [SELECT Id FROM Account WHERE Name='KKR' LIMIT 1];
        CT_PE__Fund_Vehicle__c fundVehicle = [SELECT Id FROM CT_PE__Fund_Vehicle__c WHERE PCMS_ID__c='fundvehicle1' LIMIT 1];
        CT_PE__Account_Vehicle__c investor = [SELECT Id FROM CT_PE__Account_Vehicle__c WHERE CT_PE__Account__c=:testAccount.Id LIMIT 1];

        Contact testContact1 = [SELECT Id FROM Contact WHERE LastName='Contact 1' LIMIT 1];
        Contact testContact3 = [SELECT Id FROM Contact WHERE LastName='Contact 3' LIMIT 1];

        Bulk_Action__c bulkAction1 = new Bulk_Action__c(
                Holding_Fund__c = fundVehicle.Id,
                Holding_Investor__c = investor.Id,
                Needs_Contact_Creation__c = false,
                Needs_Permission_Creation__c = true);
        Bulk_Action__c bulkAction2 = new Bulk_Action__c(
                Holding_Fund__c = fundVehicle.Id,
                Holding_Investor__c = investor.Id,
                Needs_Contact_Creation__c = false,
                Needs_Permission_Creation__c = true);
        insert new List<Bulk_Action__c>{bulkAction1, bulkAction2};

        Bulk_Action_Contact_Upload_Item__c bacui1 = new Bulk_Action_Contact_Upload_Item__c(
                Bulk_Action__c=bulkAction1.Id,
                Form_First_Name__c = 'Test',
                Form_Middle_Name__c = 'M',
                Form_Nickname__c = 'Nick',
                Form_Title__c = 'Test Title',
                Form_Last_Name__c='Contact A',
                Form_Company__c=testAccount.Id,
                Form_Portal_Email__c='test1@test.com',
                KKR_Form_Contact_Type__c='test',
                Actioned_Contact__c=testContact1.Id);
        Bulk_Action_Contact_Upload_Item__c bacui2 = new Bulk_Action_Contact_Upload_Item__c(
                Bulk_Action__c=bulkAction1.Id,
                Form_Last_Name__c='Contact B',
                Form_Company__c=testAccount.Id,
                Form_Portal_Email__c='test2@test.com',
                KKR_Form_Contact_Type__c='Client');
        Bulk_Action_Contact_Upload_Item__c bacui3 = new Bulk_Action_Contact_Upload_Item__c(
                Bulk_Action__c=bulkAction1.Id,
                Form_Last_Name__c='Contact C',
                Form_Company__c=testAccount.Id,
                Form_Portal_Email__c='test3@test.com',
                Actioned_Contact__c=testContact3.Id);
        insert new List<Bulk_Action_Contact_Upload_Item__c>{bacui1, bacui2, bacui3};

        bacui1.Final_Contact_Type__c = 'Client';
        update bacui1;

        bulkAction1.Needs_Contact_Creation__c = false;
        bulkAction1.Status__c='Submitted';
        update bulkAction1;

        Bulk_Action_Permission_Upload_Item__c bapui1 = new Bulk_Action_Permission_Upload_Item__c(Bulk_Action__c=bulkAction1.Id,
                Contact_ID__c='12345',
                Fund_ID__c='fundvehicle1',
                Tax__c='x',
                Contact__c=testContact1.Id,
                Related_BACUI__c = bacui1.Id,
                Decision_Maker__c = 'X',
                FATCA__c = 'X',
                Reporting__c = 'X',
                Authorized_Signatory__c = 'X',
                Regulatory_Legal__c = 'X');
        Bulk_Action_Permission_Upload_Item__c bapui2 = new Bulk_Action_Permission_Upload_Item__c(Bulk_Action__c=bulkAction1.Id,
                Contact_ID__c='12345',
                Fund__c=fundVehicle.Id,
                Cap_Calls__c='x',
                Contact__c=testContact3.Id,
                Related_BACUI__c = bacui2.Id,
                Decision_Maker__c = 'X',
                FATCA__c = 'X',
                Reporting__c = 'X',
                Authorized_Signatory__c = 'X',
                Regulatory_Legal__c = 'X');
        Bulk_Action_Permission_Upload_Item__c bapui3 = new Bulk_Action_Permission_Upload_Item__c(Bulk_Action__c=bulkAction1.Id,
                Contact_ID__c='67890',
                General__c='x',
                Contact__c=testContact3.Id,
                Related_BACUI__c = bacui3.Id,
                Decision_Maker__c = 'X',
                FATCA__c = 'X',
                Reporting__c = 'X',
                Authorized_Signatory__c = 'X',
                Regulatory_Legal__c = 'X');
        insert new List<Bulk_Action_Permission_Upload_Item__c>{bapui1, bapui2, bapui3};


        List<CT_PE__System_Batch_Job__c> sbjList = new List<CT_PE__System_Batch_Job__c>();
        sbjList.add(new CT_PE__System_Batch_Job__c(
                Name = 'Batch Apex - Bulk Permissions',
                CT_PE__Apex_Class__c = 'BatchApex_BulkPermissions_Job',
                CT_PE__Job_Parameters__c = '',
                CT_PE__Frequency_Minutes__c = 100,
                CT_PE__Active__c = true
        ));
        insert sbjList;

        //Missing Contact; Fund field is required.; Investor field is required.; Missing Decision Maker; Missing FATCA; Missing Reporting
        //Missing Contact; Fund field is required.; Investor field is required.; Missing Decision Maker; Missing FATCA; Missing Reporting
        //Missing Contact; Fund field is required.; Investor field is required.; Missing Decision Maker; Missing FATCA; Missing Reporting
       // system.debug([select Id, Status__c, Needs_Contact_Creation__c, Needs_Permission_Creation__c from Bulk_Action__c]);
       // system.debug([select Id, Contact_ID__c, Fund_ID__c, IRIS_ID__c, Fund__c, Investor__c, Bulk_Action__c, Related_BACUI__c, Related_BACUI__r.Actioned_Contact__c, Permissions_To_Apply__c, Issues__c from Bulk_Action_Permission_Upload_Item__c]);

        BatchApex_BulkPermissions_Job job = new BatchApex_BulkPermissions_Job();
        job.systemBatchJobName = 'Batch Apex - Bulk Permissions';
        Database.executeBatch(job);
        Test.stopTest();

        system.debug([SELECT Id, Name FROM CT_PE__Permission__c]);

        /*List<Contact> lstContacts = [select Id, LastName from Contact order by LastName asc];
        system.assertEquals('Contact 3', lstContacts[0].LastName);
        system.assertEquals('Contact A', lstContacts[1].LastName);
        system.assertEquals('Contact B', lstContacts[2].LastName);*/
    }

    @isTest
    private static void test_RetailBulkActions() {
        Id retailRecordTypeId = Schema.SObjectType.Bulk_Action__c.getRecordTypeInfosByDeveloperName().get('Automated_Contact_Permission_Onboarding').getRecordTypeId();
        Account testAccount = [SELECT Id FROM Account WHERE Name='KKR' LIMIT 1];
        CT_PE__Fund_Vehicle__c fundVehicle = [SELECT Id FROM CT_PE__Fund_Vehicle__c WHERE PCMS_ID__c='fundvehicle1' LIMIT 1];
        CT_PE__Account_Vehicle__c investor = [SELECT Id FROM CT_PE__Account_Vehicle__c WHERE CT_PE__Account__c=:testAccount.Id LIMIT 1];

        Contact testContact1 = [SELECT Id FROM Contact WHERE LastName='Contact 1' LIMIT 1];
        Contact testContact3 = [SELECT Id FROM Contact WHERE LastName='Contact 3' LIMIT 1];


        Bulk_Action__c bulkAction1 = new Bulk_Action__c(
                Holding_Fund__c = fundVehicle.Id,
                Holding_Investor__c = investor.Id,
                Needs_Contact_Creation__c = false,
                Needs_Permission_Creation__c = true,
                Type__c = 'Retail',
                RecordTypeId = retailRecordTypeId);
        Bulk_Action__c bulkAction2 = new Bulk_Action__c(
                Holding_Fund__c = fundVehicle.Id,
                Holding_Investor__c = investor.Id,
                Needs_Contact_Creation__c = false,
                Needs_Permission_Creation__c = true);
        insert new List<Bulk_Action__c>{bulkAction1, bulkAction2};

        Bulk_Action_Contact_Upload_Item__c bacui1 = new Bulk_Action_Contact_Upload_Item__c(
                Bulk_Action__c=bulkAction1.Id,
                Form_First_Name__c = 'Test',
                Form_Middle_Name__c = 'M',
                Form_Nickname__c = 'Nick',
                Form_Title__c = 'Test Title',
                Form_Last_Name__c='Contact A',
                Form_Company__c=testAccount.Id,
                Form_Portal_Email__c='test1@test.com',
                KKR_Form_Contact_Type__c='test',
                Actioned_Contact__c=testContact1.Id);
        Bulk_Action_Contact_Upload_Item__c bacui2 = new Bulk_Action_Contact_Upload_Item__c(
                Bulk_Action__c=bulkAction1.Id,
                Form_Last_Name__c='Contact B',
                Form_Company__c=testAccount.Id,
                Form_Portal_Email__c='test2@test.com',
                KKR_Form_Contact_Type__c='Client');
        Bulk_Action_Contact_Upload_Item__c bacui3 = new Bulk_Action_Contact_Upload_Item__c(
                Bulk_Action__c=bulkAction1.Id,
                Form_Last_Name__c='Contact C',
                Form_Company__c=testAccount.Id,
                Form_Portal_Email__c='test3@test.com');
        insert new List<Bulk_Action_Contact_Upload_Item__c>{bacui1, bacui2, bacui3};

        Bulk_Action_Permission_Upload_Item__c bapui1 = new Bulk_Action_Permission_Upload_Item__c(Bulk_Action__c=bulkAction1.Id,
                Contact_ID__c='12345',
                Fund_ID__c='fundvehicle1',
                Tax__c='x',
                Contact__c=testContact1.Id,
                Related_BACUI__c = bacui1.Id,
                Decision_Maker__c = 'X',
                FATCA__c = 'X',
                Reporting__c = 'X',
                Authorized_Signatory__c = 'X',
                Regulatory_Legal__c = 'X');
        Bulk_Action_Permission_Upload_Item__c bapui2 = new Bulk_Action_Permission_Upload_Item__c(Bulk_Action__c=bulkAction1.Id,
                Contact_ID__c='12345',
                Fund__c=fundVehicle.Id,
                Cap_Calls__c='x',
                Contact__c=testContact3.Id,
                Related_BACUI__c = bacui2.Id,
                Decision_Maker__c = 'X',
                FATCA__c = 'X',
                Reporting__c = 'X',
                Authorized_Signatory__c = 'X',
                Regulatory_Legal__c = 'X');
        Bulk_Action_Permission_Upload_Item__c bapui3 = new Bulk_Action_Permission_Upload_Item__c(Bulk_Action__c=bulkAction1.Id,
                Contact_ID__c='67890',
                General__c='x',
                Contact__c=testContact3.Id,
                Related_BACUI__c = bacui3.Id,
                Decision_Maker__c = 'X',
                FATCA__c = 'X',
                Reporting__c = 'X',
                Authorized_Signatory__c = 'X',
                Regulatory_Legal__c = 'X');
        insert new List<Bulk_Action_Permission_Upload_Item__c>{bapui1, bapui2, bapui3};

        for (Bulk_Action_Permission_Upload_Item__c bapui : [SELECT Id, Issues__c FROM Bulk_Action_Permission_Upload_Item__c]) {
                system.debug('Issues: ' + bapui.Issues__c);
        }
    }

}