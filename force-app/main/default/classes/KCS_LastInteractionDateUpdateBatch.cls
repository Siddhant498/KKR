/**
 * @description To update the Last Interaction Date on Pipelines( Opportunity)
 * @author      Ness Digital Engineering
 * @CreatedDate Feb 25, 2025
 * @UserStory   KS1-3170 
 */
public with sharing class KCS_LastInteractionDateUpdateBatch implements Database.Batchable<sObject>, Schedulable{
    
    public String query;
   
    /**
     * @description START Method for batch 
     * @param BC 
     * @return  `Database.QueryLocator`
     */
    public Database.QueryLocator start(Database.BatchableContext BC){
        
        query = 'SELECT Id, Activity_Extension__c, WhatId FROM Event WHERE ActivityDateTime = LAST_N_DAYS:1 AND WhatId != null WITH SECURITY_ENFORCED';

        return Database.getQueryLocator(query);
    }
    
    /**
     * @description     ExECUTE Method for batch
     * @param BC 
     * @param kavList 
     */
    public void execute(Database.BatchableContext BC, List<Event> eventList){
        
       try {
            KCS_EventTriggerHandler handler = new KCS_EventTriggerHandler();
            handler.updateRelatedPipelines(eventList);
       } catch(Exception ex) {
            KCSExceptionHandler.logException(ex,'KCS_LastInteractionDateUpdateBatch','Apex Controller');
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
        Database.executeBatch(new KCS_LastInteractionDateUpdateBatch(), 200);
    }
}