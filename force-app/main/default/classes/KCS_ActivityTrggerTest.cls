/**
 * @description Test class for KCS_EventTriggerHandler class
 * @author      (Ness Digital Engineering)
 * @CreatedDate Mar 10, 2025
 * @UserStory   KS1-3170 
 */
@isTest
public with sharing class KCS_ActivityTrggerTest {
    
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
        Opportunity opp = TestDataFactory.createOpportunity(accList[0].Id, product.Id);

        KCS_Activity__c interaction = TestDataFactory.createInteraction(opp.Id, product.Id);
        Event evnt = TestDataFactory.createEvent(opp.Id, interaction.Id);
    }

    /**
     * @description Method to test the last interaction date on pipelines
     */
    @isTest
    static void testUpdateInteractions() {
        
        List<KCS_Activity__c> actList = [SELECT Id, Name FROM KCS_Activity__c];
        update actList;

        Opportunity opp = [SELECT Id, Name, KCS_Last_Interaction_Date__c FROM Opportunity LIMIT 1];
        System.assertEquals(false, opp.KCS_Last_Interaction_Date__c != null, 'Last interaction date is updated on pipeline record.');
    }
}