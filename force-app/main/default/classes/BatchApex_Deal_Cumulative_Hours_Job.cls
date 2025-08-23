@JsonAccess(serializable='always' deserializable='always')
global with sharing class BatchApex_Deal_Cumulative_Hours_Job extends CT_PE.BatchApex_Base_Job {

    global override Database.QueryLocator start(Database.BatchableContext BC) {
        initialize();

        String sQuery = 'SELECT Id from CT_PE__Project__c where Cumulative_Hours_Batch__c != null and Cumulative_Hours_Batch__c > 0';
        logWrapper.addDescriptionLine('Query: ' + sQuery);
        return Database.getQueryLocator(sQuery);
    }

    global override void execute(Database.BatchableContext info, List<SObject> scope) {
        logWrapper.addDescriptionLine('=== execute ===');
        logWrapper.addDescriptionLine('begin execute: ' + Datetime.now());
        logWrapper.addDescriptionLine('scope size: ' + scope.size());
        List<CT_PE__Project__c> lstDeals = (List<CT_PE__Project__c>)scope;
        List<Id> lstDealIds = new List<Id>();

        logWrapper.addDescriptionLine('Processing Project IDs:');
        for (CT_PE__Project__c deal : lstDeals) {
            lstDealIds.add(deal.Id);
            logWrapper.addDescriptionLine('- ' + deal.Id);
        }

        try {
            TimesheetLineItem_Handler objHandler = new TimesheetLineItem_Handler();
            objHandler.updateCumulativeHoursFromDeals(lstDealIds);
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
        } else {
            system.debug('No System Batch Job Found');
        }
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
            String sourceName = 'BatchApex_Deal_Cumulative_Hours_Job';
            String batchJob = [SELECT id FROM CT_PE__System_Batch_Job__c WHERE CT_PE__Apex_Class__c =: sourceName LIMIT 1].id;

            CT_PE__System_Event_Log__c eventLog = new CT_PE__System_Event_Log__c(
                    CT_PE__Source_Type__c = 'Batch Apex',
                    CT_PE__Source_Name__c = sourceName,
                    CT_PE__System_Batch_Job__c = batchJob,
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