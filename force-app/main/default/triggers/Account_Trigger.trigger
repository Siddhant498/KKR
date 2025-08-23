trigger Account_Trigger on Account (after update) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final String FEATURE_ALL = 'Account.Trigger';
    private static final String FEATURE_UPDATE_DEAL_CURATED_STATUS = 'Account.UpdateDealCuratedStatus';

    private static final String FEATURE_TRIGGER_AU = 'CampaignFund.Trigger.AU';

    private static final String FEATURE_TRIGGER_AU_RECURSE = 'CampaignFund.Trigger.AU.BR';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    AccountHandler objHandler = new AccountHandler();

    //=========================================================================
    // UPDATE
    //=========================================================================
    if (Trigger.isUpdate) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_AU_RECURSE)) {
            if(CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_DEAL_CURATED_STATUS)) {
                objHandler.handleUpdateDealCuratedStatus(Trigger.new, Trigger.oldMap);
            }
            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_AU_RECURSE);
        }
        
        //UserStory   PLUS-4300
        // Enqueue the Queueable job for processing audit records
        if (Trigger.isAfter){
            if(Limits.getQueueableJobs() < Limits.getLimitQueueableJobs()) {
                System.enqueueJob(new GWS_Field_Audit_Queueable('Account', Trigger.oldMap, Trigger.newMap));
            }
        }
        
    }

}