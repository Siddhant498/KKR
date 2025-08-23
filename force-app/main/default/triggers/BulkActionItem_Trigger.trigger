trigger BulkActionItem_Trigger on CT_PE__Bulk_Action_Item__c (before insert, after insert, before update, after update, after delete) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'BulkActionItem.Trigger';
    private static final string FEATURE_ROLLUP_RULE = 'BulkActionItem.Trigger.RollupRule';
    private static final string FEATURE_SHADOW_RULE = 'BulkActionItem.Trigger.ShadowRule';

    private static final string FEATURE_TRIGGER_AI = 'BulkActionItem.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'BulkActionItem.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'BulkActionItem.Trigger.AU';
    private static final string FEATURE_TRIGGER_AD = 'BulkActionItem.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'BulkActionItem.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'BulkActionItem.Trigger.AU.BR';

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
    if(Trigger.isInsert){
        if (Trigger.isBefore) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                shadowHandler.createShadow(trigger.new);
            }
        }
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE)) {
                rollupHandler.forceParentRollup(trigger.newMap, sParentObjectName);
            }
        }
    }

    //=========================================================================
    // UPDATE
    //=========================================================================
    if(Trigger.isUpdate){
        if(Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_BU_RECURSE)){
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE)){
                rollupHandler.rollup(trigger.newMap, sParentObjectName);
            }
            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_BU_RECURSE);
        }
        if (Trigger.isBefore) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                shadowHandler.createShadow(trigger.new);
            }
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
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AD)){
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE)) {
                rollupHandler.forceParentRollup(trigger.oldMap, sParentObjectName);
            }
        }
    }
}