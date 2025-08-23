/**
 * Created by duytran on 3/4/19.
 */

global without sharing class BatchSchedule_MeetingRequestChanges implements Schedulable {
    private String cronEXP {get; set;}
    private String notificationType {get; set;}

    global BatchSchedule_MeetingRequestChanges(String emailType) {
        notificationType = emailType;
        if (notificationType == 'ICMR_Daily_Reminder') {
            cronEXP = '0 0 17 ? * MON-FRI';
        } else if (notificationType == 'ICMR_Weekly_Reminder') {
            cronEXP = '0 0 12 ? * THU';
        }
    }

    global void execute(SchedulableContext sc) {
        BatchApex_MeetingRequestChanges batchJob = new BatchApex_MeetingRequestChanges();
        batchJob.setEmailType(notificationType);
        database.executebatch(batchJob, 400);
    }

    global String getCronEXP() {
        return cronEXP;
    }
}

/*
String dailyTemplate = 'ICMR_Daily_Reminder';
BatchSchedule_MeetingRequestChanges daily = new BatchSchedule_MeetingRequestChanges(dailyTemplate);
System.schedule(dailyTemplate, daily.getCronEXP(), daily);

String weeklyTemplate = 'ICMR_Weekly_Reminder';
BatchSchedule_MeetingRequestChanges weekly = new BatchSchedule_MeetingRequestChanges(weeklyTemplate);
System.schedule(weeklyTemplate, weekly.getCronEXP(), weekly);
 */