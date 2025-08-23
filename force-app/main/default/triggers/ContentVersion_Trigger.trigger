trigger ContentVersion_Trigger on ContentVersion (after insert) {
	//========================================================================= 
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'ContentVersion.Trigger';
    private static final string FEATURE_ROLLUP_RULE = 'ContentVersion.Trigger.DealReport';

    private static final string FEATURE_TRIGGER_BI = 'ContentVersion.Trigger.BI';
    private static final string FEATURE_TRIGGER_AI = 'ContentVersion.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'ContentVersion.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'ContentVersion.Trigger.AU';
    private static final string FEATURE_TRIGGER_BD = 'ContentVersion.Trigger.BD';
    private static final string FEATURE_TRIGGER_AD = 'ContentVersion.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'ContentVersion.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'ContentVersion.Trigger.AU.BR';
    
    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;
    
    ContentVersionTriggerHandler cvHandler = new ContentVersionTriggerHandler();
    private String sObjectName = 'ContentVersion';
    
    if (Trigger.isInsert) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            cvHandler.emailCVToTalentTeam(Trigger.new);
        }
    } 
}