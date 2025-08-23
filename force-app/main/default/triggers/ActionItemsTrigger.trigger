trigger ActionItemsTrigger on Action_Item__c (after insert,after update, after delete) {
    //========================================================================= 
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'ActionItem.Trigger';
    private static final string FEATURE_ROLLUP_RULE = 'ActionItem.Trigger.DealReport';

    private static final string FEATURE_TRIGGER_BI = 'ActionItem.Trigger.BI';
    private static final string FEATURE_TRIGGER_AI = 'ActionItem.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'ActionItem.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'ActionItem.Trigger.AU';
    private static final string FEATURE_TRIGGER_BD = 'ActionItem.Trigger.BD';
    private static final string FEATURE_TRIGGER_AD = 'ActionItem.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'ActionItem.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'ActionItem.Trigger.AU.BR';
    
    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;
    
    ActionItemsTriggerHandler aitHandler = new ActionItemsTriggerHandler();
    private String sObjectName = 'Action_Item__c';
    
    if (Trigger.isInsert) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            aitHandler.generateDealActionItemReports(Trigger.new);
        }
    } else if (Trigger.isUpdate) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_AU_RECURSE)) {
            aitHandler.generateDealActionItemReports(Trigger.new);
        }
    } else if (Trigger.isDelete) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AD)) {
            aitHandler.generateDealActionItemReports(Trigger.old);
        }
    }
}