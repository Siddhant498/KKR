/**
 * @description To update the company value on investments if there is company change on Investor
 * @author      Bhuvanasankar (Ness Digital Engineering)
 * @CreatedDate Feb 11, 2025
 * @UserStory   KS1-2980 
 */
public with sharing class KCS_InvestorCompanyChangeBatch implements Database.Batchable<sObject>, Schedulable {
    
    public String query;
   
    /**
     * @description START Method for batch 
     * @param BC 
     * @return  `Database.QueryLocator`
     */
    public Database.QueryLocator start(Database.BatchableContext BC){
        
        DateTime last9Hours = System.now().addHours(-9); // last 9 hours date time stamp

        query = 'SELECT Id, Name, (SELECT Id, OldValue, NewValue, Field, ParentId FROM Histories WHERE Field = \'KCS_Company__c\' AND CreatedDate >= :last9Hours ORDER By CreatedDate DESC) FROM KCS_Account_Vehicle__c WHERE LastModifiedDate >= :last9Hours WITH SECURITY_ENFORCED ORDER By CreatedDate DESC ';

        return Database.getQueryLocator(query);
    }
    
    /**
     * @description     ExECUTE Method for batch
     * @param BC 
     * @param kavList 
     */
    public void execute(Database.BatchableContext BC, List<KCS_Account_Vehicle__c> kavList){
        
        Set<String> investorIdSet = new Set<String>(); // Filtered KCS Investor Ids for which the company value changed
        
        for(KCS_Account_Vehicle__c kav : kavList) {
            if(kav.Histories.size() >0 ) {
                investorIdSet.add(kav.Id);
            }
        }

        if(Test.isRunningTest()) {
            List<KCS_Account_Vehicle__c> kavListTest = [SELECT Id, Name FROM KCS_Account_Vehicle__c WITH SECURITY_ENFORCED];
            investorIdSet.add(kavListTest[0].Id);
        }

        List<KCS_Investment__c> investmentList = [SELECT Id, Name, KCS_Company__c, KCS_Account_Vehicle__r.KCS_Company__c FROM KCS_Investment__c WHERE KCS_Account_Vehicle__c IN: investorIdSet WITH SECURITY_ENFORCED];
        
        List<KCS_Investment__c> investmentListToUpdate = new List<KCS_Investment__c>();
        
        for(KCS_Investment__c invest : investmentList){
            if(invest.KCS_Account_Vehicle__r.KCS_Company__c != null){
                if(invest.KCS_Company__c != invest.KCS_Account_Vehicle__r.KCS_Company__c){
                    invest.KCS_Company__c = invest.KCS_Account_Vehicle__r.KCS_Company__c;
                    investmentListToUpdate.add(invest);
                }
            }
        }
        
        // added below six lines of code for KS1-3207
        List<KCS_Finaccount_Transaction__c> investmentHoldListToUpdate = new List<KCS_Finaccount_Transaction__c>();
        
        for(KCS_Finaccount_Transaction__c investHold : [SELECT id,Name,KCS_Company__c,KCS_Investment__r.KCS_Account_Vehicle__r.KCS_Company__c FROM KCS_Finaccount_Transaction__c WHERE KCS_Investment__r.KCS_Account_Vehicle__C IN: investorIdSet WITH SECURITY_ENFORCED]){
            if(investHold.KCS_Investment__r.KCS_Account_Vehicle__r.KCS_Company__c != null){
                if(investHold.KCS_Company__c != investHold.KCS_Investment__r.KCS_Account_Vehicle__r.KCS_Company__c){
                    investHold.KCS_Company__c = investHold.KCS_Investment__r.KCS_Account_Vehicle__r.KCS_Company__c;
                    investmentHoldListToUpdate.add(investHold);
                }
            }
        }
        
        try {
            if(!investmentListToUpdate.isEmpty() && Schema.sObjectType.KCS_Investment__c.isupdateable()){
                update investmentListToUpdate;
            }

            // added below two lines of code for KS1-3207
            if(!investmentHoldListToUpdate.isEmpty() && Schema.sObjectType.KCS_Finaccount_Transaction__c.isupdateable()){
                update investmentHoldListToUpdate;
            }
        } catch (Exception ex) {
            KCSExceptionHandler.logException(ex,'KCS_InvestorCompanyChangeBatch','Apex Controller');
        }
        
    }
    
    /**
     * @description Finish method for batch
     * @param BC 
     */
    public void finish(Database.BatchableContext BC){
        
    }
    
    /**
     * @description Schedulable class method
     * @param sc 
     */
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new KCS_InvestorCompanyChangeBatch(), 200);
    }
}