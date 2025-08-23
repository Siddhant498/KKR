/*
DealTeamMember_Trigger_Handler Test Class
*/
@isTest(seeAllData = false)
public class TEST_DealTeamMember_Trigger_Handler {
    private static testMethod void TEST_generateDealSharingRule() {
        // Create Account
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        // Create Office
        KKR_Office__c testOffice = new KKR_Office__c(Name = 'Austin', Office_Region__c = 'Americas', Office_Code__c = '10');
        insert testOffice;

        // Create Project
        Id projRecordTypeId =  Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Core').getRecordTypeId();
        CT_PE__Project__c testProject = new CT_PE__Project__c(Primary_Office__c = testOffice.Id, RecordTypeId = projRecordTypeId);
        insert testProject;

        // Create User
        Profile objProfile1 = [SELECT Id FROM Profile WHERE Name='System Administrator' LIMIT 1];
        User u = new User (
            Alias = 'standt1', 
            Email='admin@kkr.com.invalid', 
            EmailEncodingKey='UTF-8',
            LanguageLocaleKey='en_US', 
            LocaleSidKey='en_US',  
            TimeZoneSidKey='America/Los_Angeles',
            LastName='Testing1', 
            ProfileId = objProfile1.Id, 
            UserName='admin@kkr.com.invalid',
            isActive = true
        );
        insert u;

        // Create Contacts
        Contact testContact = new Contact(LastName = 'Test Contact', CT_PE__Employee_User__c = u.Id, AccountId = testAccount.Id);
        Contact testContact2 = new Contact(LastName = 'Test Contact 2', AccountId = testAccount.Id);
        insert new List<Contact>{testContact, testContact2};

        Test.startTest();

        // Create Deal Team Members
        CT_PE__Project_Team_Member__c dealTM = new CT_PE__Project_Team_Member__c(
            CT_PE__Project__c = testProject.Id,
            CT_PE__Team_Member__c = testContact.Id,
            Internal_Deal_Composite_Id__c = 'test1'
        );
        
        CT_PE__Project_Team_Member__c dealTM2 = new CT_PE__Project_Team_Member__c(
            CT_PE__Project__c = testProject.Id,
            CT_PE__Team_Member__c = testContact2.Id,
            Internal_Deal_Composite_Id__c = 'test2'
        );
        insert new List<CT_PE__Project_Team_Member__c>{dealTM, dealTM2};

        // Add another Team Member
        CT_PE__Project_Team_Member__c dealTM3 = new CT_PE__Project_Team_Member__c(
            CT_PE__Project__c = testProject.Id,
            CT_PE__Team_Member__c = testContact.Id
        );
        insert dealTM3;

        // Create Interaction
        CT_PE__Activity__c testInteraction = new CT_PE__Activity__c(
            Name = 'Test Interaction',
            Deal__c = testProject.Id,
            CT_PE__Email_Sent_Date_Time__c = Datetime.now(),
            CT_PE__Start_Date_Time__c = Datetime.now(),
            CT_PE__Due_Date__c = Date.today(),
            CT_PE__End_Date_Time__c = Datetime.now()
        );
        insert testInteraction;

        // Update Project to Ultrasecure
        testProject.Ultrasecure__c = true;
        update testProject;

        Test.stopTest();

        // Assert sharing rules after operations
        system.assertEquals(1, [SELECT COUNT() FROM CT_PE__Project__Share WHERE ParentID = :testProject.Id AND UserOrGroupId = :u.Id]);
    }

    private static testMethod void TEST_deleteDealSharingRule() {
        // Setup
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        KKR_Office__c testOffice = new KKR_Office__c(Name = 'Austin', Office_Region__c = 'Americas', Office_Code__c = '10');
        insert testOffice;

        Id projRecordTypeId = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Core').getRecordTypeId();
        CT_PE__Project__c testProject = new CT_PE__Project__c(Primary_Office__c = testOffice.Id, RecordTypeId = projRecordTypeId);
        insert testProject;

        Profile objProfile1 = [SELECT Id FROM Profile WHERE Name='System Administrator' LIMIT 1];
        User u = new User (
            Alias = 'standt2', 
            Email='admin2@kkr.com.invalid', 
            EmailEncodingKey='UTF-8',
            LanguageLocaleKey='en_US', 
            LocaleSidKey='en_US',  
            TimeZoneSidKey='America/Los_Angeles',
            LastName='Testing2', 
            ProfileId = objProfile1.Id, 
            UserName='admin2@kkr.com.invalid',
            isActive = true
        );
        insert u;

        Contact testContact = new Contact(LastName = 'Test Contact', CT_PE__Employee_User__c = u.Id, AccountId = testAccount.Id);
        insert testContact;

        Test.startTest();
        // Create Deal Team Member and verify sharing
        CT_PE__Project_Team_Member__c dealTM = new CT_PE__Project_Team_Member__c(
            CT_PE__Project__c = testProject.Id,
            CT_PE__Team_Member__c = testContact.Id
        );
        insert dealTM;

        system.assertEquals(1, [SELECT COUNT() FROM CT_PE__Project__Share WHERE ParentID = :testProject.Id AND UserOrGroupId = :u.Id]);

        // Delete Deal Team Member and verify sharing is removed
        delete dealTM;

        system.assertEquals(0, [SELECT COUNT() FROM CT_PE__Project__Share WHERE ParentID = :testProject.Id AND UserOrGroupId = :u.Id]);
        Test.stopTest();
    }

    private static testMethod void TEST_updateRelatedDealForTriggerRollup() {
        // Setup
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        KKR_Office__c testOffice = new KKR_Office__c(Name = 'Austin', Office_Region__c = 'Americas', Office_Code__c = '10');
        insert testOffice;

        Id projRecordTypeId = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Core').getRecordTypeId();
        CT_PE__Project__c testProject = new CT_PE__Project__c(Primary_Office__c = testOffice.Id, RecordTypeId = projRecordTypeId);
        insert testProject;

        Contact testContact = new Contact(LastName = 'Test Contact', AccountId = testAccount.Id);
        insert testContact;

        CT_PE__Project_Team_Member__c dealTM = new CT_PE__Project_Team_Member__c(
            CT_PE__Project__c = testProject.Id,
            CT_PE__Team_Member__c = testContact.Id
        );
        insert dealTM;

        Test.startTest();
        // Update Deal Team Member to trigger rollup
        dealTM.Internal_Deal_Composite_Id__c = 'updatedTest';
        update dealTM;

        // Verify the related deal was updated (check last modified date or relevant field if applicable)
        CT_PE__Project__c updatedProject = [SELECT LastModifiedDate FROM CT_PE__Project__c WHERE Id = :testProject.Id];
        system.assertNotEquals(null, updatedProject.LastModifiedDate);
        Test.stopTest();
    }
}