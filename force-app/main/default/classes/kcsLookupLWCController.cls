public with sharing class kcsLookupLWCController {
    
    @AuraEnabled(cacheable=true)
    public static List<SObject> getRelatedRecords(String objectType, String recordId, String searchKey, String consultantRecordId) {
        
        List<SObject> results = new List<SObject>();
        
        if (objectType == 'Contact') {
            if (recordId == null) {
            return new List<SObject>(); // Return an empty list instead of null
            }
            Set<Id> AccIDList = new Set<Id>();
            AccIDList.add(recordId);
            if(consultantRecordId != ''){
                AccIDList.add(consultantRecordId);
            }
            Set<Id> AccContLis = new Set<Id>();
            for (AccountContactRelation AccCon : [SELECT ContactId FROM AccountContactRelation WHERE AccountId = :recordId]) {
                AccContLis.add(AccCon.ContactId);
            }

            results = [
                SELECT Id, Name, FirstName, LastName, Email, AccountId
                FROM Contact
                WHERE (AccountId IN :AccIDList OR Id IN :AccContLis)
                AND (RecordType_Short_Name__c = 'CPG' OR RecordType_Short_Name__c = 'External' OR RecordType.Name = 'FA Contact')
                AND (NAME LIKE :('%' + searchKey + '%'))
            ];

        } else if (objectType == 'Account') {
            system.debug('searchKey: '+searchKey);
            results = [
                SELECT Id, Name,Commonly_Known_As__c
                FROM Account
                WHERE Name LIKE :('%' + searchKey + '%') or Commonly_Known_As__c LIKE :('%' + searchKey + '%')
            ];
        } else if(objectType == 'ConsultantPipelineAccount'){
            results = [
                SELECT Id, Name,Commonly_Known_As__c
                FROM Account
                WHERE (CPGC_Institution_Type__c = '104027' OR CPGC_Institution_Type__c = '109261') and (Name LIKE :('%' + searchKey + '%') or Commonly_Known_As__c LIKE :('%' + searchKey + '%'))
            ]; // KS1-3732 04/06/2025 : Added condition to check for Institution Type of Placement Agent
        }
        else if (objectType == 'Product') {
            results = [
                SELECT Id, Name,KCS_AKA_Name_s__c
                FROM KCS_Fund_Product__c
                WHERE Name LIKE :('%' + searchKey + '%') or KCS_AKA_Name_s__c LIKE :('%' + searchKey + '%')
            ];
        }else if (objectType == 'ConsultantAccount') {
            system.debug('searchKey: '+searchKey);
            results = [
                SELECT Id, Name,Commonly_Known_As__c
                FROM Account
               
                //  Added CPGC_Institution_Type__c to the WHERE clause as per KS1-3732 17/04/2025  
                 WHERE (Name LIKE :('%' + searchKey + '%') or Commonly_Known_As__c LIKE :('%' + searchKey + '%')) AND (CPGC_Institution_Type__c = '104027' OR CPGC_Institution_Type__c = '109261')

            ];
        }
        else if(objectType == 'KCS Product Close Date'){
            results = [
                SELECT Id, Name from KCS_Product_Close_Dates__c where KCS_Product__c = :recordId
            ];
        }
        System.debug('results: '+results);
        return results; // Return the collected results
        }

    @AuraEnabled(cacheable=true)
    public static sObject getRecordById(String sObjectId,String objType) {
        system.debug('objType'+objType);
        if(objType == 'Account' || objType == 'ConsultantAccount' || objType == 'ConsultantPipelineAccount'){
            return [SELECT Id, Name FROM Account WHERE Id = :sObjectId];
        }else if(objType == 'Product'){
            return [SELECT Id, Name FROM KCS_fund_Product__c WHERE Id = :sObjectId];
        }else if(objType == 'KCS Product Close Date'){
            return [SELECT Id, Name FROM KCS_Product_Close_Dates__c WHERE Id = :sObjectId];
        }else{
            return [SELECT Id, Name FROM Contact WHERE Id = :sObjectId];
        }
    }

    //ks1-3992 Added method to get solution enabled product Ids
    @AuraEnabled(cacheable=true)
    public static List<String> getSolutionEnabledProducts(){
        List<String> solutionEnabledProductIds = new List<String>();
        Map<String, Solutions_Enabled_Products__mdt> productIds = Solutions_Enabled_Products__mdt.getAll();
        for(Solutions_Enabled_Products__mdt solutionEnabledProductId : productIds.values()){
            solutionEnabledProductIds.add(solutionEnabledProductId.Product_Id__c);
        }
        return solutionEnabledProductIds;
    }
}