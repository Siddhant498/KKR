trigger BulkAction_Trigger on Bulk_Action__c (before insert, before update, after update) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'BulkAction.Trigger';
    private static final string FEATURE_GENERATE_PERMISSIONS = 'BulkAction.Trigger.CreatePerm';
    private static final string FEATURE_POPULATE_HOLDING = 'BulkAction.Trigger.PopHolding';
    private static final string FEATURE_MISSING_PERMISSIONS = 'BulkAction.Trigger.MissPerm';
    private static final string FEATURE_ISSUES = 'BulkAction.Trigger.Issues';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    BulkAction_Handler objHandler = new BulkAction_Handler();

    if (Trigger.isInsert) {
        if (Trigger.isBefore) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_POPULATE_HOLDING)) {
                objHandler.populateRelatedHoldingFields(null, Trigger.new);
            }
        }
    }
    if (Trigger.isUpdate) {
        if (Trigger.isBefore) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_POPULATE_HOLDING)) {
                objHandler.populateRelatedHoldingFields(Trigger.oldMap, Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ISSUES)) {
                objHandler.populateIssues(Trigger.new);
            }
        }
        if (Trigger.isAfter) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_MISSING_PERMISSIONS)) {
                objHandler.syncPermissionIssues(Trigger.oldMap, Trigger.new);
            }
        }
    }
}