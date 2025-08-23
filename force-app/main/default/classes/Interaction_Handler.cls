public class Interaction_Handler {

    public void emailPMRNotesToDealTeam(List<CT_PE__Activity__c> lstInteractions) {
        Id pmrRecordType = Schema.SObjectType.CT_PE__Activity__c.getRecordTypeInfosByDeveloperName().get('Partner_Meeting_Note').getRecordTypeId();

        List<CT_PE__Activity__c> lstPMRNotes = new List<CT_PE__Activity__c>();
        Set<Id> setDealPMRIds = new Set<Id>();

        for (CT_PE__Activity__c interaction : lstInteractions) {
            if (interaction.RecordTypeId == pmrRecordType) {
                lstPMRNotes.add(interaction);
                if (interaction.Deal_PMR__c != null) {
                    setDealPMRIds.add(interaction.Deal_PMR__c);
                }
            }
        }

        if (lstPMRNotes.size() > 0) {
            Map<Id, CT_PE__Project__c> mapDeals = new Map<Id, CT_PE__Project__c>([select Id, Name from CT_PE__Project__c where Id in :setDealPMRIds]);
            List<Deal_Trigger_Handler.DealEmail> lstDealEmails = new List<Deal_Trigger_Handler.DealEmail>();
            for (CT_PE__Activity__c pmrNote : lstPMRNotes) {
                if (mapDeals.get(pmrNote.Deal_PMR__c) != null) {
                    lstDealEmails.add(new Deal_Trigger_Handler.DealEmail(pmrNote.Deal_PMR__c, 'New Partner Meeting Note Posted for ' + mapDeals.get(pmrNote.Deal_PMR__c).Name, 'Partner_Meeting_Note_New', pmrNote.Id));
                }
            }
            insert Deal_Trigger_Handler.createNotificationEmailsFromDeals(lstDealEmails);
        }
    }

    //PR-3766
    // Create a process where if the ‘Notes’ field on Interaction is filled in, create a new Meeting Note record attached to the same Interaction record (parent)
    // Vice versa - if a Meeting note is created and the Notes field CT_PE__Email_Body__c  is blank, copy the Meeting note to the this Notes field'
    public void createMeetingNotes(Map<Id, CT_PE__Activity__c> mapOld, List<CT_PE__Activity__c> lstInteractions) {
        List<CT_PE__Activity_Note__c> lstInteractionMeetingNotesToInsert = new List<CT_PE__Activity_Note__c>();
        Set<Id> setInteractionsThatNeedsNotesChecked = new Set<Id>();
        for (CT_PE__Activity__c interaction : lstInteractions) {
            if (String.isNotBlank(interaction.CT_PE__Email_Body__c) &&
                    (mapOld==null || mapOld.get(interaction.Id)==null || mapOld.get(interaction.Id).CT_PE__Email_Body__c != interaction.CT_PE__Email_Body__c))
            {
                setInteractionsThatNeedsNotesChecked.add(interaction.Id);
            }
        }


        if (!setInteractionsThatNeedsNotesChecked.isEmpty()) {
            Map<Id, Set<String>> setAlreadyCreatedNotes = new Map<Id, Set<String>>();
            for (CT_PE__Activity_Note__c activityNote : [SELECT Id, CT_PE__Activity__c, CT_PE__Note__c FROM CT_PE__Activity_Note__c WHERE CT_PE__Activity__c IN :setInteractionsThatNeedsNotesChecked]) {
                if (setAlreadyCreatedNotes.get(activityNote.CT_PE__Activity__c) == null) {
                    setAlreadyCreatedNotes.put(activityNote.CT_PE__Activity__c, new Set<String>());
                }
                setAlreadyCreatedNotes.get(activityNote.CT_PE__Activity__c).add(activityNote.CT_PE__Note__c);
            }

            for (CT_PE__Activity__c interaction : lstInteractions) {
                if (setInteractionsThatNeedsNotesChecked.contains(interaction.Id)) {
                    system.debug('setAlreadyCreatedNotes.get(interaction.Id): ' + setAlreadyCreatedNotes.get(interaction.Id));
                    if (setAlreadyCreatedNotes.get(interaction.Id) != null) {
                        if (!setAlreadyCreatedNotes.get(interaction.Id).contains(interaction.CT_PE__Email_Body__c)) {
                            lstInteractionMeetingNotesToInsert.add(new CT_PE__Activity_Note__c(CT_PE__Activity__c=interaction.Id, CT_PE__Note__c=interaction.CT_PE__Email_Body__c));
                        }
                    } else {
                        lstInteractionMeetingNotesToInsert.add(new CT_PE__Activity_Note__c(CT_PE__Activity__c=interaction.Id, CT_PE__Note__c=interaction.CT_PE__Email_Body__c));
                    }
                }
            }
            insert lstInteractionMeetingNotesToInsert;
        }
    }
}