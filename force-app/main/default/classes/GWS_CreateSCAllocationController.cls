/**
 * @UserStory    PLUS-3758- Bulk Add RM Coverage to Companies
 * @CreatedDate  22 April 2025 
 * @Author       Shital Chavan
 * @description  Apex controller for Inserting Sales Credit Allocation records.
                 Provides methods to Fetch, Insert Sales Credit Allocation records .
*/

public with sharing class GWS_CreateSCAllocationController {
    
    // @description         : Method to fetch the sales credit allocation records based on the company, product and currency.
    @AuraEnabled
    public static List<GWS_Sales_Credit_Allocation_Rules__c> fetchSCAllocations(String companyId, String productId, String currencyCode) {
        List<GWS_Sales_Credit_Allocation_Rules__c> scAllocations = new List<GWS_Sales_Credit_Allocation_Rules__c>();
        try {
            // Query to get the sales credit allocation records for the given company, product and currency
            scAllocations  = [SELECT Id, Name, GWS_Company_ID__c, GWS_Product__c, GWS_RM__c,GWS_RM__r.Name, GWS_RM_Percent__c, GWS_Rule_Type__c, GWS_Sales_Channel__c, GWS_Territory__c, GWS_Territory_Percent__c, CurrencyIsoCode, LastModifiedBy.Name, LastModifiedById, LastModifiedDate FROM GWS_Sales_Credit_Allocation_Rules__c WHERE GWS_Company_ID__c = :companyId AND GWS_Product__c = :productId AND CurrencyIsoCode = :currencyCode WITH SECURITY_ENFORCED ORDER BY CreatedDate ASC];
        } catch (Exception e) {
            KCSExceptionHandler.logException(e, 'GWS_CreateSCAllocationController', 'Apex Controller');
            throw new AuraHandledException(e.getMessage());
        }
        return scAllocations;
    }
 
    /**
     * @description         : Method to validate the sales credit allocation records based on the company, product and currency. The RM % and Territory % should not be greater than 100, grouped by company, product and currency.
     * @param scAllocations List<GWS_Sales_Credit_Allocation_Rules__c>
     * @return void
     * @exception 
     */
    @AuraEnabled
    public static Boolean validateSCAllocationRecords(String scAllocationsString ) {
        
        Boolean isValid = true;
        List<GWS_Sales_Credit_Allocation_Rules__c> scAllocations = new List<GWS_Sales_Credit_Allocation_Rules__c>();

        // Deserialize the JSON string into a list of GWS_Sales_Credit_Allocation_Rules__c objects
        if (String.isNotBlank(scAllocationsString)) {
            scAllocations = (List<GWS_Sales_Credit_Allocation_Rules__c>) JSON.deserialize(scAllocationsString, List<GWS_Sales_Credit_Allocation_Rules__c>.class);
        }

        // Check if the list is empty
        if (scAllocations == null || scAllocations.isEmpty()) {
            throw new AuraHandledException('No records to validate.');
        }

        Set<String> allKeySet = new Set<String>();
        Map<String, Decimal> rmPercentages = new Map<String, Decimal>();
        Map<String, Decimal> territoryPercentages = new Map<String, Decimal>();

        for (GWS_Sales_Credit_Allocation_Rules__c scAllocation : scAllocations) {
            
            String key = scAllocation.GWS_Company_ID__c + '-' + scAllocation.GWS_Product__c + '-' + scAllocation.CurrencyIsoCode;
            allKeySet.add(key);
            if (!rmPercentages.containsKey(key) && scAllocation.GWS_Rule_Type__c == 'RM') {
                rmPercentages.put(key, 0);
            }

            if (!territoryPercentages.containsKey(key) && scAllocation.GWS_Rule_Type__c == 'Territory') {
                territoryPercentages.put(key, 0);
            }

            if(scAllocation.GWS_Rule_Type__c == 'RM' && (scAllocation.GWS_RM_Percent__c != null && scAllocation.GWS_RM_Percent__c > 0)) {
                rmPercentages.put(key, rmPercentages.get(key) + scAllocation.GWS_RM_Percent__c);
            } else if(scAllocation.GWS_Rule_Type__c == 'Territory' && (scAllocation.GWS_Territory_Percent__c != null && scAllocation.GWS_Territory_Percent__c > 0)) {
                territoryPercentages.put(key, territoryPercentages.get(key) + scAllocation.GWS_Territory_Percent__c);
            }
        }

        // Check if the RM % and Territory % are not equals to 99.99% or 100%


        for (String key : allKeySet) {
            if ((rmPercentages.containsKey(key) && rmPercentages.get(key) < 99.99)
                || (territoryPercentages.containsKey(key) && (territoryPercentages.get(key) != 100 && territoryPercentages.get(key) != 99.99))) {
                System.debug(' !!!! rmPercentages.get(key) :::: ' + rmPercentages.get(key) + ' !!!! territoryPercentages.get(key) :::: ' + territoryPercentages.get(key));
                isValid = false;
                throw new AuraHandledException('You have existing records that must be edited or removed first so that the total is 100%.');
            }
        }
        return isValid;
    }

    /**
     * @description             Method to upsert GWS_Sales_Credit_Allocation_Rules__c list
     * @param scAllocationsString 
     * @return Boolean
     */
    @AuraEnabled
    public static Boolean upsertSCAllocationList(String scAllocationsString) {
        Boolean isSuccess = false;
        List<GWS_Sales_Credit_Allocation_Rules__c> scAllocations = new List<GWS_Sales_Credit_Allocation_Rules__c>();

        // Deserialize the JSON string into a list of GWS_Sales_Credit_Allocation_Rules__c objects
        if (String.isNotBlank(scAllocationsString)) {
            scAllocations = (List<GWS_Sales_Credit_Allocation_Rules__c>) JSON.deserialize(scAllocationsString, List<GWS_Sales_Credit_Allocation_Rules__c>.class);
        }

        if(scAllocations.size() > 0 && Schema.sObjectType.GWS_Sales_Credit_Allocation_Rules__c.isCreateable()) {
            // All records are valid and can be inserted
            try {
                // Insert & Update the sales credit allocation records
                upsert scAllocations;
                isSuccess = true;
            } catch (Exception e) {
                isSuccess = false;
                KCSExceptionHandler.logException(e, 'GWS_CreateSCAllocationController', 'Apex Controller');
            }
        }
        return isSuccess;
    }

    /**
     * @description         : Method to delete the sales credit allocation record.
     * @param scAllocations GWS_Sales_Credit_Allocation_Rules__c
     * @return void
     * @exception 
     */
    @AuraEnabled
    public static void deleteSCAllocation(List<String> scAllocationIdList) {
        try {
            if (scAllocationIdList != null && Schema.sObjectType.GWS_Sales_Credit_Allocation_Rules__c.isDeletable()) {
                // Query to get the sales credit allocation record
                GWS_Sales_Credit_Allocation_Rules__c scAllocation = [SELECT Id FROM GWS_Sales_Credit_Allocation_Rules__c WHERE Id IN :scAllocationIdList WITH SECURITY_ENFORCED LIMIT 1 ];

                // Delete the sales credit allocation record
                delete scAllocation;
            }
        } catch (Exception e) {
            // Handle DML exception
            KCSExceptionHandler.logException(e, 'GWS_CreateSCAllocationController', 'Apex Controller');
            throw new AuraHandledException('Error deleting record: ' + e.getMessage());
        }
    }

    /**
     * @description         : Method to fetch sales credit allocation record based on the scaRecordId.
     * @return GWS_Sales_Credit_Allocation_Rules__c
     * @exception 
     */
    @AuraEnabled
    public static List<GWS_Sales_Credit_Allocation_Rules__c> fetchSCAllocationRecord(String scaRecordId) {
        List<GWS_Sales_Credit_Allocation_Rules__c> scAllocationList = new List<GWS_Sales_Credit_Allocation_Rules__c>();
        try {
            if (scaRecordId != null) {
                // Query to get the sales credit allocation record
                scAllocationList = [SELECT Id, Name, GWS_Company_ID__c, GWS_Product__c, GWS_RM__c, GWS_RM_Percent__c, GWS_Rule_Type__c, GWS_Sales_Channel__c, GWS_Territory__c, GWS_Territory_Percent__c, CurrencyIsoCode FROM GWS_Sales_Credit_Allocation_Rules__c WHERE Id = :scaRecordId WITH SECURITY_ENFORCED ];
            }
        } catch (Exception e) {
            // Handle DML exception
            KCSExceptionHandler.logException(e, 'GWS_CreateSCAllocationController', 'Apex Controller');
            throw new AuraHandledException('Error fetching record: ' + e.getMessage());
        }
        return scAllocationList;
    }
}