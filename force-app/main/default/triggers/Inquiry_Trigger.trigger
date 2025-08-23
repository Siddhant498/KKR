trigger Inquiry_Trigger on Case(before insert, after insert, before update, after update) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final String FEATURE_ALL = 'Inquiry.Trigger';
    private static final String FEATURE_CLOSED_STATUS_AUTOMATION = 'Inquiry.ClosedStatusAuto';
    private static final String FEATURE_CREATE_IMPACTED_RECORDS = 'Inquiry.CreatedImpactedRecords';

    private static final String FEATURE_TRIGGER_BI = 'Inquiry.Trigger.BI';
    private static final String FEATURE_TRIGGER_AI = 'Inquiry.Trigger.AI';
    private static final String FEATURE_TRIGGER_BU = 'Inquiry.Trigger.BU';
    private static final String FEATURE_TRIGGER_AU = 'Inquiry.Trigger.AU';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL))
        return;

    Inquiry_Handler objHandler = new Inquiry_Handler();

    //=========================================================================
    // INSERT
    //=========================================================================
    if (Trigger.isInsert) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CLOSED_STATUS_AUTOMATION)) {
                objHandler.closedInquiryAutomation(null, Trigger.new);
				objHandler.convertRecordType(Trigger.new);
            }
        }
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CREATE_IMPACTED_RECORDS)) {
                objHandler.createImpactedRecords(Trigger.new, null);
            }
        }
    }

    //=========================================================================
    // UPDATE
    //=========================================================================
    if (Trigger.isUpdate) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BU)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CLOSED_STATUS_AUTOMATION)) {
                objHandler.closedInquiryAutomation(Trigger.oldMap, Trigger.new);
				objHandler.convertRecordType(Trigger.new);
            }
        }
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU)) {
            if (
                CT_UI.Common_Feature.isEnabled(FEATURE_CREATE_IMPACTED_RECORDS) &&
                !TriggerRecursion.hasTriggerRun(FEATURE_CREATE_IMPACTED_RECORDS)
            ) {
                TriggerRecursion.triggerRan(FEATURE_CREATE_IMPACTED_RECORDS);
                objHandler.createImpactedRecords(Trigger.new, null);
				objHandler.updateChildInquiryStatus(Trigger.new,Trigger.oldMap);
            }
        }
		
    }
	  if(Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate)){
        objHandler.UpdateSpecialHandlingInvestor(Trigger.new,Trigger.oldMap);
		}
}