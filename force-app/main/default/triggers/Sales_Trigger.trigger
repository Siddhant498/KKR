trigger Sales_Trigger on Sales__c (before insert, after insert, before update, after update, before delete, after delete, after undelete) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'Sales.Trigger';
//    private static final string FEATURE_DUPLICATE = 'Sales.Trigger.Duplicate';
    private static final string FEATURE_ROLLUP_RULE = 'Sales.Trigger.RollupRule';
    private static final string FEATURE_SHADOW_RULE = 'Sales.Trigger.ShadowRule';
//    private static final string FEATURE_OBJECT_RULE = 'Sales.Trigger.ObjectRule';
//    private static final string FEATURE_CREATE_RULE = 'Sales.Trigger.CreateRule';
//    private static final string FEATURE_SHADOW_OBJECT_RULE = 'Sales.Trigger.ShadowObjectRule';
//    private static final string FEATURE_SHARING_RULE = 'Sales.Trigger.SharingRule';

    private static final string FEATURE_TRIGGER_BI = 'Sales.Trigger.BI';
    private static final string FEATURE_TRIGGER_AI = 'Sales.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'Sales.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'Sales.Trigger.AU';
    private static final string FEATURE_TRIGGER_BD = 'Sales.Trigger.BD';
    private static final string FEATURE_TRIGGER_AD = 'Sales.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'Sales.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'Sales.Trigger.AU.BR';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL))
        return;

    CT_PE.Trigger_Rollup_Handler rollupHandler = new CT_PE.Trigger_Rollup_Handler();
    CT_PE.Trigger_Shadow_Handler shadowHandler = new CT_PE.Trigger_Shadow_Handler();

    private String sParentObjectName;
    if (trigger.new != null)
        sParentObjectName = CT_UI.Common_Schema.getObjectNameFromSObject(trigger.new.get(0));
    else
        sParentObjectName = CT_UI.Common_Schema.getObjectNameFromSObject(trigger.old.get(0));

    //=========================================================================
    // INSERT
    //=========================================================================
    
    if(Trigger.isInsert || Trigger.isUndelete){
        
        if(Trigger.isAfter){
            // @UserStory   PLUS-4300
            // Enqueue the Queueable job for processing audit records
            if(Limits.getQueueableJobs() < Limits.getLimitQueueableJobs()) {
                System.enqueueJob(new GWS_Field_Audit_Queueable('Sales__c', null, Trigger.newMap));
            }
        }
        
        if(Trigger.isInsert){
            if(Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BI)) {
                if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                    shadowHandler.createShadow(Trigger.new);
                }
            }
    
            if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
                if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE)) {
                    rollupHandler.forceParentRollup(trigger.newMap, sParentObjectName);
                }
                if(KCS_Setting__c.getInstance('sales_trigger').Enable__c == true){
                   SalesHandler.upsertContactAttr(Trigger.new); //kcs requirement 
                }
                
            }
        }
        
    }

    //=========================================================================
    // UPDATE
    //=========================================================================
    if(Trigger.isUpdate){
        
        if (Trigger.isAfter) {
            // @UserStory   PLUS-4300
            // Enqueue the Queueable job for processing audit records
            if(Limits.getQueueableJobs() < Limits.getLimitQueueableJobs()) {
                System.enqueueJob(new GWS_Field_Audit_Queueable('Sales__c', Trigger.oldMap, Trigger.newMap));
            }
            
        }
        
        if(Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_BU_RECURSE)){
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                shadowHandler.createShadow(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE)){
                rollupHandler.rollup(trigger.newMap, sParentObjectName);
            }
            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_BU_RECURSE);
        }

        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_AU_RECURSE)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE)){
                rollupHandler.forceParentRollup(trigger.newMap, sParentObjectName);
            }

            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_AU_RECURSE);
        }

    }

    //=========================================================================
    // DELETE
    //=========================================================================
    if(Trigger.isDelete){
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BD)){
        }

        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AD)){
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE)) {
                rollupHandler.forceParentRollup(trigger.oldMap, sParentObjectName);
            }
        }
    }
}