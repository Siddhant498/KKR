trigger PartnerMeetingRequest_Trigger on Partner_Meeting_Request__c (before insert, after insert, before update, after update, before delete, after delete) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'PMeetingRequest.Trigger';
    private static final string FEATURE_SCHEDULING = 'PMeetingRequest.Scheduling';
    private static final string FEATURE_ROLLUP_RULE = 'PMeetingRequest.Trigger.RollupRule';
    private static final string FEATURE_ROLLUP_RULE_PARENT = 'PMeetingRequest.Trigger.RollupRuleParent';
    private static final string FEATURE_SHADOW_RULE = 'PMeetingRequest.Trigger.ShadowRule';
    private static final string FEATURE_SHADOW_OBJECT_RULE = 'PMeetingRequest.Trigger.ShadowObjectRule';
    private static final string FEATURE_LIMIT_ROLLUP_REPROCESSING = 'PMeetingRequest.Trigger.AdvRollup';

    private static final string FEATURE_TRIGGER_BI = 'PMeetingRequest.Trigger.BI';
    private static final string FEATURE_TRIGGER_AI = 'PMeetingRequest.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'PMeetingRequest.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'PMeetingRequest.Trigger.AU';
    private static final string FEATURE_TRIGGER_BD = 'PMeetingRequest.Trigger.BD';
    private static final string FEATURE_TRIGGER_AD = 'PMeetingRequest.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'PMeetingRequest.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'PMeetingRequest.Trigger.AU.BR';

    private static Set<String> recursionCheck = new Set<String>();

    private String sObjName;
    if (trigger.new != null)
        sObjName = CT_UI.Common_Schema.getObjectNameFromSObject(trigger.new.get(0));
    else
            sObjName = CT_UI.Common_Schema.getObjectNameFromSObject(trigger.old.get(0));

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    PartnerMeetingRequest_Trigger_Handler mrHandler = new PartnerMeetingRequest_Trigger_Handler();
    CT_PE.Trigger_Rollup_Handler rollupHandler = new CT_PE.Trigger_Rollup_Handler();
    CT_PE.Trigger_Shadow_Handler shadowHandler = new CT_PE.Trigger_Shadow_Handler();
    CT_PE.Trigger_Shadow_Object_Handler shadowObjHandler = new CT_PE.Trigger_Shadow_Object_Handler();

    if (Trigger.isInsert) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                shadowHandler.createShadow(trigger.new);
            }
        } else if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            //if (EntitlementMapping_Helper.triggerHasNotRun(FEATURE_TRIGGER_AU_RECURSE))
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SCHEDULING)) {
                EntitlementMapping_Helper.triggerHasNotRun(FEATURE_TRIGGER_AU_RECURSE);
                mrHandler.processMeetingRequests_Insert(Trigger.newMap);
                //Insert Child Team Member records (Synchronous)
            }
//This is currently being prevented, environmentally, by record lock
//            if(CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE)){
//                rollupHandler.rollup(trigger.newMap,sObjName);
//                //Rollup Child records to parent
//                //Parent field is used to populate email template
//            }
//            Better practice: (Call Notification Creator directly) Insert Notification Emails, with any relevant rollups
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)) {
                rollupHandler.forceParentRollup(trigger.newMap, sObjName);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_OBJECT_RULE)) {
                shadowObjHandler.processShadowObjectRule(Trigger.old, Trigger.new);
            }
        }
    } else if (Trigger.isUpdate) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BU)
                && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_BU_RECURSE)) {
            // Additional recursion check was added for test class issue
            if (EntitlementMapping_Helper.triggerHasNotRun(FEATURE_TRIGGER_BU_RECURSE)) {
                if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE)){
                    rollupHandler.rollup(trigger.newMap, sObjName);
                }
                if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                    shadowHandler.createShadow(trigger.new);
                }
            }
            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_BU_RECURSE);
        } else if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU)
                && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_AU_RECURSE)) {
            // Additional recursion check was added for test class issue
            if (EntitlementMapping_Helper.triggerHasNotRun(FEATURE_TRIGGER_AU_RECURSE)) {
                if (CT_UI.Common_Feature.isEnabled(FEATURE_SCHEDULING)) {
                    mrHandler.processMeetingRequests_Update(Trigger.old, Trigger.newMap);
                }
                if(CT_UI.Common_Feature.isEnabled(FEATURE_LIMIT_ROLLUP_REPROCESSING, false)) {
                    rollupHandler.checkParentRollup(Trigger.newMap, Trigger.oldMap, sObjName);
                } else {
                    rollupHandler.forceParentRollup(trigger.newMap, sObjName);
                }
                if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_OBJECT_RULE)) {
                    shadowObjHandler.processShadowObjectRule(Trigger.old, Trigger.new);
                }
            }
            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_AU_RECURSE);
        }
    } else if (Trigger.isDelete) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BD)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_OBJECT_RULE)) {
                shadowObjHandler.processShadowObjectRule(Trigger.old, Trigger.new);
            }
        } else if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AD)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SCHEDULING)) {
                mrHandler.processMeetingRequests_Delete(Trigger.old);
            }

            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)){
                rollupHandler.forceParentRollup(trigger.oldMap, sObjName);
            }
        }
    }
}