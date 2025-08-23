trigger LeadRM_Trigger on Lead_RM__c (before insert, after insert, before update, after update, before delete, after delete) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'LeadRM.Trigger';
    private static final string FEATURE_ROLLUP_RULE = 'LeadRM.Trigger.RollupRule';
    private static final string FEATURE_ROLLUP_RULE_PARENT = 'LeadRM.Trigger.RollupRuleParent';
    // private static final string FEATURE_SHADOW_RULE = 'LeadRM.Trigger.ShadowRule';
    // private static final string FEATURE_SHADOW_OBJECT_RULE = 'LeadRM.Trigger.ShadowObjectRule';
    private static final string FEATURE_LIMIT_ROLLUP_REPROCESSING = 'LeadRM.Trigger.AdvRollup';

    private static final string FEATURE_TRIGGER_BI = 'LeadRM.Trigger.BI';
    private static final string FEATURE_TRIGGER_AI = 'LeadRM.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'LeadRM.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'LeadRM.Trigger.AU';
    private static final string FEATURE_TRIGGER_BD = 'LeadRM.Trigger.BD';
    private static final string FEATURE_TRIGGER_AD = 'LeadRM.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'LeadRM.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'LeadRM.Trigger.AU.BR';

    private String sObjName;
    if (Trigger.new != null)
        sObjName = CT_UI.Common_Schema.getObjectNameFromSObject(Trigger.new.get(0));
    else
        sObjName = CT_UI.Common_Schema.getObjectNameFromSObject(Trigger.old.get(0));

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    CT_PE.Trigger_Rollup_Handler rollupHandler = new CT_PE.Trigger_Rollup_Handler();
    CT_PE.Trigger_Shadow_Handler shadowHandler = new CT_PE.Trigger_Shadow_Handler();
    CT_PE.Trigger_Shadow_Object_Handler shadowObjHandler = new CT_PE.Trigger_Shadow_Object_Handler();


    //=========================================================================
    // INSERT
    //=========================================================================
    if (Trigger.isInsert) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BI)) {
            // if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
            //     shadowHandler.createShadow(Trigger.new);
            // }
        } else if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)) {
                rollupHandler.forceParentRollup(Trigger.newMap, sObjName);
            }
            // if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_OBJECT_RULE)) {
            //     shadowObjHandler.processShadowObjectRule(Trigger.old, Trigger.new);
            // }
        }
    }

    //=========================================================================
    // UPDATE
    //=========================================================================
    if (Trigger.isUpdate) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_BU_RECURSE)) {
            if(CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE)){
                rollupHandler.rollup(Trigger.newMap, sObjName);
            }
            // if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
            //     shadowHandler.createShadow(Trigger.new);
            // }
            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_BU_RECURSE);
        } else if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_AU_RECURSE)) {
            if(CT_UI.Common_Feature.isEnabled(FEATURE_LIMIT_ROLLUP_REPROCESSING, false)) {
                rollupHandler.checkParentRollup(Trigger.newMap, Trigger.oldMap, sObjName);
            } else {
                rollupHandler.forceParentRollup(Trigger.newMap, sObjName);
            }
            // if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_OBJECT_RULE)) {
            //     shadowObjHandler.processShadowObjectRule(Trigger.old, Trigger.new);
            // }
            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_AU_RECURSE);
        }
    }

    //=========================================================================
    // DELETE
    //=========================================================================
    if (Trigger.isDelete) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BD)) {
            // if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_OBJECT_RULE)) {
            //     shadowObjHandler.processShadowObjectRule(Trigger.old, Trigger.new);
            // }
        } else if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AD)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)){
                rollupHandler.forceParentRollup(Trigger.oldMap, sObjName);
            }
        }
    }
}