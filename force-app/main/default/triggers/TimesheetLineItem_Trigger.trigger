trigger TimesheetLineItem_Trigger on CT_PE__Timesheet_Line_Item__c (after insert, after update, after delete) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'TLI.Trigger';

    private static final string FEATURE_CUMULATIVE_HOURS = 'TLI.Trigger.CumulativeHours';

    private static final string FEATURE_TRIGGER_AI = 'TLI.Trigger.AI';
    private static final string FEATURE_TRIGGER_AU = 'TLI.Trigger.AU';
    private static final string FEATURE_TRIGGER_AD = 'TLI.Trigger.AD';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    TimesheetLineItem_Handler objHandler = new TimesheetLineItem_Handler();

    if (Trigger.isInsert) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CUMULATIVE_HOURS)) {
                objHandler.updateCumulativeHours(null, Trigger.new);
            }
        }
    } else if (Trigger.isUpdate) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CUMULATIVE_HOURS)) {
                objHandler.updateCumulativeHours(Trigger.oldMap, Trigger.new);
            }
        }
    } else if (Trigger.isDelete) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AD)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CUMULATIVE_HOURS)) {
                objHandler.updateCumulativeHours(null, Trigger.old);
            }
        }
    }
}