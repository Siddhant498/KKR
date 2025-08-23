trigger Contact_Trigger on Contact (before insert, before update, after insert, after update) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'Contact.Trigger';
    private static final string FEATURE_CLEAR_CLONE_FIELDS = 'Contact.Trigger.CloneFields';
    private static final string FEATURE_DELETE_CPG_PERMISSIONS = 'Contact.Trigger.DelCPGPerm';
    private static final string FEATURE_CPG_UPDATES = 'Contact.Trigger.CGPUpdate';
    private static final string FEATURE_DEL_NON_RIO_PERM = 'Contact.Trigger.DelNonRIOPerm';
    private static final string FEATURE_FIELD_VALIDATION = 'Contact.Trigger.FieldVal';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    Contact_Handler objHandler = new Contact_Handler();

    if (Trigger.isInsert) {
        if (Trigger.isBefore) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CLEAR_CLONE_FIELDS)) {
                objHandler.clearFieldsOnClone(Trigger.new);
            }
            
            if (CT_UI.Common_Feature.isEnabled(FEATURE_FIELD_VALIDATION)) {
                objHandler.fieldEditabilityValidation(null, Trigger.new);
            }
        }
        if (Trigger.isAfter) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CPG_UPDATES)) {
                objHandler.cpgUpdates(null, Trigger.new);
            }
            objHandler.createEmploymentHistory(null, Trigger.new); //savon IF 4-8-25
        }
    }

    if (Trigger.isUpdate) {
        if (Trigger.isAfter) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_DELETE_CPG_PERMISSIONS)) {
                objHandler.deleteCPGContactPermissions(Trigger.oldMap, Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CPG_UPDATES)) {
                objHandler.cpgUpdates(Trigger.oldMap, Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_DEL_NON_RIO_PERM)) {
                objHandler.deletePermissionsOnRIOContactChange(Trigger.newMap);
            }
             objHandler.rioFalseContactcleanup(Trigger.oldMap, Trigger.new);
             objHandler.createEmploymentHistory(Trigger.oldMap, Trigger.new); //savon IF 4-8-25
             objHandler.updateTradeRecords(Trigger.oldMap, Trigger.new); //savon IF 4-8-25
             
        }
          if (Trigger.isBefore) {
             
             objHandler.disableWSNonRIO(Trigger.oldMap, Trigger.new);
            
            objHandler.updateInvalidEmailReviewOnContact(Trigger.new,Trigger.oldMap); //RIO -> FECS-11156
            
            if (CT_UI.Common_Feature.isEnabled(FEATURE_FIELD_VALIDATION)) {
                objHandler.fieldEditabilityValidation(Trigger.oldMap, Trigger.new);
            }
            objHandler.updateMainPointOfContact(Trigger.oldMap, Trigger.new); //savon IF 4-8-25
        }
    }
}