@isTest(seeAllData = false)
public class TEST_Investment_Trigger_Handler {

    @isTest
    static void TEST_assignInvestmentUniqueId() {
        Id accId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('CKA').getRecordTypeId();
        Account acc = new Account(Name='Test Account', RecordTypeId=accId);
        insert acc;

        CT_PE__Account_Vehicle__c accountVehicle = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=acc.Id, IRIS_ID__c='123');
        insert accountVehicle;

        CT_PE__Fund_Vehicle__c fundVehicle = new CT_PE__Fund_Vehicle__c(PCMS_ID__c='456');
        insert fundVehicle;

        CT_PE__Finaccount__c investment = new CT_PE__Finaccount__c(CT_PE__Account__c=acc.Id, CT_PE__Account_Vehicle__c=accountVehicle.Id, CT_PE__Fund_Vehicle__c=fundVehicle.Id);
        insert investment;
        
         Underlined_Fund_Investor_relation__c ufir = new Underlined_Fund_Investor_relation__c(
            Fund__c = fundVehicle.Id,
            Investor__c = accountVehicle.Id,
            Status__c = 'Submitted for Delete permissions'
        );
        insert ufir;

        investment = [select Id, Unique_ID__c from CT_PE__Finaccount__c where Id=:investment.Id limit 1];
        system.assertEquals('123_456', investment.Unique_ID__c);
    }

    static testMethod void TEST_flagInvestmentsWithoutPermissions() {
        Id accId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('CKA').getRecordTypeId();
        Account testAccount = new Account(Name='Test Account', RecordTypeId=accId);
        insert testAccount;

        Id internalRecordType = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId();

        Contact testContact = new Contact(AccountId=testAccount.Id, LastName='Test Contact', PCMS_Contact_Type__c='Internal', Contact_Type__c='Internal', Contact_Sub_Type__c='Alumni', RecordTypeId=internalRecordType);
        insert testContact;

        CT_PE__Fund_Vehicle__c testFundVehicle = new CT_PE__Fund_Vehicle__c(PCMS_ID__c='1');
        insert testFundVehicle;

        CT_PE__Account_Vehicle__c testAccountVehicle = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=testAccount.Id, IRIS_ID__c='2', Investor_Type__c = 'Internal');
        insert testAccountVehicle;

        CT_PE__Permission_Type__c testPermissionType = new CT_PE__Permission_Type__c(Name='Capital Calls/Distributions');
        insert testPermissionType;
        
        CT_PE__Permission__c testPermission = new CT_PE__Permission__c(CT_PE__Permission_Type__c=testPermissionType.Id, CT_PE_Fund_Vehicle__c=testFundVehicle.Id, CT_PE__Account_Vehicle__c=testAccountVehicle.Id, CT_PE__Contact__c=testContact.Id, CT_PE__Alert_Status__c='Active');
        insert testPermission;
        
          Underlined_Fund_Investor_relation__c ufir = new Underlined_Fund_Investor_relation__c(
            Fund__c = testFundVehicle.Id,
            Investor__c = testAccountVehicle.Id,
            Status__c = 'Completed for Create permissions'
        );
        insert ufir;

        Test.StartTest();
        CT_PE__Finaccount__c testInvestment = new CT_PE__Finaccount__c(CT_PE__Account__c=testAccount.Id, CT_PE__Account_Vehicle__c=testAccountVehicle.Id, CT_PE__Fund_Vehicle__c=testFundVehicle.Id);
        insert testInvestment;
        
        testInvestment.CT_PE__Fund_Vehicle__c = null;
        update testInvestment;
       
        Test.StopTest();
    }
}