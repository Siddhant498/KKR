trigger RootCause_Trigger on Root_Cause__c (after insert, before update, after update, after delete) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final String FEATURE_ALL = 'RootCause.Trigger';
    private static final String FEATURE_ROLLUP_RULE = 'RootCause.Trigger.RollupRule';
    private static final String FEATURE_ROLLUP_RULE_PARENT = 'RootCause.Trigger.RollupRuleParent';

    private static final String FEATURE_TRIGGER_AI = 'RootCause.Trigger.AI';
    private static final String FEATURE_TRIGGER_BU = 'RootCause.Trigger.BU';
    private static final String FEATURE_TRIGGER_AU = 'RootCause.Trigger.AU';
    private static final String FEATURE_TRIGGER_AD = 'RootCause.Trigger.AD';

    private static final String FEATURE_TRIGGER_BU_RECURSE = 'RootCause.Trigger.BU.BR';
    private static final String FEATURE_TRIGGER_AU_RECURSE = 'RootCause.Trigger.AU.BR';

    private String sObjName;
    if (Trigger.new != null)
        sObjName = CT_UI.Common_Schema.getObjectNameFromSObject(Trigger.new.get(0));
    else
            sObjName = CT_UI.Common_Schema.getObjectNameFromSObject(Trigger.old.get(0));

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    CT_PE.Trigger_Rollup_Handler rollupHandler = new CT_PE.Trigger_Rollup_Handler();

    //=========================================================================
    // INSERT
    //=========================================================================
    if (Trigger.isInsert) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            if(CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)) {
                rollupHandler.forceParentRollup(trigger.newMap, sObjName);
            }
        }
    }

    //=========================================================================
    // UPDATE
    //=========================================================================
    if (Trigger.isUpdate) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_BU_RECURSE)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE)) {
                rollupHandler.rollup(trigger.newMap, sObjName);
            }

            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_BU_RECURSE);
        } else if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_AU_RECURSE)) {
            if(CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT, false)) {
                rollupHandler.forceParentRollup(Trigger.newMap, sObjName);
            }

            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_AU_RECURSE);
        }
    }

    //=========================================================================
    // DELETE
    //=========================================================================
    if (Trigger.isDelete) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AD)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)){
                rollupHandler.forceParentRollup(Trigger.oldMap, sObjName);
            }
        }
    }
}