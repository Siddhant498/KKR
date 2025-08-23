public without sharing class CompanyNote_Trigger_Handler {

    public void sendNoteToDeal(List<Company_Note__c> scope) {
        List<Note__c> newNotes = new List<Note__c>();
        for(Company_Note__c note : scope) {
            System.debug(note.Company__c);
            List<CT_PE__Project__c> deal = [SELECT Id FROM CT_PE__Project__c WHERE CT_PE__Account__c = :note.Company__c AND RecordType.Name = 'Europe' AND CreatedBy.Profile.Name LIKE '%EMEA%' AND Deal_Stage__c IN ('Early Diligence', 'First Round Bids', 'Binding Bids', 'On Hold', 'Completed', 'Portfolio', 'Ex-Portfolio') ORDER BY CreatedDate DESC];
            if(!deal.isEmpty()) {
                Note__c dealNote = new Note__c();
                dealNote.Deal__c = deal[0].Id;
                dealNote.Notes__c = note.Notes__c;
                dealNote.Company__c = note.Company__c;
                newNotes.add(dealNote);
            }
        }

        if(!newNotes.isEmpty()) {
            insert newNotes;
        }
    }
}