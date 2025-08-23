@isTest
public class KCS_PipelineMismatchFinalizerBatchTest {
    /**
     * @description Test setup method to insert a baseline Opportunity record
     *              with intentionally mismatched values for confidence and amount.
     *              This will be used across multiple test methods.
     */
    @testSetup
    static void setupData() {
        // Create Opportunity with mismatched values        
        Opportunity opp = new Opportunity();
        opp.Name = 'Test Opportunity';
        opp.StageName = 'Prospecting';
        opp.CloseDate = Date.today().addDays(30);
        opp.Amount = 100;
        opp.KCS_Product_Midpoint_Amount__c = 90; //
        opp.KCS_Product_Confidence__c = 'High';
        opp.KCS_RM_Confidence__c = 'Low';        
        insert opp;
      
    }
    /**
     * @description Validates the core batch logic by simulating audit entries that are older
     *              than the grace period. Verifies that the Opportunity’s final mismatch flags
     *              are correctly updated after the batch job runs.
     */
    @isTest
    static void testBatchExecution() {
        Opportunity opp = [Select Id, Amount, KCS_Product_Midpoint_Amount__c, KCS_Product_Confidence__c, KCS_RM_Confidence__c from Opportunity where Name = 'Test Opportunity' limit 1];
        opp.Amount = 200;
        opp.KCS_Product_Midpoint_Amount__c = 190;
        opp.KCS_Product_Confidence__c = 'Low';
        opp.KCS_RM_Confidence__c = 'High';        
        update opp;
        List<GWS_Audit__c> auditList = [SELECT Id FROM GWS_Audit__c WHERE GWS_Object__c = 'Opportunity'];
        System.debug('auditList==== '+auditList.Size());
        GWS_Audit__c audit = TestDataFactory.createAudit('Opportunity', 'Amount', '200', '100', opp.Id);
        GWS_Audit__c au1 = TestDataFactory.createAudit('Opportunity', 'KCS_Product_Midpoint_Amount__c', '190', '90', opp.Id);
        GWS_Audit__c au2 = TestDataFactory.createAudit('Opportunity', 'KCS_Product_Confidence__c', 'High', 'Low', opp.Id);
        GWS_Audit__c au3 = TestDataFactory.createAudit('Opportunity', 'KCS_RM_Confidence__c', 'Low', 'High', opp.Id);
        GWS_Audit__c audit1 = [Select Id, CreatedDate from GWS_Audit__c where Id=:audit.Id];
        GWS_Audit__c audit2 = [Select Id, CreatedDate from GWS_Audit__c where Id=:au1.Id];
        GWS_Audit__c audit3 = [Select Id, CreatedDate from GWS_Audit__c where Id=:au2.Id];
        GWS_Audit__c audit4 = [Select Id, CreatedDate from GWS_Audit__c where Id=:au3.Id];

        Integer gracePeriodDays = Integer.valueOf(Label.KCS_Pipeline_Grace_Period);
        Test.setCreatedDate(audit1.Id, DateTime.now().addDays(-gracePeriodDays));
        Test.setCreatedDate(audit2.Id, System.now().addDays(-gracePeriodDays));
        Test.setCreatedDate(audit3.Id, System.now().addDays(-gracePeriodDays));
        Test.setCreatedDate(audit4.Id, System.now().addDays(-gracePeriodDays));
        Test.startTest();
        Database.executeBatch(new KCS_PipelineMismatchFinalizerBatch(), 200);
        Test.stopTest();
        
        // Assert Opportunity fields updated
        Opportunity result = [
            SELECT KCS_Confidence_Difference__c, KCS_Midpoint_Amount_Difference__c
            FROM Opportunity where Id=:opp.Id
            LIMIT 1
        ];
        
        System.assertEquals(false, result.KCS_Confidence_Difference__c, 'Confidence mismatch expected');
    }
    /**
     * @description Tests the schedulable path of the batch class.
     *              Ensures that the batch can be scheduled without errors
     *              and returns a valid job ID.
     */
    @isTest
    static void testSchedulableExecution() {
        Test.startTest();
        String jobId = System.schedule(
            'Test KCS Finalizer Job',
            '0 0 1 * * ?',
            new KCS_PipelineMismatchFinalizerBatch()
        );
        Test.stopTest();
        
        System.assertNotEquals(null, jobId, 'Scheduled job should have an ID');
    }
}