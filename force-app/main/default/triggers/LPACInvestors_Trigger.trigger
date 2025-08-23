trigger LPACInvestors_Trigger on LPAC_Investors__c (before insert, before update) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'LPACInvestors.Trigger';
    private static final string FEATURE_SHADOW_RULE = 'LPACInvestors.Trigger.ShadowRule';

    private static final string FEATURE_TRIGGER_BI = 'LPACInvestors.Trigger.BI';
    private static final string FEATURE_TRIGGER_BU = 'LPACInvestors.Trigger.BU';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'LPACInvestors.Trigger.BU.BR';

    private static Set<String> recursionCheck = new Set<String>();

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    CT_PE.Trigger_Shadow_Handler shadowHandler = new CT_PE.Trigger_Shadow_Handler();

    if (Trigger.isInsert) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                shadowHandler.createShadow(trigger.new);
            }
        }
    } else if (Trigger.isUpdate) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BU)
                && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_BU_RECURSE)) {
            // Additional recursion check was added for test class issue
            if (EntitlementMapping_Helper.triggerHasNotRun(FEATURE_TRIGGER_BU_RECURSE)) {
                if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                    shadowHandler.createShadow(trigger.new);
                }
            }
            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_BU_RECURSE);
        }
    }
}