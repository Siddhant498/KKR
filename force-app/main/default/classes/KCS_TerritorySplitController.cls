/**
 * @UserStory    KS1-3068 - Update Territory Split action
 * @CreatedDate  04 Feb 2025 
 * @Author       Shital Chavan
 * @description  Apex controller for managing Pipeline Territory Split in Lightning Web Components.
                 Provides methods to fetch, save, and delete Territory Splits associated with a specific Pipeline.
 */

public with sharing class KCS_TerritorySplitController {

   /**
    * @description Fetches Pipeline Territory Splits associated with a specific Pipeline(opportunity)
    * @param opportunityId
    */
    @AuraEnabled(cacheable=true)
    public static List<Pipeline_Regional_Split__c> fetchTerritorySplit(Id opportunityId) {
        try {
            return [SELECT Id, Sales_Channel__c, Territory__c, Pipeline__c FROM Pipeline_Regional_Split__c WHERE Pipeline__c = :opportunityId WITH SECURITY_ENFORCED];
        } catch (Exception e) {
            KCSExceptionHandler.logException(e, 'KCS_TerritorySplitController', 'Apex Controller');
            return new List<Pipeline_Regional_Split__c>();
        }
    }
    
   /**
    * @description Based on pipeline(opportunity) Id and list of Territory Splits, fetches the list of existing Territory Splits 
      and compares it with the list of new Territory Splits and Avoid dublication. Update the credited territory field on pipeline with respective insertion and deletion of the territory split records 
    * @param opportunityId
    * @param territorySplits
    */
    @AuraEnabled
    public static boolean saveTerritorySplit(Id opportunityId, List<Pipeline_Regional_Split__c> territorySplits) {
        boolean isDuplicate = false;
        try {
            List<Pipeline_Regional_Split__c> existingTerritorySplits = fetchTerritorySplit(opportunityId);
            List<Pipeline_Regional_Split__c> territoryListToDelete = new List<Pipeline_Regional_Split__c>();
            List<Pipeline_Regional_Split__c> territoryListToInsert = new List<Pipeline_Regional_Split__c>();

            Map<Id, Pipeline_Regional_Split__c> existingTerritoryMap = new Map<Id, Pipeline_Regional_Split__c>();
            List<String> territorylist = new List<String>();
            List<String> finalTerritory = new List<String>();
        
            for(Pipeline_Regional_Split__c existingTerritory : existingTerritorySplits) {
                existingTerritoryMap.put(existingTerritory.Id, existingTerritory);
                finalTerritory.add(existingTerritory.Sales_Channel__c + ';' + existingTerritory.Territory__c);
            }
            
            for(Pipeline_Regional_Split__c territorySplit : territorySplits) {
                String concatenateTerritorySplit = territorySplit.Sales_Channel__c + ';' + territorySplit.Territory__c;
                if((!existingTerritoryMap.containsKey(territorySplit.Id)) && territorySplit.Pipeline__c == opportunityId && finalTerritory.contains(concatenateTerritorySplit)) {
                    isDuplicate = true;
                }else if((!existingTerritoryMap.containsKey(territorySplit.Id)) && territorySplit.Pipeline__c == opportunityId && !finalTerritory.contains(concatenateTerritorySplit)) {
                    territoryListToInsert.add(territorySplit);
                    territorylist.add(territorySplit.Territory__c);
                    isDuplicate = false;
                } 
            }
            
            if(!territoryListToDelete.isEmpty()) {
                delete territoryListToDelete;
            }

            if(!territoryListToInsert.isEmpty()) {
                insert territoryListToInsert;   
            }

        } catch (Exception e) {
            KCSExceptionHandler.logException(e, 'KCS_TerritorySplitController', 'Apex Controller');
        }
        return isDuplicate;
    }

  /**
   * @description Based on Territory Split Ids, deletes the corresponding Territory Splits
   * @param territorySplitIds
   */
    @AuraEnabled
    public static void deleteTerritorySplit(List<Id> territorySplitIds) {
        try {
            List<Pipeline_Regional_Split__c> territoryListToDelete = [SELECT Id,Territory__c,Pipeline__c FROM Pipeline_Regional_Split__c WHERE Id IN :territorySplitIds WITH SECURITY_ENFORCED];
            delete territoryListToDelete;     
        } catch (Exception e) {
            KCSExceptionHandler.logException(e, 'KCS_TerritorySplitController', 'Apex Controller');
        }
    }
}