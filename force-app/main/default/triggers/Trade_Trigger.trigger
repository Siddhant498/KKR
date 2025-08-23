/**
 * @description       : Trigger on Trade__c  object
 * @author            : Kyle Graham (InvestorFlow)
 * @test class        : TEST_Triggers
 * @last modified on  : 04/04/2025
 * @last modified by  : Kyle Graham (InvestorFlow)
**/ 
trigger Trade_Trigger on Trade__c (before insert, after insert, before update, after update, after delete) { 

 //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final String FEATURE_ALL = 'Trade.Trigger';
    private static final String FEATURE_ROLLUP_RULE = 'Trade.Trigger.RollupRule';
    private static final String FEATURE_ROLLUP_RULE_PARENT = 'Trade.Trigger.RollupParent';
    private static final string FEATURE_SHADOW_RULE = 'Trade.Trigger.ShadowRule';

    private static final String FEATURE_TRIGGER_BI = 'Trade.Trigger.BI';
    private static final String FEATURE_TRIGGER_AI = 'Trade.Trigger.AI';
    private static final String FEATURE_TRIGGER_BU = 'Trade.Trigger.BU';
    private static final String FEATURE_TRIGGER_AU = 'Trade.Trigger.AU';
    private static final String FEATURE_TRIGGER_AD = 'Trade.Trigger.AD';

    if(!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    CT_PE.Trigger_Rollup_Handler rollupHandler = new CT_PE.Trigger_Rollup_Handler();
    CT_PE.Trigger_Shadow_Handler shadowHandler = new CT_PE.Trigger_Shadow_Handler();

    private String sObjectName;
    if(Trigger.new != null) {
        sObjectName = CT_UI.Common_Schema.getObjectNameFromSObject(Trigger.new.get(0));
    } else {
        sObjectName = CT_UI.Common_Schema.getObjectNameFromSObject(Trigger.old.get(0));
    }

    //=========================================================================
    // INSERT
    //=========================================================================
    if(Trigger.isInsert) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                shadowHandler.createShadow(trigger.new);
            }
        }
        if(Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            if(CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)) {
                rollupHandler.forceParentRollup(Trigger.newMap, sObjectName);
            }
        }
    }

    //=========================================================================
    // UPDATE
    //=========================================================================
    if(Trigger.isUpdate) {
        if(Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BU)){
            if(CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE)){
                rollupHandler.rollup(Trigger.newMap, sObjectName);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                shadowHandler.createShadow(trigger.new);
            }
        }

        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU)){
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)){
                rollupHandler.forceParentRollup(Trigger.newMap, sObjectName);
            }
        }
    }

    //=========================================================================
    // DELETE
    //=========================================================================
    if(Trigger.isDelete){
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AD)){
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)) {
                rollupHandler.forceParentRollup(Trigger.oldMap, sObjectName);
            }
        }
    }
}