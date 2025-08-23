/**
 * Created by codecaesar on 5/4/20.
 */

trigger CompanyMergeTrigger on Company_Merge__c (before insert, before update, after insert, after update) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'CompanyMerge.Trigger';
    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL))
        return;

    if (Trigger.isInsert) {
        if (Trigger.isBefore) {
                CompanyMergeTriggerHandler.mergeCompanies(trigger.new);
        }
    }


}