/**
 * @description Test class for KCS_LastEmailDateUpdateBatch class
 * @author      (Ness Digital Engineering)
 * @CreatedDate July 21, 2025
 * @UserStory   KS1-2141
 */
@IsTest
public class KCS_LastEmailDateUpdateBatchTest {

    /**
     * @description Method to create test data for the test class
     */
    @TestSetup
    static void makeTestData(){
        
        Id ckaRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('CKA').getRecordTypeId();       	

        // Create Account with CKA Record Type
        Account acc1 = new Account(Name = 'Acc With Email Task', RecordTypeId = ckaRecordTypeId);
        insert acc1;
 
        // Create Task with account
        Task task1 = new Task(Subject = 'Email: Welcome',
            ActivityDate = System.today(),
            WhatId = acc1.Id,
            Status = 'Completed',
            Priority = 'Normal'
        );
        insert task1;
        
        Account acc2 = new Account(Name = 'Acc Without Task', RecordTypeId = ckaRecordTypeId, KCS_Last_Email_Date__c = System.today());
        insert acc2;
 

        Account acc3 = new Account(Name = 'Acc Already Updated', RecordTypeId = ckaRecordTypeId, KCS_Last_Email_Date__c = System.today());
        insert acc3;
 
        Task task3 = new Task(Subject = 'Email: Follow-up',
            ActivityDate = System.today(),
            WhatId = acc3.Id,
            Status = 'Completed',
            Priority = 'Normal'
        );
        insert task3;
        
    }
    
    /**
     * @description Method to test KCS_LastEmailDateUpdateBatch
     */
    @IsTest
    static void testKCS_LastEmailDateUpdateBatch(){
        
        Test.startTest();
        	Database.executeBatch(new KCS_LastEmailDateUpdateBatch(), 200);
        Test.stopTest();
        
        //validation
        Account acc1 = [SELECT KCS_Last_Email_Date__c FROM Account WHERE Name = 'Acc With Email Task'];
        System.assertEquals(System.today(), acc1.KCS_Last_Email_Date__c);
 
        Account acc2 = [SELECT KCS_Last_Email_Date__c FROM Account WHERE Name = 'Acc Without Task'];
        System.assertEquals(null, acc2.KCS_Last_Email_Date__c);
 

        Account acc3 = [SELECT KCS_Last_Email_Date__c FROM Account WHERE Name = 'Acc Already Updated'];
        System.assertEquals(System.today(), acc3.KCS_Last_Email_Date__c);
    }
    
    /**
     * @description Method to test scheduleBatch method
     */
    @isTest
    static void testScheduleBatch() {
        String CRON_EXP = '0 0 0 3 9 ? 2042';
        String jobId = System.schedule('testBasicScheduledApex', CRON_EXP, new KCS_LastEmailDateUpdateBatch());

        // Get the information from the CronTrigger API object
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, 
            NextFireTime
            FROM CronTrigger WHERE id = :jobId];

        // Verify the expressions are the same
        System.assertEquals(CRON_EXP, ct.CronExpression);

        // Verify the job has not run
        System.assertEquals(0, ct.TimesTriggered);

        // Verify the next time the job will run
        System.assertEquals('2042-09-03 00:00:00', 
            String.valueOf(ct.NextFireTime));
    }
}