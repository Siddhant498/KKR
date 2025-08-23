/**
 * Created by duytran on 2/1/19.
 */

global class BatchSchedule_WeeklyCheckinReport implements Schedulable {
    private String cronEXP {get; set;}
    private String region {get; set;}
    //private String testEmailAddress {get; set;}
    private String orgEmailAddress {get; set;}
    //private Boolean sendOneEmail {get; set;}

    global BatchSchedule_WeeklyCheckinReport(String officeRegion, String orgEmail) {
        region = officeRegion;
        orgEmailAddress = orgEmail;
        //sendOneEmail = false;

        cronEXP = '';
        if (region == 'Americas') {
            cronEXP = '0 0 9 ? * MON';
        } else if (region == 'Asia') {
            cronEXP = '0 0 20 ? * SUN';
        } else if (region == 'EMEA') {
            cronEXP = '0 0 4 ? * MON';
        }
    }

    /*global void setTestEmailAddress(String testEmail) {
        testEmailAddress = testEmail;
    }

    global void sendOnlyOneEmail(Boolean onlyOne) {
        sendOneEmail = onlyOne;
    }*/

    global String getCronEXP() {
        return cronEXP;
    }

    global String getJobName() {
        return 'Weekly Check-ins ' + region;
    }

    global void execute(SchedulableContext sc) {
        BatchApex_WeeklyCheckinReport report = new BatchApex_WeeklyCheckinReport();
        report.setOfficeRegion(region);
        report.setOrgEmailAddress(orgEmailAddress);
        /*if (String.isNotEmpty(testEmailAddress)) {
            report.setTestUserEmail(testEmailAddress);
        }
        if (sendOneEmail) {
            report.setOnlyOneEmailSend(true);
        }*/
        database.executebatch(report, 400);
    }
}