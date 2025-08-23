trigger LPACInvestment_Trigger on LPAC_Investment__c (before insert, before update, before delete, after insert, after update, after delete) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final String FEATURE_ALL = 'LPACInvestment.Trigger';

    private static final String FEATURE_SYNC_PERMISSION = 'LPACInvestment.Trigger.SyncPermission';

    private static final string FEATURE_TRIGGER_BI = 'LPACInvestment.Trigger.BI';
    private static final string FEATURE_TRIGGER_AI = 'LPACInvestment.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'LPACInvestment.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'LPACInvestment.Trigger.AU';
    private static final string FEATURE_TRIGGER_BD = 'LPACInvestment.Trigger.BD';
    private static final string FEATURE_TRIGGER_AD = 'LPACInvestment.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'LPACInvestment.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'LPACInvestment.Trigger.AU.BR';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    LPACHandler handler = new LPACHandler();

    if (Trigger.isInsert) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SYNC_PERMISSION)) {
                handler.syncPermission(Trigger.new, null);
            }
        }
    }
    if (Trigger.isUpdate) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_AU_RECURSE)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SYNC_PERMISSION)) {
                handler.syncPermission(Trigger.new, Trigger.oldMap);
            }
        }
    }
    if (Trigger.isDelete) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AD)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SYNC_PERMISSION)) {
                handler.syncPermission(null, Trigger.oldMap);
            }
        }
    }
}