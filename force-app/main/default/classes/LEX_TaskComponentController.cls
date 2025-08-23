public with sharing class LEX_TaskComponentController {
	@AuraEnabled
    public static List<Task__c> getTaskList(Id dealId, Integer intOffset) {
        return [SELECT Id, CreatedDate, CreatedBy.Name, Name, Task_Status__c, Date_of_Task_Completion__c, Point_of_Contact__c, Task_URL__c, Button_Value__c, Assigned_to__c, Category__c, Deal__c FROM Task__c WHERE Deal__c = :dealId ORDER BY Task_Order__c ASC LIMIT 10 OFFSET :intOffset];
    }
    
}