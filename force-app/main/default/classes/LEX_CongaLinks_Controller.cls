public with sharing class LEX_CongaLinks_Controller {
    @AuraEnabled(cacheable=true)
    public static List<Link__c> getFilteredLinks() {
        List<Link__c> links = new List<Link__c>();
        List<Link__c> masterLinklist = [SELECT Id, Name, URL__c, Partner_Server_URL__c, Label__c, Permission_Assignment__c 
                                        FROM Link__c ORDER BY Order__c ASC];

        for (Link__c l : masterLinklist) {
            if (String.isBlank(l.Permission_Assignment__c)) {
                continue;
            }
            
            Boolean hasPermission = false;
            for (String permissionName : l.Permission_Assignment__c.split(';')) {
                if (FeatureManagement.checkPermission(permissionName.trim())) {
                    hasPermission = true;
                    break;
                }
            }

            if (hasPermission) {
                l.URL__c = l.URL__c.replace('{!$Api.Partner_Server_URL_370}', l.Partner_Server_URL__c)
                                   .replace('{!$User.Id}', UserInfo.getUserId());
                links.add(l);
            }
        }
        return links;
    }
}