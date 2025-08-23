/**
 * Created by duytran on 2019-06-05.
 */

global class BatchSchedule_DealSharing_Scanner implements Schedulable {
    private String cronEXP {get; set;}

    global BatchSchedule_DealSharing_Scanner() {
        cronEXP = '0 0 8 1/1 * ? *';
    }

    global void setCronEXP(String newCron) {
        cronEXP = newCron;
    }

    global String getCronEXP() {
        return cronEXP;
    }

    global String getJobName() {
        return 'Deal Sharing: Scan/Fix invalid sharings';
    }

    global void execute(SchedulableContext sc) {
        BatchApex_DealSharing_Scanner report = new BatchApex_DealSharing_Scanner();
        database.executebatch(report, 800);
    }
}

/* TEST SCRIPT
BatchSchedule_DealSharing_Scanner reportJob = new BatchSchedule_DealSharing_Scanner();
//reportJob.setCronEXP('0 0 8 1/1 * ? *'); //this is the default value
System.schedule(reportJob.getJobName(), reportJob.getCronEXP(), reportJob);
* */