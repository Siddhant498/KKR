/**
* @description To update the Client Segmentation field on the Account object
* @author      Ness Digital Engineering
* @CreatedDate Feb 07, 2025
* @UserStory   KS1-3062 
* @version     1.0
* Change Log:
* Date        Author      Description
* ----------  ----------  ---------------------------------------------------
* Feb 07, 2025  Ness        Initial version
* Jun 04, 2025  Ness        KS1-3732: Added condition to check for Description field
*                            to set Client Segmentation value to Not Applicable
*/
public with sharing class KCS_CompanyClientSegmentationBatch implements Database.Batchable<sObject>, Schedulable {
    public String query;
    public Set<string> accountIdSet = new Set<string>();
    
    /**
* @description Constructor
*/
    public KCS_CompanyClientSegmentationBatch() {
        DateTime last24Hours = System.now().addHours(-24); // last 24 hours date time stamp
     
        for(CT_PE__Finaccount_Transaction__c tran : [SELECT CT_PE__Finaccount__c,CT_PE__Finaccount__r.CT_PE__Account__c,CT_PE__Finaccount__r.CT_PE__Account__r.AssociatedEmployee_Shadow__c FROM CT_PE__Finaccount_Transaction__c WHERE LastModifiedDate >= :last24Hours AND CT_PE__Finaccount__r.CT_PE__Account__r.RecordType.DeveloperName = 'CKA' AND CT_PE__Finaccount__r.CT_PE__Account__r.KCS_Client_Segmentation_Override__c = FALSE WITH SECURITY_ENFORCED]) {
            if(tran.CT_PE__Finaccount__r.CT_PE__Account__r.AssociatedEmployee_Shadow__c == null) {
                accountIdSet.add(tran.CT_PE__Finaccount__r.CT_PE__Account__c);
            }
        }
    }
    /**
* @description Batch START method
* @param bc 
* @return  `Database.QueryLocator`
*/
    public Database.QueryLocator start(Database.BatchableContext bc){
        String query = 'SELECT Id,Name, CPGC_Client_Segmentation__c, Total_Subscription_Amount__c, CPGC_Institution_Type__c, Description, CreatedDate FROM Account WHERE (KCS_Client_Segmentation_Override__c = false AND RecordType.Name = \'CKA\' AND AssociatedEmployee_Shadow__c = null) OR ID IN : accountIdSet WITH SECURITY_ENFORCED';
        return Database.getQueryLocator(query);
    }
    
    /**
* @description Batch EXECUTE method
* @param bc 
* @param companyList 
*/
    public void execute(Database.BatchableContext bc, List<Account> companyList){ // NOPMD
        Datetime last24HoursTime = System.now().addHours(-24);
        String oldValue; // Client Segmentation Value
        List<Account> accountsToBeUpdated = new List<Account>();
        for(Account acc : companyList) {
            oldValue = acc.CPGC_Client_Segmentation__c;
            if( acc.CreatedDate >= last24HoursTime && (acc.CPGC_Institution_Type__c == '104027' || acc.CPGC_Institution_Type__c == '109261' || ( String.isNotBlank(acc.Description) && acc.Description.contains(System.Label.KCS_SOURCEMARKETHUB)  && acc.Total_Subscription_Amount__c == 0))) { // 104027 (Consultant Company), 109261 (Placement Ageent) // Added condition as per KS1-3732
                acc.CPGC_Client_Segmentation__c = '100553';} // 	Not Applicable
            //Classify Based on Total Commitment
            else{ 
                if( acc.Total_Subscription_Amount__c == 0 && acc.CreatedDate >= last24HoursTime) {
                    acc.CPGC_Client_Segmentation__c = '104'; // Prospect
                } else if (acc.Total_Subscription_Amount__c > 0 && acc.Total_Subscription_Amount__c <= 100000000 && accountIdSet.contains(acc.Id)) {
                    acc.CPGC_Client_Segmentation__c = '100547'; // 	Silver LP/Client
                } else if(acc.Total_Subscription_Amount__c > 100000000 && acc.Total_Subscription_Amount__c <= 500000000 && accountIdSet.contains(acc.Id)) {  
                    acc.CPGC_Client_Segmentation__c = '102'; // Gold LP/Client
                } else if (acc.Total_Subscription_Amount__c > 500000000 && accountIdSet.contains(acc.Id)) {  
                    acc.CPGC_Client_Segmentation__c = '99'; // Platinum LP/Client
                } 
            }      
            if(oldValue != acc.CPGC_Client_Segmentation__c) {
                accountsToBeUpdated.add(acc);
            }
            oldValue = '';
        }
        try {
            if(!accountsToBeUpdated.isEmpty() && Schema.sObjectType.Account.isupdateable()) {
                update accountsToBeUpdated;
            }
        } catch(Exception ex) {
            KCSExceptionHandler.logException(ex,'KCS_CompanyClientSegmentationBatch','Apex Controller');
        }
        
    }
    
    /**
* @description Batch FINISH method
* @param bc 
*/
    public void finish(Database.BatchableContext bc){
        System.debug('KCS_CompanyClientSegmentationBatch: Batch Job has finished');
    }
    
    /**
* @description Schedulable class method
* @param sc 
*/
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new KCS_CompanyClientSegmentationBatch(), 2000);
    }
}