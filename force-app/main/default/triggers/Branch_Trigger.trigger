trigger Branch_Trigger on CT_PE__Office__c (after insert, before update, after update, after delete, after undelete) {
//=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'Branch.Trigger';
    private static final string FEATURE_ROLLUP_RULE = 'Branch.Trigger.RollupRule';
    private static final string FEATURE_ROLLUP_RULE_PARENT = 'Branch.Trigger.RollupRuleParent';

    private static final string FEATURE_TRIGGER_BI = 'Branch.Trigger.BI';
    private static final string FEATURE_TRIGGER_AI = 'Branch.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'Branch.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'Branch.Trigger.AU';
    private static final string FEATURE_TRIGGER_BD = 'Branch.Trigger.BD';
    private static final string FEATURE_TRIGGER_AD = 'Branch.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'Branch.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'Branch.Trigger.AU.BR';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    CT_PE.Trigger_Rollup_Handler rollupHandler = new CT_PE.Trigger_Rollup_Handler();
    private String sObjectName = 'CT_PE__Office__c';

    if (Trigger.isInsert || Trigger.isUndelete ) {
    	if (Trigger.isInsert) {
            if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
                if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)){
                    rollupHandler.forceParentRollup(trigger.newMap, sObjectName);
                }
            }
        }
        
        // Enqueue the Queueable job for processing audit records
        if(Limits.getQueueableJobs() < Limits.getLimitQueueableJobs()) {
            System.enqueueJob(new GWS_Field_Audit_Queueable('CT_PE__Office__c', null, Trigger.newMap));
        }
        
    } else if (Trigger.isUpdate) {
        
        if (Trigger.isAfter) {
            // Enqueue the Queueable job for processing audit records
            if(Limits.getQueueableJobs() < Limits.getLimitQueueableJobs()) {
                System.enqueueJob(new GWS_Field_Audit_Queueable('CT_PE__Office__c', Trigger.oldMap, Trigger.newMap));
            }
           
        }
        
        
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_BU_RECURSE)) {
            if(CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE)){
                rollupHandler.rollup(trigger.newMap, sObjectName);
            }

            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_BU_RECURSE);
        } else if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_AU_RECURSE)) {
            if(CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)) {
                rollupHandler.forceParentRollup(trigger.newMap, sObjectName);
            }

            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_AU_RECURSE);
        }
    } else if (Trigger.isDelete) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AD)) {
            if(CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)) {
                rollupHandler.forceParentRollup(trigger.oldMap, sObjectName);
            }
        }
    }
}