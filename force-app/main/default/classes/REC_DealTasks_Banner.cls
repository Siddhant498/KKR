public with sharing class REC_DealTasks_Banner {
    @AuraEnabled
    public static String findJPBStatus(id get_dealid){
        String jpbStatus = [SELECT JPB_Error_Message__c FROM CT_PE__Project__c WHERE id = :get_dealid LIMIT 1].JPB_Error_Message__c;
        if (jpbStatus != null || jpbStatus != '<ul></ul>'){
            return jpbStatus;
        } else {return null;}
    }
}