trigger DealTeamMember_Trigger on CT_PE__Project_Team_Member__c (after insert, after update, after delete) {

    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'DealTM.Trigger';
    private static final string FEATURE_CREATE_SHARING = 'DealTM.Trigger.CreateSharing';
    private static final string FEATURE_UPDATE_DEAL = 'DealTM.Trigger.UpdateDeal';

    private static final string FEATURE_TRIGGER_AI = 'DealTM.Trigger.AI';
    private static final string FEATURE_TRIGGER_AD = 'DealTM.Trigger.AD';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    DealTeamMember_Trigger_Handler dtmHandler = new DealTeamMember_Trigger_Handler();

    if (Trigger.isInsert) {
        if (Trigger.isAfter) {
            dtmHandler.generateDealSharingRule(trigger.new);

            if (CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_DEAL)) {
                dtmHandler.updateRelatedDealForTriggerRollup(Trigger.new);
            }
        }
    } else if (Trigger.isUpdate) {
        if (Trigger.isAfter) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_DEAL)) {
                dtmHandler.updateRelatedDealForTriggerRollup(Trigger.new);
            }
        }
    } else if (Trigger.isDelete) {
        if (Trigger.isAfter) {
            dtmHandler.deleteDealSharingRule(trigger.old);

            if (CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_DEAL)) {
                dtmHandler.updateRelatedDealForTriggerRollup(Trigger.old);
            }
        }
    }
}