public with sharing class RealEstateEquityHomeController {
    @AuraEnabled(cacheable=true)
    public static List<CT_PE__Activity__c> getAllRealEstateEquityRecords() {
        try {
            return [
                SELECT Id,
                       Deal__c,
                       Deal__r.CitySta__c,
                       Deal__r.Name,
                       Deal__r.DT_RE__c,
                       Deal__r.Deal_Team_Initials__c,
                       Deal__r.RecordType.Name,
                       REE_IC_Approvers__c,
                       REE_IC_Rejectors__c,
                       Created_Date__c,
                       IC__c
                FROM CT_PE__Activity__c
                WHERE (Deal__r.RecordType.Name = 'Real Estate Equity V2' 
                      OR Deal__r.RecordType.Name = 'Platform Deal')
                AND IC__c IN ('US Regional Real Estate IC', 'Global Real Estate IC')
                ORDER BY Deal__r.Name ASC
            ];
        } catch (Exception e) {
            System.debug('Error fetching records: ' + e.getMessage());
            throw new AuraHandledException('Error fetching records: ' + e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<Contact> getApproverContacts(Id activityRecordId) {
        try {
            // Get the IC type from the Activity
            CT_PE__Activity__c activity = [
                SELECT IC__c 
                FROM CT_PE__Activity__c 
                WHERE Id = :activityRecordId 
                LIMIT 1
            ];

            if (activity == null || String.isBlank(activity.IC__c)) {
                return new List<Contact>();
            }

            // Query contacts where their REE_IC_Approver_Indicator__c matches the IC type
            List<Contact> approvers = [
                SELECT Id, Name, REE_IC_Approver_Indicator__c
                FROM Contact
                WHERE RecordType.Name = 'Internal Contact'
                AND REE_IC_Approver_Indicator__c INCLUDES (:activity.IC__c)
                ORDER BY Name ASC
            ];

            return approvers;
        } catch (Exception e) {
            System.debug('Error fetching approvers: ' + e.getMessage());
            throw new AuraHandledException('Error fetching approvers: ' + e.getMessage());
        }
    }
}