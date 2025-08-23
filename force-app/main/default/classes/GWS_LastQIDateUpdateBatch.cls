/*********************************************************************************************
* @description       : Batch class to compare and update latest interaction date on Contact and Wealth Team. 
* 
* Test Class: GWS_LastQIDateUpdateBatch
* 
* Modifications Log
* Date         Modified by       Modification     JIRA
* 08-05-2025   Ness Team         Bhargava Ram	
* 24-07-2025   Ness Team         Reena Saxena     #4398
*/

public without sharing class  GWS_LastQIDateUpdateBatch implements Database.Batchable<SObject>, Database.Stateful,Schedulable {
    
    public String query;
    public Database.QueryLocator start(Database.BatchableContext BC) {
        
        // Query all Contacts along with their wealth Id
        Integer offsetHr = -Integer.valueof(Label.GWS_ContactInteractionDateUpdate); //To update offset of -1hr
        DateTime lastModifiedDate = System.now().addHours(offsetHr); 
        
        query = 'SELECT Id,Wealth_Team__c ,Last_Quality_Interaction_Date__c FROM Contact WHERE  LastModifiedDate >= :lastModifiedDate AND Wealth_Team__c!=null AND Last_Quality_Interaction_Date__c!=null';
        return Database.getQueryLocator(query);
        
    }
    
    public void execute(Database.BatchableContext BC, List<Contact> scope) {
        // Map to store the latest date for each Wealth record
        Map<Id, Date> wealthLatestDateMap = new Map<Id, Date>();
        
        // Iterate over the Contacts to find the latest date for each Account
        Set<Id> weathids=new Set<Id>();
        
        for (Contact contact : scope) 
        {
            if(contact.Wealth_Team__c!=null)
            {
                weathids.add(contact.Wealth_Team__c);
            }
        }
        System.debug('weathids: ' + weathids );  
        // Define the current date
        Date today = Date.today();
        
        // SOQL query to get the latest date that is not in the future
        List<AggregateResult> results = [
            //Wealth_Team__c
            //Last_Quality_Interaction__c
            SELECT MAX(Last_Quality_Interaction_Date__c) latestDate, Wealth_Team__c wtid
            FROM Contact
            WHERE Last_Quality_Interaction_Date__c <= :today
            AND Wealth_Team__c =:weathids
            //Wealth_Team__c
            GROUP BY Wealth_Team__c
            //HAVING MAX(Last_Quality_Interaction_Date__c) <= :lastModifiedDate
            
        ];
        
        // Iterate through the results
        for (AggregateResult ar : results) {
            Date latestDate = (Date) ar.get('latestDate');
            Id wtrecid = (Id) ar.get('wtid');
            // Process the results as needed
            if(wtrecid!=null)
            {
                
                wealthLatestDateMap.put(wtrecid,latestDate);
            }
           //System.debug('Latest Date: ' + latestDate + ', Record wtrecid: ' + wtrecid);
        }
        
        // List to hold Wealth_Team__c to update
        List<Wealth_Team__c> WealthrecorsToUpdate = new List<Wealth_Team__c>();
        List<Contact> contactRecordsToBeUpdate = new List<Contact>();
        
        // update the GWS_Last_Team_quality_Interaction_Date__c field
        for (Wealth_Team__c welthIdrec : [select id,Name,GWS_Last_Team_quality_Interaction_Date__c from Wealth_Team__c where Id IN:wealthLatestDateMap.keySet()] ) {
            
            if(welthIdrec.GWS_Last_Team_quality_Interaction_Date__c != wealthLatestDateMap.get(welthIdrec.id))
            {
                
                Wealth_Team__c welthrec = new Wealth_Team__c(Id = welthIdrec.Id,GWS_Last_Team_quality_Interaction_Date__c = wealthLatestDateMap.get(welthIdrec.Id));
                // system.debug('WealthrecorsToUpdate welthrec'+welthIdrec.Id);
                WealthrecorsToUpdate.add(welthrec);
            }
            
        }
        
        // update the Last_Team_QI_Interaction_Date__c field
        for(Contact contactRecord : [select id,Name,Last_Team_QI_Interaction_Date__c,Wealth_Team__c from contact where Wealth_Team__c IN:weathids]){
            if(contactRecord.Last_Team_QI_Interaction_Date__c != wealthLatestDateMap.get(contactRecord.Wealth_Team__c)){
                Contact contact = new Contact(Id = contactRecord.Id, Last_Team_QI_Interaction_Date__c = wealthLatestDateMap.get(contactRecord.Wealth_Team__c));
                contactRecordsToBeUpdate.add(contact);
            }
        }
        
        
        // Update Wealth_Team__c
        if (!WealthrecorsToUpdate.isEmpty()) {
            //system.debug('WealthrecorsToUpdate'+WealthrecorsToUpdate);
            //system.debug('WealthrecorsToUpdate size'+WealthrecorsToUpdate.size());
            update WealthrecorsToUpdate;
        }
        
        // Update Contact
        if(!contactRecordsToBeUpdate.isEmpty()){
            update contactRecordsToBeUpdate;
        }
        
    }
    
    public void finish(Database.BatchableContext BC) {
        // Any post-processing can be done here
    }
    
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new GWS_LastQIDateUpdateBatch(), 200);
    }
}