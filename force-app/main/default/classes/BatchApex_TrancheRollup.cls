@JsonAccess(serializable='always' deserializable='always')
global with sharing class BatchApex_TrancheRollup extends CT_PE.BatchApex_Base_Job implements Database.Stateful {
    private CT_PE__System_Batch_Job__c jobDefinition;
    //private EventLogger logger;

    global override Database.QueryLocator start(Database.BatchableContext ctx) {
        setup();
        //AND Deal__c = \'a0q7c000007XpVnAAK\'
        CT_UI.Common_QueryBuilder qb = new CT_UI.Common_QueryBuilder('Tranche__c');
        qb.addQueryField('Id');
        qb.addQueryField('isDeleted');
        qb.addQueryField('Deal__c');        
        qb.addQueryField('Total_Deal_Size_MM__c');
        qb.addWhereFilter('Deal__c != null AND Deal__r.RecordType.Name = \'Real Estate Credit - Securities\' AND Total_Deal_Size_MM__c != null');
        System.debug(qb);
        if (!String.isBlank(jobDefinition.CT_PE__Query_Where_Clause__c)) {
            qb.addWhereFilter(jobDefinition.CT_PE__Query_Where_Clause__c);
        }

        log.addMessage('Running with query: ' + qb.toString());
        log.addMessage('Batch job started at ' + System.now());

        return Database.getQueryLocator(qb.toString());
    }

    global override void execute(Database.BatchableContext ctx, List<sObject> scope) {
    try {
        Set<Id> uniqueDealIds = new Set<Id>();

        for (sObject record : scope) {
            Tranche__c tranche = (Tranche__c)record;
            uniqueDealIds.add(tranche.Deal__c);
        }

        Map<Id, Decimal> dealIdToTotalDealSize = new Map<Id, Decimal>();
        for (AggregateResult result : [
            SELECT Deal__c, SUM(Total_Deal_Size_MM__c) totalDealSize
            FROM Tranche__c
            WHERE Deal__c IN :uniqueDealIds
            GROUP BY Deal__c
        ]) {
            Id dealId = (Id)result.get('Deal__c');
            Decimal totalDealSize = (Decimal)result.get('totalDealSize');

            dealIdToTotalDealSize.put(dealId, totalDealSize);
        }

        List<CT_PE__Project__c> dealsToUpdate = new List<CT_PE__Project__c>();

        for (CT_PE__Project__c deal : [
            SELECT Id, KKR_Total_Deal_Size__c
            FROM CT_PE__Project__c
            WHERE Id IN :dealIdToTotalDealSize.keySet()
        ]) {
            Id dealId = deal.Id;
            Decimal totalDealSize = dealIdToTotalDealSize.get(dealId);

            if (totalDealSize != deal.KKR_Total_Deal_Size__c) {
                deal.KKR_Total_Deal_Size__c = totalDealSize;
                dealsToUpdate.add(deal);
            }
        }  
        if (!dealsToUpdate.isEmpty()) {
            System.debug('Updating deals ' + dealsToUpdate);
            update dealsToUpdate;
       	 }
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
        if (Test.isRunningTest()) {
        SystemBatchJobName = 'Aggregate - Deal - Tranche FF Amt';
        } 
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
        System.debug('Name is ' + SystemBatchJobName);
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