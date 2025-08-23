@isTest(seeAllData=false)
public class TEST_Interaction_Handler {
    public static testMethod void TEST_emailPMRNotesToDealTeam(){ 
        Id pmrRecordType = Schema.SObjectType.CT_PE__Activity__c.getRecordTypeInfosByDeveloperName().get('Partner_Meeting_Note').getRecordTypeId();

        CT_PE__Project__c newDeal = new CT_PE__Project__c();
        insert newDeal;

        Contact newContact = new Contact(LastName='Test Contact', Email='test@test.com', CT_PE__Employee_User__c=UserInfo.getUserId());
        insert newContact;

        CT_PE__Project_Team_Member__c newDealTeamMember = new CT_PE__Project_Team_Member__c(CT_PE__Project__c=newDeal.Id, CT_PE__Team_Member__c=newContact.Id);
        insert newDealTeamMember;

        CT_PE__Activity__c newInteraction = new CT_PE__Activity__c(RecordTypeId=pmrRecordType, Deal_PMR__c=newDeal.Id);
        insert newInteraction;

        system.assertEquals(1, [select Id from CT_PE__Notification_Email__c].size());
    }

    public static testMethod void TEST_CreateMeetingNotes() {
        CT_PE__Activity__c newInteraction = new CT_PE__Activity__c(
                CT_PE__Email_Body__c='Test Note',
                Interaction_Sub_Type__c='test'
        );
        insert newInteraction;

        CT_PE__Activity_Note__c newMeetingNote = [SELECT Id, CT_PE__Note__c FROM CT_PE__Activity_Note__c WHERE CT_PE__Activity__c = :newInteraction.Id];
        system.assertEquals('Test Note', newMeetingNote.CT_PE__Note__c);
    }
}