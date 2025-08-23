/**
 * @description Batch class to update the child record's Parent Company field.
 * @author      Anushi Tiwari(Ness Digital Engineering)
 * @CreatedDate July 11, 2025
 * @UserStory   PLUS-4300
 */
@IsTest
public class GWS_ParentCompanyUpdateBatchTest {

    // Utility method to create Accounts with Parent relationship
    private static Account createAccount(String name, Id parentId) {
        return new Account(Name = name, ParentId = parentId);
    }
    
    // Utility method to create GWS_Audit__c record (CreatedDate auto-populated)
    private static GWS_Audit__c createAuditRecord(String objName, String fieldName, String newValue, String oldValue, String recordId) {
        return new GWS_Audit__c(
            GWS_Object__c = objName,
            GWS_Field__c = fieldName,
            GWS_New_Value__c = newValue,
            GWS_Old_Value__c = oldValue,
            GWS_Record_Id__c = recordId
        );
    }

    @TestSetup
    static void setupData() {
        // Create Parent Company RecordType
       	//KCS_Setting__c setting = new  KCS_Setting__c();
        //KCS_Setting__c.getInstance('sales_trigger').Enable__c = false;
        //update setting;
        
        insert new KCS_Setting__c(Name = 'sales_trigger', Enable__c = true);
        
        List<RecordType> lstRecordType = [SELECT Id FROM RecordType WHERE SobjectType = 'Account' and DeveloperName = 'Parent_Company'];

        // Insert Parent Account
        Account parentAccount = new Account(Name = 'Parent Company', RecordTypeId = lstRecordType[0].Id);
        insert parentAccount;

        // Insert Child Account linked to Parent
        Account childAccount = new Account(Name = 'Child Company', ParentId = parentAccount.Id);
        insert childAccount;
        
        KCS_Fund_Product__c product = TestDataFactory.createKCSProduct();

        // Insert Contact related to child Account
        insert new Contact(LastName = 'Test Contact', AccountId = childAccount.Id);

        // Insert Trade__c record related to child Account
        insert new Trade__c(Company_Platform__c = childAccount.Id);

        // Insert Opportunity related to child Account
        Opportunity opportunity = new Opportunity(Name = 'Opportunity Test', StageName = 'Prospecting', CloseDate = Date.today().addDays(30), AccountId = childAccount.Id);
        insert opportunity;

        // Insert CT_PE__Office__c record related to child Account
        insert new CT_PE__Office__c(Name = 'Branch Test', CT_PE__Account__c = childAccount.Id);

        // Insert Sales__c record related to child Account
        insert new Sales__c(Amount__c = 10000, Date__c = Date.today().addDays(30), Company_CKA__c = childAccount.Id, Related_Pipeline__c=opportunity.Id, KCS_Product__c=product.Id );

        // Insert CT_PE__Activity__c record related to child Account
        //insert new CT_PE__Activity__c(Name = 'Activity Test', Primary_Company__c = childAccount.Id);
    }

    @IsTest
    static void testBatchPositiveScenario() {
        Account childAccount = [SELECT Id, ParentId FROM Account WHERE Name = 'Child Company' LIMIT 1];
        Contact con = [SELECT Id FROM Contact WHERE AccountId = :childAccount.Id LIMIT 1];
        Trade__c trade = [SELECT Id FROM Trade__c WHERE Company_Platform__c = :childAccount.Id LIMIT 1];
        Opportunity opp = [SELECT Id FROM Opportunity WHERE AccountId = :childAccount.Id LIMIT 1];
        CT_PE__Office__c branch = [SELECT Id FROM CT_PE__Office__c WHERE CT_PE__Account__c = :childAccount.Id LIMIT 1];
        Sales__c sales = [SELECT Id FROM Sales__c WHERE Company_CKA__c = :childAccount.Id LIMIT 1];
        //CT_PE__Activity__c activity = [SELECT Id FROM CT_PE__Activity__c WHERE Primary_Company__c = :childAccount.Id LIMIT 1];

        // Create Audit records simulating changes
        List<GWS_Audit__c> audits = new List<GWS_Audit__c>{
            createAuditRecord('Account', 'ParentId', childAccount.ParentId, null, childAccount.Id),
            createAuditRecord('Contact', 'AccountId', childAccount.Id, null, con.Id),
            createAuditRecord('Trade__c', 'Company_Platform__c', childAccount.Id, null, trade.Id),
            createAuditRecord('Opportunity', 'AccountId', childAccount.Id, null, opp.Id),
            createAuditRecord('CT_PE__Office__c', 'CT_PE__Account__c', childAccount.Id, null, branch.Id),
            createAuditRecord('Sales__c', 'Company_CKA__c', childAccount.Id, null, sales.Id)
            //,createAuditRecord('CT_PE__Activity__c', 'Primary_Company__c', childAccount.Id, null, activity.Id)
        };
        insert audits;

        Test.startTest();
        GWS_ParentCompanyUpdateBatch batch = new GWS_ParentCompanyUpdateBatch();
        batch.execute(null, audits);
        Test.stopTest();

        // Assert all related records have updated parent company
        System.assertEquals(childAccount.ParentId, [SELECT GWS_Parent_Company__c FROM Contact WHERE Id = :con.Id].GWS_Parent_Company__c);
        System.assertEquals(childAccount.ParentId, [SELECT Parent_Company__c FROM Trade__c WHERE Id = :trade.Id].Parent_Company__c);
        System.assertEquals(childAccount.ParentId, [SELECT GWS_Parent_Company__c FROM Opportunity WHERE Id = :opp.Id].GWS_Parent_Company__c);
        System.assertEquals(childAccount.ParentId, [SELECT GWS_Parent_Company__c FROM CT_PE__Office__c WHERE Id = :branch.Id].GWS_Parent_Company__c);
        System.assertEquals(childAccount.ParentId, [SELECT Parent_Company__c FROM Sales__c WHERE Id = :sales.Id].Parent_Company__c);
        //System.assertEquals(childAccount.ParentId, [SELECT GWS_Parent_Company__c FROM CT_PE__Activity__c WHERE Id = :activity.Id].GWS_Parent_Company__c);
    }

    @IsTest
    static void testBatchNoRecords() {
        Test.startTest();
        GWS_ParentCompanyUpdateBatch batch = new GWS_ParentCompanyUpdateBatch();
        batch.execute(null, new List<GWS_Audit__c>()); // simulate empty batch
        Test.stopTest();
    }

    @IsTest
    static void testBatchExceptionHandling() {
        GWS_Audit__c badAudit = new GWS_Audit__c(
            GWS_Object__c = 'Account',
            GWS_Field__c = 'ParentId',
            GWS_New_Value__c = 'InvalidId',
            GWS_Old_Value__c = null,
            GWS_Record_Id__c = 'InvalidId'
        );
        insert badAudit;

        Test.startTest();
        GWS_ParentCompanyUpdateBatch batch = new GWS_ParentCompanyUpdateBatch();
        try {
            batch.execute(null, new List<GWS_Audit__c>{badAudit});
        } catch (Exception e) {
            System.assert(false, 'Batch should handle exceptions internally.');
        }
        Test.stopTest();
    }

    @IsTest
    static void testBatchSchedulable() {
        Test.startTest();
        GWS_ParentCompanyUpdateBatch batch = new GWS_ParentCompanyUpdateBatch();
        batch.execute((SchedulableContext) null);
        Test.stopTest();

        List<AsyncApexJob> jobs = [SELECT Id, Status, JobType FROM AsyncApexJob WHERE JobType = 'BatchApex' ORDER BY CreatedDate DESC LIMIT 1];
        System.assert(!jobs.isEmpty(), 'Batch job should be queued');
    }

    @IsTest
    static void testBatchStartAndFinish() {
        Test.startTest();
        GWS_ParentCompanyUpdateBatch batch = new GWS_ParentCompanyUpdateBatch();
        Database.QueryLocator locator = batch.start(null);
        System.assertNotEquals(null, locator, 'Start should return a valid QueryLocator');
        batch.finish(null); // Simulate finish call
        Test.stopTest();
    }
}