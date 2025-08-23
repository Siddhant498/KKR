trigger CampaignInvestor_Trigger on Campaign_Investor__c (before insert, before update, before delete, after insert, after update, after delete) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final String FEATURE_ALL = 'CampaignInvestor.Trigger';
    private static final String FEATURE_SCHEDULING = 'CampaignInvestor.Scheduling';
    private static final String FEATURE_UPDATE_CAMPAIGN_GENERATE_CONTACT_STATUS = 'CampaignInvestor.GenConStatus';
    private static final String FEATURE_ROLLUP_RULE = 'CampaignInvestor.Trigger.RollupRule';
    private static final String FEATURE_ROLLUP_RULE_PARENT = 'CampaignInvestor.Trigger.RollupRuleParent';
    private static final String FEATURE_SHADOW_RULE = 'CampaignInvestor.Trigger.ShadowRule';
    private static final String FEATURE_SHADOW_OBJECT_RULE = 'CampaignInvestor.Trigger.ShadowObjectRule';
    private static final String FEATURE_LIMIT_ROLLUP_REPROCESSING = 'CampaignInvestor.Trigger.AdvRollup';

    private static final String FEATURE_TRIGGER_BI = 'CampaignInvestor.Trigger.BI';
    private static final String FEATURE_TRIGGER_AI = 'CampaignInvestor.Trigger.AI';
    private static final String FEATURE_TRIGGER_BU = 'CampaignInvestor.Trigger.BU';
    private static final String FEATURE_TRIGGER_AU = 'CampaignInvestor.Trigger.AU';
    private static final String FEATURE_TRIGGER_BD = 'CampaignInvestor.Trigger.BD';
    private static final String FEATURE_TRIGGER_AD = 'CampaignInvestor.Trigger.AD';

    private static final String FEATURE_TRIGGER_BU_RECURSE = 'CampaignInvestor.Trigger.BU.BR';
    private static final String FEATURE_TRIGGER_AU_RECURSE = 'CampaignInvestor.Trigger.AU.BR';

    private String sObjName;
    if (Trigger.new != null)
        sObjName = CT_UI.Common_Schema.getObjectNameFromSObject(Trigger.new.get(0));
    else
        sObjName = CT_UI.Common_Schema.getObjectNameFromSObject(Trigger.old.get(0));

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    CT_PE.Trigger_Rollup_Handler rollupHandler = new CT_PE.Trigger_Rollup_Handler();
    CT_PE.Trigger_Shadow_Handler shadowHandler = new CT_PE.Trigger_Shadow_Handler();
    CT_PE.Trigger_Shadow_Object_Handler shadowObjHandler = new CT_PE.Trigger_Shadow_Object_Handler();
    CampaignInvestorHandler objHandler = new CampaignInvestorHandler();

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