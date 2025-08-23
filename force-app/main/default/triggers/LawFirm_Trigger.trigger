trigger LawFirm_Trigger on Law_Firm_Approval_Request__c (before update) {
  //=========================================================================
  // FEATURE SUPPORT
  //=========================================================================
  private static final String FEATURE_ALL = 'Deal.Trigger';
  private static final String FEATURE_APPROVAL_EMAIL = 'Deal.Trigger.Approval_Email';

  private static final string FEATURE_TRIGGER_BU = 'Deal.Trigger.BU';

  if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

  DealLawFirmTriggerHandler objHandler = new DealLawFirmTriggerHandler();

  if(Trigger.isUpdate) {
    if(Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BU)) {
      if(CT_UI.Common_Feature.isEnabled(FEATURE_APPROVAL_EMAIL)) {
        objHandler.sendApprovalEmail(Trigger.new, Trigger.oldMap);
      }
    }
  }
}