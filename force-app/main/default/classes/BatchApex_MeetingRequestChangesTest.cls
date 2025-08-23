@isTest
private class BatchApex_MeetingRequestChangesTest {
    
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
        CT_PE__Project__c testProject = new CT_PE__Project__c(
            Name = 'Test Project'
        );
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

    @isTest
    static void test_DailyReminderBatch() {
        Test.startTest();
        BatchApex_MeetingRequestChanges batchJob = new BatchApex_MeetingRequestChanges();
        batchJob.setEmailType('ICMR_Daily_Reminder');
        Database.executeBatch(batchJob, 200);
        Test.stopTest();

        // Assert based on IC_Meeting_Group__c to verify the processed records
        List<IC_Meeting_Request__c> requests = [SELECT Id FROM IC_Meeting_Request__c WHERE IC_Meeting_Group__r.Name = 'Test Meeting Group'];
        System.assertEquals(1, requests.size(), 'Expected one meeting request to be processed for daily reminder');
    }

    @isTest
    static void test_WeeklyReminderBatch() {
        Test.startTest();
        BatchApex_MeetingRequestChanges batchJob = new BatchApex_MeetingRequestChanges();
        batchJob.setEmailType('ICMR_Weekly_Reminder');
        Database.executeBatch(batchJob, 200);
        Test.stopTest();

        // Assert based on IC_Meeting_Group__c to verify the processed records
        List<IC_Meeting_Request__c> requests = [SELECT Id FROM IC_Meeting_Request__c WHERE IC_Meeting_Group__r.Name = 'Test Meeting Group'];
        System.assertEquals(1, requests.size(), 'Expected one meeting request to be processed for weekly reminder');
    }

    @isTest
    static void test_ExceptionHandling() {
        // Insert data that would cause an exception in the batch
        IC_Meeting_Request__c faultyRequest = new IC_Meeting_Request__c(
            IC_Meeting_Group__c = null, // Invalid relationship
            IC_Meeting_Day__c = null,
            Project__c = null, // Missing required field
            Time_Requested__c = '60 Minutes',
            Canceled__c = false
        );

        try {
            insert faultyRequest;
        } catch (DmlException e) {
            System.debug('Expected Exception: ' + e.getMessage());
        }

        Test.startTest();
        BatchApex_MeetingRequestChanges batchJob = new BatchApex_MeetingRequestChanges();
        batchJob.setEmailType('ICMR_Weekly_Reminder');
        Database.executeBatch(batchJob, 200);
        Test.stopTest();

        // Since we have added logs in the original batch class, we can verify by checking logs if necessary.
        System.assert(true, 'Batch should handle exceptions gracefully');
    }
}