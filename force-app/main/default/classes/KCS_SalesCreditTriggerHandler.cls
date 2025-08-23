/**
* @description Handler class for KCS_SalesCreditTrigger
* @author      (Ness Digital Engineering)
* @CreatedDate March 11, 2025
* @UserStory   KS1-3418 & KS1-3419 
*/
public with sharing class KCS_SalesCreditTriggerHandler {
    
    /**
	* @description To update the Count of RM & Territory on Sales Object	
	* @param salesCredit 
	*/
    public static void updateRMAndTerritory(List<Sales_Credit__c> salesCredit) {
        try{
            
            if(!salesCredit.isEmpty()){
                
                set<id> salesIds = new set<id>();
                
                for(Sales_Credit__c sc: salesCredit){
                    if(sc.Sales__c != null){
                        salesIds.add(sc.Sales__c);
                    }
                }
                
                Map<Id, Integer> rmCountMap = new Map<Id, Integer>();
                Map<Id, Integer> territoryCountMap = new Map<Id, Integer>();
                
                List<AggregateResult> results = [SELECT Sales__c, COUNT(Id) totalCount, COUNT(RM__c) countRM, COUNT(Territory__c) countTerritory from Sales_Credit__c 
                                                 WHERE Sales__c IN:salesIds AND Sales__r.CompositeKey__c LIKE 'INSTI_EPISODIC%' AND CompositeKey__c LIKE 'INSTI_EPISODIC%' WITH SECURITY_ENFORCED GROUP BY Sales__c];
                
                for(AggregateResult result : results){
                    rmCountMap.put((Id) result.get('Sales__c'), (Integer) result.get('countRM'));
                    territoryCountMap.put((Id) result.get('Sales__c'), (Integer) result.get('countTerritory'));
                }
                
                List<Sales__c> salesToUpdate = new List<Sales__c>();
                
                for(Id salesId : salesIds){
                    Integer countOfRM = rmCountMap.get(salesId) != null ? rmCountMap.get(salesId) : 0;
                    Integer countOfTerritory = territoryCountMap.get(salesId) != null ? territoryCountMap.get(salesId) : 0;
                    
                    salesToUpdate.add(new Sales__c(Id = salesId, KCS_Count_of_Credited_RM__c = countOfRM, KCS_Count_Of_Credited_Territory__c = countOfTerritory));
                }
                
                if(!salesToUpdate.isEmpty()){
                    update salesToUpdate;
                }
            }
            
        }catch(Exception ex){
            KCSExceptionHandler.logException(ex,'KCS_SalesCreditTriggerHandler','Apex Controller');
        }
    }
}