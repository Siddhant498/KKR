trigger LPAC_Automated_Perm_LPACInv on LPAC_Investment__c (after insert, after update, after delete) {
    
    LPAC_Automated_Perm_Handler lpacHandler = new LPAC_Automated_Perm_Handler();
    
    if(Trigger.isInsert)
        lpacHandler.lpacInvestInsert(Trigger.newMap);
    /*else if (Trigger.isUpdate)
        lpacHandler.lpacInvestUpdate(Trigger.newMap, Trigger.oldMap); */       
    else if (Trigger.isDelete)
        lpacHandler.lpacInvestDelete(Trigger.oldMap);
}