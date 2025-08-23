@IsTest
public class TEST_InteractionNote_Handler {
    public static testMethod void TEST_copyNoteToInteraction() {
        CT_PE__Activity__c newInteraction = new CT_PE__Activity__c(
                Interaction_Sub_Type__c='test'
        );
        insert newInteraction;

        CT_PE__Activity_Note__c testInteractionMeetingNote = new CT_PE__Activity_Note__c(
                CT_PE__Activity__c = newInteraction.Id,
                CT_PE__Note__c = 'Test Note'
        );
        insert testInteractionMeetingNote;

        newInteraction = [SELECT Id, CT_PE__Email_Body__c from CT_PE__Activity__c WHERE Id = :newInteraction.Id];
        system.assertEquals('Test Note', newInteraction.CT_PE__Email_Body__c);

        system.assertEquals(1, [SELECT Id FROM CT_PE__Activity_Note__c WHERE CT_PE__Activity__c = :newInteraction.Id].size());
    }
}