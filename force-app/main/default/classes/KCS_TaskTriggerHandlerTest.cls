/**
 * @description Test class for KCS_TaskTriggerHandler class
 * @author      (Ness Digital Engineering)
 * @CreatedDate July 21, 2025
 * @UserStory   KS1-2141
 */
@IsTest
public class KCS_TaskTriggerHandlerTest {

    /**
     * @description Method to create test data for the test class
     */
    @TestSetup
    static void prepareTestData(){
		
		Id ckaRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('CKA').getRecordTypeId();       	

        // Create Account with CKA Record Type
        Account acc = new Account(Name = 'Test CKA Account', RecordTypeId = ckaRecordTypeId);
        insert acc;
        
        // Create Tasks for the Account
        List<Task> tasks = new List<Task>{
            new Task(WhatId = acc.Id, Subject = 'Email: First', ActivityDate = Date.newInstance(2024, 11, 1), Status = 'Completed'),
            new Task(WhatId = acc.Id, Subject = 'Email: Second', ActivityDate = Date.newInstance(2024, 11, 9), Status = 'Completed'),
            new Task(WhatId = acc.Id, Subject = 'Email: Third', ActivityDate = Date.newInstance(2025, 4, 4), Status = 'Completed')
        };
        insert tasks;
    }
    
     /**
     * @description Method to test updateRelatedCompanies method
     */
    @isTest
    static void testUpdateRelatedCompanies() {
        
        Account acc = [SELECT Id, KCS_Last_Email_Date__c FROM Account WHERE Name = 'Test CKA Account' LIMIT 1];
        List<Task> tasks = [SELECT Id, WhatId FROM Task WHERE WhatId = :acc.Id];

        // Test Insert 
        Test.startTest();
        acc = [SELECT Id, KCS_Last_Email_Date__c FROM Account WHERE Id = :acc.Id];
        Date today = Date.today();
        Date expectedDate;
        for(Task t : [SELECT ActivityDate FROM Task WHERE WhatId = :acc.Id AND Subject LIKE 'Email:%' AND ActivityDate <= :today ORDER BY ActivityDate DESC]) {
            expectedDate = t.ActivityDate;
            break;
        }
        System.assertEquals(expectedDate, acc.KCS_Last_Email_Date__c, 'KCS_Last_Email_Date__c should match the latest eligible Task ActivityDate after insert');

        // Test Update
        Task t2 = [SELECT Id FROM Task WHERE Subject = 'Email: Second' AND WhatId = :acc.Id LIMIT 1];
        t2.ActivityDate = Date.newInstance(2025, 5, 1);
        update t2;

        acc = [SELECT Id, KCS_Last_Email_Date__c FROM Account WHERE Id = :acc.Id];
        expectedDate = null;
        for(Task t : [SELECT ActivityDate FROM Task WHERE WhatId = :acc.Id AND Subject LIKE 'Email:%' AND ActivityDate <= :today ORDER BY ActivityDate DESC]) {
            expectedDate = t.ActivityDate;
            break;
        }
        System.assertEquals(expectedDate, acc.KCS_Last_Email_Date__c, 'KCS_Last_Email_Date__c should update after Task date change');

        // Test Delete
        delete [SELECT Id FROM Task WHERE WhatId = :acc.Id];
        acc = [SELECT Id, KCS_Last_Email_Date__c FROM Account WHERE Id = :acc.Id];
        System.assert(acc.KCS_Last_Email_Date__c != null, 'KCS_Last_Email_Date__c should be not null after all Tasks are deleted');
        Test.stopTest();
    }
    

}