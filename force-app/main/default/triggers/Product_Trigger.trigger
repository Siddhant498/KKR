trigger Product_Trigger on CT_PE__Fund__c (before insert,before update) {
    
    Product_Handler objHandler = new Product_Handler();
    if (Trigger.isInsert) {
        if (Trigger.isBefore) {
            objHandler.populateLongname(Trigger.new, NULL);
        }
        
    }

    if (Trigger.isUpdate) {
        if (Trigger.isBefore) {
           
                objHandler.populateLongname(Trigger.new,Trigger.oldMap);
            
        }
        
    }
}