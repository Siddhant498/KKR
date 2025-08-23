trigger User_Trigger on User (before update, after update) {
	//========================================================================= 
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'User.Trigger';
    private static final string FEATURE_ENTITLEMENT_MAPPING = 'User.Trigger.Entitlement.Mapping';
    private static final string FEATURE_USERHISTORY_AUDIT = 'User.Trigger.HistoryAudit';

    private static final string FEATURE_TRIGGER_BI = 'User.Trigger.BI';
    private static final string FEATURE_TRIGGER_AI = 'User.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'User.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'User.Trigger.AU';
    private static final string FEATURE_TRIGGER_BD = 'User.Trigger.BD';
    private static final string FEATURE_TRIGGER_AD = 'User.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'User.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'User.Trigger.AU.BR';
    
    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;
    
    User_Trigger_Handler utHandler = new User_Trigger_Handler();
    Trigger_History_Handler triggerHistoryHandler = new Trigger_History_Handler();
    
    if (Trigger.isUpdate) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_BU_RECURSE)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ENTITLEMENT_MAPPING)) {
                utHandler.updateUserGroupMembers(Trigger.new);
            }

            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_BU_RECURSE);
        } else if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_USERHISTORY_AUDIT)) {
                triggerHistoryHandler.createHistoryRecords(trigger.oldMap, trigger.new);
            }
        }
    }
}