@isTest(SeeAllData=false)
private with sharing class TEST_Lead_Handler {
    // 489 KKR Automatic Lead Conversion
    // We are using Web-to-Lead forms to capture site visitors who demonstrate strong marketing qualification.
    // Many of these incoming Leads already exist as Contacts in KKR's org. We want to introduce an automatic lead conversion process to help manage Lead data better.
    //
    // Process flow is attached. Key callouts:
    // - Match Email from Lead on Contact Email, Portal Email, and Email 3
    // - If there is more than one match, create an email alert that notifies todd.segal@kkr.com and alexandra.lazar@kkr.com, and do no action for converting
    // - If there is no match, no action should happen. Lead stays as a Lead.
    // Mapping from Lead to Contact
    // - Need new field on Contact called "Web Lead Source" that's populated with value from Lead
    // - Need new field called "Converted from Contact" that auto-populates from a converted lead
    // - Should only map to existing Contact, there should be no net new Accounts, Contact, or Opportunity created
    private static testMethod void TEST_automaticLeadConversion() {
        Account objAccount = new Account(Name='Test Account');
        insert objAccount;

        Contact objContact1 = new Contact(FirstName='Test', LastName='Contact 01', Email='test@invalid.invalid1', Contact_ID__c='1', AccountId=objAccount.Id, Portal_Email__c='fake@invalid.invalid');
        Contact objContact2 = new Contact(FirstName='Test', LastName='Contact 02', Portal_Email__c='test@invalid.invalid1', Contact_ID__c='2', AccountId=objAccount.Id);
        Contact objContact3 = new Contact(FirstName='Test', LastName='Contact 03', CT_PE__Email_3__c='test@invalid.invalid3', Contact_ID__c='3', AccountId=objAccount.Id);
        insert new List<Contact>{objContact1, objContact2, objContact3};

        Id leadRecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('Web_Subscription_Lead').getRecordTypeId();
        Lead newLead = new Lead(LastName='Test Lead', Email='test@invalid.invalid1', Company=objAccount.Id, RecordTypeId=leadRecordTypeId);
        insert newLead;
    }

    private static testMethod void TEST_createContactAttributesAfterLeadConvert() {
        Contact_Attribute_Type__c marketCAT = new Contact_Attribute_Type__c(Name='Market Update Calls', Source__c='RIO');
        insert marketCAT;

        Id leadRecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('Web_Subscription_Lead').getRecordTypeId();
        Lead testLead = new Lead(
                Web_lead_Fund__c = 'McVey',
                RecordTypeId = leadRecordTypeId,
                LastName = 'Test Last Name',
                Company = 'Test Company'
        );
        insert testLead;

        Database.LeadConvert lc = new Database.LeadConvert();
        lc.setLeadId(testLead.Id);
        LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
        lc.setConvertedStatus(convertStatus.MasterLabel);

        Test.startTest();
        Database.LeadConvertResult lcr = Database.convertLead(lc);
        Test.stopTest();

        List<Contact_Attribute__c> newContactAttribute = [SELECT Id FROM Contact_Attribute__c WHERE Contact__c = :lcr.getContactId()];
        system.assertEquals(1, newContactAttribute.size());
    }
        private static testMethod void TEST_createContactAttributesAfterLeadConvertSocial() {
        Contact_Attribute_Type__c marketCAT = new Contact_Attribute_Type__c(Name='Market Update Calls', Source__c='RIO');
        insert marketCAT;

        Id leadRecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('Social_Subscription_Lead').getRecordTypeId();
        Lead testLead = new Lead(
                Web_lead_Fund__c = 'McVey',
                RecordTypeId = leadRecordTypeId,
                LastName = 'Test Last Name',
                Company = 'Test Company'
        );
        insert testLead;

        Database.LeadConvert lc = new Database.LeadConvert();
        lc.setLeadId(testLead.Id);
        LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
        lc.setConvertedStatus(convertStatus.MasterLabel);

        Test.startTest();
        Database.LeadConvertResult lcr = Database.convertLead(lc);
        Test.stopTest();

        List<Contact_Attribute__c> newContactAttribute = [SELECT Id FROM Contact_Attribute__c WHERE Contact__c = :lcr.getContactId()];
        system.assertEquals(1, newContactAttribute.size());
    }
}