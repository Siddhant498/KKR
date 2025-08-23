/**
 * @description Trigger on Event object.
 * @author      Ness Digital Engineering
 * @CreatedDate Feb 25, 2025
 * @UserStory   KS1-3170 
 */
trigger KCS_EventTrigger on Event (after insert, after update, after delete) {

    KCS_EventTriggerHandler objHandler = new KCS_EventTriggerHandler();
    if(trigger.isAfter && (trigger.isInsert || trigger.isUpdate)) {
        objHandler.updateRelatedPipelines(Trigger.new);
    }

    if(trigger.isAfter && trigger.isDelete) {
        objHandler.updateRelatedPipelines(Trigger.old);
    }
}