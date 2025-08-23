/**
 * @description PLUS-3672 : To update the Key_Contacts_RTF__c field on the CT_PE__Office__c object based on the Key_Contact__c field on the Contact object.
 */
trigger GWS_ContactTrigger on Contact (after insert, after update, after delete, after undelete) {
    static boolean hasAlreadyRun = false;
    if (Trigger.isAfter && !hasAlreadyRun) {
        
        if (Trigger.isUpdate) {
            GWS_ContactTriggerHandler.updateKeyContacts(Trigger.newMap, Trigger.oldMap);
            // Enqueue the Queueable job for processing audit records
            if(Limits.getQueueableJobs() < Limits.getLimitQueueableJobs()) {
                System.enqueueJob(new GWS_Field_Audit_Queueable('Contact', Trigger.oldMap, Trigger.newMap));
            }
           
        }
        
        if (Trigger.isDelete) {
            GWS_ContactTriggerHandler.validateKeyContacts(Trigger.oldMap);
        }

        if (Trigger.isInsert || Trigger.isUndelete) {
           GWS_ContactTriggerHandler.validateKeyContacts(Trigger.newMap);
           // Enqueue the Queueable job for processing audit records
            if(Limits.getQueueableJobs() < Limits.getLimitQueueableJobs()) {
                System.enqueueJob(new GWS_Field_Audit_Queueable('Contact', null, Trigger.newMap));
            }
        }
        hasAlreadyRun = true; // Prevent re-entrancy
    }
    
}