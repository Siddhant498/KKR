@isTest(SeeAllData=false)
public class TEST_TimesheetLineItem_Handler {
    public static testMethod void TEST_updateCumulativeHours() {
        insert new CT_PE__System_Batch_Job__c(
                Name = 'Test Cumulative Hours Batch',
                CT_PE__Active__c = true,
                CT_PE__Apex_Class__c = 'BatchApex_Deal_Cumulative_Hours_Job'
        );
        CT_PE__Timesheet_Type__c timesheetType = new CT_PE__Timesheet_Type__c();
        insert timesheetType;

        CT_PE__Timesheet_Period__c timesheetPeriod = new CT_PE__Timesheet_Period__c(CT_PE__Timesheet_Type__c=timesheetType.Id, CT_PE__Start__c=system.today().addDays(7));
        insert timesheetPeriod;

        CT_PE__Timesheet__c timesheet = new CT_PE__Timesheet__c(CT_PE__Timesheet_Period__c=timesheetPeriod.Id);
        insert timesheet;

        CT_PE__Project__c deal = new CT_PE__Project__c();
        insert deal;

        CT_PE__Timesheet_Line_Item__c timesheetLineItem = new CT_PE__Timesheet_Line_Item__c(CT_PE__Timesheet__c=timesheet.Id, CT_PE__Related_Project__c=deal.Id, CT_PE__Units__c=10);
        insert timesheetLineItem;

        update timesheetLineItem;

        BatchApex_Deal_Cumulative_Hours_Job batchJob = new BatchApex_Deal_Cumulative_Hours_Job();
        Database.executeBatch(batchJob);

        delete timesheetLineItem;
    }
}