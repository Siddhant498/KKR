/**
 * Created by kyle on 12/6/19.
 */
@isTest(seeAllData = false)
public with sharing class Test_CampaignTriggers {
    @isTest
    static void Test_CampaignTriggers(){
        Campaign c = new Campaign(Name='Test Campaign');
        insert c;

        CT_PE__Fund__c f = new CT_PE__Fund__c(Name='Test Fund');
        insert f;

        insert new Campaign_Investor__c(Campaign__c=c.Id);
        insert new Campaign_Permission_Type__c(Campaign__c=c.Id);
        insert new Campaign_Product__c(Campaign__c=c.Id, Product__c=f.Id);
        insert new Campaign_Fund__c(Campaign__c=c.Id);
    }

    @isTest
    static void Test_LPACMembershipTrigger(){
        //insert new LPAC_Membership__c();
    }

    @isTest
    static void Test_FundGroupingTrigger(){
        CT_PE__Fund_Vehicle__c f = new CT_PE__Fund_Vehicle__c(Name='Test Fund');
        insert f;
        Fund_Group__c fg = new Fund_Group__c();
        insert fg;
        
        Fund_Group__c fg1 = new Fund_Group__c();
        insert fg1;
        
        insert new Fund_Grouping__c(Fund__c=f.Id, Fund_Group__c=fg1.Id);
    }
}