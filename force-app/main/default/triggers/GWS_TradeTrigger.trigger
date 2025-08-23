/**
 * @description PLUS-3672 : To update the Key_Contacts_RTF__c field on the CT_PE__Office__c object based on the Key_Contact__c field on the Contact object.
 */
trigger GWS_TradeTrigger on Trade__c (after insert, after update, after undelete) {
    
    if (Trigger.isAfter) {
        
        // @UserStory   PLUS-4300
        if (Trigger.isUpdate) {
            // Enqueue the Queueable job for processing audit records
            if(Limits.getQueueableJobs() < Limits.getLimitQueueableJobs()) {
                System.enqueueJob(new GWS_Field_Audit_Queueable('Trade__c', Trigger.oldMap, Trigger.newMap));
            }
           
        }
       
		//@UserStory   PLUS-4300
        if (Trigger.isInsert || Trigger.isUndelete) {
           // Enqueue the Queueable job for processing audit records
            if(Limits.getQueueableJobs() < Limits.getLimitQueueableJobs()) {
                System.enqueueJob(new GWS_Field_Audit_Queueable('Trade__c', null, Trigger.newMap));
            }
        }
    }
    
}