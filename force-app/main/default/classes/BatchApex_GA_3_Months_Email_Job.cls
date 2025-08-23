global with sharing class BatchApex_GA_3_Months_Email_Job extends CT_PE.BatchApex_Base_Job {
    // PR-2205
    // Email should be generated when:
    // Pipeline Status = 7.Portfolio (REC_Status__c is the Pipeline Status field for REC, CD_REC__c contains the date)
    // One of the Account Allocations = 'GA'
    // Investment Type <> Securities
    global override Database.QueryLocator start(Database.BatchableContext BC) {
        initialize();
        Set<String> setITREC = new Set<String>{
                'Securities – Investment Grade',
                'Securities – SASB (BIG + Non Control)',
                'Securities – SASB (Control / First Loss)',
                'Securities – Conduit BIG / B-Pieces'
        };

        String sQuery = 'SELECT Id, Name, (select Id, GA_3_Months_Email_Sent__c from Deal_Aux__r) from CT_PE__Project__c where REC_Status__c=\'7. Portfolio\' AND ' +
                'Date_Closed__c < LAST_N_DAYS:90 AND ' +
                '(Allocation_Account_1__c = \'GA\' OR Allocation_Account_2__c = \'GA\' OR Allocation_Account_3__c = \'GA\') AND ' +
                'IT_REC__c not in :setITREC AND ' +
                'Id in (select Deal__c from Deal_Aux__c where GA_3_Months_Email_Sent__c=false)';
        return Database.getQueryLocator(sQuery);
    }

    global override void execute(Database.BatchableContext info, List<SObject> scope) {
        logWrapper.addDescriptionLine('=== execute ===');
        logWrapper.addDescriptionLine('begin execute: ' + Datetime.now());
        logWrapper.addDescriptionLine('scope size: ' + scope.size());
        List<CT_PE__Project__c> lstDeals = (List<CT_PE__Project__c>)scope;
        List<Id> lstDealIds = new List<Id>();
        Map<Id, List<String>> mapDeal_Emails = new Map<Id, List<String>>();

        for (CT_PE__Project__c deal : lstDeals) {
            lstDealIds.add(deal.Id);
            mapDeal_Emails.put(deal.Id, new List<String>());
        }

        String targetId;
        if (jobParameters != null) {
            if (jobParameters.get('Emails') != null) {
                for (CT_PE__Project__c deal : lstDeals) {
                    mapDeal_Emails.get(deal.Id).addAll(CT_UI.Common_Type.convertDelimitedStringToTrimmedList(String.valueOf(jobParameters.get('Emails')), ';'));
                }
            }
            if (jobParameters.get('Target Id') != null) {
                targetId = String.valueOf(jobParameters.get('Target Id'));
            }
        }

        for (CT_PE__Project_Team_Member__c dealTeamMember : [select Id, CT_PE__Project__c, CT_PE__Team_Member__r.Email from CT_PE__Project_Team_Member__c where CT_PE__Project__c in :mapDeal_Emails.keySet()]) {
            mapDeal_Emails.get(dealTeamMember.CT_PE__Project__c).add(dealTeamMember.CT_PE__Team_Member__r.Email);
        }

        List<CT_PE__Notification_Email__c> notificationEmailsToInsert = new List<CT_PE__Notification_Email__c>();
        List<Deal_Aux__c> lstDealAuxToUpdate = new List<Deal_Aux__c>();
        for (CT_PE__Project__c p : lstDeals) {
            CT_PE__Notification_Email__c notificationEmail = new CT_PE__Notification_Email__c();
            notificationEmail.CT_PE__Target_Id__c = targetId;
            notificationEmail.CT_PE__What_Id__c = p.Id;
            notificationEmail.CT_PE__Subject__c = 'Closed Loan Folder Notification - [' + p.Name + ']';
            notificationEmail.CT_PE__To_Addresses__c = String.join(mapDeal_Emails.get(p.Id),';');
            notificationEmail.CT_PE__Template_Unique_Name__c = 'GA_New_Loan_Closed_Reminder_Notification';
            notificationEmail.CT_PE__Delivery_Status__c = 'Pending';
            notificationEmailsToInsert.add(notificationEmail);
            for (Deal_Aux__c dealAux : p.Deal_Aux__r) {
                lstDealAuxToUpdate.add(new Deal_Aux__c(Id=dealAux.Id, GA_3_Months_Email_Sent__c=true));
            }
        }
        try {
            insert notificationEmailsToInsert;
            update lstDealAuxToUpdate;
        } catch (Exception e) {
            System.debug(e.getMessage());
            System.debug(e.getStackTraceString());
            logWrapper.addDescriptionLine('*** Exception Occurred ***');
            logWrapper.addException(e);
        }
        logWrapper.addDescriptionLine('end execute: ' + Datetime.now());
    }

    global override void finish(Database.BatchableContext BC) {
        logWrapper.addDescriptionLine('=== finish ===');
        logWrapper.addDescriptionLine('End Time: ' + Datetime.now());
        logWrapper.writeLog();
    }


    private CT_PE__System_Batch_Job__c  SystemBatchJobSetting = null;
    private Map<String,Object> jobParameters = null;
    private EventLogWrapper logWrapper {get; set;}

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
                    jobParameters =
                            (Map<String, Object>) JSON.deserializeUntyped(SystemBatchJobSetting.CT_PE__Job_Parameters__c);
                } catch (Exception e) {
                    system.debug('Failed to parse job prams: ' + e);
                }
            }
        } else {
            system.debug('No System Batch Job Found');
        }
        if (jobParameters != null) {
            if (jobParameters.get('Emails') != null) {
                logWrapper.addParam('Emails', String.valueOf(jobParameters.get('Emails')));
            }
            if (jobParameters.get('Target Id') != null) {
                logWrapper.addParam('Target Id', String.valueOf(jobParameters.get('Target Id')));
            }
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

        public void addParam(String key, String value) {
            params.put(key, value);
        }

        public void addDescription(String value) {
            description += value;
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
                    CT_PE__Source_Name__c = 'BatchApex_GA_3_Months_Email_Job',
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