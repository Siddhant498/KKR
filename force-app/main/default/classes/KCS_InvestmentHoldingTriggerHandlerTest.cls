/**
 * @description Test class for KCS_InvestmentHoldingTriggerHandler class
 * @Author Shital Chavan
 * @CreatedDate: 25 Feb 2025 
 */

@isTest
public with sharing class KCS_InvestmentHoldingTriggerHandlerTest {

    /**
     * @description Testing the apex method for updating the Investment Holding record
     */
    @isTest
    public static void updateInvestmentHoldingTest() {
        
        Test.startTest();
        KCS_Investment__c investment = TestDataFactory.createKCSInvestment();
        KCS_Finaccount_Transaction__c holding = new KCS_Finaccount_Transaction__c(KCS_Investment__c = investment.Id);
        insert holding;
        Test.stopTest();

        KCS_Finaccount_Transaction__c updatedHolding = [SELECT Id, KCS_Investment__c,KCS_Company__c,KCS_Product__c,KCS_Investor__c,KCS_Fund_Vehicle__c FROM KCS_Finaccount_Transaction__c WHERE Id =:holding.Id];

        System.assertEquals(investment.KCS_Company__c,updatedHolding.KCS_Company__c,'Company should be same');
        System.assertEquals(investment.KCS_Fund_Product__c,updatedHolding.KCS_Product__c,'Product should be same');
        System.assertEquals(investment.KCS_Account_Vehicle__c,updatedHolding.KCS_Investor__c,'Investor should be same');
        System.assertEquals(investment.KCS_Fund_Vehicle__c,updatedHolding.KCS_Fund_Vehicle__c,'Fund Vehicle should be same');
    }
}