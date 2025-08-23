@isTest
public class RealEstateEquityBatchTest {
    @isTest
    static void testBatch() {
        // Create Project first (this is the Deal)
        CT_PE__Project__c project = new CT_PE__Project__c();
        insert project;
        
        // Create Deal_Aux and link it to the Project
        Deal_Aux__c dealAux = new Deal_Aux__c(
            Deal__c = project.Id  // Link Deal_Aux to Project
        );
        insert dealAux;
        
        // Update Project with Deal_Aux reference
        project.Deal_Aux__c = dealAux.Id;
        update project;
        
        // Create older Activity linked to the Project
        CT_PE__Activity__c olderActivity = new CT_PE__Activity__c(
            Deal__c = project.Id,
            REE_IC_Approvers__c = 'Old Approver ,',
            REE_IC_Rejectors__c = 'Old Rejector ,'
        );
        insert olderActivity;
        
        // Force CreatedDate to be different
        Test.setCreatedDate(olderActivity.Id, DateTime.now().addDays(-5));
        
        // Create newer Activity linked to the same Project
        CT_PE__Activity__c newerActivity = new CT_PE__Activity__c(
            Deal__c = project.Id,
            REE_IC_Approvers__c = 'New Approver ,',
            REE_IC_Rejectors__c = 'New Rejector ,'
        );
        insert newerActivity;
        
        Test.startTest();
        Database.executeBatch(new RealEstateEquityBatch());
        Test.stopTest();
        
        Deal_Aux__c updated = [SELECT REE_IC_Approvers__c, REE_IC_Rejectors__c 
                              FROM Deal_Aux__c WHERE Id = :dealAux.Id];
        
        // Should match the newer activity's values, not the older one
        System.assertEquals(newerActivity.REE_IC_Approvers__c, updated.REE_IC_Approvers__c, 
            'Deal_Aux__c should be updated with the most recent activity\'s approvers');
        System.assertEquals(newerActivity.REE_IC_Rejectors__c, updated.REE_IC_Rejectors__c,
            'Deal_Aux__c should be updated with the most recent activity\'s rejectors');
    }
    
    @isTest
    static void testBatchNoValidRecords() {
        // Create Project
        CT_PE__Project__c project = new CT_PE__Project__c();
        insert project;
        
        // Create Deal_Aux
        Deal_Aux__c dealAux = new Deal_Aux__c(Deal__c = project.Id);
        insert dealAux;
        
        // Link Deal_Aux to Project
        project.Deal_Aux__c = dealAux.Id;
        update project;
        
        // Create Activity with no approvers/rejectors
        CT_PE__Activity__c activity = new CT_PE__Activity__c(
            Deal__c = project.Id,
            REE_IC_Approvers__c = null,
            REE_IC_Rejectors__c = null
        );
        insert activity;
        
        Test.startTest();
        Database.executeBatch(new RealEstateEquityBatch());
        Test.stopTest();
        
        Deal_Aux__c updated = [SELECT REE_IC_Approvers__c, REE_IC_Rejectors__c 
                              FROM Deal_Aux__c WHERE Id = :dealAux.Id];
        
        // Should not have been updated
        System.assertEquals(null, updated.REE_IC_Approvers__c);
        System.assertEquals(null, updated.REE_IC_Rejectors__c);
    }
}