trigger Permission_Trigger on CT_PE__Permission__c (before insert, before update, after insert, after update, after delete) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'Permission.Trigger';
    private static final string FEATURE_CREATE_PLATFORM_EVENTS = 'Permission.Trigger.Platform';
    private static final string FEATURE_PREVENT_DUPE_WIRE = 'Permission.Trigger.PreventWire';
    private static final string FEATURE_UPDATE_INVESTMENT = 'Permission.Trigger.Investment';
    private static final String FEATURE_FORCE_COMP_CALC = 'Permission.Trigger.ForceCompUpdate';
    private static final string FEATURE_UPDATE_CAPITAL_CALL_INVESTMENT = 'Permission.Trigger.CCInvestment';
    private static final string FEATURE_CLONE_GROUP_CONTACT = 'Permission.Trigger.CloneGC';
    private static final string FEATURE_SYNC_INVESTOR_ACCOUNT = 'Permission.Trigger.SyncInvestor';
    private static final string FEATURE_FIELD_UPDATES = 'Permission.Trigger.FieldUpdates';
    
    //This logic is here specifically, as it should never be able to be disabled.
    if((Trigger.isInsert || Trigger.isUpdate) && Trigger.isBefore){
        Permission_Handler.buildCompositeIds(Trigger.new, Trigger.oldMap, CT_UI.Common_Feature.isEnabled(FEATURE_CREATE_PLATFORM_EVENTS));
    }
    
    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL))
        return;
    
    Permission_Handler permissionHandler = new Permission_Handler();
    
    //=========================================================================
    // INSERT
    //=========================================================================
    if (Trigger.isInsert) {
        if (Trigger.isBefore) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_INVESTMENT)) {
                permissionHandler.updatePermissionInvestment(trigger.new);
                permissionHandler.preventDuplicateSetPermissionCreation(trigger.new); //RIO - FECS-9108
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_FIELD_UPDATES)) {
                permissionHandler.permissionFieldUpdates(trigger.new, null);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_PREVENT_DUPE_WIRE)) {
                permissionHandler.preventWireCallbackType(trigger.new, null);
            }
           permissionHandler.updatealerttrue(null,trigger.new);
        }
        if (Trigger.isAfter) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CREATE_PLATFORM_EVENTS)) {
               permissionHandler.createPlatformEvents(trigger.oldMap, Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_CAPITAL_CALL_INVESTMENT)) {
                permissionHandler.updateRelatedInvestments(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CLONE_GROUP_CONTACT)) {
                permissionHandler.cloneGroupContactPermissions(trigger.oldMap, trigger.new);
            }
            //permissionHandler.cloneContactPermissions(trigger.new);
            //permissionHandler.createRecordsOnApprovalObj(null, trigger.new);
        }
    }
    
    //=========================================================================
    // UPDATE
    //=========================================================================
    if (Trigger.isUpdate) {
        if (Trigger.isBefore) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SYNC_INVESTOR_ACCOUNT)) {
                permissionHandler.updatePermissionInvestment(trigger.new);
                permissionHandler.preventDuplicateSetPermissionCreation(trigger.new); //RIO - FECS-9108
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_INVESTMENT)) {
                permissionHandler.updateCompanyOnInvestorCompanyChange(trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_FIELD_UPDATES)) {
                permissionHandler.permissionFieldUpdates(trigger.new, trigger.oldMap);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_PREVENT_DUPE_WIRE)) {
                permissionHandler.preventWireCallbackType(trigger.new, trigger.oldMap);
            }
            permissionHandler.updatealerttrue(trigger.oldMap,trigger.new );
        }
        if (Trigger.isAfter) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CREATE_PLATFORM_EVENTS)) {
               permissionHandler.createPlatformEvents(trigger.oldMap, Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_CAPITAL_CALL_INVESTMENT)) {
                permissionHandler.updateRelatedInvestments(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CLONE_GROUP_CONTACT)) {
                permissionHandler.cloneGroupContactPermissions(trigger.oldMap, trigger.new);
            }
          // permissionHandler.updatealerttrue(trigger.oldMap, trigger.new);
        }
    }
    
    //=========================================================================
    // DELETE
    //=========================================================================
    if (Trigger.isDelete) {
        if (Trigger.isAfter) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_CAPITAL_CALL_INVESTMENT)) {
               permissionHandler.updateRelatedInvestments(Trigger.old);
               permissionHandler.archivePermissionstodeletedObject(Trigger.old);
            }
           // permissionHandler.updatePermAppRecords(Trigger.oldMap);
        }
    }
}