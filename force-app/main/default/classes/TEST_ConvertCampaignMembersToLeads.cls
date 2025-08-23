@isTest
public with sharing class TEST_ConvertCampaignMembersToLeads {

    @TestSetup
    public static void makeData() {

        RecordType ckaRecordType = [SELECT Id FROM RecordType WHERE SobjectType = 'Account' AND Name = 'CKA'];
        RecordType rioContactRecordType = [SELECT Id FROM RecordType WHERE SobjectType = 'Contact' AND Name != 'CPG Contact'][0];

        Account testAccount = new Account(Name = 'Test Account', RecordTypeId = ckaRecordType.Id);
        insert testAccount;

        Account defaultAccount = new Account(Name = 'Company Not Assigned', RecordTypeId = ckaRecordType.Id);
        insert defaultAccount;

        Campaign testCampaign = new Campaign(
            Name = 'Test Campaign', 
            To_Active_Investors_Only__c = true,
            Contact_Types_Exclude__c = null
        );	
        insert testCampaign;

        Campaign noCampaignMembers = new Campaign(
            Name = 'Test Campaign No Members', 
            To_Active_Investors_Only__c = true,
            Contact_Types_Exclude__c = null
        );	
        insert noCampaignMembers;

        List<Contact> contacts = new List<Contact>();
        for(Integer i = 0; i <10; i++) {
            Contact testContact = new Contact(
                LastName = 'Test Contact' + i, 
                email = 'invalid@kkr.com.invalid',
                AccountId = testAccount.Id, 
                RecordTypeId = rioContactRecordType.Id, 
                Archived__c = false,
                Deleted__c = false, 
                Contact_Id__c = '1234' + i,
                Web_Access__c = false
            );
            contacts.add(testContact);
        }
        insert contacts;

        List<CampaignMember> campaignMembers = new List<CampaignMember>();
        for(Integer i = 0; i <10; i++) {
            CampaignMember testCampaignMember = new CampaignMember(
                CampaignId = testCampaign.Id,
                ContactId = contacts[i].Id
            );
            campaignMembers.add(testCampaignMember);
        }
        insert campaignMembers;
        
    }

    @isTest
    public static void testFireBatchJobCampaignMembersToLeads() {

        Campaign campaign = [SELECT Id FROM Campaign WHERE Name = 'Test Campaign' LIMIT 1];
        Campaign noMembers = [SELECT Id FROM Campaign WHERE Name = 'Test Campaign No Members' LIMIT 1];

        test.startTest();
        String successfulResult = ConvertCampaignMembersToLeads_Controller.fireBatchJobCampaignMembersToLeads(campaign.Id);
        String failedResult = ConvertCampaignMembersToLeads_Controller.fireBatchJobCampaignMembersToLeads(noMembers.Id);
        test.stopTest();

        Assert.areEqual('Success', successfulResult, 'String matches');
        Assert.areNotEqual('Success', failedResult, 'Strings are different');

    }
}