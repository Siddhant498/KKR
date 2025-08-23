trigger LPAC_Automated_Perm_LPACMemb on LPAC_Membership__c (before update, before insert,after insert, after update, before delete) {
    
    LPAC_Automated_Perm_Handler lpacHandler = new LPAC_Automated_Perm_Handler();
    
    if(Trigger.isInsert)
    {
        if(Trigger.isBefore)
        {
            lpacHandler.beforeLPACInsert(Trigger.newMap);
        }
        else
        {
            System.debug('LPAC Membership Insert');
            lpacHandler.lpacMembershipInsert(Trigger.newMap);
        }
    }
    else if (Trigger.isUpdate)
    {
        if(Trigger.isBefore)
        {
            lpacHandler.beforeLPACUpdate(Trigger.newMap,Trigger.oldMap);
        }
        else
        {
            System.debug('LPAC Membership Update');
            lpacHandler.lpacMembershipUpdate(Trigger.newMap, Trigger.oldMap);        
        }
    }
    else if (Trigger.isDelete)
    {
        System.debug('LPAC Membership Delete');
        lpacHandler.lpacMembershipDelete(Trigger.oldMap);
    }
}