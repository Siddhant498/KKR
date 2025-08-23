/**
 * @UserStory    KS1-4283 - Update Last RM Note on Interaction
 * @CreatedDate  24 July 2025 
 * @Author       Deepanshu Jain
 * @description  Apex Handler Class for KCSConDocTrigger (ContentDocument Trigger)
*/
public with sharing class KCSConDocTriggerHandler {
    /**
     * @description : To Update Last RM note value on Pipeline
     * @param inputs : List<ContentDocument> newList
     * @return void
     * @exception 
     */
    public static void handleUpdate(List<ContentDocument> newList){
        // Set to store the IDs of note documents
        Set<Id> notesDocIdSet = new Set<Id>();
        // List to store opportunities that need to be updated
        List<Opportunity> oppUpdateList = new List<Opportunity>();
        // Map to store the relationship between opportunity ID and note ID
        Map<Id, Id> oppIdToNoteIdMap = new Map<Id, Id>();
        // Map to store the relationship between note ID and its text content
        Map<Id, String> noteIdToTextMap = new Map<Id, String>();
        
        // Loop through the new list of content documents
        for(ContentDocument conDoc : newList)
        {
            // Check if the document is of type 'SNOTE'
            if(conDoc.FileType == 'SNOTE'){
                // Add the document ID to the set of note document IDs
                notesDocIdSet.add(conDoc.Id);
            }
        }
        
        // Check if there are any note document IDs
        if(!notesDocIdSet.isEmpty()){
            oppIdToNoteIdMap = fetchLinkUsingDocId(notesDocIdSet);
            
            // Check if there are any opportunities associated with note documents
            if(!oppIdToNoteIdMap.isEmpty()){
                noteIdToTextMap = fetchNoteText(oppIdToNoteIdMap.values());
                
                Opportunity opp;
                // Loop through the opportunities associated with note documents
                for(Id oppId : oppIdToNoteIdMap.keySet()){
                    // Create a new Opportunity object
                    opp = new Opportunity();
                    // Set the ID of the opportunity
                    opp.Id = oppId;
                    // Set the Last RM Note field of the opportunity to the content of the associated note
                    opp.KCS_Last_RM_Note__c = noteIdToTextMap.get(oppIdToNoteIdMap.get(oppId));
                    // Add the opportunity to the list of opportunities to be updated
                    oppUpdateList.add(opp);
                }
                
                // Check if there are any opportunities to update
                if(!oppUpdateList.isEmpty()){
                    try {
                        // Update the opportunities
                        update oppUpdateList;
                    } catch (Exception e) {
                        // Log any exceptions that occur during the update
                        KCSExceptionHandler.logException(e, 'KCSConDocTriggerHandler', 'Apex Trigger Handler');
                    }
                }
            }
        }
    }
    
    /**
     * @description : To Update Last RM note value on Pipeline while deletion
     * @param inputs : List<ContentDocument> newList
     * @return void
     * @exception 
     */
    public static void handleDelete(List<ContentDocument> oldList){
        // Set to store the IDs of note documents
        Set<Id> notesDocIdSet = new Set<Id>();
        // Set to store the IDs of opportunities
        Set<Id> oppIdSet = new Set<Id>();
        // List to store opportunities that need to be updated
        List<Opportunity> oppUpdateList = new List<Opportunity>();
        // Map to store the relationship between opportunity ID and note ID
        Map<Id, Id> oppIdToNoteIdMap = new Map<Id, Id>();
        // Map to store the relationship between note ID and its text content
        Map<Id, String> noteIdToTextMap = new Map<Id, String>();
        
        // Loop through the new list of content documents
        for(ContentDocument conDoc : oldList)
        {
            // Check if the document is of type 'SNOTE'
            if(conDoc.FileType == 'SNOTE'){
                // Add the document ID to the set of note document IDs
                notesDocIdSet.add(conDoc.Id);
            }
        }
        
        // Check if there are any note document IDs
        if(!notesDocIdSet.isEmpty()){
            oppIdSet = fetchLinkUsingDocId(notesDocIdSet).keySet();
            
            if(!oppIdSet.isEmpty()){
                // Query the ContentDocumentLink object to get the latest linked entities (opportunities) for the note documents
                for(ContentDocumentLink docLink: [SELECT Id, LinkedEntityId, LinkedEntity.Type, ContentDocumentId
                                                  FROM ContentDocumentLink 
                                                  WHERE LinkedEntityId IN :oppIdSet
                                                  AND ContentDocumentId NOT IN :notesDocIdSet
                                                  ORDER BY ContentDocument.LastModifiedDate])
                {
                    // Map the opportunity ID to the note document ID
                    oppIdToNoteIdMap.put(docLink.LinkedEntityId, docLink.ContentDocumentId);
                }
            }

            // Check if there are any opportunities associated with note documents
            if(!oppIdToNoteIdMap.isEmpty()){
                noteIdToTextMap = fetchNoteText(oppIdToNoteIdMap.values());
            }
            
            Opportunity opp;
            // Loop through the opportunities associated with note documents
            for(Id oppId : oppIdSet){
                // Create a new Opportunity object
                opp = new Opportunity();
                // Set the ID of the opportunity
                opp.Id = oppId;
                // Set the Last RM Note field of the opportunity to the content of the associated note
                opp.KCS_Last_RM_Note__c = oppIdToNoteIdMap.containsKey(oppId) ? noteIdToTextMap.get(oppIdToNoteIdMap.get(oppId)) : '';
                // Add the opportunity to the list of opportunities to be updated
                oppUpdateList.add(opp);
            }
            
            // Check if there are any opportunities to update
            if(!oppUpdateList.isEmpty()){
                try {
                    // Update the opportunities
                    update oppUpdateList;
                } catch (Exception e) {
                    // Log any exceptions that occur during the update
                    KCSExceptionHandler.logException(e, 'KCSConDocTriggerHandler', 'Apex Trigger Handler');
                }
            }
        }
    }

    /**
     * @description : To fetch the CDL using Document Id Set
     * @param inputs : Set<Id> notesDocIdSet
     * @return Map<Id, Id>
     * @exception 
     */
    private static Map<Id, Id> fetchLinkUsingDocId (Set<Id> notesDocIdSet){
        Map<Id, Id> oppIdToNoteIdMap = new Map<Id, Id>();
        // Query the ContentDocumentLink object to get the linked entities (opportunities) for the note documents
        for(ContentDocumentLink docLink: [SELECT Id, LinkedEntityId, LinkedEntity.Type, ContentDocumentId
                                            FROM ContentDocumentLink 
                                            WHERE ContentDocumentId IN :notesDocIdSet])
        {
            // Check if the linked entity is an opportunity
            if(docLink.LinkedEntity.Type == 'Opportunity'){
                // Map the opportunity ID to the note document ID
                oppIdToNoteIdMap.put(docLink.LinkedEntityId, docLink.ContentDocumentId);
            }
        }
        return oppIdToNoteIdMap;
    }

    /**
     * @description : To fetch the notes text using Note Id List
     * @param inputs : List<Id> noteIdList
     * @return Map<Id, String>
     * @exception 
     */
    private static Map<Id, String> fetchNoteText(List<Id> noteIdList){
        Map<Id, String> noteIdToTextMap = new Map<Id, String>();
        // Query the ContentNote object to get the content of the notes
        for(ContentNote note : [SELECT Id, Content 
                                FROM ContentNote 
                                WHERE Id IN :noteIdList])
        {
            // Convert the note content (Blob) to a string and store it in the map
            Blob noteBody = note.Content;
            noteIdToTextMap.put(note.Id, note.Content != null ? noteBody.toString() : '');
        }
        return noteIdToTextMap;
    }
}