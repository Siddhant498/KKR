trigger IndividualEmailResult_Trigger on et4ae5__IndividualEmailResult__c (before insert, before update, after insert, after update) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'EmailResult.Trigger';
    private static final string FEATURE_STATUS_AUTOMATION = 'EmailResult.Trigger.PopCampaignId';
    private static final string FEATURE_CONTACT_AUTOMATION = 'EmailResult.Trigger.PopContactId';
    private static final string FEATURE_POPULATE_PARENT_CAMPAIGN = 'EmailResult.Trigger.PopUltCampaign';
    private static final string FEATURE_TRIGGER_AI = 'EmailResult.Trigger.AI';
    private static final string FEATURE_SHADOW_RULE = 'EmailResult.Trigger.ShadowRule';
    private static final string FEATURE_SHADOW_OBJECT_RULE = 'EmailResult.Trigger.ShadowObjectRule';
    private static final string FEATURE_LEAD_CONVERT = 'EmailResult.Trigger.LeadConvert';
    CT_PE.Trigger_Shadow_Handler shadowHandler = new CT_PE.Trigger_Shadow_Handler();
    CT_PE.Trigger_Shadow_Object_Handler shadowObjHandler = new CT_PE.Trigger_Shadow_Object_Handler();

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    IndividualEmailResult_Trigger_Handler objHandler = new IndividualEmailResult_Trigger_Handler();
    if (Trigger.isInsert) {
        if (Trigger.isBefore) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)) {
                shadowHandler.createShadow(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_STATUS_AUTOMATION)) {
                objHandler.populateCampaignId(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_STATUS_AUTOMATION)) {
                objHandler.populateContactId(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_POPULATE_PARENT_CAMPAIGN)) {
                objHandler.populateUltimateCampaignId(Trigger.new);
            }
        }
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)){
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_OBJECT_RULE)) {
                shadowObjHandler.processShadowObjectRule(Trigger.old, Trigger.new);
            }
            if(CT_UI.Common_Feature.isEnabled(FEATURE_LEAD_CONVERT)) {
                objHandler.handleLeadConvert(Trigger.new);
            }
        }
    } else if (Trigger.isUpdate) {
        if (Trigger.isBefore) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_STATUS_AUTOMATION)) {
                objHandler.populateCampaignId(Trigger.new);
               	objHandler.updateContactBounceOnIER(Trigger.new,Trigger.oldMap); //RIO
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_POPULATE_PARENT_CAMPAIGN)) {
                objHandler.populateUltimateCampaignId(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)) {
                shadowHandler.createShadow(trigger.new);
            }
        }
    }
}