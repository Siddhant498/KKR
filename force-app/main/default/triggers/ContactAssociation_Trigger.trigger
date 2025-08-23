trigger ContactAssociation_Trigger on Contact_Association__c (before insert,after insert) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'ContactAssociation.Trigger';
    private static final string FEATURE_CLONE_GROUP_CONTACT = 'ContactAssociation.Trigger.CloneGC';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL))
        return;

    ContactAssociation_Handler contactAssociationHandler = new ContactAssociation_Handler();

    //=========================================================================
    // INSERT
    //=========================================================================
    if (Trigger.isInsert) {
        if (Trigger.isAfter) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_CLONE_GROUP_CONTACT)) {
                contactAssociationHandler.cloneGroupContactPermissions(trigger.new);
            }
        }
    }
    
    if(Trigger.isBefore && Trigger.isInsert){
        system.debug('Testing Line Number 25 ');
        contactAssociationHandler.checkDuplicateRecordContactAssociation(trigger.new);
    }
}