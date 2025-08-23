trigger LPAC_Automated_Perm_AltIntParty on Interested_Parties__c (after insert, after update, after delete) {
    
    LPAC_Automated_Perm_Handler lpacHandler = new LPAC_Automated_Perm_Handler();
    
    if(Trigger.isInsert)
        lpacHandler.altIntPartyInsert(Trigger.newMap);
    else if (Trigger.isUpdate)
        lpacHandler.altIntPartyUpdate(Trigger.newMap, Trigger.oldMap);        
    else if (Trigger.isDelete)
        lpacHandler.altIntPartyDelete(Trigger.oldMap);
}