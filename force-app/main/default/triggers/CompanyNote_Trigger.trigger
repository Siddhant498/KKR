trigger CompanyNote_Trigger on Company_Note__c (before insert) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final String FEATURE_ALL = 'CompanyNote.Trigger';
    private static final String FEATURE_COMPANYNOTE_DEALTRANSFER = 'CompanyNote.Trigger.CompanyNoteDealTransfer';

    private static final String FEATURE_TRIGGER_BI = 'CompanyNote.Trigger.BI';

    private static final String FEATURE_TRIGGER_BI_RECURSE = 'CompanyNote.Trigger.BI.BR';

    if(!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    CompanyNote_Trigger_Handler handler = new CompanyNote_Trigger_Handler();

    if(Trigger.isInsert) {
        if(Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BI)) {
            if(CT_UI.Common_Feature.isEnabled(FEATURE_COMPANYNOTE_DEALTRANSFER)) {
                handler.sendNoteToDeal(Trigger.new);
            }
        }
    }
}