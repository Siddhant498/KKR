public with sharing class KCSCustomMetadataController {
    
    @AuraEnabled(cacheable=true)
    public static List<KCS_Custom_Links__mdt> getHomePageDashboard() {
        return [SELECT id,KCS_URL_Caption__c,KCS_Custom_URL__c,KCS_Sort_Order__c  FROM KCS_Custom_Links__mdt WHERE KCS_Type__c = 'Homepage' order by KCS_Sort_Order__c ASC];
    }
    
    @AuraEnabled(cacheable=true)
    public static List<KCS_Custom_Links__mdt> getTableauDashboard() {
        return [SELECT id,KCS_URL_Caption__c,KCS_Custom_URL__c,KCS_Sort_Order__c  FROM KCS_Custom_Links__mdt WHERE KCS_Type__c = 'Tableau' order by KCS_Sort_Order__c ASC];
    }
}