/**
 * @description Handler class for KCS_EventTrigger trigger
 * @author      (Ness Digital Engineering)
 * @CreatedDate Feb 25, 2025
 * @UserStory   KS1-3170 
 */
public with sharing class KCS_EventTriggerHandler {
    
    
    /**
     * @description To update the Last Interaction Date on Pipelines (Opportunities)
     * @param events 
     */
    public void updateRelatedPipelines(List<Event> events) {
        // Collect all the whatIds related to Opportunities/Pipelines
        Set<String> objIdSet = new Set<String>();
        Map<Id, Event> eventMap = new Map<Id, Event>(events);

        List<String>  objectList = System.Label.KCS_Last_Interaction_Objects != null ? System.Label.KCS_Last_Interaction_Objects.split(',') : new List<String>();
        
        // Query the Related record details of events based on WhatId 
       
        for(Event evtObj : events){
            if(evtObj.whatId != null && objectList.contains(String.valueOf(evtObj.whatId).substring(0,3)) ){
                objIdSet.add(evtObj.whatId);
            }
        }

        // Fetch all the KCS_Activity__c records related to the whatIds
        Map<String, Event> latestEventmap = new Map<String, Event>();                                   // Map of record Ids and the latest events related to the pipeline
        DateTime currentDateTime = System.now();                                                        // Used to compare the ActivityDateTime of the events
        List<Account> accountsToBeUpdated = new List<Account>();
        List<Opportunity> opportunitiesToBeUpdated = new List<Opportunity>();
        if(objIdSet.size() > 0){
            List<Account> accList = new List<Account>();
            accList = [SELECT Id, KCS_Last_Interaction_Date__c, (SELECT Id, ActivityDateTime, WhatId, Activity_Extension__c, What.RecordType.DeveloperName FROM Events WHERE ActivityDateTime <= :currentDateTime AND Activity_Extension__c != null ORDER By ActivityDateTime DESC LIMIT 1) FROM Account WHERE ID IN : objIdSet AND RecordType.Name = 'CKA'];
            System.debug(' !!!! accList :::: '+accList.size());
            for(Account acc : accList) {
                if(acc.events.size() > 0) {
                    acc.KCS_Last_Interaction_Date__c = acc.events[0].ActivityDateTime;
                } else {
                    acc.KCS_Last_Interaction_Date__c = null;
                }
                accountsToBeUpdated.add(acc);
            }

            // update the records Companies
            if(!accountsToBeUpdated.isEmpty() && Schema.sObjectType.Account.isUpdateable()) {
                List<Database.SaveResult> result = Database.update(accountsToBeUpdated,false);
                
                // Iterate through each returned result
                for (Database.SaveResult sr : result) {
                    if (sr.isSuccess()) {
                        // Operation was successful, so get the ID of the record that was processed
                        System.debug('Successfully updated record: record ID: ' + sr.getId());
                    }
                    else {
                        // Operation failed, so get all errors                
                        for(Database.Error err : sr.getErrors()) {
                            String returnValue = err.getStatusCode() + ': ' + err.getMessage();
                            KCSExceptionHandler.logException(returnValue,'KCS_EventTriggerHandler','Apex Controller', String.valueOf(sr.getId()));
                        }
                    }
                }
            }
            
            List<Opportunity> oppList = [SELECT Id, KCS_Last_Interaction_Date__c, (SELECT Id, ActivityDateTime, WhatId, Activity_Extension__c, What.RecordType.DeveloperName FROM Events WHERE ActivityDateTime <= :currentDateTime AND Activity_Extension__c != null ORDER By ActivityDateTime DESC LIMIT 1) FROM Opportunity WHERE ID IN : objIdSet AND (RecordType.DeveloperName = 'KCS_Investor' OR RecordType.DeveloperName = 'KCS_Consultant')];
            // System.debug(' !!!! oppList :::: '+oppList.size());
            for(Opportunity opp : oppList) {
                if(opp.events.size() > 0) {
                    opp.KCS_Last_Interaction_Date__c = opp.events[0].ActivityDateTime;
                    
                } else {
                    opp.KCS_Last_Interaction_Date__c = null;
                }
                opportunitiesToBeUpdated.add(opp);
            }

            // update the records Companies
            if(!opportunitiesToBeUpdated.isEmpty() && Schema.sObjectType.Opportunity.isUpdateable()) {
                
                List<Database.SaveResult> result = Database.update(opportunitiesToBeUpdated,false);
                
                // Iterate through each returned result
                for (Database.SaveResult sr : result) {
                    if (sr.isSuccess()) {
                        // Operation was successful, so get the ID of the record that was processed
                        System.debug('Successfully updated record: record ID: ' + sr.getId());
                    }
                    else {
                        // Operation failed, so get all errors                
                        for(Database.Error err : sr.getErrors()) {
                            String returnValue = err.getStatusCode() + ': ' + err.getMessage();
                            KCSExceptionHandler.logException(returnValue,'KCS_EventTriggerHandler','Apex Controller', String.valueOf(sr.getId()));
                        }
                    }
                }
            }
            
        }
    }

   
}