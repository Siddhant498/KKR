trigger MailingRecipient_Trigger on Mailing_Recipient__c (before insert, before update) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'MailingRecipient.Trigger';
    private static final string FEATURE_UPDATE_CAMPAIGN_COUNTS = 'MailingRecipient.Trigger.Counts';
    private static final string FEATURE_SHADOW_RULE = 'MailingRecipient.Trigger.ShadowRule';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    CT_PE.Trigger_Shadow_Handler shadowHandler = new CT_PE.Trigger_Shadow_Handler();

    if (Trigger.isInsert) {
        if (Trigger.isBefore) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                shadowHandler.createShadow(trigger.new);
            }
        }
    } else if (Trigger.isUpdate) {
        if (Trigger.isBefore) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                shadowHandler.createShadow(trigger.new);
            }
        }
    }
}