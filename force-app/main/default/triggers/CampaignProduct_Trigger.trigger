trigger CampaignProduct_Trigger on Campaign_Product__c (before insert, before update, before delete, after insert, after update, after delete) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'CampaignProduct.Trigger';
    private static final string FEATURE_SCHEDULING = 'CampaignProduct.Scheduling';
    private static final string FEATURE_ROLLUP_RULE = 'CampaignProduct.Trigger.RollupRule';
    private static final string FEATURE_ROLLUP_RULE_PARENT = 'CampaignProduct.Trigger.RollupRuleParent';
    private static final string FEATURE_SHADOW_RULE = 'CampaignProduct.Trigger.ShadowRule';
    private static final string FEATURE_SHADOW_OBJECT_RULE = 'CampaignProduct.Trigger.ShadowObjectRule';
    private static final string FEATURE_LIMIT_ROLLUP_REPROCESSING = 'CampaignProduct.Trigger.AdvRollup';

    private static final string FEATURE_TRIGGER_BI = 'CampaignProduct.Trigger.BI';
    private static final string FEATURE_TRIGGER_AI = 'CampaignProduct.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'CampaignProduct.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'CampaignProduct.Trigger.AU';
    private static final string FEATURE_TRIGGER_BD = 'CampaignProduct.Trigger.BD';
    private static final string FEATURE_TRIGGER_AD = 'CampaignProduct.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'CampaignProduct.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'CampaignProduct.Trigger.AU.BR';

    private String sObjName;
    if (trigger.new != null)
        sObjName = CT_UI.Common_Schema.getObjectNameFromSObject(trigger.new.get(0));
    else
            sObjName = CT_UI.Common_Schema.getObjectNameFromSObject(trigger.old.get(0));

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    CT_PE.Trigger_Rollup_Handler rollupHandler = new CT_PE.Trigger_Rollup_Handler();
    CT_PE.Trigger_Shadow_Handler shadowHandler = new CT_PE.Trigger_Shadow_Handler();
    CT_PE.Trigger_Shadow_Object_Handler shadowObjHandler = new CT_PE.Trigger_Shadow_Object_Handler();


    //=========================================================================
    // INSERT
    //=========================================================================
    if (Trigger.isInsert) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                shadowHandler.createShadow(trigger.new);
            }
        } else if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)) {
                rollupHandler.forceParentRollup(trigger.newMap, sObjName);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_OBJECT_RULE)) {
                shadowObjHandler.processShadowObjectRule(Trigger.old, Trigger.new);
            }
        }
    }

    //=========================================================================
    // UPDATE
    //=========================================================================
    if (Trigger.isUpdate) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_BU_RECURSE)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                shadowHandler.createShadow(trigger.new);
            }
            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_BU_RECURSE);
        } else if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_AU_RECURSE)) {
            if(CT_UI.Common_Feature.isEnabled(FEATURE_LIMIT_ROLLUP_REPROCESSING, false)) {
                rollupHandler.checkParentRollup(Trigger.newMap, Trigger.oldMap, sObjName);
            } else {
                rollupHandler.forceParentRollup(trigger.newMap, sObjName);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_OBJECT_RULE)) {
                shadowObjHandler.processShadowObjectRule(Trigger.old, Trigger.new);
            }
            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_AU_RECURSE);
        }
    }

    //=========================================================================
    // DELETE
    //=========================================================================
    if (Trigger.isDelete) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BD)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_OBJECT_RULE)) {
                shadowObjHandler.processShadowObjectRule(Trigger.old, Trigger.new);
            }
        } else if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AD)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)){
                rollupHandler.forceParentRollup(trigger.oldMap, sObjName);
            }
        }
    }
}