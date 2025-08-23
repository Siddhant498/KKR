global with sharing class BatchApex_Deal_UpdateCuratedStatus implements Database.Batchable<SObject>, Database.Stateful {
    private final Set<Id> setCompanyId;
    private final Set<String> setDealRecordTypeNameFilter = new Set<String> {Constants.DEAL_RECORD_TYPE_NAME_EURPORE};
    private final Set<String> setDealCuratedStatusFilter = new Set<String> {null, Constants.DEAL_CURATED_STATUS_REMOVED};
    private final Set<String> setDealStageFilter = new Set<String> {
            Constants.DEAL_STAGE_EARLY_DILIGENCE,
            Constants.DEAL_STAGE_FIRST_ROUND_BIDS,
            Constants.DEAL_STAGE_BINDING_BIDS,
            Constants.DEAL_STAGE_COMPLETED
    };

    private EventLogger objEventLogger;
    private Integer scopeSize = 0;

    global BatchApex_Deal_UpdateCuratedStatus(Set<Id> setCompanyId) {
        this.setCompanyId = setCompanyId;
        this.objEventLogger = new EventLogger('BatchApex', BatchApex_Deal_UpdateCuratedStatus.class.getName());
    }

    global Database.QueryLocator start(Database.BatchableContext ctx) {
        objEventLogger.addDescriptionLine('=== start ===');
        objEventLogger.addDescriptionLine('Start Time: ' + Datetime.now());
        String strQuery = 'SELECT Id, CT_PE__Account__c, Company_Interest_Level__c, DC__c, DC__r.LastName,  ' +
                'RecordTypeId, CS__c, Deal_Stage__c  ' +
                'FROM CT_PE__Project__c ' +
                'WHERE RecordType.Name IN :setDealRecordTypeNameFilter ' +
                //'AND CS__c IN :setDealCuratedStatusFilter ' +
                'AND Deal_Stage__c IN :setDealStageFilter ' +
                'AND CT_PE__Account__c IN :setCompanyId';
        return Database.getQueryLocator(strQuery);
    }

    global void execute(Database.BatchableContext ctx, List<CT_PE__Project__c> scope) {
        scopeSize = scope.size();
        // Update Curated Status for Deals (scope)
        new Deal_Trigger_Handler().handleUpdateCuratedStatus(scope, null, true);

        Integer i =0;
        for(Database.SaveResult objSaveResult : Database.update(scope, false)) {
            if(!objSaveResult.isSuccess()) {
                objEventLogger.addExceptionLine('=== Error - Deal Id ' + scope[i].Id + ' ===');
                for(Database.Error objError : objSaveResult.getErrors()) {
                    objEventLogger.addExceptionLine(objError.getMessage());
                }
            }
            i++;
        }
    }

    global void finish(Database.BatchableContext ctx) {
        if(scopeSize>0) {
            objEventLogger.addDescriptionLine('=== finish ===');
            objEventLogger.addDescriptionLine('End Time: ' + Datetime.now());
            objEventLogger.writeLog();
        }
    }

}