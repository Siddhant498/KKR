/**
 * Created by duytran on 10/1/18.
 */

trigger UserGrouping_Trigger on User_Grouping__c (after insert, after update, after delete) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'UserGrouping.Trigger';
    private static final string FEATURE_ENTITLEMENT_MAPPING = 'UserGrouping.Trigger.Entitlement.Mapping';
    private static final string FEATURE_USERHISTORY_AUDIT = 'UserGrouping.Trigger.HistoryAudit';

    private static final string FEATURE_TRIGGER_BI = 'UserGrouping.Trigger.BI';
    private static final string FEATURE_TRIGGER_AI = 'UserGrouping.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'UserGrouping.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'UserGrouping.Trigger.AU';
    private static final string FEATURE_TRIGGER_BD = 'UserGrouping.Trigger.BD';
    private static final string FEATURE_TRIGGER_AD = 'UserGrouping.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'UserGrouping.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'UserGrouping.Trigger.AU.BR';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    UserGrouping_Trigger_Handler ugtHandler = new UserGrouping_Trigger_Handler();
    Trigger_History_Handler triggerHistoryHandler = new Trigger_History_Handler();

    if (Trigger.isInsert) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ENTITLEMENT_MAPPING)) {
                ugtHandler.processUserGroupings(null, Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_USERHISTORY_AUDIT)) {
                triggerHistoryHandler.createHistoryRecords(trigger.oldMap, trigger.new);
            }
        }
    } else if (Trigger.isUpdate) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ENTITLEMENT_MAPPING) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_AU_RECURSE)) {
                ugtHandler.processUserGroupings(Trigger.old, Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_USERHISTORY_AUDIT)) {
                triggerHistoryHandler.createHistoryRecords(trigger.oldMap, trigger.new);
            }
        }

        CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_AU_RECURSE);
    } else if (Trigger.isDelete) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AD)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ENTITLEMENT_MAPPING)) {
                ugtHandler.processUserGroupings(Trigger.old, null);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_USERHISTORY_AUDIT)) {
                triggerHistoryHandler.createHistoryRecords(trigger.oldMap, trigger.new, true);
            }
        }
    }
}