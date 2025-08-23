public class RealEstateEquityBatch implements Database.Batchable<sObject>, Database.Stateful {
    
    public Integer recordsProcessed = 0;
    
    public Database.QueryLocator start(Database.BatchableContext BC) {
        // Include CreatedDate in the query
        return Database.getQueryLocator('SELECT Id, Deal__c, REE_IC_Approvers__c, REE_IC_Rejectors__c, CreatedDate FROM CT_PE__Activity__c WHERE Deal__c != null');
    }
    
    public void execute(Database.BatchableContext BC, List<CT_PE__Activity__c> activities) {
        // First filter activities that have non-empty approvers or rejectors
        List<CT_PE__Activity__c> validActivities = new List<CT_PE__Activity__c>();
        for(CT_PE__Activity__c activity : activities) {
            if(String.isNotBlank(activity.REE_IC_Approvers__c) || 
               String.isNotBlank(activity.REE_IC_Rejectors__c)) {
                validActivities.add(activity);
            }
        }
        
        if(validActivities.isEmpty()) return;
        
        // Map to store the most recent activity for each project
        Map<Id, CT_PE__Activity__c> latestActivityByProject = new Map<Id, CT_PE__Activity__c>();
        
        // Find the most recent activity for each project
        for(CT_PE__Activity__c activity : validActivities) {
            if(!latestActivityByProject.containsKey(activity.Deal__c) || 
               activity.CreatedDate > latestActivityByProject.get(activity.Deal__c).CreatedDate) {
                latestActivityByProject.put(activity.Deal__c, activity);
            }
        }
        
        recordsProcessed += latestActivityByProject.size();
        
        Set<Id> projectIds = latestActivityByProject.keySet();
        
        Map<Id, CT_PE__Project__c> projectMap = new Map<Id, CT_PE__Project__c>([
            SELECT Id, Deal_Aux__c FROM CT_PE__Project__c 
            WHERE Id IN :projectIds AND Deal_Aux__c != null
        ]);
        
        Map<Id, Deal_Aux__c> dealsToUpdate = new Map<Id, Deal_Aux__c>();
        
        for(Id projectId : latestActivityByProject.keySet()) {
            CT_PE__Activity__c latestActivity = latestActivityByProject.get(projectId);
            
            if(projectMap.containsKey(projectId) && 
               projectMap.get(projectId).Deal_Aux__c != null) {
                
                dealsToUpdate.put(
                    projectMap.get(projectId).Deal_Aux__c,
                    new Deal_Aux__c(
                        Id = projectMap.get(projectId).Deal_Aux__c,
                        REE_IC_Approvers__c = latestActivity.REE_IC_Approvers__c,
                        REE_IC_Rejectors__c = latestActivity.REE_IC_Rejectors__c
                    )
                );
            }
        }
        
        if(!dealsToUpdate.isEmpty()) {
            try {
                update dealsToUpdate.values();
            } catch(Exception e) {
                System.debug('Error updating Deal_Aux__c records: ' + e.getMessage());
            }
        }
    }
    
    public void finish(Database.BatchableContext BC) {
        System.debug('Total records processed: ' + recordsProcessed);
    }
}