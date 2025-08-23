/*****************************************************************************
* @description     : Scheduling class for BatchApex_EventsToInteractions_Job
* @author          : Anand Vijayakumar
* @group           : Default-namespace
* @createdDate     : 07-17-2023
* @lastModifiedDate : 07-17-2023
* @testClass       : TEST_BatchApex_EventsToInteractions_Job
****************************************************************************/
global class BatchSchedule_EventsToInteractions_Job implements Schedulable {
    global void execute(SchedulableContext sc) {
        BatchApex_EventsToInteractions_Job eventsToInteractionsJob = new BatchApex_EventsToInteractions_Job();
        Database.executeBatch(eventsToInteractionsJob);
    }
}