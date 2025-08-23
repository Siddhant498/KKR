trigger Task_Trigger on Task (before insert, after insert, before update, after update, after delete) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'Task.Trigger';

    private static final string FEATURE_STATUS_AUTOMATION = 'Task.Trigger.StatusAuto';
    private static final string FEATURE_CAPTURE_EMAIL = 'Task.Trigger.CaptureEmail';
    private static final string FEATURE_SHADOW_RULE = 'Task.Trigger.ShadowRule';

    private static final string FEATURE_ROLLUP_RULE_PARENT = 'Task.Trigger.RollupRuleParent';
    private static final string FEATURE_LIMIT_ROLLUP_REPROCESSING = 'Task.Trigger.AdvRollup';

    private static final string FEATURE_TRIGGER_AD = 'Task.Trigger.AD';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    private String sObjName;
    if (trigger.new != null)
        sObjName = CT_UI.Common_Schema.getObjectNameFromSObject(trigger.new.get(0));
    else
            sObjName = CT_UI.Common_Schema.getObjectNameFromSObject(trigger.old.get(0));


    CT_PE.Trigger_Rollup_Handler rollupHandler = new CT_PE.Trigger_Rollup_Handler();
    CT_PE.Trigger_Shadow_Handler shadowHandler = new CT_PE.Trigger_Shadow_Handler();

    Task_Trigger_Handler objHandler = new Task_Trigger_Handler();
    if (Trigger.isInsert) {
        if (Trigger.isBefore) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CAPTURE_EMAIL)) {
                objHandler.captureFromAddress(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                shadowHandler.createShadow(trigger.new);
            }
        }
        if (Trigger.isAfter) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_STATUS_AUTOMATION)) {
                objHandler.statusAutomation(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CAPTURE_EMAIL)) {
                objHandler.updateCaseStatusFromToAddress(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)) {
                rollupHandler.forceParentRollup(trigger.newMap, sObjName);
            }
        }
    } else if (Trigger.isUpdate) {
        if (Trigger.isBefore) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                shadowHandler.createShadow(trigger.new);
            }
        } else if (Trigger.isAfter) {
            if(CT_UI.Common_Feature.isEnabled(FEATURE_LIMIT_ROLLUP_REPROCESSING, false)) {
                rollupHandler.checkParentRollup(Trigger.newMap, Trigger.oldMap, sObjName);
            } else {
                rollupHandler.forceParentRollup(trigger.newMap, sObjName);
            }
        }
    } else if (Trigger.isDelete) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AD)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)){
                rollupHandler.forceParentRollup(trigger.oldMap, sObjName);
            }
        }
    }
}