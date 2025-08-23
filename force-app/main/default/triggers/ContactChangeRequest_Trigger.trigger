trigger ContactChangeRequest_Trigger on Contact_Change_Request__c (before insert, before update, before delete, after insert, after update) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final String FEATURE_ALL = 'ContactCR.Trigger';
    private static final String FEATURE_SHADOW_RULE = 'ContactCR.Trigger.ShadowRule';
    private static final String FEATURE_SHADOW_OBJECT_RULE = 'ContactCR.Trigger.ShadowObjectRule';

    private static final String FEATURE_TRIGGER_BI = 'ContactCR.Trigger.BI';
    private static final String FEATURE_TRIGGER_AI = 'ContactCR.Trigger.AI';
    private static final String FEATURE_TRIGGER_BU = 'ContactCR.Trigger.BU';
    private static final String FEATURE_TRIGGER_AU = 'ContactCR.Trigger.AU';
    private static final String FEATURE_TRIGGER_BD = 'ContactCR.Trigger.BD';

    private static final String FEATURE_TRIGGER_BU_RECURSE = 'ContactCR.Trigger.BU.BR';
    private static final String FEATURE_TRIGGER_AU_RECURSE = 'ContactCR.Trigger.AU.BR';

    private String sObjName;
    if (Trigger.new != null)
        sObjName = CT_UI.Common_Schema.getObjectNameFromSObject(Trigger.new.get(0));
    else
            sObjName = CT_UI.Common_Schema.getObjectNameFromSObject(Trigger.old.get(0));

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    CT_PE.Trigger_Shadow_Handler shadowHandler = new CT_PE.Trigger_Shadow_Handler();
    CT_PE.Trigger_Shadow_Object_Handler shadowObjHandler = new CT_PE.Trigger_Shadow_Object_Handler();

    //=========================================================================
    // INSERT
    //=========================================================================
    if (Trigger.isInsert) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                shadowHandler.createShadow(Trigger.new);
            }
        } else if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_OBJECT_RULE)) {
                shadowObjHandler.processShadowObjectRule(Trigger.old, Trigger.new);
            }
        }
    }

    //=========================================================================
    // UPDATE
    //=========================================================================
    if (Trigger.isUpdate) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_BU_RECURSE)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                shadowHandler.createShadow(Trigger.new);
            }
            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_BU_RECURSE);
        } else if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_AU_RECURSE)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_OBJECT_RULE)) {
                shadowObjHandler.processShadowObjectRule(Trigger.old, Trigger.new);
            }
            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_AU_RECURSE);
        }
    }

    //=========================================================================
    // DELETE
    //=========================================================================
    if (Trigger.isDelete) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BD)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_OBJECT_RULE)) {
                shadowObjHandler.processShadowObjectRule(Trigger.old, Trigger.new);
            }
        }
    }
}