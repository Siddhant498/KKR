/**
 * @UserStory    KS1-3207 - Update Product and Company on Investment Holdings
 * @CreatedDate  25 Feb 2025 
 * @Author       Shital Chavan
 * @description  Apex Trigger for updating Company, Product, Investor and Fund on Investment Holding with respect to the values on the related Investment records, when Investment Holding records get created
 */

 trigger KCS_InvestmentHoldingTrigger on KCS_Finaccount_Transaction__c (before insert) {
    if(trigger.isBefore && trigger.isInsert){
        KCS_InvestmentHoldingTriggerHandler.updateInvestmentHolding(trigger.new);
    }
}