/**
 * Created by duytran on 9/14/18.
 */

trigger UserPublicGroupException_Trigger on User_Public_Group_Exception__c (after insert, after update, after delete) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'UserPublicGroupException.Trigger';
    private static final string FEATURE_ENTITLEMENT_MAPPING = 'UserPublicGroupException.Trigger.EntitlementMapping';
    private static final string FEATURE_USERHISTORY_AUDIT = 'User.Trigger.HistoryAudit';

    private static final string FEATURE_TRIGGER_BI = 'UserPublicGroupException.Trigger.BI';
    private static final string FEATURE_TRIGGER_AI = 'UserPublicGroupException.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'UserPublicGroupException.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'UserPublicGroupException.Trigger.AU';
    private static final string FEATURE_TRIGGER_BD = 'UserPublicGroupException.Trigger.BD';
    private static final string FEATURE_TRIGGER_AD = 'UserPublicGroupException.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'UserPublicGroupException.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'UserPublicGroupException.Trigger.AU.BR';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    UserPublicGroupException_Trigger_Handler upgeHandler = new UserPublicGroupException_Trigger_Handler();
    Trigger_History_Handler triggerHistoryHandler = new Trigger_History_Handler();

    if (Trigger.isInsert) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ENTITLEMENT_MAPPING)) {
                upgeHandler.regenerateGroupMember(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_USERHISTORY_AUDIT)) {
                triggerHistoryHandler.createHistoryRecords(null, trigger.new);
            }
        }
    }

    if (Trigger.isUpdate) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_BU_RECURSE)) {
            if (!CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_BU_RECURSE)) {
                if (CT_UI.Common_Feature.isEnabled(FEATURE_ENTITLEMENT_MAPPING)) {
                    upgeHandler.regenerateGroupMember(Trigger.new);
                }

                CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_BU_RECURSE);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_USERHISTORY_AUDIT)) {
                triggerHistoryHandler.createHistoryRecords(trigger.oldMap, trigger.new);
            }
        }
    }

    if (Trigger.isDelete) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AD)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ENTITLEMENT_MAPPING)) {
                upgeHandler.regenerateGroupMember(Trigger.old);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_USERHISTORY_AUDIT)) {
                triggerHistoryHandler.createHistoryRecords(trigger.oldMap, trigger.new, true);
            }
        }
    }
}