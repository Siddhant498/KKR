/**
 * @UserStory    KS1-4283 - Update Last RM Note on Interaction
 * @CreatedDate  24 July 2025 
 * @Author       Deepanshu Jain
 * @description  Trigger on ContentDocumentLink Object
*/
trigger KCSConDocLinkTrigger on ContentDocumentLink (after insert) {
    if (Trigger.isAfter && Trigger.isInsert) {
        KCSConDocLinkTriggerHandler.handleInsert(Trigger.newMap);
    }
}