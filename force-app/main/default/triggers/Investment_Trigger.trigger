trigger Investment_Trigger on CT_PE__Finaccount__c (before insert, before update, after insert, after update) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'Investment.Trigger';
    private static final string FEATURE_ASSIGN_UNIQUE_ID = 'Investment.Trigger.UniqueId';
    private static final string FEATURE_FLAG_CAP_CALL_MAIL_PERMISSION = 'Investment.Trigger.FlagCCMP';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    Investment_Trigger_Handler objHandler = new Investment_Trigger_Handler();

    if (Trigger.isInsert) {
        if (Trigger.isBefore) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ASSIGN_UNIQUE_ID)) {
                objHandler.assignInvestmentUniqueId(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_FLAG_CAP_CALL_MAIL_PERMISSION)) {
                objHandler.flagInvestmentsWithoutPermissions(Trigger.new);
            }
        }
        if (Trigger.isAfter) {
            objHandler.clonePermForNewFunds(Trigger.newMap, null);
            objHandler.createInternalPermForNewFunds(Trigger.new); //RIO -> FECS-11353
        }
    }

    if (Trigger.isUpdate) {
        if (Trigger.isBefore) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ASSIGN_UNIQUE_ID)) {
                objHandler.assignInvestmentUniqueId(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_FLAG_CAP_CALL_MAIL_PERMISSION)) {
                objHandler.flagInvestmentsWithoutPermissions(Trigger.new);
            }
        }
        if (Trigger.isAfter) {
            objHandler.clonePermForNewFunds(Trigger.newMap, Trigger.oldMap);
            objHandler.createInvestmentInquiries(Trigger.new, Trigger.oldMap);
        }
    }
}