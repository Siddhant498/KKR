@isTest
private class BatchSchedule_MeetingRequestChangesTest {
    
    @TestSetup
    static void setup() {
        // Create IC Meeting Group
        IC_Meeting_Group__c meetingGroup = new IC_Meeting_Group__c(
            Name = 'Test Meeting Group',
            Earliest_Start_Time__c = Time.newInstance(9, 0, 0, 0),
            Latest_End_Time__c = Time.newInstance(17, 0, 0, 0),
            Order__c = 1
        );
        insert meetingGroup;

        // Create IC Meeting Day
        IC_Meeting_Day__c meetingDay = new IC_Meeting_Day__c(
            Name = 'Test Meeting Day',
            IC_Meeting_Date__c = Date.today().addDays(7) // NEXT_WEEK
        );
        insert meetingDay;

        // Create Project (Required Field)
        CT_PE__Project__c testProject = new CT_PE__Project__c(Name = 'Test Project');
        insert testProject;

        // Create a Contact for Presenter and Invitee
        Contact presenterContact = new Contact(
            FirstName = 'John',
            LastName = 'Doe',
            Email = 'johndoe@example.com'
        );
        insert presenterContact;

        // Create IC Meeting Request with required fields and relationships
        IC_Meeting_Request__c meetingRequest = new IC_Meeting_Request__c(
            IC_Meeting_Group__c = meetingGroup.Id,
            IC_Meeting_Day__c = meetingDay.Id,
            Project__c = testProject.Id,
            Presenter_Ids__c = presenterContact.Id,
            Other_Invitee_Ids__c = presenterContact.Id,
            Time_Requested__c = '30 Minutes',
            Canceled__c = false,
            Pending_Approval__c = false,
            Last_Time_Changed_Datetime__c = Date.today()
        );
        insert meetingRequest;
    }

    // Mock Schedulable Context
    class MockSchedulableContext implements SchedulableContext {
        public String getTriggerId() {
            return Id.valueOf('707000000000000AAA'); // Mock Id for CronTrigger
        }
    }

    @isTest
    static void test_ScheduleDailyReminder() {
        Test.startTest();

        // Schedule Daily Reminder
        BatchSchedule_MeetingRequestChanges dailySchedule = new BatchSchedule_MeetingRequestChanges('ICMR_Daily_Reminder');
        String cronExp = dailySchedule.getCronEXP();
        String jobId = System.schedule('Daily Meeting Request Reminder', cronExp, dailySchedule);

        // Verify the scheduled job
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE Id = :jobId];
        System.assertEquals('0 0 17 ? * MON-FRI', ct.CronExpression, 'Cron expression should match for daily reminder');
        System.assertNotEquals(null, ct.NextFireTime, 'Next fire time should be set for daily reminder');

        Test.stopTest();
    }

    @isTest
    static void test_ScheduleWeeklyReminder() {
        Test.startTest();

        // Schedule Weekly Reminder
        BatchSchedule_MeetingRequestChanges weeklySchedule = new BatchSchedule_MeetingRequestChanges('ICMR_Weekly_Reminder');
        String cronExp = weeklySchedule.getCronEXP();
        String jobId = System.schedule('Weekly Meeting Request Reminder', cronExp, weeklySchedule);

        // Verify the scheduled job
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE Id = :jobId];
        System.assertEquals('0 0 12 ? * THU', ct.CronExpression, 'Cron expression should match for weekly reminder');
        System.assertNotEquals(null, ct.NextFireTime, 'Next fire time should be set for weekly reminder');

        Test.stopTest();
    }

    @isTest
    static void test_ExecuteMethod() {
        Test.startTest();

        // Execute the schedulable job using a mock context
        BatchSchedule_MeetingRequestChanges dailySchedule = new BatchSchedule_MeetingRequestChanges('ICMR_Daily_Reminder');
        dailySchedule.execute(new MockSchedulableContext());

        // Verify batch job was queued
        List<AsyncApexJob> jobs = [SELECT Id, Status, JobType FROM AsyncApexJob WHERE JobType = 'BatchApex'];
        System.assert(jobs.size() > 0, 'Batch job should have been queued');

        Test.stopTest();
    }

    @isTest
    static void test_InvalidNotificationType() {
        Test.startTest();

        // Create instance with an invalid notification type
        BatchSchedule_MeetingRequestChanges invalidSchedule = new BatchSchedule_MeetingRequestChanges('Invalid_Type');
        
        // The cron expression should be null for invalid types
        System.assertEquals(null, invalidSchedule.getCronEXP(), 'Cron expression should be null for invalid notification types');

        Test.stopTest();
    }
}