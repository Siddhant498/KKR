/**
 * @description Test class for KCS_EventTriggerHandler class
 * @author      (Ness Digital Engineering)
 * @CreatedDate Feb 25, 2025
 * @UserStory   KS1-3170 
 */
@isTest
private class KCS_EventTriggerHandlerTest {

    /**
     * @description Method to create test data for the test class
     */
    @TestSetup
    static void prepareTestData(){
        List<Account> accList = TestDataFactory.createAccount(5,  false);
        for(Account acc : accList){
            acc.CPGC_Institution_Type__c = '491';
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('CKA').getRecordTypeId();
        }
        accList[0].CPGC_Institution_Type__c = '104027';
        insert accList;

        KCS_Fund_Product__c product = TestDataFactory.createKCSProduct();
        TestDataFactory.createOpportunity(accList[0].Id, product.Id);
    }

    /**
     * @description Method to test updateRelatedPipelines method
     */
    @isTest
    static void testUpdateRelatedPipelines() {
        
        Opportunity opp = [SELECT Id,RecordTypeId FROM Opportunity LIMIT 1];
        opp.RecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('KCS_Investor').getRecordTypeId();
        update opp;
        Account acc = [SELECT Id,RecordTypeId FROM Account LIMIT 1];
        
        KCS_Fund_Product__c product = [SELECT Id FROM KCS_Fund_Product__c LIMIT 1];
        
        KCS_Activity__c interaction = TestDataFactory.createInteraction(opp.Id, product.Id);
        Event evnt = TestDataFactory.createEvent(opp.Id, interaction.Id);
		Event evnt1 = TestDataFactory.createEvent(acc.Id, interaction.Id);
        
        Opportunity opp1 = [SELECT Id, KCS_Last_Interaction_Date__c FROM Opportunity LIMIT 1];
		
        Test.startTest();
        KCS_LastInteractionDateUpdateBatch batchObj = new KCS_LastInteractionDateUpdateBatch();
        Database.executeBatch(batchObj);
        Test.stopTest();

        System.assertEquals(evnt.StartDateTime, opp1.KCS_Last_Interaction_Date__c, 'Last Interaction Date is updated succesfully on pipeline.');
    }

    /**
     * @description Method to test scheduleBatch method
     */
    @isTest
    static void testScheduleBatch() {
        String CRON_EXP = '0 0 0 3 9 ? 2042';
        String jobId = System.schedule('testBasicScheduledApex', CRON_EXP, new KCS_LastInteractionDateUpdateBatch());

        // Get the information from the CronTrigger API object
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, 
            NextFireTime
            FROM CronTrigger WHERE id = :jobId];

        // Verify the expressions are the same
        System.assertEquals(CRON_EXP, ct.CronExpression);

        // Verify the job has not run
        System.assertEquals(0, ct.TimesTriggered);

        // Verify the next time the job will run
        System.assertEquals('2042-09-03 00:00:00', 
            String.valueOf(ct.NextFireTime));
    }
}