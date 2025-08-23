trigger CampaignFund_Trigger on Campaign_Fund__c (before insert, before update, before delete, after insert, after update, after delete) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final String FEATURE_ALL = 'CampaignFund.Trigger';
    private static final String FEATURE_SCHEDULING = 'CampaignFund.Scheduling';
    private static final String FEATURE_UPDATE_CAMPAIGN_GENERATE_CONTACT_STATUS = 'CampaignFund.UpdateCampGenConStatus';
    private static final String FEATURE_ROLLUP_RULE = 'CampaignFund.Trigger.RollupRule';
    private static final String FEATURE_ROLLUP_RULE_PARENT = 'CampaignFund.Trigger.RollupRuleParent';
    private static final String FEATURE_SHADOW_RULE = 'CampaignFund.Trigger.ShadowRule';
    private static final String FEATURE_SHADOW_OBJECT_RULE = 'CampaignFund.Trigger.ShadowObjectRule';
    private static final String FEATURE_LIMIT_ROLLUP_REPROCESSING = 'CampaignFund.Trigger.AdvRollup';

    private static final String FEATURE_TRIGGER_BI = 'CampaignFund.Trigger.BI';
    private static final String FEATURE_TRIGGER_AI = 'CampaignFund.Trigger.AI';
    private static final String FEATURE_TRIGGER_BU = 'CampaignFund.Trigger.BU';
    private static final String FEATURE_TRIGGER_AU = 'CampaignFund.Trigger.AU';
    private static final String FEATURE_TRIGGER_BD = 'CampaignFund.Trigger.BD';
    private static final String FEATURE_TRIGGER_AD = 'CampaignFund.Trigger.AD';

    private static final String FEATURE_TRIGGER_BU_RECURSE = 'CampaignFund.Trigger.BU.BR';
    private static final String FEATURE_TRIGGER_AU_RECURSE = 'CampaignFund.Trigger.AU.BR';

    private String sObjName;
    if (Trigger.new != null)
        sObjName = CT_UI.Common_Schema.getObjectNameFromSObject(Trigger.new.get(0));
    else
        sObjName = CT_UI.Common_Schema.getObjectNameFromSObject(Trigger.old.get(0));

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    CT_PE.Trigger_Rollup_Handler rollupHandler = new CT_PE.Trigger_Rollup_Handler();
    CT_PE.Trigger_Shadow_Handler shadowHandler = new CT_PE.Trigger_Shadow_Handler();
    CT_PE.Trigger_Shadow_Object_Handler shadowObjHandler = new CT_PE.Trigger_Shadow_Object_Handler();
    CampaignFundHandler objHandler = new CampaignFundHandler();

    //=========================================================================
    // INSERT
    //=========================================================================
    if (Trigger.isInsert) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                shadowHandler.createShadow(Trigger.new);
            }
        } else if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)) {
                rollupHandler.forceParentRollup(Trigger.newMap, sObjName);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_OBJECT_RULE)) {
                shadowObjHandler.processShadowObjectRule(Trigger.old, Trigger.new);
            }
            if(CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_CAMPAIGN_GENERATE_CONTACT_STATUS)) {
                objHandler.updateCampaignGenerateContactStatus(Trigger.new);
            }
        }
    }

    //=========================================================================
    // UPDATE
    //=========================================================================
    if (Trigger.isUpdate) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_BU_RECURSE)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                shadowHandler.createShadow(Trigger.new);
            }
            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_BU_RECURSE);
        } else if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_AU_RECURSE)) {
            if(CT_UI.Common_Feature.isEnabled(FEATURE_LIMIT_ROLLUP_REPROCESSING, false)) {
                rollupHandler.checkParentRollup(Trigger.newMap, Trigger.oldMap, sObjName);
            } else {
                rollupHandler.forceParentRollup(Trigger.newMap, sObjName);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_OBJECT_RULE)) {
                shadowObjHandler.processShadowObjectRule(Trigger.old, Trigger.new);
            }
            if(CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_CAMPAIGN_GENERATE_CONTACT_STATUS)) {
                objHandler.updateCampaignGenerateContactStatus(Trigger.new);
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
                rollupHandler.forceParentRollup(Trigger.oldMap, sObjName);
            }
            if(CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_CAMPAIGN_GENERATE_CONTACT_STATUS)) {
                objHandler.updateCampaignGenerateContactStatus(Trigger.old);
            }
        }
    }
}