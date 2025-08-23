public with sharing class RealEstateEquityController {
    @AuraEnabled(cacheable=true)
    public static List<CT_PE__Project__c> getRealEstateEquityRecordFromActivity(Id activityRecordId) {
        try {
            CT_PE__Activity__c activityRecord = [
                SELECT Deal__c,
                       Deal__r.Id,
                       Deal__r.CitySta__c,
                       Deal__r.Name,
                       Deal__r.DT_RE__c,
                       Deal__r.Deal_Team_Initials__c,
                       Deal__r.RecordType.Name,
                       Created_Date__c,
                       IC__c
                FROM CT_PE__Activity__c
                WHERE Id = :activityRecordId
                LIMIT 1
            ];
            System.debug('Activity Record: ' + activityRecord);
            
            // Check that the related Deal exists and matches the RecordType
            if(activityRecord.Deal__r != null && (activityRecord.Deal__r.RecordType.Name == 'Real Estate Equity V2' || activityRecord.Deal__r.RecordType.Name == 'Platform Deal')){
                return new List<CT_PE__Project__c>{ activityRecord.Deal__r };
            }
            return new List<CT_PE__Project__c>();
        } catch (Exception e) {
            System.debug('Error fetching record: ' + e.getMessage());
            throw new AuraHandledException('Error fetching record: ' + e.getMessage());
        }
    }
    

    @AuraEnabled(cacheable=true)
    public static List<Contact> getApproverContacts(Id activityRecordId) {
        try {
            // Get the IC type from the Activity
            CT_PE__Activity__c activity = [
                SELECT IC__c, REE_IC_Approvers__c, REE_IC_Rejectors__c
                FROM CT_PE__Activity__c 
                WHERE Id = :activityRecordId 
                LIMIT 1
            ];

            if (activity == null || String.isBlank(activity.IC__c)) {
                return new List<Contact>();
            }

            System.debug('Current Approvers: ' + activity.REE_IC_Approvers__c);
            System.debug('Current Rejectors: ' + activity.REE_IC_Rejectors__c);

            // Query contacts where their REE_IC_Approver_Indicator__c matches the IC type
            List<Contact> approvers = [
                SELECT Id, Name, REE_IC_Approver_Indicator__c
                FROM Contact
                WHERE RecordType.Name = 'Internal Contact'
                AND REE_IC_Approver_Indicator__c INCLUDES (:activity.IC__c)
                ORDER BY Name ASC
            ];

            System.debug('Found ' + approvers.size() + ' approver contacts');
            return approvers;
        } catch (Exception e) {
            System.debug('Error fetching approvers: ' + e.getMessage());
            throw new AuraHandledException('Error fetching approvers: ' + e.getMessage());
        }
    }
}