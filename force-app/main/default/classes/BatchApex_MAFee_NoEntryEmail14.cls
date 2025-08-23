@JsonAccess(serializable='always' deserializable='always')
global with sharing class BatchApex_MAFee_NoEntryEmail14 extends CT_PE.BatchApex_Base_Job implements Database.Stateful {
    private CT_PE__System_Batch_Job__c jobDefinition;
    //private EventLogger logger;

    global override Database.QueryLocator start(Database.BatchableContext ctx) {
        setup();
        String pullafterdate = System.Label.MA_Fee_ReminderEmail_Initiation_Date;
        CT_UI.Common_QueryBuilder qb = new CT_UI.Common_QueryBuilder('CT_PE__Project__c');
        qb.addQueryField('Id');
        qb.addQueryField('CT_PE__Status__c');
        qb.addWhereFilter('((CT_PE__Status__c = \'Completed\' AND Date_Signed__c < LAST_N_DAYS:13 AND Date_Signed__c > '+pullafterdate+') OR (CT_PE__Status__c = \'Portfolio\' AND Date_Closed__c < LAST_N_DAYS:13 AND Date_Closed__c > '+pullafterdate+')) AND id NOT IN (SELECT Deal__c FROM M_A_Fee__c) AND RecordType.Name != \'Real Estate Equity\' AND RecordType.Name != \'Real Estate Equity V2\' AND RecordType.Name != \'Platform Deal\' AND MA_Fee_Status__c != \'No Fee Paid\' AND MA_Fee_Status__c = \'7 Day Reminder Sent\' ');
        if (!String.isBlank(jobDefinition.CT_PE__Query_Where_Clause__c)) {
            qb.addWhereFilter(jobDefinition.CT_PE__Query_Where_Clause__c);
        }
        log.addMessage('Running with query: ' + qb.toString());
        log.addMessage('Batch job started at ' + System.now());

        return Database.getQueryLocator(qb.toString());
    }

    global override void execute(Database.BatchableContext ctx, List<sObject> scope) {
        try {
            integer remindercount = 14;
            MAFeeService.sendNoEntryEmail(scope, remindercount);
        } catch (Exception ex) {
            log.addError(ex.getMessage());
        }
    }

    global override void finish(Database.BatchableContext ctx) {
        try{
            log.addMessage('Batch job finished at' + System.now());
        }catch(Exception e){     
        }finally {
            log.writeLog();
            runNextInSequence();
        }
    }

    private void setup() {
        log = new CT_PE.EventLogger('Batch Apex', SystemBatchJobName);
        List<CT_PE__System_Batch_Job__c> systemBatchJob = [
            SELECT
                Id,
                Name,
                CT_PE__Job_Parameters__c,
                CT_PE__Active__c,
                CT_PE__Apex_Class__c,
                CT_PE__Last_Query_Date_Time__c,
                CT_PE__Frequency_Minutes__c,
                CT_PE__Next_Run__c,
                CT_PE__Last_Trigger_Id__c,
                CT_PE__Query_Where_Clause__c,
                CT_PE__Related_Query_Where_Clause__c,
                CT_PE__Batch_Iterator_Type__c,
                CT_PE__Scope_Size__c
            FROM CT_PE__System_Batch_Job__c
            WHERE CT_PE__Active__c = TRUE AND Name = :SystemBatchJobName
            LIMIT 1
        ];
        if (systemBatchJob.size() > 0) {
            jobDefinition = systemBatchJob.get(0);
            log.log.CT_PE__System_Batch_Job__c = jobDefinition.Id;
            log.addMessage('Starting run of '+systemBatchJobName+' at '+System.now().format('MM/dd/yyyy HH:mm:ss', UserInfo.getTimeZone().toString()));
            if(!String.isBlank(jobDefinition.CT_PE__Job_Parameters__c)){
                log.addMessage('Job Parameters: '+jobDefinition.CT_PE__Job_Parameters__c);
            } else {
                log.addMessage('Job ran with no parameters.');
            }
            //log.setSystemBatchJob(jobDefinition.Id);
            //log.setParam(jobDefinition.CT_PE__Job_Parameters__c);
        } else {
            System.debug('No System Batch Job Found');
            log.addError('Failed to locate job with name: ' + SystemBatchJobName);
        }
        log.writeLog();
    }
}