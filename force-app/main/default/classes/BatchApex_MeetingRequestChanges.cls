/**
 * Created by duytran on 3/4/19.
 */

public without sharing class BatchApex_MeetingRequestChanges implements Database.Batchable<sObject>, Database.Stateful {
    private String notificationEmailType {get; set;}
    private EntitlementMapping_Helper.EventLogWrapper logWrapper {get; set;}

    public BatchApex_MeetingRequestChanges() {
        logWrapper = new EntitlementMapping_Helper.EventLogWrapper();
    }

    public Database.QueryLocator start(Database.BatchableContext BC) {
        logWrapper.addDescriptionLine('=== start ===');
        logWrapper.addDescriptionLine('Start Time: ' + Datetime.now());

        String query = 'SELECT Id, Name, IC_Meeting_Groups__c, Time_Requested__c, Time_Requested_Reason__c, IC_Meeting_Group__c, Company__c,'
            + ' IC_Meeting_Group__r.Earliest_Start_Time__c, IC_Meeting_Group__r.Latest_End_Time__c, Project__c,'
            + ' Meeting_Date__c, Presenter_Ids__c, Other_Invitee_Ids__c, IC_Meeting_Group__r.Order__c, IC_Meeting_Group__r.Name, Pending_Approval__c,'
            + ' IC_Meeting_Day__c, IC_Meeting_Day__r.IC_Meeting_Date__c, Last_Time_Changed_Datetime__c, CreatedById'
            + ' FROM IC_Meeting_Request__c WHERE Canceled__c = FALSE'
            + ' AND IC_Meeting_Day__r.IC_Meeting_Date__c = NEXT_WEEK';
        if ('ICMR_Daily_Reminder'.equals(notificationEmailType)) {
            query += ' AND Last_Time_Changed_Datetime__c = TODAY AND Pending_Approval__c = FALSE ';
        } else {
            query += ' AND (Pending_Approval__c = FALSE OR Ad_Hoc_IC_Meeting__c = TRUE)';
        }
        query += ' ORDER BY Name';
        logWrapper.addDescriptionLine('query: ' + query);

        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext BC, List<SObject> scope) {
        logWrapper.addDescriptionLine('=== execute ===');
        logWrapper.addDescriptionLine('begin execute: ' + Datetime.now());
        logWrapper.addDescriptionLine('scope size: ' + scope.size());
        try {
            Notification_Creator creator = new Notification_Creator();
            List<Notification_Creator.NotificationWrapper> requestWrappers = new List<Notification_Creator.NotificationWrapper>();
            for (IC_Meeting_Request__c mr : (List<IC_Meeting_Request__c>)scope) {
                requestWrappers.add(new Notification_Creator.NotificationWrapper(mr, notificationEmailType));
            }
            creator.processMeetingRequests(requestWrappers, logWrapper);
        } catch (Exception e) {
            System.debug(e.getMessage());
            System.debug(e.getStackTraceString());
            logWrapper.addDescriptionLine('*** Exception Occurred ***');
            logWrapper.addException(e);
        }
        logWrapper.addDescriptionLine('end execute: ' + Datetime.now());
    }

    public void finish(Database.BatchableContext BC) {
        logWrapper.addDescriptionLine('=== finish ===');
        logWrapper.addDescriptionLine('End Time: ' + Datetime.now());
        logWrapper.writeLog();
    }

    public void setEmailType(String emailType) {
        notificationEmailType = emailType;
        logWrapper.addParam('Notification Type', notificationEmailType);
    }
}

/* TEST SCRIPT

String daily = 'ICMR_Daily_Reminder';
String weekly = 'ICMR_Weekly_Reminder';
BatchApex_MeetingRequestChanges batchJob = new BatchApex_MeetingRequestChanges();
batchJob.setEmailType(daily);
database.executebatch(batchJob, 400);
* */