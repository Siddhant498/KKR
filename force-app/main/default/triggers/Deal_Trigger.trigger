trigger Deal_Trigger on CT_PE__Project__c (before insert, after insert, before update, after update) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'Deal.Trigger';
    private static final string FEATURE_ROLLUP_RULE = 'Deal.Trigger.RollupRule';
    private static final string FEATURE_ROLLUP_RULE_PARENT = 'Deal.Trigger.RollupRuleParent';
    private static final string FEATURE_ROLLUP_TRIGGER = 'Deal.Trigger.RollupTrigger';
    private static final string FEATURE_UPDATE_OFFICE = 'Deal.Trigger.UpdatePrimaryOffice';
    private static final string FEATURE_ENTITLEMENT_MAPPING = 'Deal.Trigger.Entitlement.Mapping';
    private static final string FEATURE_DEAL_GROUPING = 'Deal.Trigger.DealGrouping';
    private static final string FEATURE_COMPANYGICS = 'Deal.Trigger.COMPANYGICS';
    private static final string FEATURE_EMAIL_ALERT_REC = 'Deal.Trigger.EMAILALERTREC';
    private static final string FEATURE_EMAIL_ALERT_REC_CIRCLED = 'Deal.Trigger.EmailAlertRECCircled';
    private static final string FEATURE_UPDATE_CURATED_STATUS = 'Deal.Trigger.UpdateCuratedStatus';
    private static final string FEATURE_UPDATE_GICS_NAME_FROM_ID = 'Deal.Trigger.GICSName';
    private static final string FEATURE_DEALHISTORY_AUDIT = 'Deal.Trigger.HistoryAudit';
    //private static final string FEATURE_REQUEST_DEAL_CODE = 'Deal.Trigger.RequestDealCode';

    private static final string FEATURE_TRIGGER_BI = 'Deal.Trigger.BI';
    private static final string FEATURE_TRIGGER_AI = 'Deal.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'Deal.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'Deal.Trigger.AU';
    private static final string FEATURE_TRIGGER_BD = 'Deal.Trigger.BD';
    private static final string FEATURE_TRIGGER_AD = 'Deal.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'Deal.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'Deal.Trigger.AU.BR';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    Deal_Trigger_Handler dtHandler = new Deal_Trigger_Handler();
    Trigger_History_Handler triggerHistoryHandler = new Trigger_History_Handler();
    private String sObjectName = 'CT_PE__Project__c';

    if (Trigger.isInsert) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BI)) {
            dtHandler.setDealCountry(Trigger.old, Trigger.new);
            dtHandler.setOwner_SecurityFlags(Trigger.new);

            if (CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_OFFICE)) {
                dtHandler.setPrimaryOffice(Trigger.new);
            }
            /*if (CT_UI.Common_Feature.isEnabled(FEATURE_REQUEST_DEAL_CODE)) {
                dtHandler.updateRequestDealCodeProperties(null, Trigger.new);
            }*/
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_TRIGGER)) {
                dtHandler.rollupTeamMemberFields(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_CURATED_STATUS)) {
                dtHandler.handleUpdateCuratedStatus(Trigger.new, null, false);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_GICS_NAME_FROM_ID)) {
                dtHandler.updateGICSNameFromCode(null, Trigger.new);
            }
        } else if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ENTITLEMENT_MAPPING)) {
                dtHandler.updateSharingRule(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_DEAL_GROUPING)) {
                dtHandler.generateDealGroupings(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_COMPANYGICS)) {
                Deal_Trigger_Handler.updateCompanyGICS(Trigger.new);
            }
        }
    } else if (Trigger.isUpdate) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_BU_RECURSE)) {
            dtHandler.setDealCountry(Trigger.old, Trigger.new);

            if (CT_UI.Common_Feature.isEnabled(FEATURE_ENTITLEMENT_MAPPING)) {
                dtHandler.setOwner_SecurityFlags(Trigger.new);
                dtHandler.updateSharingRule(Trigger.old, Trigger.new);
            }
            /*if (CT_UI.Common_Feature.isEnabled(FEATURE_REQUEST_DEAL_CODE)) {
                dtHandler.updateRequestDealCodeProperties(Trigger.oldMap, Trigger.new);
            }*/
            if (CT_UI.Common_Feature.isEnabled(FEATURE_ROLLUP_TRIGGER)) {
                dtHandler.rollupTeamMemberFields(Trigger.new);
            }
            //if (CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_CURATED_STATUS)) {
            //dtHandler.handleUpdateCuratedStatus(Trigger.new, Trigger.oldMap, false);
            //}
            if (CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_GICS_NAME_FROM_ID)) {
                dtHandler.updateGICSNameFromCode(Trigger.oldMap, Trigger.new);
            }

            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_BU_RECURSE);
        } else if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU) && !CT_PE.Trigger_Recursion_Handler.hasTriggerRun(FEATURE_TRIGGER_AU_RECURSE)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_DEAL_GROUPING)) {
                dtHandler.updateDealGroupings(Trigger.old, Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_COMPANYGICS)) {
                Deal_Trigger_Handler.updateCompanyGICS(Trigger.oldMap, Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_EMAIL_ALERT_REC)) {
                dtHandler.emailAlertRECMarkedClosed(Trigger.oldMap, Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_EMAIL_ALERT_REC_CIRCLED)) {
                dtHandler.emailAlertRECMarkedCircled(Trigger.oldMap, Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_DEALHISTORY_AUDIT)) {
                triggerHistoryHandler.createHistoryRecords(trigger.oldMap, trigger.new);
            }


            if (!System.isBatch() && !System.isFuture() && CT_UI.Common_Feature.isEnabled(FEATURE_ENTITLEMENT_MAPPING)) {
                dtHandler.processDealRecordsForNoteSharing(Trigger.new);
            }

            CT_PE.Trigger_Recursion_Handler.triggerRan(FEATURE_TRIGGER_AU_RECURSE);
        }
    }
}