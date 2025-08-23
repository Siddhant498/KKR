trigger LPACMembership_Trigger on LPAC_Membership__c (before insert, after insert, before update, after update, before delete, after delete) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'LPACMem.Trigger';
    private static final string FEATURE_ROLLUP_RULE = 'LPACMem.Trigger.RollupRule';
    private static final string FEATURE_ROLLUP_RULE_PARENT = 'LPACMem.Trigger.RollupRuleParent';

    private static final string FEATURE_TRIGGER_BI = 'LPACMem.Trigger.BI';
    private static final string FEATURE_TRIGGER_AI = 'LPACMem.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'LPACMem.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'LPACMem.Trigger.AU';
    private static final string FEATURE_TRIGGER_BD = 'LPACMem.Trigger.BD';
    private static final string FEATURE_TRIGGER_AD = 'LPACMem.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'LPACMem.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'LPACMem.Trigger.AU.BR';

    private static final String FEATURE_POPULATE_NAME = 'LPACMem.Trigger.PopulateName';
    private static final String FEATURE_SYNC_PERMISSION = 'LPACMem.Trigger.SyncPermission';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    CT_PE.Trigger_Rollup_Handler rollupHandler = new CT_PE.Trigger_Rollup_Handler();
    private String sObjectName = 'LPAC_Membership__c';

    LPACHandler handler = new LPACHandler();

    if (Trigger.isInsert) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_POPULATE_NAME)) {
                handler.populateLPACMembershipName(Trigger.new);
            }
        }
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)) {
                rollupHandler.forceParentRollup(trigger.newMap, sObjectName);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SYNC_PERMISSION)) {
                handler.syncPermission(Trigger.new, null);
            }
        }
    } else if (Trigger.isUpdate) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_BU_RECURSE)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_POPULATE_NAME)) {
                handler.populateLPACMembershipName(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE)) {
                rollupHandler.rollup(trigger.newMap, sObjectName);
            }

            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_BU_RECURSE);
        } else if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_AU_RECURSE)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)) {
                rollupHandler.forceParentRollup(trigger.newMap, sObjectName);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SYNC_PERMISSION)) {
                handler.syncPermission(Trigger.new, Trigger.oldMap);
            }

            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_AU_RECURSE);
        }
    } else if (Trigger.isDelete) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BD)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SYNC_PERMISSION)) {
                handler.deletePermission(Trigger.oldMap.keySet());
            }
        }
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AD)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)) {
                rollupHandler.forceParentRollup(trigger.oldMap, sObjectName);
            }
        }
    }
}