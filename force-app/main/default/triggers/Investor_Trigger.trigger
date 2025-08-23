trigger Investor_Trigger on CT_PE__Account_Vehicle__c (before insert,before update,after update) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'Investor.Trigger';
    private static final string FEATURE_ON_CHANGE_COMPANY = 'Investor.Trigger.CompanyChange';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    Investor_Handler objHandler = new Investor_Handler();
    if (Trigger.isInsert) {
        if (Trigger.isBefore) {
            objHandler.populateSpecialHandlingInvestorModifiedBy(NULL, Trigger.new);
        }
        
    }

    if (Trigger.isUpdate) {
        if (Trigger.isBefore) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ON_CHANGE_COMPANY)) {
                objHandler.populateSpecialHandlingInvestorModifiedBy(Trigger.oldMap, Trigger.new);
            }
        }
        if (Trigger.isAfter) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ON_CHANGE_COMPANY)) {
                objHandler.onCompanyChange(Trigger.oldMap, Trigger.new);
            }
            objHandler.UpdateSpecialHandlingInvestor(Trigger.new,Trigger.oldMap);
        }
    }
}