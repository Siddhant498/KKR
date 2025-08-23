/**
 * @UserStory    KS1-4283 - Update Last RM Note on Interaction
 * @CreatedDate  24 July 2025 
 * @Author       Deepanshu Jain
 * @description  Trigger on ContentDocument Object
*/
trigger KCSConDocTrigger on ContentDocument (after update, before delete) {
    if (Trigger.isAfter && Trigger.isUpdate) {
        KCSConDocTriggerHandler.handleUpdate(Trigger.new);
    }
    if (Trigger.isBefore && Trigger.isDelete) {
        KCSConDocTriggerHandler.handleDelete(Trigger.old);
    }
}