trigger SendJunction_Trigger on et4ae5__SendJunction__c (after insert) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'SendJunction.Trigger';
    private static final string FEATURE_CAMPAIGN_SENT = 'SendJunction.Trigger.CampaignSent';

    private static final string FEATURE_TRIGGER_AI = 'SendJunction.Trigger.AI';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    SendJunction_Handler objHandler = new SendJunction_Handler();
    if (Trigger.isInsert) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)){
            if(CT_UI.Common_Feature.isEnabled(FEATURE_CAMPAIGN_SENT)) {
                objHandler.updateCampaignSentOnInsert(Trigger.new);
            }
        }
    }
}