public with sharing class New_PM_Note_Ctrl {
    @AuraEnabled
    public static Map<String,String> initialize(Map<String,String> params) {
        Map<String,String> response = new Map<String,String>();
        String recordId = params.get('recordId');
        id recId = params.get('recordId');
        String sObjName = recId.getSObjectType().getDescribe().getName();
        Partner_Meeting_Request__c data = [
            SELECT Id, Deal__c, Deal__r.Name, Meeting_Day__r.IC_Meeting_Date__c,
            Partner_Meeting_Group__r.Name, Partner_Meeting_Groups__c, Presenter_Ids__c
            FROM Partner_Meeting_Request__c WHERE Id = :recordId
        ];
        
        Set<String> pmGroupNames = new Set<String>();
        pmGroupNames.add(data.Partner_Meeting_Group__r.Name);
        if (String.isNotBlank(data.Partner_Meeting_Groups__c)) {
            for (String icgName : data.Partner_Meeting_Groups__c.split(',')) {
                pmGroupNames.add(icgName.trim());
            }
        }
        
        Set<String> contactIds = new Set<String>();
        for (Partner_Meeting_Group_Membership__c icmgm : [
            SELECT Id, Contact__c FROM Partner_Meeting_Group_Membership__c
            WHERE Type__c = 'PM Member' AND Partner_Meeting_Group__r.Name IN :pmGroupNames
        ]) {
            contactIds.add(icmgm.Contact__c);
        }
        
        Set<String> contactCapstoneIds = new Set<String>();
        for (Partner_Meeting_Group_Membership__c pmcmgm : [
            SELECT Id, Contact__c FROM Partner_Meeting_Group_Membership__c
            WHERE Type__c = 'KKR Capstone' AND Partner_Meeting_Group__r.Name IN :pmGroupNames
        ]) {
            contactCapstoneIds.add(pmcmgm.Contact__c);
        }
        
        response.put('contactList', JSON.serialize(contactIds));
        response.put('capstoneList', JSON.serialize(contactCapstoneIds));
        response.put('data', JSON.serialize(data));
        response.put('dueDate', data.Meeting_Day__r.IC_Meeting_Date__c.format());
        return response;
    }
}