/**
 * Created by duytran on 3/7/19.
 */

trigger ICMeetingRequestTeamMember_Trigger on IC_Meeting_Request_Team_Member__c (before insert, before update, before delete, after insert, after update, after delete) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'ICMeetingRequestTeamMember.Trigger';
    private static final string FEATURE_SCHEDULING = 'ICMeetingRequestTeamMember.Scheduling';
    private static final string FEATURE_ROLLUP_RULE = 'ICMeetingRequestTeamMember.Trigger.RollupRule';
    private static final string FEATURE_ROLLUP_RULE_PARENT = 'ICMeetingRequestTeamMember.Trigger.RollupRuleParent';
    private static final string FEATURE_SHADOW_RULE = 'ICMeetingRequestTeamMember.Trigger.ShadowRule';
    private static final string FEATURE_SHADOW_OBJECT_RULE = 'ICMeetingRequestTeamMember.Trigger.ShadowObjectRule';
    private static final string FEATURE_LIMIT_ROLLUP_REPROCESSING = 'ICMeetingRequestTeamMember.Trigger.AdvRollup';

    private static final string FEATURE_TRIGGER_BI = 'ICMeetingRequestTeamMember.Trigger.BI';
    private static final string FEATURE_TRIGGER_AI = 'ICMeetingRequestTeamMember.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'ICMeetingRequestTeamMember.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'ICMeetingRequestTeamMember.Trigger.AU';
    private static final string FEATURE_TRIGGER_BD = 'ICMeetingRequestTeamMember.Trigger.BD';
    private static final string FEATURE_TRIGGER_AD = 'ICMeetingRequestTeamMember.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'ICMeetingRequestTeamMember.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'ICMeetingRequestTeamMember.Trigger.AU.BR';

    private static Set<String> recursionCheck = new Set<String>();

    private String sObjName;
    if (trigger.new != null)
        sObjName = CT_UI.Common_Schema.getObjectNameFromSObject(trigger.new.get(0));
    else
        sObjName = CT_UI.Common_Schema.getObjectNameFromSObject(trigger.old.get(0));

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    CT_PE.Trigger_Rollup_Handler rollupHandler = new CT_PE.Trigger_Rollup_Handler();
    CT_PE.Trigger_Shadow_Handler shadowHandler = new CT_PE.Trigger_Shadow_Handler();
    CT_PE.Trigger_Shadow_Object_Handler shadowObjHandler = new CT_PE.Trigger_Shadow_Object_Handler();

    if (Trigger.isInsert) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_SHADOW_RULE)){
                shadowHandler.createShadow(trigger.new);
            }
        } else if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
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
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)){
                rollupHandler.forceParentRollup(trigger.oldMap, sObjName);
            }
        }
    }
}