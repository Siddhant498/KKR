@isTest(seeAllData = false)
public class TEST_IndividualEmailResult_Handler {

    private static testMethod void TEST_populateCampaignId() {
        Campaign c = new Campaign(Name='Test Campaign');
        insert c;

        et4ae5__SendDefinition__c sendDefinition = new et4ae5__SendDefinition__c();
        sendDefinition.et4ae5__Campaigns__c = '<a target="_self" href="/'+c.Id+'">Test Campaign (KKR Fund) 06.16.2020</a><br>';
        insert sendDefinition;

        et4ae5__IndividualEmailResult__c emailResult = new et4ae5__IndividualEmailResult__c(et4ae5__SendDefinition__c=sendDefinition.Id);
        insert emailResult;

        emailResult = [select Id, Campaign__c from et4ae5__IndividualEmailResult__c where Id=:emailResult.Id];
        system.assertEquals(c.Id, emailResult.Campaign__c);

        Campaign cUlt = new Campaign(Name='Test Parent Campaign');
        insert cUlt;

        Campaign c2 = new Campaign(Name='Test Campaign 2', ParentId=cUlt.Id);
        insert c2;

        et4ae5__SendDefinition__c sendDefinition2 = new et4ae5__SendDefinition__c();
        sendDefinition2.et4ae5__Campaigns__c = '<a target="_self" href="/'+c2.Id+'">Test Campaign (KKR Fund) 06.16.2020</a><br>';
        insert sendDefinition2;

        emailResult.et4ae5__SendDefinition__c = sendDefinition2.Id;
        update emailResult;

        emailResult = [select Id, Campaign__c, Parent_Campaign__c from et4ae5__IndividualEmailResult__c where Id=:emailResult.Id];
        system.assertEquals(c2.Id, emailResult.Campaign__c);
        system.assertEquals(cUlt.Id, emailResult.Parent_Campaign__c);
    }

    @IsTest
    static void TEST_leadConvert() {
        Account objAccount = new Account(Name='Test Account');
        insert objAccount;
        Map<String, Schema.RecordTypeInfo> mapContactRecordTypes = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName();
        Contact objContact = new Contact(LastName='Test Contact', AccountId=objAccount.Id, RecordTypeId=mapContactRecordTypes.get('Mailing_Only_Contact').getRecordTypeId());
        insert objContact;
        Lead objLead = new Lead(LastName='Test Contact', Email='invalid@invalid.invalid', RIO_Contact__c=objContact.Id, Company=objAccount.Name);
        insert objLead;
        Campaign objCampaign = new Campaign(Name='Test Campaign');
        insert objCampaign;
        et4ae5__SendDefinition__c objSendDef = new et4ae5__SendDefinition__c();
        objSendDef.et4ae5__Campaigns__c = '<a target="_self" href="/'+objCampaign.Id+'">Test Campaign (KKR Fund) 06.16.2020</a><br>';
        insert objSendDef;
        et4ae5__IndividualEmailResult__c objEmailResult = new et4ae5__IndividualEmailResult__c(et4ae5__SendDefinition__c=objSendDef.Id, et4ae5__Lead__c=objLead.Id);
        Test.startTest();
        insert objEmailResult;
        Test.stopTest();
        objLead = [SELECT Id, IsConverted, ConvertedContactId FROM Lead WHERE Id=:objLead.Id];
        System.assert(objLead.IsConverted, 'Lead is not converted');
        System.assertEquals(objLead.ConvertedContactId, objContact.Id, 'Converted contact id does not match contact on Lead');
    }
}