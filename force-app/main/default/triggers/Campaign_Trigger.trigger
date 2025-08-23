trigger Campaign_Trigger on Campaign(before update, after update) {
    private static final String FEATURE_ALL = 'Campaign.Trigger';
    private static final String FEATURE_FIRE_RIO_CAMPAIGN_JOB = 'Campaign.Trigger.RIOCampignJob';
    //private static final String FEATURE_FIRE_GENERATE_CAMPAIGN_MEMBERS_JOB = 'Campaign.Trigger.GenCamMem';
    //private static final String FEATURE_FIRE_MRCOUNT_JOB = 'Campaign.Trigger.MRCountJob';
    private static final String FEATURE_COUNT_FUND_ACTIVE_INVESTOR = 'Campaign.Trigger.CountFundActiveInvestor';
    private static final String FEATURE_GENERATE_CONTACT_STATUS = 'Campaign.Trigger.GenConStat';
    private static final String FEATURE_CAMPAIGN_STATUS = 'Campaign.Trigger.Status';
    private static final String FEATURE_UPDATE_PARENT_GENERATE_CONTACT_STATUS = 'Campaign.Trigger.UPGenConStat';
    private static final String FEATURE_CREATE_LEADS = 'Campaign.Trigger.CreateLeads';
    private static final String FEATURE_CONTACT_STATUS_ON_DELETE = 'Campaign.ContactStatusOnDelete';

    private static final String FEATURE_TRIGGER_AI = 'Campaign.Trigger.AI';
    private static final String FEATURE_TRIGGER_BU = 'Campaign.Trigger.BU';
    private static final String FEATURE_TRIGGER_AU = 'Campaign.Trigger.AU';
    private static final String FEATURE_TRIGGER_AU_RECURSE = 'Campaign.Trigger.AU.BR';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL))
        return;

    CampaignHandler objHandler = new CampaignHandler();
    if (Trigger.isUpdate) {
        if (Trigger.isBefore && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_BU)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CAMPAIGN_STATUS)) {
                objHandler.updateStatusField(Trigger.new);
            }
            if (CT_UI.Common_Feature.isEnabled(FEATURE_GENERATE_CONTACT_STATUS)) {
                objHandler.updateGenerateContactStatusOnExclusionChange(Trigger.oldMap, Trigger.new);
            }
        }
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU)) {
            if (!CampaignHandler.hasTriggerRun(FEATURE_TRIGGER_AU_RECURSE)) {
                CampaignHandler.triggerRan(FEATURE_TRIGGER_AU_RECURSE);
                if (!System.isBatch() && CT_UI.Common_Feature.isEnabled(FEATURE_COUNT_FUND_ACTIVE_INVESTOR)) {
                    objHandler.countFundActiveInvestor(Trigger.newMap.keySet());
                }
            }
            /*if (CT_UI.Common_Feature.isEnabled(FEATURE_CREATE_LEADS)) {
                objHandler.createLeadsFromMailingRecipients(Trigger.oldMap, Trigger.new);
            }*/
            if (CT_UI.Common_Feature.isEnabled(FEATURE_FIRE_RIO_CAMPAIGN_JOB)) {
                objHandler.fireBatchJobOnGenerateContactStatusChange(Trigger.oldMap, Trigger.new);
            }
        }
    }
}