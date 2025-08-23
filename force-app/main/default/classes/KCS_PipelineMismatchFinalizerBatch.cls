/**
* @description  This batch class responsible for Opportunity records update based on audit object.
* @author       Ness Digital Engineering
* @Story        KS1-4449
* @date         2025-05-28
* @since        2025-05-30
* Test Class    KCS_PipelineMismatchFinalizerBatchTest
*/
public class KCS_PipelineMismatchFinalizerBatch implements Database.Batchable<SObject>, Database.Stateful,Schedulable {
    
    private static final Set<String> relevantFields = new Set<String>{
            'Amount',
            'KCS_Product_Midpoint_Amount__c',
            'KCS_Product_Confidence__c',
            'KCS_RM_Confidence__c'
            };
                private Integer gracePeriodDays = Integer.valueOf(Label.KCS_Pipeline_Grace_Period);
    public Database.QueryLocator start(Database.BatchableContext bc) {
        
        DateTime startDate = System.now().addDays(-(gracePeriodDays + 1));
        DateTime endDate = System.now().addDays(-gracePeriodDays);
        System.debug('startDate'+startDate);
        System.debug('endDate'+endDate);
        return Database.getQueryLocator([
            SELECT Id, GWS_Record_Id__c, GWS_Object__c, GWS_Field__c, GWS_New_Value__c, GWS_Old_Value__c, CreatedDate
            FROM GWS_Audit__c
            WHERE GWS_Object__c = 'Opportunity'
            AND GWS_Field__c IN :relevantFields
            AND CreatedDate >= : startDate
            AND CreatedDate < :endDate
        ]);
    }
    
    public void execute(Database.BatchableContext bc, List<GWS_Audit__c> auditRecords) {
        try{
            // Group audit records by Opportunity ID
            Map<Id, List<GWS_Audit__c>> auditMap = new Map<Id, List<GWS_Audit__c>>();
            
            for (GWS_Audit__c audit : auditRecords) {
                if (String.isNotBlank(audit.GWS_Record_Id__c)) {
                    Id oppId = (Id)audit.GWS_Record_Id__c;
                    if (!auditMap.containsKey(oppId)) {
                        auditMap.put(oppId, new List<GWS_Audit__c>());
                    }
                    auditMap.get(oppId).add(audit);
                }
            }
            
            if (auditMap.isEmpty()) return;
            
            // Query Opportunities in batch
            Map<Id, Opportunity> oppMap = new Map<Id, Opportunity>(
                [SELECT Id, Amount, KCS_Product_Midpoint_Amount__c,
                 KCS_Product_Confidence__c, KCS_RM_Confidence__c,KCS_Midpoint_Amount_Difference__c,
                 KCS_Pending_Confidence_Difference__c, KCS_Pending_Midpoint_Amount_Difference__c	,
                 KCS_Confidence_Difference__c
                 FROM Opportunity
                 WHERE Id IN :auditMap.keySet()]
            );
            
            List<Opportunity> oppsToUpdate = new List<Opportunity>();
            
            for (Id oppId : auditMap.keySet()) {
                Opportunity opp = oppMap.get(oppId);
                if (opp == null) continue;
                
                // Evaluate if mismatch still exists
                Boolean confidenceMismatch = opp.KCS_Product_Confidence__c != opp.KCS_RM_Confidence__c;
                
                Boolean midpointMismatch = false;
                if (opp.Amount!= null && opp.KCS_Product_Midpoint_Amount__c != null) {
                    Decimal rm = opp.Amount;
                    Decimal product = opp.KCS_Product_Midpoint_Amount__c;
                    //midpointMismatch = Math.abs(product - rm) > (rm * 0.10);
                    Decimal percentDiff = Math.abs(rm - product);
                    Decimal allowedDiff = 0.1 * rm;
                    midpointMismatch = percentDiff > allowedDiff;
                }
                
                // Get the most recent audit timestamp for this opportunity
                DateTime latestAudit = null;
                for (GWS_Audit__c record : auditMap.get(oppId)) {
                    if (latestAudit == null || record.CreatedDate > latestAudit) {
                        latestAudit = record.CreatedDate;
                        System.debug('latestAudit'+latestAudit);
                    }
                }
                System.debug('System.now().addDays(-gracePeriodDays'+System.now().addDays(-gracePeriodDays));
                if (latestAudit != null && latestAudit <= System.now().addDays(-gracePeriodDays)) {
                    // Grace period has expired; update final mismatch fields
                    opp.KCS_Confidence_Difference__c = confidenceMismatch;
                    opp.KCS_Midpoint_Amount_Difference__c = midpointMismatch;
                    oppsToUpdate.add(opp);
                }
            }
            
            if (!oppsToUpdate.isEmpty()) {
                update oppsToUpdate;
            }
        }catch (Exception e) {
            KCSExceptionHandler.logException(e,'KCS_PipelineMismatchFinalizerBatch','BatchApex'); 
        }
    }
    
    public void finish(Database.BatchableContext bc) {
        // Optional: logging, notifications, etc.
    }
    
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new KCS_PipelineMismatchFinalizerBatch(), 200);
    }
}