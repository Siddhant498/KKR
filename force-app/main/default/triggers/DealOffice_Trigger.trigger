trigger DealOffice_Trigger on Deal_Office__c (after insert, after update, after delete) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'DealOffice.Trigger';
    private static final string FEATURE_ENTITLEMENT_MAPPING = 'DealOffice.Trigger.Entitlement.Mapping';
    private static final string FEATURE_UPDATE_DEAL_COUNTRY = 'DealOffice.UpdateDealCountry';

    private static final string FEATURE_TRIGGER_BI = 'DealOffice.Trigger.BI';
    private static final string FEATURE_TRIGGER_AI = 'DealOffice.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'DealOffice.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'DealOffice.Trigger.AU';
    private static final string FEATURE_TRIGGER_BD = 'DealOffice.Trigger.BD';
    private static final string FEATURE_TRIGGER_AD = 'DealOffice.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'DealOffice.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'DealOffice.Trigger.AU.BR';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    DealOffice_Trigger_Handler dotHandler = new DealOffice_Trigger_Handler();

    if (Trigger.isInsert) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ENTITLEMENT_MAPPING)) {
                dotHandler.reprocessDealSharingRules(Trigger.new);
            }
            if(CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_DEAL_COUNTRY)) {
                dotHandler.updateDealCountry(Trigger.new, null);
            }
        }
    } else if (Trigger.isUpdate) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_AU_RECURSE)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ENTITLEMENT_MAPPING)) {
                dotHandler.reprocessDealSharingRules(Trigger.old, Trigger.new);
            }
            if(CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_DEAL_COUNTRY)) {
                dotHandler.updateDealCountry(Trigger.new, Trigger.oldMap);
            }
            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_AU_RECURSE);
        }
    } else if (Trigger.isDelete) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AD)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ENTITLEMENT_MAPPING)) {
                dotHandler.reprocessDealSharingRules(Trigger.old);
            }
            if(CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_DEAL_COUNTRY)) {
                dotHandler.updateDealCountry(Trigger.old, null);
            }
        }
    }
}