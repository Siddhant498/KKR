trigger GWS_OpportunityTrigger on Opportunity (before insert, after insert, before update, after update, after undelete) {
    // @UserStory   KS1-4449 start
    if(Trigger.isBefore){
        if(Trigger.isInsert){
           KCS_PipelineMismatchHandler.evaluateMismatches(trigger.new, null); 
        }
        if(Trigger.isUpdate){
            KCS_PipelineMismatchHandler.evaluateMismatches(trigger.new, trigger.oldMap);
        }
    }   
    // KS1-4449 end
    if (Trigger.isAfter) {
        
        if (Trigger.isUpdate) {
            
            // @UserStory   PLUS-4300
            // Enqueue the Queueable job for processing audit records
            if(Limits.getQueueableJobs() < Limits.getLimitQueueableJobs()) {
                System.enqueueJob(new GWS_Field_Audit_Queueable('Opportunity', Trigger.oldMap, Trigger.newMap));
            }
            
        }
        
        
        if (Trigger.isInsert || Trigger.isUndelete) {
            
            // @UserStory   PLUS-4300
            // Enqueue the Queueable job for processing audit records
            if(Limits.getQueueableJobs() < Limits.getLimitQueueableJobs()) {
                System.enqueueJob(new GWS_Field_Audit_Queueable('Opportunity', null, Trigger.newMap));
            }
        }
    }

}