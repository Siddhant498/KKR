@isTest
public with sharing class TEST_BatchApex_CampaignMembersToLeads {
    @testSetup static void setup() {

        RecordType rioRecordType = [SELECT Id FROM RecordType WHERE SobjectType = 'Account' AND Name = 'CKA'];
        RecordType rioContactRecordType = [SELECT Id FROM RecordType WHERE SobjectType = 'Contact' AND Name != 'CPG Contact'][0];
        RecordType companyRecordType = [SELECT Id FROM RecordType WHERE SobjectType = 'Account' AND Name = 'Company'][0];

        List<Mailing_Recipient__c> mailingRecipients = [SELECT Id, Campaign__c, Contact__c, Fund__c, Investor__c, Permission_Type__c FROM Mailing_Recipient__c WHERE Investor_Company__c != null LIMIT 20];
        insert mailingRecipients;
        
        Account testAccount = new Account(Name = 'Test Account', RecordTypeId = rioRecordType.Id);
        insert testAccount;
        Account testAccount2 = new Account(Name = 'Company Not Assigned', RecordTypeId = companyRecordType.Id);
        insert testAccount2;
        
        CT_PE__Account_Vehicle__c testInvestor = new CT_PE__Account_Vehicle__c(CT_PE__Account__c = testAccount.Id);
        insert testInvestor;
        Campaign testCampaign = new Campaign(
            Name = 'Test Campaign', 
            To_Active_Investors_Only__c = true,  
            Investor__c = testInvestor.Id, 
            Contact_Types_Exclude__c = null
        );
        insert testCampaign;
        Campaign_Investor__c testCampaignInvestor = new Campaign_Investor__c(Campaign__c = testCampaign.Id, Investor__c = testInvestor.Id);
        insert testCampaignInvestor;

        List<Contact> contacts = new List<Contact>();
        for(Integer i = 0; i <10; i++) {
            Contact testContact = new Contact(
                LastName = 'Test Contact' + i, 
                email = 'invalid@kkr.com.invalid',
                AccountId = testAccount.Id, 
                RecordTypeId = rioContactRecordType.Id, 
                Archived__c = false,
                Deleted__c = false, 
                Contact_Id__c = '1234' + i
            );
            contacts.add(testContact);
        }
        insert contacts;
        Contact con = new Contact(
            FirstName = 'Undeletable',
            LastName = 'Test Contact undeletable', 
            email = 'invalid@kkr.com.invalid',
            AccountId = testAccount.Id, 
            RecordTypeId = rioContactRecordType.Id, 
            Contact_Id__c = '1234123'
        );
        insert con;

        List<CampaignMember> campaignMembers = new List<CampaignMember>();
        for(Integer i = 0; i <10; i++) {
            CampaignMember testCampaignMember = new CampaignMember(
                CampaignId = testCampaign.Id,
                ContactId = contacts[i].Id
            );
            campaignMembers.add(testCampaignMember);
        }
        insert campaignMembers;

        CampaignMember cannotDelete = new CampaignMember(
            CampaignId = testCampaign.Id,
            ContactId = con.Id
        );
        insert cannotDelete;
    }

    private static testMethod void testLeadConversion() {
        Campaign testCampaign = [SELECT Id FROM Campaign WHERE Name = 'Test Campaign'];
        List<CampaignMember> campaignMembers = [SELECT Id FROM CampaignMember WHERE CampaignId =: testCampaign.Id];
        List<Id> campaignMemberIds = new List<Id>();
        for(CampaignMember cm : campaignMembers) {
            campaignMemberIds.add(cm.Id);
        }
        System.Test.startTest();
        Database.executeBatch(new BatchApex_CampaignMembersToLeads_Job(campaignMemberIds));
        System.Test.stopTest();

        List<Lead> leads = [SELECT Id FROM Lead WHERE Campaign__c =: testCampaign.Id];

        Assert.areEqual(11, [SELECT LeadId FROM CampaignMember WHERE Campaign.Name = 'Test Campaign'].size(), '11 Campaign Members with LeadIds.');
		Assert.areEqual(11, leads.size(), '11 Leads');
    }

    private static testMethod void testError() {
        List<CampaignMember> campaignMembers = [SELECT Id FROM CampaignMember WHERE FirstName = 'Undeletable'];
        List<Id> campaignMemberIds = new List<Id>();
        for(CampaignMember cm : campaignMembers) {
            cm.addError('undeletable');
            campaignMemberIds.add(cm.Id);
        }
        update campaignMembers;

        System.Test.startTest();
        Database.executeBatch(new BatchApex_CampaignMembersToLeads_Job(campaignMemberIds));
        System.Test.stopTest();
        
        Assert.areEqual(1, [SELECT Id FROM CampaignMember WHERE FirstName = 'Undeletable'].size(), 'CampaignMember was not deleted');
    }
}