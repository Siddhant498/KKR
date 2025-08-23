trigger Lead_Trigger on Lead (after insert, after update) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final String FEATURE_ALL = 'Lead.Trigger';
    private static final String FEATURE_LEAD_CONVERSION = 'Lead.Trigger.Lead_Convert';
    private static final String FEATURE_CONVERT_CONTACT_ATTRIBUTES = 'Lead.Trigger.Convert_ConAtt';

    private static final string FEATURE_TRIGGER_AI = 'Lead.Trigger.AI';
    private static final string FEATURE_TRIGGER_AU = 'Lead.Trigger.AU';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    Lead_Handler objHandler = new Lead_Handler();

    if(Trigger.isInsert) {
        if(Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            if(CT_UI.Common_Feature.isEnabled(FEATURE_LEAD_CONVERSION)) {
                objHandler.automaticLeadConversion(Trigger.new);
            }
        }
    }
    if (Trigger.isUpdate) {
        if(Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU)) {
            if(CT_UI.Common_Feature.isEnabled(FEATURE_CONVERT_CONTACT_ATTRIBUTES)) {
                objHandler.createContactAttributesAfterLeadConvert(Trigger.new);
            }
        }
    }
}