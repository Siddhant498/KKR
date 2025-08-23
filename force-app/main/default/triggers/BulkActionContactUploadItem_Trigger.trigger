trigger BulkActionContactUploadItem_Trigger on Bulk_Action_Contact_Upload_Item__c (before insert, after insert, before update, after update) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'BACUI.Trigger';
    private static final string FEATURE_MERGE_CONTACTS = 'BACUI.Trigger.MergeContacts';
    private static final string FEATURE_FINAL_FIELDS = 'BACUI.Trigger.FinalFields';
    private static final string FEATURE_BULK_ACTION_READY = 'BACUI.Trigger.BulkActionReady';
    private static final string FEATURE_CHANGED_CLIENT = 'BACUI.Trigger.ChangedClient';
    private static final string FEATURE_CHANGED_ISSUES = 'BACUI.Trigger.ChangedIssues';
    private static final string FEATURE_CHANGED_CONTACT_TYPE = 'BACUI.Trigger.ChangedContactType';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    BulkActionContactUploadItem_Handler objHandler = new BulkActionContactUploadItem_Handler();

    if (Trigger.isInsert) {
        if (Trigger.isBefore) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_MERGE_CONTACTS)) {
                objHandler.mergeExistingContactsAndSetFinalFields(Trigger.new);
            }
        }
        if (Trigger.isAfter) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_BULK_ACTION_READY)) {
                objHandler.setBulkActionReady(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CHANGED_ISSUES)) {
                objHandler.updateParentIssues(null, Trigger.new);
            }
        }
    }

    system.debug('trigger.new: ' + trigger.new);
    if (Trigger.isUpdate) {
        if (Trigger.isBefore) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_MERGE_CONTACTS)) {
                objHandler.mergeExistingContactsAndSetFinalFields(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CHANGED_CLIENT)) {
                objHandler.bacuiFieldChanges(Trigger.oldMap, Trigger.new);
            }
        }
        if (Trigger.isAfter) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CHANGED_ISSUES)) {
                objHandler.updateParentIssues(Trigger.oldMap, Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CHANGED_CONTACT_TYPE)) {
                objHandler.updateBAPUIFinalContactType(Trigger.oldMap, Trigger.new);
            }
        }
    }
}