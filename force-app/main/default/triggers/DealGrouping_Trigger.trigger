/**
 * Created by duytran on 9/20/18.
 */

trigger DealGrouping_Trigger on Deal_Grouping__c (after insert, after update, after delete) {
//=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'DealGrouping.Trigger';
    private static final string FEATURE_ROLLUP_RULE = 'DealGrouping.Trigger.RollupRule';
    private static final string FEATURE_ROLLUP_RULE_PARENT = 'DealGrouping.Trigger.RollupRuleParent';
    private static final string FEATURE_LIMIT_ROLLUP_REPROCESSING = 'DealGrouping.Trigger.AdvRollup'; //"Only update when changes requiring update are detected"
    private static final string FEATURE_ENTITLEMENT_MAPPING = 'DealGrouping.Trigger.Entitlement.Mapping';

    private static final string FEATURE_TRIGGER_BI = 'DealGrouping.Trigger.BI';
    private static final string FEATURE_TRIGGER_AI = 'DealGrouping.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'DealGrouping.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'DealGrouping.Trigger.AU';
    private static final string FEATURE_TRIGGER_BD = 'DealGrouping.Trigger.BD';
    private static final string FEATURE_TRIGGER_AD = 'DealGrouping.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'DealGrouping.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'DealGrouping.Trigger.AU.BR';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    DealGrouping_Trigger_Handler dgtHandler = new DealGrouping_Trigger_Handler();
    CT_PE.Trigger_Rollup_Handler rollupHandler = new CT_PE.Trigger_Rollup_Handler();
    private String sObjectName = 'Deal_Grouping__c';

    if (Trigger.isInsert) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ENTITLEMENT_MAPPING)) {
                dgtHandler.generateDealSharingRule(null, Trigger.new);
            }

            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)){
                rollupHandler.forceParentRollup(trigger.newMap, sObjectName);
            }
        }
    } else if (Trigger.isUpdate) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_BU_RECURSE)) {
            if(CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE)){
                rollupHandler.rollup(trigger.newMap, sObjectName);
            }

            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_BU_RECURSE);
        } else if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_AU_RECURSE)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ENTITLEMENT_MAPPING)) {
                dgtHandler.generateDealSharingRule(Trigger.old, Trigger.new);
            }

            if(CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)) {
                if(CT_UI.Common_Feature.isEnabled(FEATURE_LIMIT_ROLLUP_REPROCESSING)){
                    rollupHandler.checkParentRollup(trigger.newMap,trigger.oldMap,sObjectName);
                }else{
                    rollupHandler.forceParentRollup(trigger.newMap, sObjectName);
                }
            }

            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_AU_RECURSE);
        }
    } else if (Trigger.isDelete) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AD)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ENTITLEMENT_MAPPING)) {
                dgtHandler.deleteDealSharingRule_AfterDelete(Trigger.old);
            }

            if(CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_RULE_PARENT)) {
                rollupHandler.forceParentRollup(trigger.oldMap, sObjectName);
            }
        }
    }
}