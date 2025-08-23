trigger DealDocument_Trigger on Deal_Document__c (before update, after update) {
  //=========================================================================
  // FEATURE SUPPORT
  //=========================================================================
  private static final String FEATURE_ALL = 'Deal.Trigger';
  private static final String FEATURE_APPROVAL_EMAIL = 'Deal.Trigger.Approval_Email';
  private static final String FEATURE_MOST_RECENT_APPROVAL_EMAIL = 'Deal.Trigger.MostRecent_Email';
  private static final String FEATURE_UPDATE_LATEST_COMMENTS = 'DealDoc.Trigger.LatestComments';

  private static final string FEATURE_TRIGGER_BU = 'Deal.Trigger.BU';
  private static final string FEATURE_TRIGGER_AU = 'Deal.Trigger.AU';

  if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

  DealDocumentTriggerHandler objHandler = new DealDocumentTriggerHandler();

  if(Trigger.isUpdate) {
    if(Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BU)) {
      if(CT_UI.Common_Feature.isEnabled(FEATURE_UPDATE_LATEST_COMMENTS)) {
        objHandler.updateLatestComments(Trigger.new);
      }
      if(CT_UI.Common_Feature.isEnabled(FEATURE_MOST_RECENT_APPROVAL_EMAIL)) {
        objHandler.mostRecentApproverDealTeamEmail(Trigger.oldMap, Trigger.new);
      }
    }
    if(Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU)) {
      if(CT_UI.Common_Feature.isEnabled(FEATURE_APPROVAL_EMAIL)) {
        objHandler.sendApprovalEmail(Trigger.new, Trigger.oldMap);
      }
    }
  }
}