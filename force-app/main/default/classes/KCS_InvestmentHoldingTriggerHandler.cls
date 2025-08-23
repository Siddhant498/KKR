/**
 * @UserStory    KS1-3207 - Update Product and Company on Investment Holdings
 * @CreatedDate  25 Feb 2025 
 * @Author       Shital Chavan
 * @description  Apex Trigger Handler for updating Company, Product, Investor and Fund on Investment Holding with respect to the values on the related Investment records, when Investment Holding records get created
 */

public with sharing class KCS_InvestmentHoldingTriggerHandler {

    /**
    * @description Fetches Investment records for Investment Holding and update the Company, Product, Investor and Fund on Investment Holding records with respect to the values on the related Investment records.
    * @param investmentHoldingList
    */
    public static void updateInvestmentHolding(List<KCS_Finaccount_Transaction__c> investmentHoldingList) {
        
        Set<Id> investmentIdSet = new Set<Id>();

        for(KCS_Finaccount_Transaction__c holding : investmentHoldingList) {
            if(holding.KCS_Investment__c != null){
                investmentIdSet.add(holding.KCS_Investment__c);
            }
        }

        if(!investmentIdSet.isEmpty()){
            Map<Id,KCS_Investment__c> investmentMap = new Map<Id,KCS_Investment__c>([SELECT Id,KCS_Company__c,KCS_Fund_Product__c,KCS_Account_Vehicle__c,KCS_Fund_Vehicle__c FROM KCS_Investment__c WHERE Id IN:investmentIdSet WITH SECURITY_ENFORCED]);
            
            for(KCS_Finaccount_Transaction__c  holding: investmentHoldingList) {
                if(holding.KCS_Investment__c != null && investmentMap.containsKey(holding.KCS_Investment__c)){
                    KCS_Investment__c investment = investmentMap.get(holding.KCS_Investment__c);
                    holding.KCS_Company__c = investment.KCS_Company__c;
                    holding.KCS_Product__c = investment.KCS_Fund_Product__c;
                    holding.KCS_Investor__c = investment.KCS_Account_Vehicle__c;
                    holding.KCS_Fund_Vehicle__c = investment.KCS_Fund_Vehicle__c;               
                }
            }
        }
    }
}