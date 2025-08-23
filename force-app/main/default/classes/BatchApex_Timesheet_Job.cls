/**
 * Created by codecaesar on 4/29/20.
 */

global with sharing class BatchApex_Timesheet_Job  extends CT_PE.BatchApex_Base_Job implements Database.Stateful {

    private CT_PE__System_Batch_Job__c  jobDefinition;
    private Map<String,Object> jobParameters;
    private CT_PE__Batch_Aggregate__c aggregateSetting;
    private List<CT_PE__Batch_Aggregate__c> aggregateSettings;
    private CT_PE__System_Event_Log__c log;
    private Integer updateCounter;


    global override Database.QueryLocator start(Database.BatchableContext BC) {
        setup();

        CT_UI.Common_QueryBuilder qb = new CT_UI.Common_QueryBuilder('CT_PE__Project__c');
        qb.addQueryField('ID');
        qb.addQueryField('Name');
        qb.addQueryField('Hours_1__c');
        qb.addQueryField('W_C_Monday_1__c');
        qb.addQueryField('Hours_2__c');
        qb.addQueryField('W_C_Monday_2__c');
        qb.addQueryField('Hours_3__c');
        qb.addQueryField('W_C_Monday_3__c');
        qb.addQueryField('Hours_4__c');
        qb.addQueryField('W_C_Monday_4__c');
        String recordType = 'Europe';
        String WhereClause =  'RecordType.Name = \'' + String.escapeSingleQuotes(recordType) + '\' AND ((Hours_1__c != NULL) OR (Hours_2__c != NULL) OR (Hours_3__c != NULL) OR (Hours_4__c != NULL))';

        if (!String.isBlank(WhereClause)){
            qb.addWhereFilter(WhereClause);
        }

        //qb.setRowLimit(100);

        addLogEvent('Running with query: '+qb.toString());
        addLogEvent('Batch started at '+system.now());
        System.debug(qb.toString());
        return Database.getQueryLocator(qb.toString());
    }
    global override void execute(Database.BatchableContext BC, List<sObject> scope){
        List <CT_PE__Project__c> DealList = (List<CT_PE__Project__c>)scope;
        for (CT_PE__Project__c thisDeal : DealList){
            System.debug(''+thisDeal.Name);
        }

        List<Date> PeriodList = new List<Date>();
        Map<Date, CT_PE__Timesheet_Period__c> TimesheetPeriodListMap = new Map<Date, CT_PE__Timesheet_Period__c>();

        List<CT_PE__Timesheet_Period__c> TimesheetPeriodList = [select Id , Name , CT_PE__Description__c ,
                CT_PE__End__c , CT_PE__Start__c , CT_PE__Timesheet_Type__c
        from CT_PE__Timesheet_Period__c
        WHERE CT_PE__Timesheet_Type__r.Name = 'KKR Europe'];
        System.debug(''+TimesheetPeriodList);

        ID TimePeriodTypeID = TimesheetPeriodList.get(0).CT_PE__Timesheet_Type__c;

        for(CT_PE__Timesheet_Period__c thisPeriod: TimesheetPeriodList) {
            TimesheetPeriodListMap.put(thisPeriod.CT_PE__Start__c, thisPeriod);
        }
        List<CT_PE__Timesheet__c> TimesheetList = new List<CT_PE__Timesheet__c>();
        System.debug(TimesheetPeriodListMap);
        List<TimeSheetLineItem> TimeSheetLineItemList = new List<TimeSheetLineItem>();
        for (CT_PE__Project__c thisDeal : DealList) {
            System.debug(''+thisDeal);
            if (thisDeal.W_C_Monday_1__c!= NULL && thisDeal.Hours_1__c != NULL) {
                CT_PE__Timesheet_Period__c Period;
                for(CT_PE__Timesheet_Period__c thisPeriod: TimesheetPeriodList) {
                    if (thisDeal.W_C_Monday_1__c >= thisPeriod.CT_PE__Start__c && thisDeal.W_C_Monday_1__c <= thisPeriod.CT_PE__End__c) Period = thisPeriod;
                }
                if (Period != NULL) {


                    CT_PE__Timesheet__c thisTimeSheet = new CT_PE__Timesheet__c();

                    thisTimeSheet.CT_PE__Timesheet_Period__c = Period.ID;
                    thisTimeSheet.Name = Period.ID;
                    thisTimeSheet.CompositeID__c = Period.ID;
                    TimesheetList.add(thisTimeSheet);
                    TimeSheetLineItem newTimeSheetLineItem = new TimeSheetLineItem(thisDeal.ID, thisTimeSheet.CT_PE__Contact__c, thisDeal.Hours_1__c, Period.ID, thisTimeSheet.CompositeID__c);
                    TimeSheetLineItemList.add(newTimeSheetLineItem);
                }

            }

            if (thisDeal.W_C_Monday_2__c!= NULL && thisDeal.Hours_2__c != NULL) {
                CT_PE__Timesheet_Period__c Period;
                for(CT_PE__Timesheet_Period__c thisPeriod: TimesheetPeriodList) {
                    if (thisDeal.W_C_Monday_2__c >= thisPeriod.CT_PE__Start__c && thisDeal.W_C_Monday_2__c <= thisPeriod.CT_PE__End__c) {
                        Period = thisPeriod;
                    } else {
                        System.debug('ELSE::'+thisDeal.W_C_Monday_2__c+'!='+thisPeriod.CT_PE__Start__c);
                    }
                }
                if (Period != NULL) {
                    System.debug(''+Period);

                    CT_PE__Timesheet__c thisTimeSheet = new CT_PE__Timesheet__c();

                    thisTimeSheet.CT_PE__Timesheet_Period__c = Period.ID;
                    thisTimeSheet.Name = Period.ID;
                    thisTimeSheet.CompositeID__c = Period.ID;
                    TimesheetList.add(thisTimeSheet);
                    TimeSheetLineItem newTimeSheetLineItem = new TimeSheetLineItem(thisDeal.ID, thisTimeSheet.CT_PE__Contact__c, thisDeal.Hours_2__c, Period.ID, thisTimeSheet.CompositeID__c);
                    TimeSheetLineItemList.add(newTimeSheetLineItem);
                }


            }

            if (thisDeal.W_C_Monday_3__c!= NULL && thisDeal.Hours_3__c != NULL) {
                CT_PE__Timesheet_Period__c Period;
                for(CT_PE__Timesheet_Period__c thisPeriod: TimesheetPeriodList) {
                    if (thisDeal.W_C_Monday_3__c >= thisPeriod.CT_PE__Start__c && thisDeal.W_C_Monday_3__c <= thisPeriod.CT_PE__End__c) Period = thisPeriod;
                }
                if (Period != NULL) {


                    CT_PE__Timesheet__c thisTimeSheet = new CT_PE__Timesheet__c();

                    thisTimeSheet.CT_PE__Timesheet_Period__c = Period.ID;
                    thisTimeSheet.Name = Period.ID;
                    thisTimeSheet.CompositeID__c = Period.ID;
                    TimesheetList.add(thisTimeSheet);
                    TimeSheetLineItem newTimeSheetLineItem = new TimeSheetLineItem(thisDeal.ID, thisTimeSheet.CT_PE__Contact__c, thisDeal.Hours_3__c, Period.ID, thisTimeSheet.CompositeID__c);
                    TimeSheetLineItemList.add(newTimeSheetLineItem);
                }
            }

            if (thisDeal.W_C_Monday_4__c!= NULL && thisDeal.Hours_4__c != NULL) {
                CT_PE__Timesheet_Period__c Period;
                for(CT_PE__Timesheet_Period__c thisPeriod: TimesheetPeriodList) {
                    if (thisDeal.W_C_Monday_4__c >= thisPeriod.CT_PE__Start__c && thisDeal.W_C_Monday_4__c <= thisPeriod.CT_PE__End__c) Period = thisPeriod;
                }
                if (Period != NULL) {


                    CT_PE__Timesheet__c thisTimeSheet = new CT_PE__Timesheet__c();

                    thisTimeSheet.CT_PE__Timesheet_Period__c = Period.ID;
                    thisTimeSheet.Name = Period.ID;
                    thisTimeSheet.CompositeID__c = Period.ID;
                    TimesheetList.add(thisTimeSheet);
                    TimeSheetLineItem newTimeSheetLineItem = new TimeSheetLineItem(thisDeal.ID, thisTimeSheet.CT_PE__Contact__c, thisDeal.Hours_4__c, Period.ID, thisTimeSheet.CompositeID__c);
                    TimeSheetLineItemList.add(newTimeSheetLineItem);
                }
            }

        }
        Set<CT_PE__Timesheet__c> TimesheetSet = new Set<CT_PE__Timesheet__c>(TimesheetList);
        List<CT_PE__Timesheet__c> TimesheetInsert = new List<CT_PE__Timesheet__c>();
        TimesheetInsert.addAll(TimesheetSet);
        upsert TimesheetInsert CompositeID__c;
//
        Map<String, CT_PE__Timesheet__c> TimesheetMap  = new Map<String, CT_PE__Timesheet__c>();
        for (CT_PE__Timesheet__c thisTimesheet :  TimesheetSet) {
            TimesheetMap.put(thisTimesheet.CompositeID__c, thisTimesheet);
        }
        List<CT_PE__Timesheet_Line_Item__c> TimeSheetLineItemUpsertList = new List<CT_PE__Timesheet_Line_Item__c>();
        for (TimeSheetLineItem thisTimeSheetLineItem : TimeSheetLineItemList) {
            CT_PE__Timesheet__c thisTimesheet = TimesheetMap.get(thisTimeSheetLineItem.TimesheetCompositeID);
            if (thisTimesheet != null) {
                CT_PE__Timesheet_Line_Item__c thisLineItem = new CT_PE__Timesheet_Line_Item__c();
                thisLineItem.CT_PE__Units__c = thisTimeSheetLineItem.HourUnits;
                thisLineItem.CT_PE__Timesheet__c = thisTimesheet.ID;
                thisLineItem.CT_PE__Related_Project__c = thisTimeSheetLineItem.RelatedProjectID;
                thisLineItem.CompositeID__c = thisTimeSheetLineItem.CompositeID;
                TimeSheetLineItemUpsertList.add(thisLineItem);
            }

        }
        Map<String, CT_PE__Timesheet_Line_Item__c> lineMap = new Map<String, CT_PE__Timesheet_Line_Item__c>();
        List<CT_PE__Timesheet_Line_Item__c> TimeSheetLineItemUpsertList2 = new List<CT_PE__Timesheet_Line_Item__c>();
        for (CT_PE__Timesheet_Line_Item__c thisItem : TimeSheetLineItemUpsertList) {
            lineMap.put(thisItem.CompositeID__c, thisItem);
        }
        for (String Composite : lineMap.keySet()) {
            TimeSheetLineItemUpsertList2.add(lineMap.get(Composite));
        }

        upsert TimeSheetLineItemUpsertList2 CompositeID__c;


    }
    global override void finish(Database.BatchableContext BC){

    }

    private void addLogEvent(String message){
        log.CT_PE__Event_Description__c += message +'\n';
    }

    private void addLogException(String message){
        if(log.CT_PE__Exception_Description__c.length()<=30000){
            log.CT_PE__Exception_Description__c += message +'\n';
        }

        log.CT_PE__Exception_Occured__c = true;
    }

    private void setup(){
        updateCounter = 0;

        log = new CT_PE__System_Event_Log__c();
        log.CT_PE__Source_Name__c = 'BatchApex_Timesheet';
        log.CT_PE__Source_Type__c = 'Batch Apex';
        SystemBatchJobName = 'Timesheet Batch';

        List<CT_PE__System_Batch_Job__c> systemBatchJob = [
                SELECT Id, Name, CT_PE__Job_Parameters__c, CT_PE__Active__c, CT_PE__Apex_Class__c, CT_PE__Last_Query_Date_Time__c, CT_PE__Frequency_Minutes__c, CT_PE__Next_Run__c,
                        CT_PE__Last_Trigger_Id__c, CT_PE__Query_Where_Clause__c, CT_PE__Related_Query_Where_Clause__c, CT_PE__Batch_Iterator_Type__c, CT_PE__Scope_Size__c
                FROM CT_PE__System_Batch_Job__c
                WHERE CT_PE__Active__c = true AND Name =: SystemBatchJobName
                LIMIT 1
        ];
        if (systemBatchJob.size() > 0) {
            jobDefinition = systemBatchJob.get(0);
            log.CT_PE__Source_Parameters__c = jobDefinition.CT_PE__Job_Parameters__c;
            log.CT_PE__System_Batch_Job__c = jobDefinition.Id;
            log.CT_PE__Event_Description__c = '';
            log.CT_PE__Exception_Description__c = '';
        } else {
            system.debug('No System Batch Job Found');
            log.CT_PE__Event_Description__c = 'Failed to locate job with name: '+SystemBatchJobName;
            log.CT_PE__Exception_Occured__c = true;
        }
    }


    public class TimeSheetLineItem {
        public ID RelatedProjectID;
        public ID ContactID;
        public ID DatePeriod;
        public Decimal HourUnits;
        public String CompositeID;
        public String TimesheetCompositeID;
        public TimeSheetLineItem (ID thisRelatedProjectID, ID thisContactID, Decimal thisHourUnits, ID thisDatePeriod, String thisTimesheetCompositeID) {
            this.RelatedProjectID = thisRelatedProjectID;
            this.ContactID = thisContactID;
            this.HourUnits = thisHourUnits;
            this.DatePeriod = thisDatePeriod;
            this.CompositeID = this.ContactID+'|'+this.RelatedProjectID+'|'+this.DatePeriod;
            this.TimesheetCompositeID = thisTimesheetCompositeID;
        }
    }
}