trigger BulkActionPermissionUploadItem_Trigger  on Bulk_Action_Permission_Upload_Item__c (before insert, before update, after insert, after update) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'BAPUI.Trigger';
    private static final string FEATURE_SET_ISSUES = 'BAPUI.Trigger.SetIssues';
    private static final string FEATURE_SYNC_CONTACT_UPDATE = 'BAPUI.Trigger.SyncContactUpdate';
    private static final string FEATURE_CHECK_PERMISSIONS = 'BAPUI.Trigger.CheckPerms';
    private static final string FEATURE_BULK_ACTION_READY = 'BAPUI.Trigger.BulkActionReady';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'BAPUI.Trigger.AU.BR';
    private static final string FEATURE_CHANGED_ISSUES = 'BAPUI.Trigger.ChangedIssues';
    private static final string FEATURE_UPDATE_PWP = 'BAPUI.Trigger.UpdatePWP';
    private static final string FEATURE_UPDATE_BACUI = 'BAPUI.Trigger.UpdateBACUI';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    BulkActionPermissionUploadItem_Handler objHandler = new BulkActionPermissionUploadItem_Handler();

    if (Trigger.isInsert) {
        if (Trigger.isBefore) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SET_ISSUES)) {
                objHandler.populateFields(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_PWP)) {
                objHandler.updateFinalContactType(Trigger.new);
            }
        }
        if (Trigger.isAfter) {
            if(CT_UI.Common_Feature.isEnabled(FEATURE_CHECK_PERMISSIONS)) {
                objHandler.checkPermissions(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_BULK_ACTION_READY)) {
                objHandler.setBulkActionReady(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CHANGED_ISSUES)) {
                objHandler.updateParentIssues(null, Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_BACUI)) {
                objHandler.afterUpdate(Trigger.new, Trigger.oldMap);
            }
        }
    }

    if (Trigger.isUpdate) {
        if (Trigger.isBefore) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SET_ISSUES)) {
                objHandler.populateFields(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_PWP)) {
                objHandler.updateFinalContactType(Trigger.new);
            }
        }
        if (Trigger.isAfter) {
            if(CT_UI.Common_Feature.isEnabled(FEATURE_SYNC_CONTACT_UPDATE) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_AU_RECURSE)) {
                objHandler.syncContactUpdate(Trigger.new, Trigger.oldMap);
            }
            if(CT_UI.Common_Feature.isEnabled(FEATURE_CHECK_PERMISSIONS)) {
                objHandler.checkPermissions(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_BULK_ACTION_READY)) {
                objHandler.setBulkActionReady(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CHANGED_ISSUES)) {
                objHandler.updateParentIssues(Trigger.oldMap, Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_BACUI)) {
                objHandler.afterUpdate(Trigger.new, Trigger.oldMap);
            }
        }
    }
}