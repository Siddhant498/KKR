trigger SalesCredit_Trigger on Sales_Credit__c (before insert, after insert, before update, after update, before delete, after delete) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'SalesCredit.Trigger';
//    private static final string FEATURE_DUPLICATE = 'SalesCredit.Trigger.Duplicate';
    private static final string FEATURE_ROLLUP_RULE = 'SalesCredit.Trigger.RollupRule';
    private static final string FEATURE_SHADOW_RULE = 'SalesCredit.Trigger.ShadowRule';
//    private static final string FEATURE_OBJECT_RULE = 'SalesCredit.Trigger.ObjectRule';
//    private static final string FEATURE_CREATE_RULE = 'SalesCredit.Trigger.CreateRule';
//    private static final string FEATURE_SHADOW_OBJECT_RULE = 'SalesCredit.Trigger.ShadowObjectRule';
//    private static final string FEATURE_SHARING_RULE = 'SalesCredit.Trigger.SharingRule';

    private static final string FEATURE_TRIGGER_BI = 'SalesCredit.Trigger.BI';
    private static final string FEATURE_TRIGGER_AI = 'SalesCredit.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'SalesCredit.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'SalesCredit.Trigger.AU';
    private static final string FEATURE_TRIGGER_BD = 'SalesCredit.Trigger.BD';
    private static final string FEATURE_TRIGGER_AD = 'SalesCredit.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'SalesCredit.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'SalesCredit.Trigger.AU.BR';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL))
        return;

    CT_PE.Trigger_Rollup_Handler rollupHandler = new CT_PE.Trigger_Rollup_Handler();
    CT_PE.Trigger_Shadow_Handler shadowHandler = new CT_PE.Trigger_Shadow_Handler();

    private String sParentObjectName;
    if (trigger.new != null)
        sParentObjectName = CT_UI.Common_Schema.getObjectNameFromSObject(trigger.new.get(0));
    else
        sParentObjectName = CT_UI.Common_Schema.getObjectNameFromSObject(trigger.old.get(0));

    //=========================================================================
    // INSERT
    //=========================================================================
    if(Trigger.isInsert){
        if(Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                shadowHandler.createShadow(Trigger.new);
            }
        }

        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE)) {
                rollupHandler.forceParentRollup(trigger.newMap, sParentObjectName);
            }
        }
    }

    //=========================================================================
    // UPDATE
    //=========================================================================
    if(Trigger.isUpdate){
        if(Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_BU_RECURSE)){
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                shadowHandler.createShadow(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE)){
                rollupHandler.rollup(trigger.newMap, sParentObjectName);
            }
            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_BU_RECURSE);
        }

        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_AU_RECURSE)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE)){
                rollupHandler.forceParentRollup(trigger.newMap, sParentObjectName);
            }

            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_AU_RECURSE);
        }

    }

    //=========================================================================
    // DELETE
    //=========================================================================
    if(Trigger.isDelete){
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BD)){
        }

        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AD)){
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE)) {
                rollupHandler.forceParentRollup(trigger.oldMap, sParentObjectName);
            }
        }
    }
}