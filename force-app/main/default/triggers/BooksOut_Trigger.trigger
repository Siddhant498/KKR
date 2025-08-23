trigger BooksOut_Trigger on Books_Out__c (after insert, before update, after update, after delete) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'BooksOut.Trigger';
    private static final string FEATURE_ROLLUP_RULE = 'BooksOut.Trigger.RollupRule';

    private static final string FEATURE_TRIGGER_AI = 'BooksOut.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'BooksOut.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'BooksOut.Trigger.AU';
    private static final string FEATURE_TRIGGER_AD = 'BooksOut.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'BooksOut.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'BooksOut.Trigger.AU.BR';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL))
        return;

    CT_PE.Trigger_Rollup_Handler rollupHandler = new CT_PE.Trigger_Rollup_Handler();

    private String sParentObjectName;
    if (trigger.new != null)
        sParentObjectName = CT_UI.Common_Schema.getObjectNameFromSObject(trigger.new.get(0));
    else
        sParentObjectName = CT_UI.Common_Schema.getObjectNameFromSObject(trigger.old.get(0));

    //=========================================================================
    // INSERT
    //=========================================================================
    if(Trigger.isInsert){
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE)) {
                rollupHandler.forceParentRollup(trigger.newMap, sParentObjectName);
            }
        }
        if (Trigger.isAfter){
            System.enqueueJob(new KCS_BooksOutTriggerHandler(trigger.new, null, trigger.newMap));
        }
    }

    //=========================================================================
    // UPDATE
    //=========================================================================
    if(Trigger.isUpdate){
        if(Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_BU_RECURSE)){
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
		if (Trigger.isAfter){
            System.enqueueJob(new KCS_BooksOutTriggerHandler(trigger.new, trigger.oldMap, trigger.newMap));
        }
    }

    //=========================================================================
    // DELETE
    //=========================================================================
    if(Trigger.isDelete){
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AD)){
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE)) {
                rollupHandler.forceParentRollup(trigger.oldMap, sParentObjectName);
            }
        }
    }
}