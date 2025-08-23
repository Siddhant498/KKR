public class InteractionNote_Handler {
    //PR-3766
    public void copyNoteToInteraction(List<CT_PE__Activity_Note__c> lstActivityNotes) {
        Map<Id, String> mapActivityId_Note = new Map<Id, String>();
        for (CT_PE__Activity_Note__c activityNote : lstActivityNotes) {
            if (activityNote.CT_PE__Activity__c != null && String.isNotBlank(activityNote.CT_PE__Note__c)) {
                mapActivityId_Note.put(activityNote.CT_PE__Activity__c, activityNote.CT_PE__Note__c);

                // PLUS-1829 - Removed
                //mapActivityId_Note.put(activityNote.CT_PE__Activity__c, activityNote.CT_PE__Note__c.replaceAll('<[^>]+>',' '));
            }
        }

        if (!mapActivityId_Note.isEmpty()) {
            List<CT_PE__Activity__c> lstInteractionsToUpdate = new List<CT_PE__Activity__c>();
            for (Id activityId : mapActivityId_Note.keySet()) {
                lstInteractionsToUpdate.add(new CT_PE__Activity__c(Id=activityId, CT_PE__Email_Body__c = mapActivityId_Note.get(activityId)));
            }
            if (lstInteractionsToUpdate.size() > 0) {
                update lstInteractionsToUpdate;
            }
        }

        /*if (!mapActivityId_Note.isEmpty()) {
            List<CT_PE__Activity__c> lstInteractionsToUpdate = new List<CT_PE__Activity__c>();
            for (CT_PE__Activity__c interaction : [SELECT Id, CT_PE__Email_Body__c FROM CT_PE__Activity__c WHERE Id IN :mapActivityId_Note.keySet()]) {
                if (String.isBlank(interaction.CT_PE__Email_Body__c)) {
                    lstInteractionsToUpdate.add(new CT_PE__Activity__c(Id = interaction.Id, CT_PE__Email_Body__c = mapActivityId_Note.get(interaction.Id)));
                }
            }
            if (lstInteractionsToUpdate.size() > 0) {
                update lstInteractionsToUpdate;
            }
        }*/
    }
}