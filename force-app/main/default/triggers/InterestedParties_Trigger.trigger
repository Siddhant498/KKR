trigger InterestedParties_Trigger on Interested_Parties__c (before insert, after insert, before update, after update, before delete, after delete) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final String FEATURE_ALL = 'InterestedParties.Trigger';

    private static final String FEATURE_SYNC_PERMISSION = 'InterestedParties.Trigger.SyncPermission';

    private static final string FEATURE_TRIGGER_BI = 'InterestedParties.Trigger.BI';
    private static final string FEATURE_TRIGGER_AI = 'InterestedParties.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'InterestedParties.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'InterestedParties.Trigger.AU';
    private static final string FEATURE_TRIGGER_BD = 'InterestedParties.Trigger.BD';
    private static final string FEATURE_TRIGGER_AD = 'InterestedParties.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'InterestedParties.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'InterestedParties.Trigger.AU.BR';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    LPACHandler handler = new LPACHandler();

    if (Trigger.isInsert) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SYNC_PERMISSION)) {
                handler.syncPermission(Trigger.new, null);
                handler.populateInterestedPartyOnContact(Trigger.new, null);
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
                handler.populateInterestedPartyOnContact(null, Trigger.Old);
            }
        }
    }
}