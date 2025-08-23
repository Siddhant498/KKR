/**
 * @description Trigger on Task object.
 * @author      Ness Digital Engineering
 * @CreatedDate July 14, 2025
 * @UserStory   KS1-2141 
 */
trigger KCS_TaskTrigger on Task (after insert,after update, after delete, after undelete) {

    
    KCS_TaskTriggerHandler taskHandler = new KCS_TaskTriggerHandler();
    if(trigger.isAfter && trigger.isInsert) {
        taskHandler.updateRelatedCompanies(trigger.New, null);
    }
    
    if(trigger.isAfter && (trigger.isUpdate || trigger.isUndelete)){
        taskHandler.updateRelatedCompanies(trigger.New, trigger.OldMap);
    }
    
    if(trigger.isAfter && trigger.isDelete) {
        taskHandler.updateRelatedCompanies(trigger.old, null);
    }
}