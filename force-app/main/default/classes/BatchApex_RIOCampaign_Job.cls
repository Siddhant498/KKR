global with sharing class BatchApex_RIOCampaign_Job extends CT_PE.BatchApex_Base_Job {
    List<Mailing_Recipient__c> lstMailingRecipientsToInsert;
    private EventLogWrapper logWrapper {get; set;}
    private Integer scopeSize {get;set;}

    private static final string ADHOCMAILING = 'Ad Hoc Mailing';
    global override Database.QueryLocator start(Database.BatchableContext BC) {
        initialize();

        String query = 'select Id, To_Active_Investors_Only__c, Fund__c, Investor__c, Doc_Type_1__c, Contact_Types_Exclude__c from Campaign where Member_Status__c=\'Submitted\' and Disable_Member_Generation__c=false';
        logWrapper.addDescriptionLine('Scope query: ' + query);

        return Database.getQueryLocator(query);
    }

    global override void execute(Database.BatchableContext info, List<SObject> scope) {
        logWrapper.addDescriptionLine('=== execute ===');
        logWrapper.addDescriptionLine('scope size: ' + scope.size());
        scopeSize = scope.size();
        if (scope.size() > 0) {
            //try {
            List<Campaign> lstCampaigns = (List<Campaign>) scope;
            List<Campaign> lstCampaignsToUpdate = new List<Campaign>();
            for (Campaign c : lstCampaigns) {
                //c.RIO_Campaign_Job_Fired__c = true;
                //c.RIO_Campaign_Delete_Fired__c = false;
                c.Member_Status__c = 'Calculating';
                c.Generate_Contact_Status__c = Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_IN_PROGRESS;
                //c.Rollup_Status__c = 'Submitted';
                c.Last_Generate_Contacts_Time__c = System.now();
                lstCampaignsToUpdate.add(c);
            }
            Database.SaveResult[] srList = Database.update(lstCampaignsToUpdate,false);

            Integer iterator = 0;
            for (Database.SaveResult sr : srList) {
                if (!sr.isSuccess()) {
                    Id saveResultId = lstCampaignsToUpdate[iterator].Id;
                    iterator++;
                    logWrapper.addDescriptionLine('Campaign Failed to Update: ' + saveResultId);
                    logWrapper.addDescriptionLine('Error: ' + sr.getErrors());
                }
            }
            //} catch (exception e) {
            //system.debug('Exception occurred: ' + e.getMessage() + ' [' + e.getLineNumber() + ']');
            //logWrapper.addDescriptionLine('*** Exception Occurred ***');
            //logWrapper.addException(e);
            //}
        }
    }

    global override void finish(Database.BatchableContext BC) {
        Database.executeBatch(new BatchApex_GenerateContacts_Job(), 100);

        if (scopeSize > 0) {
            logWrapper.addDescriptionLine('=== finish ===');
            logWrapper.addDescriptionLine('End Time: ' + Datetime.now());
            logWrapper.writeLog();
        }
    }


    private CT_PE__System_Batch_Job__c  SystemBatchJobSetting = null;
    //private CT_PE__BatchApex_Statistics Statistics = null;
    //private BatchApex_EventLog EventLog = null;
    private Map<String,Object> jobParameters = null;

    private void initialize() {

        lstMailingRecipientsToInsert = new List<Mailing_Recipient__c>();
        logWrapper = new EventLogWrapper();
        /*logWrapper.addParam('User office region', officeRegion);
        logWrapper.addParam('OrgWideEmailAddress', owea.Id);
        logWrapper.addParam('Test email address', testEmailAddress);
        logWrapper.addParam('Only send ONE email', onlyOneEmail + '');*/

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

        public void writeLog() {
            if (description.length() >= 32768) description = description.substring(0, 32767);

            CT_PE__System_Event_Log__c eventLog = new CT_PE__System_Event_Log__c(
                    CT_PE__Source_Type__c = 'Batch Apex',
                    CT_PE__Source_Name__c = 'BatchApex_RIOCampaign_Job',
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