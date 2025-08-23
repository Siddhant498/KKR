/**
 * @description       : 
 * @author            : william.hawkins@cloudtheoryinc.com
 * @group             : 
 * @last modified on  : 2020-12-08
 * @last modified by  : william.hawkins@cloudtheoryinc.com
 * Modifications Log 
 * Ver   Date         Author                               Modification
 * 1.0   2020-11-05   william.hawkins@cloudtheoryinc.com   Initial Version
**/
trigger Contact_Merge_Request on Contact_Merge_Request__c  (after insert, before insert, after update) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
     private static final string FEATURE_ALL = 'ContactMerge.Trigger';
     if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL))
         return;

    if (Trigger.isBefore) {
        System.debug(trigger.new);
        ContactMergeHandler.updateContactMergeRequest(trigger.new);
    }
    if (Trigger.isAfter) {
        ContactMergeHandler.MergeContacts(trigger.new);
    }

}