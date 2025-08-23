@isTest
public class KCS_PipelineMismatchHandlerTest {
    /**
* Test scenario where both confidence and amount fields have mismatches.
* Verifies that both pending flags are set to true after insert.
*/
    @isTest
    static void testConfidenceAndAmountMismatch() {
        // Create Opportunity with different confidence values and amounts
        Opportunity opp = new Opportunity();
        opp.Name = 'Confidence Mismatch';
        opp.StageName = 'Prospecting';
        opp.CloseDate = Date.today().addDays(30);
        opp.Amount = 200;
        opp.KCS_Product_Confidence__c = 'High';
        opp.KCS_RM_Confidence__c = 'Low';
        opp.KCS_Product_Midpoint_Amount__c = 400;
        insert opp;
        
        opp = [SELECT Id,KCS_Pending_Confidence_Difference__c,KCS_Pending_Midpoint_Amount_Difference__c FROM Opportunity WHERE ID = :opp.Id];
        System.assertEquals(true, opp.KCS_Pending_Confidence_Difference__c, 'Expected confidence mismatch flag');
        System.assertEquals(true, opp.KCS_Pending_Midpoint_Amount_Difference__c, 'Expected no amount mismatch');
    }
    /**
* Test scenario where confidence values differ but amount values match.
* Verifies that only the confidence mismatch flag is set.
*/
    @isTest
    static void testEvaluateConfidenceMismatch() {
        // Create Opportunity with confidence mismatch
        Opportunity opp = new Opportunity();
        opp.Name = 'Amount Mismatch';
        opp.StageName = 'Prospecting';
        opp.CloseDate = Date.today().addDays(30);
        opp.Amount = 10000;
        opp.KCS_Product_Confidence__c = 'Low';
        opp.KCS_RM_Confidence__c = 'High';
        opp.KCS_Product_Midpoint_Amount__c =10000;
        insert opp;
        
        opp = [SELECT Id,KCS_Pending_Confidence_Difference__c,KCS_Pending_Midpoint_Amount_Difference__c FROM Opportunity WHERE ID = :opp.Id];
        System.assertEquals(true, opp.KCS_Pending_Confidence_Difference__c, 'Expected confidence mismatch flag');
        System.assertEquals(false, opp.KCS_Pending_Midpoint_Amount_Difference__c, 'Expected no amount mismatch');
    }
    /**
* Test scenario where amount has more than 10% mismatch but confidence values are same.
* Verifies that only the amount mismatch flag is set.
*/
    @isTest
    static void testEvaluateAmountMismatch() {
        // Create Opportunity with more than 10% amount mismatch
        Opportunity opp = new Opportunity();
        opp.Name = 'Amount Mismatch';
        opp.StageName = 'Prospecting';
        opp.CloseDate = Date.today().addDays(30);
        opp.Amount = 110;
        opp.KCS_Product_Confidence__c = 'Medium';
        opp.KCS_RM_Confidence__c = 'Medium';
        opp.KCS_Product_Midpoint_Amount__c = 140;
        insert opp;
        
        opp = [SELECT Id,KCS_Pending_Confidence_Difference__c,KCS_Pending_Midpoint_Amount_Difference__c FROM Opportunity WHERE ID = :opp.Id];
        System.assertEquals(false, opp.KCS_Pending_Confidence_Difference__c, 'Expected confidence mismatch flag');
        System.assertEquals(true, opp.KCS_Pending_Midpoint_Amount_Difference__c, 'Expected no amount mismatch');
    }
    /**
* Test update scenario where mismatches are resolved.
* Ensures that pending flags are cleared after the fields are corrected.
*/
    @isTest
    static void testConfidenceAndAmountMismatchUpdate() {
        // Create and Update Opportunity with different confidence values and amounts
        Opportunity opp = new Opportunity();
        opp.Name = 'Confidence Mismatch';
        opp.StageName = 'Prospecting';
        opp.CloseDate = Date.today().addDays(30);
        opp.Amount = 200;
        opp.KCS_Product_Confidence__c = 'High';
        opp.KCS_RM_Confidence__c = 'Low';
        opp.KCS_Product_Midpoint_Amount__c = 400;
        insert opp;
        
        opp.Amount = 200;
        opp.KCS_Product_Confidence__c = 'Low';
        opp.KCS_RM_Confidence__c = 'Low';
        opp.KCS_Product_Midpoint_Amount__c = 200;
        update opp;
        
        opp = [SELECT Id,KCS_Pending_Confidence_Difference__c,KCS_Pending_Midpoint_Amount_Difference__c FROM Opportunity WHERE ID = :opp.Id];
        System.assertEquals(false, opp.KCS_Pending_Confidence_Difference__c, 'Expected confidence mismatch flag');
        System.assertEquals(false, opp.KCS_Pending_Midpoint_Amount_Difference__c, 'Expected no amount mismatch');
    }
}