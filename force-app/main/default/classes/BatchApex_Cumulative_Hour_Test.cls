@isTest
private class BatchApex_Cumulative_Hour_Test {
    @TestSetup
    static void setupTestData() {
        System.debug('### Starting test setup');
        Date today = Date.today();
        
         CT_PE__System_Batch_Job__c batchJob = new CT_PE__System_Batch_Job__c(
            Name = 'BatchApex_Deal_Cumulative_Hours_Job',
            CT_PE__Active__c = true,
            CT_PE__Scope_Size__c = '400',
            CT_PE__Apex_Class__c = 'BatchApex_Deal_Cumulative_Hours_Job'
        );
        insert batchJob;
        
        // 1. Create a Contact
        Contact testContact = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            Email = 'test@example.com'
        );
        insert testContact;
        System.debug('### Test Contact created with ID: ' + testContact.Id);
        
        // 2. Create two Project/Deal records - one with Cumulative_Hours_Batch__c > 0 for the main test
        CT_PE__Project__c testDeal = new CT_PE__Project__c(
            Name = 'Test Deal',
            Cumulative_Hours_Batch__c = 1
        );
        insert testDeal;
        System.debug('### Test Deal created with ID: ' + testDeal.Id);
        // Create a Timesheet Type
        CT_PE__Timesheet_Type__c timetype = new CT_PE__Timesheet_Type__c(
        	CT_PE__Copy_from_Previous_Week_on_Load__c = false,
            CT_PE__Copy_Units_from_Previous_Week__c = false,
            CT_PE__Disable_Current_Week_Period__c = false,
            CT_PE__Show_Availability__c  = false,
            CT_PE__Show_Categories__c = false,
            CT_PE__Show_Confirmation__c = false,
            CT_PE__Show_Copy_from_Previous_Week__c = false,
            CT_PE__Show_MDs__c = false, 
            CT_PE__Show_Save_Draft__c = false,
            CT_PE__Show_Submit__c = false,
            CT_PE__Show_Total__c = true,
            CT_PE__Show_Unit_Picklist__c = false,
            CT_PE__Start_of_Week__c = 'Monday',
            CT_PE__Submit_Days_From_End__c = -1,
            CT_PE__Time_Allocation_Unit__c = 'Hour',
            Name = 'KKR Europe'
        );
        //Create Timesheet type
        CT_PE__Timesheet_Period__c timesheetperiod = new CT_PE__Timesheet_Period__c(
            CT_PE__Timesheet_Type__c = timetype.id,
            REE_Staffing__c = false,
            CT_PE__Start__c = today,
            CT_PE__End__c = today.addDays(5)
        );
        // Create a Timesheet record linked to the contact
        CT_PE__Timesheet__c timesheet = new CT_PE__Timesheet__c(
            CT_PE__Contact__c = testContact.Id,
            CT_PE__Confirmed__c = false,
            CT_PE__Submitted__c = false,
            CT_PE__Timesheet_Period__c = timesheetperiod.id
        );
        insert timesheet;
        System.debug('### Timesheet created with ID: ' + timesheet.Id);
        
        // Create another test deal for exception handling test
        CT_PE__Project__c testDealException = new CT_PE__Project__c(
            Name = 'Test Deal Exception',
            Cumulative_Hours_Batch__c = 0
        );
        insert testDealException;
        System.debug('### Exception Test Deal created with ID: ' + testDealException.Id);
        
        System.debug('### Test setup completed');
    }

    @isTest
    static void testDealCumulativeHoursBatch() {
        System.debug('### Starting testDealCumulativeHoursBatch test method');
        BatchApex_Deal_Cumulative_Hours_Job batchApex = new BatchApex_Deal_Cumulative_Hours_Job();
        batchApex.SystemBatchJobName = BatchApex_Deal_Cumulative_Hours_Job.class.getName();
        
        CT_PE__Project__c testDeal = [SELECT Id, Cumulative_Hours_Batch__c FROM CT_PE__Project__c 
                                      WHERE Name = 'Test Deal' LIMIT 1];
        CT_PE__Timesheet__c timesheet = [SELECT id, CT_PE__Total_Units__c FROM CT_PE__Timesheet__c];
        System.debug('### Initial Deal Cumulative_Hours_Batch__c value: ' + testDeal.Cumulative_Hours_Batch__c);
        System.debug('### Timesheet Hours: ' + timesheet.CT_PE__Total_Units__c);
        System.debug('### Starting batch execution test');
        
        Test.startTest();
        CT_PE__Timesheet_Line_Item__c timesheetLineItem = new CT_PE__Timesheet_Line_Item__c(
            CT_PE__Related_Project__c = testDeal.Id,
            CT_PE__Units__c = 9, // Hours logged
            CT_PE__Timesheet__c = timesheet.Id  // Link to the timesheet record
        );
        insert timesheetLineItem;
        System.debug('### Timesheet Line Item created with ID: ' + timesheetLineItem.Id + ' and Hours: ' + timesheetLineItem.CT_PE__Units__c);
        Database.executeBatch(batchApex);
        Test.stopTest();
        
        // After Test.stopTest(), the batch job will have completed
        // Verify the deal has been updated with cumulative hours
        CT_PE__Project__c updatedDeal = [SELECT Id, Prior_Upcoming_Weeks_Hours__c FROM CT_PE__Project__c WHERE Id = :testDeal.Id];
        System.debug('### Updated Deal Cumulative_Hours_Batch__c value: ' + updatedDeal.Prior_Upcoming_Weeks_Hours__c);
        
        // If we know exactly how the calculation works, we can make a more specific assertion
        System.debug('### Comparing expected hours to actual hours: ' + updatedDeal.Prior_Upcoming_Weeks_Hours__c);
        System.assertEquals(9, updatedDeal.Prior_Upcoming_Weeks_Hours__c, 
            'Deal Cumulative_Hours_Batch__c should match the hours from the timesheet');
        
        System.debug('### testDealCumulativeHoursBatch test completed successfully');
    }
    
    @isTest
    static void testDealCumulativeHoursBatch_ExceptionHandling() {
        System.debug('### Starting testDealCumulativeHoursBatch_ExceptionHandling test method');
        
        // Get the exception test deal created in setup
        CT_PE__Project__c testDeal = [SELECT Id, Cumulative_Hours_Batch__c FROM CT_PE__Project__c 
                                     WHERE Name = 'Test Deal Exception' LIMIT 1];
        System.debug('### Exception Test Deal ID: ' + testDeal.Id);
        
        // Count existing event logs before running the batch
        Integer initialLogCount = [SELECT COUNT() FROM CT_PE__System_Event_Log__c 
                                  WHERE CT_PE__Source_Name__c = 'BatchApex_Deal_Cumulative_Hours_Job'];
        System.debug('### Initial event log count: ' + initialLogCount);
        
        System.debug('### Starting batch execution test');
        BatchApex_Deal_Cumulative_Hours_Job batchApex = new BatchApex_Deal_Cumulative_Hours_Job();
        batchApex.SystemBatchJobName = BatchApex_Deal_Cumulative_Hours_Job.class.getName();
        
        Test.startTest();
        Database.executeBatch(batchApex);
        Test.stopTest();
        System.debug('### Batch execution completed');
        
        // Verify exception was logged
        List<CT_PE__System_Event_Log__c> eventLogs = [
            SELECT Id, CT_PE__Exception_Occured__c
            FROM CT_PE__System_Event_Log__c
            WHERE CT_PE__Source_Name__c = 'BatchApex_Deal_Cumulative_Hours_Job'
        ];
        
        System.assertNotEquals(0, eventLogs.size(), 'An event log should be created');
        
        System.debug('### testDealCumulativeHoursBatch_ExceptionHandling test completed successfully');
    }
}