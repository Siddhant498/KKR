/**
 * @description  This class is responsible for Opportunity trigger Events.
 * @author       Ness Digital Engineering
 * @Story        KS1-4449
 * @date         2025-05-27
 * @since        2025-05-30
 * @see          Opportunity
 */
public class KCS_PipelineMismatchHandler {
    public static void evaluateMismatches(List<Opportunity> newList, Map<Id, Opportunity> oldMap){
        for (Opportunity opp : newList) {
            Opportunity old = (oldMap != null && oldMap.containsKey(opp.Id)) ? oldMap.get(opp.Id) : null;

            // Check for confidence mismatch
            Boolean confidenceMismatch = opp.KCS_Product_Confidence__c != opp.KCS_RM_Confidence__c;

            // Check for amount mismatch (greater than 10% difference)
            Decimal rmAmount = opp.Amount ?? 0;
            Decimal productAmount = opp.KCS_Product_Midpoint_Amount__c ?? 0;
            Boolean amountMismatch = false;

            if (rmAmount != null && productAmount != null && rmAmount != 0) {
                //Decimal percentDiff = ((productAmount - rmAmount).abs() / rmAmount) * 100;
                //amountMismatch = percentDiff > 10;
                Decimal percentDiff = Math.abs(rmAmount - productAmount);
                Decimal allowedDiff = 0.1 * rmAmount;
                System.debug('percentDiff==== '+percentDiff);
                System.debug('allowedDiff===== '+allowedDiff);
                amountMismatch = percentDiff > allowedDiff;
            }
            
            // Determine if there was a change
            Boolean changedConfidence = old == null || opp.KCS_Product_Confidence__c != old.KCS_Product_Confidence__c
                || opp.KCS_RM_Confidence__c != old.KCS_RM_Confidence__c;

            Boolean changedAmount = old == null || opp.Amount != old.Amount
                || opp.KCS_Product_Midpoint_Amount__c != old.KCS_Product_Midpoint_Amount__c;

            // Set pending flags only if a mismatch was introduced or changed
            if (changedConfidence || changedAmount) {
                opp.KCS_Pending_Confidence_Difference__c = confidenceMismatch;
                opp.KCS_Pending_Midpoint_Amount_Difference__c = amountMismatch;
                if(old != null){
                    if(opp.KCS_Pending_Confidence_Difference__c == false && old.KCS_Pending_Confidence_Difference__c == true && old.KCS_Confidence_Difference__c == true){
                        opp.KCS_Confidence_Difference__c = false;
                    }
                    if(opp.KCS_Pending_Midpoint_Amount_Difference__c == false && old.KCS_Pending_Midpoint_Amount_Difference__c == true && old.KCS_Midpoint_Amount_Difference__c == true){
                        opp.KCS_Midpoint_Amount_Difference__c = false;
                    }
                }
            }
        }
    }
}