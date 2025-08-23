public with sharing class LEX_EliminatedDealLaunch {
    @AuraEnabled
    public static String getDealStatus(Id recordId) {
        CT_PE__Project__c deal = [SELECT Status_REE__c FROM CT_PE__Project__c WHERE Id = :recordId LIMIT 1];
        return deal.Status_REE__c;
    }
}