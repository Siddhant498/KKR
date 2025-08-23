/**
 * Created by duytran on 2/7/20.
 */

public with sharing class New_IC_Note_Ctrl {
    @AuraEnabled
    public static Map<String,String> initialize(Map<String,String> params) {
        Map<String,String> response = new Map<String,String>();

        String recordId = params.get('recordId');
        IC_Meeting_Request__c icmr = [
            SELECT Id, Project__c, Project__r.Name, IC_Meeting_Day__r.IC_Meeting_Date__c,
                IC_Meeting_Group__r.Name, IC_Meeting_Groups__c, Presenter_Ids__c
            FROM IC_Meeting_Request__c WHERE Id = :recordId
        ];

        Set<String> icGroupNames = new Set<String>();
        icGroupNames.add(icmr.IC_Meeting_Group__r.Name);
        if (String.isNotBlank(icmr.IC_Meeting_Groups__c)) {
            for (String icgName : icmr.IC_Meeting_Groups__c.split(',')) {
                icGroupNames.add(icgName.trim());
            }
        }

        Set<String> contactIds = new Set<String>();
        for (IC_Meeting_Group_Membership__c icmgm : [
            SELECT Id, Contact__c FROM IC_Meeting_Group_Membership__c
            WHERE IC_Meeting_Group__r.Name IN :icGroupNames
        ]) {
            contactIds.add(icmgm.Contact__c);
        }
        response.put('contactList', JSON.serialize(contactIds));
        response.put('icmr', JSON.serialize(icmr));
        response.put('dueDate', icmr.IC_Meeting_Day__r.IC_Meeting_Date__c.format());

        return response;
    }
}