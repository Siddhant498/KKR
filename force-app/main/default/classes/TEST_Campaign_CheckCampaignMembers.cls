@isTest(SeeAllData=false)
private with sharing class TEST_Campaign_CheckCampaignMembers {
    private static testMethod void TEST_checkCampaignMembers_Email() {
        Campaign testCampaign = new Campaign(Name = 'Test Campaign', Deduplicate_By__c='Email Only');
        insert testCampaign;

        Contact testContact1 = new Contact(LastName='Test Contact 1', Email='test1@test.com.invalid');
        insert testContact1;

        Mailing_Recipient__c testMailingRecipient1 = new Mailing_Recipient__c(Campaign__c=testCampaign.Id, Contact__c=testContact1.Id);
        insert testMailingRecipient1;

        CampaignMember testCampaignMember1 = new CampaignMember(CampaignId=testCampaign.Id, ContactId=testContact1.Id);
        insert testCampaignMember1;

        Test.startTest();
        Campaign_CheckCampaignMembers_Controller.checkCampaignMembers(testCampaign.Id);
        Test.stopTest();
    }

    private static testMethod void TEST_checkCampaignMembers_EmailFund() {
        Campaign testCampaign = new Campaign(Name = 'Test Campaign', Deduplicate_By__c='Fund + Email');
        insert testCampaign;

        Contact testContact1 = new Contact(LastName='Test Contact 1', Email='test1@test.com.invalid');
        insert testContact1;

        Mailing_Recipient__c testMailingRecipient1 = new Mailing_Recipient__c(Campaign__c=testCampaign.Id, Contact__c=testContact1.Id);
        insert testMailingRecipient1;

        CampaignMember testCampaignMember1 = new CampaignMember(CampaignId=testCampaign.Id, ContactId=testContact1.Id);
        insert testCampaignMember1;

        Test.startTest();
        Campaign_CheckCampaignMembers_Controller.checkCampaignMembers(testCampaign.Id);
        Test.stopTest();
    }
}