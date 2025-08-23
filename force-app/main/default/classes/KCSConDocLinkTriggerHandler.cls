/**
 * @UserStory    KS1-4283 - Update Last RM Note on Interaction
 * @CreatedDate  24 July 2025 
 * @Author       Deepanshu Jain
 * @description  Apex Handler Class for KCSConDocLinkTrigger (ContentDocumentLink Trigger)
*/
public with sharing class KCSConDocLinkTriggerHandler {
    /**
     * @description : To Update Last RM note value on Pipeline
     * @param inputs : Map<Id, ContentDocumentLink> newMap
     * @return void
     * @exception 
     */
    public static void handleInsert(Map<Id, ContentDocumentLink> newMap){
        // List to store opportunities that need to be updated
        List<Opportunity> oppUpdateList = new List<Opportunity>();
        // Map to store opportunity Id to note Id
        Map<Id, Id> oppIdToNoteIdMap = new Map<Id, Id>();
        // Map to store note Id to note text
        Map<Id, String> noteIdToTextMap = new Map<Id, String>();

        // Loop through ContentDocumentLink records to find SNOTE files linked to Opportunities
        for(ContentDocumentLink docLink : [SELECT Id, LinkedEntityId, ContentDocument.FileType,
                                           LinkedEntity.Type, ContentDocumentId
                                           FROM ContentDocumentLink 
                                           WHERE Id IN :newMap.keySet()])
        {
            // Check if the file is a SNOTE and linked to an Opportunity
            if(docLink.ContentDocument.FileType == 'SNOTE' && docLink.LinkedEntity.Type == 'Opportunity'){
                // Add the opportunity Id and note Id to the map
                oppIdToNoteIdMap.put(docLink.LinkedEntityId, docLink.ContentDocumentId);
            }
        }

        // If there are opportunities with linked notes
        if(!oppIdToNoteIdMap.isEmpty()){
            // Loop through ContentNote records to get the note text
            for(ContentNote note : [SELECT Id, Content 
                                    FROM ContentNote 
                                    WHERE Id IN :oppIdToNoteIdMap.values()])
            {
                // Convert the note content to string and store it in the map
                Blob noteBody = note.Content;
                noteIdToTextMap.put(note.Id, noteBody.toString());
            }

            // Loop through opportunities with linked notes
            for(Id oppId : oppIdToNoteIdMap.keySet()){
                Opportunity opp = new Opportunity();
                opp.Id = oppId;
                // Set the KCS_Last_RM_Note__c field to the note text
                opp.KCS_Last_RM_Note__c = noteIdToTextMap.get(oppIdToNoteIdMap.get(oppId));
                oppUpdateList.add(opp);
            }

            // If there are opportunities to update
            if(!oppUpdateList.isEmpty()){
                // Update the opportunities
                try {
                    update oppUpdateList;
                } catch (Exception e) {
                    KCSExceptionHandler.logException(e, 'KCSConDocLinkTriggerHandler', 'Apex Trigger Handler');
                }
            }
        }
    }
}