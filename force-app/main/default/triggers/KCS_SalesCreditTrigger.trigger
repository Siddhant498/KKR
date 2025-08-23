/**
 * @description     This trigger is used to update the Count of RM & Territory on Sales Object.
 * @author          Ness Digital Engineering.
 * @CreatedDate     Mar 11, 2025
 * @UserStory       KS1-3418 & KS1-3419 
 */
trigger KCS_SalesCreditTrigger on Sales_Credit__c (after insert, after update, after delete) {
    
    if(trigger.isAfter && trigger.isInsert || trigger.isAfter && trigger.isUpdate){
        KCS_SalesCreditTriggerHandler.updateRMAndTerritory(trigger.new);
    }
    
    if(trigger.isAfter && trigger.isDelete){
        KCS_SalesCreditTriggerHandler.updateRMAndTerritory(trigger.old);
    }

}