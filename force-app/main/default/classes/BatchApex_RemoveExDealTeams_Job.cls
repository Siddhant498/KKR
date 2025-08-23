global with sharing class BatchApex_RemoveExDealTeams_Job extends CT_PE.BatchApex_Base_Job {
    private CT_PE__System_Batch_Job__c  SystemBatchJobSetting = null;
    private Map<String,Object> jobParameters = null;
    private EventLogWrapper logWrapper {get; set;}

    global override Database.QueryLocator start(Database.BatchableContext BC) {
        initialize();

        Date startDate;
        if (jobParameters != null && jobParameters.get('Start Date') != null)
            startDate = Date.parse(String.valueOf(jobParameters.get('Start Date')));

        String sQuery = 'SELECT Id from CT_PE__Project_Team_Member__c where CT_PE__Team_Member__r.Current_Employee__c = false';
        if (startDate != null)
            sQuery += ' and CT_PE__Project__r.CreatedDate > :startDate';

        return Database.getQueryLocator(sQuery);
    }

    global override void execute(Database.BatchableContext info, List<SObject> scope) {
        logWrapper.addDescriptionLine('=== execute ===');
        logWrapper.addDescriptionLine('scope size: ' + scope.size());

        List<CT_PE__Project_Team_Member__c> lstDealTeamMembers = (List<CT_PE__Project_Team_Member__c>)scope;

        try {
            CT_UI.Common_Database.secureDelete2(lstDealTeamMembers, false);
        } catch (Exception e) {
            logWrapper.addDescriptionLine('*** Exception Occurred ***');
            logWrapper.addException(e);
        }

    }

    global override void finish(Database.BatchableContext BC) {
        logWrapper.addDescriptionLine('=== finish ===');
        logWrapper.addDescriptionLine('End Time: ' + Datetime.now());
        logWrapper.writeLog();
    }

    private void initialize() {
        logWrapper = new EventLogWrapper();

        logWrapper.addDescriptionLine('=== start ===');
        logWrapper.addDescriptionLine('Start Time: ' + Datetime.now());

        // GET SETTING
        List<CT_PE__System_Batch_Job__c> systemBatchJob = [
                SELECT Id, Name, CT_PE__Job_Parameters__c, CT_PE__Active__c, CT_PE__Apex_Class__c, CT_PE__Last_Query_Date_Time__c, CT_PE__Frequency_Minutes__c, CT_PE__Next_Run__c,
                        CT_PE__Last_Trigger_Id__c, CT_PE__Query_Where_Clause__c, CT_PE__Related_Query_Where_Clause__c, CT_PE__Batch_Iterator_Type__c, CT_PE__Scope_Size__c
                FROM CT_PE__System_Batch_Job__c
                WHERE CT_PE__Active__c = true AND Name =: SystemBatchJobName
                LIMIT 1
        ];
        if (systemBatchJob.size() > 0) {
            SystemBatchJobSetting = systemBatchJob.get(0);

            if(!String.isBlank(SystemBatchJobSetting.CT_PE__Job_Parameters__c)){
                try {
                    jobParameters = (Map<String, Object>) JSON.deserializeUntyped(SystemBatchJobSetting.CT_PE__Job_Parameters__c);
                } catch (Exception e) {
                    system.debug('Failed to parse job prams: ' + e);
                }
            }
        } else {
            system.debug('No System Batch Job Found');
        }

        // SETUP STATISTICS
        //Statistics = new BatchApex_Statistics();

        // SETUP EVENT LOG
        //EventLog = new BatchApex_EventLog(SystemBatchJobSetting);

    }

    private class EventLogWrapper {
        private Map<String,String> params {get; set;}
        private String description {get; set;}
        private String exceptionDescription {get; set;}

        public EventLogWrapper() {
            params = new Map<String,String>();
            description = '';
            exceptionDescription = '';
        }

        public void addDescriptionLine(String value) {
            description += value + '\n';
        }

        public void addException(Exception e) {
            exceptionDescription += '[line ' + e.getLineNumber() + '] : ' + e.getMessage() + '\n';
            exceptionDescription += e.getStackTraceString() + '\n';
            exceptionDescription += e.getTypeName() + '\n';
            exceptionDescription += e.getCause() + '\n';
        }

        public void writeLog() {
            if (description.length() >= 32768) description = description.substring(0, 32767);

            CT_PE__System_Event_Log__c eventLog = new CT_PE__System_Event_Log__c(
                    CT_PE__Source_Type__c = 'Batch Apex',
                    CT_PE__Source_Name__c = 'BatchApex_RemoveExDealTeams_Job',
                    CT_PE__Event_Description__c = description,
                    CT_PE__Source_Parameters__c = params + ''
            );
            if (String.isNotEmpty(exceptionDescription)) {
                eventLog.CT_PE__Exception_Occured__c = true;
                eventLog.CT_PE__Exception_Description__c = exceptionDescription;
            }
            CT_UI.Common_Database.secureInsert2(eventLog);
        }
    }
}