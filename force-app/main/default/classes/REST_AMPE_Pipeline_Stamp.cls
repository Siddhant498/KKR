global with sharing class REST_AMPE_Pipeline_Stamp implements Schedulable{
    @TestVisible private static List<CT_PE_Project_c__x> mockedRequests = new List<CT_PE_Project_c__x>();
    @TestVisible private static List<CT_PE_Project_c__x> mockedRequestsNT = new List<CT_PE_Project_c__x>();
    
    global void execute(SchedulableContext sc){
        doGet();
    }
    global static void doGet() {
        insertPipelineDeals();
    }
    @future(callout=true)
    global static void insertPipelineDeals(){
        //active bucket
        List<CT_PE__Project__c> activedeals = [SELECT id, Name FROM CT_PE__Project__c WHERE
                                               (Exclude_CRG__c = FALSE AND RecordType.Name = 'Private Equity - CRG' AND Primary_Office_Region__c = 'Americas' AND CT_PE__Status__c = 'Active Evaluation' AND BU__c INCLUDES ('AMPE', 'AMPE-Core', 'Balance Sheet', 'TBD'))
                                               OR
                                               (((Pipeline_Status_FIG__c = 'Active discussions (higher current resource intensity)' OR Pipeline_Status_FIG__c = 'Active') OR ((Pipeline_Status_FIG__c = 'Active' OR Pipeline_Status_FIG__c = 'Active') AND Is_Add_on__c = 'TRUE')) AND (RecordTypeId = '0121H000001ECP8QAO' OR RecordTypeId = '0121H000001NDP8QAO'))
                                               OR
                                               (((Review_Timing_HC__c = 'Active') OR ((Review_Timing_HC__c = 'Active') AND Is_Add_on__c = 'TRUE')) AND RecordTypeId = '0121H000001eXZ5QAM')
                                               OR
                                               (((RT__c = '2nd Round Active Deals' AND PnP__c = 'Priority') OR ((RT__c = 'Active (Ongoing process, NDA in place, Imminent NDA receipt, Active proprietary review)' AND PnP__c = 'Priority'))) AND RecordTypeId = '0121H000001NEvJQAW' AND Portfolio_Add_On__c != TRUE)
                                               OR
                                               ((Status_TMT__c = 'Active') AND (CT_PE__Sector__c = 'Software' OR CT_PE__Sector__c = 'Internet') AND RecordTypeId = '0121H000001NEvOQAW')
                                               OR
                                               ((Status_TMT__c = 'Active') AND (CT_PE__Sector__c != 'Software' AND CT_PE__Sector__c != 'Internet') AND RecordTypeId = '0121H000001NEvOQAW')
                                               OR
                                               (((Review_Timing_HC__c = 'Active') OR ((Review_Timing_HC__c = 'Active') AND Is_Add_on__c = 'TRUE')) AND RecordTypeId = '0121H000001eXZ4QAM')];
        System.debug('Active Deals ===> '+activedeals.size());
        List<CT_PE_Project_c__x> activeNGT = (!mockedRequests.isEmpty()) ? mockedRequests : [SELECT id, Name__c FROM CT_PE_Project_c__x WHERE CT_PE_Status_c__c = 'Active' AND Deal_Stage_c__c = 'Advanced Diligence' AND Region_c__c = 'US'];
        System.debug('Active NGT Deals ===> '+activeNGT.size());
        //near term bucket
        List <CT_PE__Project__c> neartermdeals = [SELECT id, Name FROM CT_PE__Project__c WHERE
                                                  (Exclude_CRG__c = FALSE AND (RecordType.Name = 'Private Equity - CRG' AND Primary_Office_Region__c = 'Americas' AND Timing_CRG__c = 'Next 12 Months' AND CT_PE__Status__c = 'Tracked' AND Priority_CRG__c = 'Pipeline - Tier I'))
                                                  OR
                                                  ((Status_TMT__c = 'Early') AND (CT_PE__Sector__c = 'Software' or CT_PE__Sector__c = 'Internet') AND RecordTypeId = '0121H000001NEvOQAW')
                                                  OR
                                                  (((Pipeline_Status_FIG__c = 'Next 6 Months') OR ((Pipeline_Status_FIG__c = 'Next 6 Months') AND Is_Add_on__c = 'FALSE')) AND (RecordTypeId = '0121H000001ECP8QAO' OR RecordTypeId = '0121H000001NDP8QAO'))
                                                  OR
                                                  (((Review_Timing_HC__c = 'Active Pipeline') OR ((Review_Timing_HC__c = 'Active Pipeline') AND Is_Add_on__c = 'TRUE')) AND RecordTypeId = '0121H000001eXZ5QAM')
                                                  OR
                                                  ((RT__c = 'Next 3 Months / Proprietary Ideas' AND PnP__c = 'Priority') AND RecordTypeId = '0121H000001NEvJQAW' AND Portfolio_Add_On__c != TRUE)
                                                  OR
                                                  ((Status_TMT__c = 'Early') AND (CT_PE__Sector__c != 'Software' AND CT_PE__Sector__c != 'Internet') AND RecordTypeId = '0121H000001NEvOQAW')
                                                  OR
                                                  (((Review_Timing_HC__c = 'Active Pipeline') OR ((Review_Timing_HC__c = 'Active Pipeline') AND Is_Add_on__c = 'TRUE')) AND RecordTypeId = '0121H000001eXZ4QAM')];
        System.debug('Near Term Deals ===> '+neartermdeals.size());
        List<CT_PE_Project_c__x> neartermNGT = (!mockedRequestsNT.isEmpty()) ? mockedRequestsNT : [SELECT id, Name__c FROM CT_PE_Project_c__x WHERE 
                                                CT_PE_Status_c__c = 'Active' AND Deal_Stage_c__c = 'Early Diligence' AND Region_c__c = 'US'];
        System.debug('Near Term NGT Deals ===> '+neartermNGT.size());
        
        //active deals insert
        List<AMPE_Pipeline_Report_Stamp__c> activestampdeals = new List<AMPE_Pipeline_Report_Stamp__c>();
        for(Integer i=0; i<activedeals.size();i++){
            AMPE_Pipeline_Report_Stamp__c stampactive = new AMPE_Pipeline_Report_Stamp__c();
            stampactive.DealId__c = String.valueOf(activedeals[i].id);
            stampactive.Deal_Name__c = String.valueOf(activedeals[i].Name);
            stampactive.Date__c = System.today();
            stampactive.Report_Bucket__c = 'Active Priority';
            activestampdeals.add(stampactive);
        }
        for(Integer i=0; i<activeNGT.size();i++){
            AMPE_Pipeline_Report_Stamp__c stampangt = new AMPE_Pipeline_Report_Stamp__c();
            stampangt.DealId__c = String.valueOf(activeNGT[i].id);
            stampangt.Deal_Name__c = String.valueOf(activeNGT[i].Name__c);
            stampangt.Date__c = System.today();
            stampangt.Report_Bucket__c = 'Active Priority';
            activestampdeals.add(stampangt);
        }
        System.debug('Total Active Being Inserted ===> '+activestampdeals.size());
        insert activestampdeals;
        //insert neart term
        List<AMPE_Pipeline_Report_Stamp__c> nearstampdeals = new List<AMPE_Pipeline_Report_Stamp__c>();
        for(Integer i=0; i<neartermdeals.size();i++){
            AMPE_Pipeline_Report_Stamp__c stampnear = new AMPE_Pipeline_Report_Stamp__c();
            stampnear.DealId__c = String.valueOf(neartermdeals[i].id);
            stampnear.Deal_Name__c = String.valueOf(neartermdeals[i].Name);
            stampnear.Date__c = System.today();
            stampnear.Report_Bucket__c = 'Near-Term Priority';
            nearstampdeals.add(stampnear);
        }
        for(Integer i=0; i<neartermNGT.size();i++){
            AMPE_Pipeline_Report_Stamp__c stampnnear = new AMPE_Pipeline_Report_Stamp__c();
            stampnnear.DealId__c = String.valueOf(neartermNGT[i].id);
            stampnnear.Deal_Name__c = String.valueOf(neartermNGT[i].Name__c);
            stampnnear.Date__c = System.today();
            stampnnear.Report_Bucket__c = 'Near-Term Priority';
            nearstampdeals.add(stampnnear);
        }
        
        System.debug('Total Near Term Being Inserted ===> '+nearstampdeals.size());
        insert nearstampdeals;
    }
    
}