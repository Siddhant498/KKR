trigger FundsImpacted_Trigger on Funds_Impacted__c (after insert, before update, after update, after delete) {
//=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'FundsImpacted.Trigger';
    private static final string FEATURE_ROLLUP_RULE = 'FundsImpacted.Trigger.RollupRule';
    private static final string FEATURE_ROLLUP_RULE_PARENT = 'FundsImpacted.Trigger.RollupRuleParent';

    private static final string FEATURE_TRIGGER_BI = 'FundsImpacted.Trigger.BI';
    private static final string FEATURE_TRIGGER_AI = 'FundsImpacted.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'FundsImpacted.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'FundsImpacted.Trigger.AU';
    private static final string FEATURE_TRIGGER_BD = 'FundsImpacted.Trigger.BD';
    private static final string FEATURE_TRIGGER_AD = 'FundsImpacted.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'FundsImpacted.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'FundsImpacted.Trigger.AU.BR';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    CT_PE.Trigger_Rollup_Handler rollupHandler = new CT_PE.Trigger_Rollup_Handler();
    private String sObjectName = 'Funds_Impacted__c';

    if (Trigger.isInsert) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)){
                rollupHandler.forceParentRollup(trigger.newMap, sObjectName);
            }
        }
    } else if (Trigger.isUpdate) {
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