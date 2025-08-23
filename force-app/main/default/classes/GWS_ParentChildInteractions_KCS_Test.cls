/**
 * @description Test class for GWS_ParentChildInteractions_KCS class
 * @author      (Ness Digital Engineering)
 * @CreatedDate July 7, 2025
 */
@IsTest
public class GWS_ParentChildInteractions_KCS_Test {

    /**
     * @description Method to create test data for the test class
     */
    @testSetup
    static void setupTestData() {
        // Create a parent account with record type 'Parent Company'
        Account parentAccount = new Account(
            Name = 'Parent Company',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Parent_Company').getRecordTypeId()
        );
        insert parentAccount;

        // Create a child account related to the parent Company
        Account childAccount = new Account(
            Name = 'Child Company',
            ParentId = parentAccount.Id,
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('CKA').getRecordTypeId()
        );
        insert childAccount;

        // Create an event related to the child account
        Event childEvent = new Event(
            Subject = 'Child Event',
            WhatId = childAccount.Id,
            StartDateTime = System.now(),
            EndDateTime = System.now().addDays(1)
        );
        insert childEvent;
    }
    
    /**
     * @description getPage method
     */
    @IsTest
    static void testGetPage() {
        
        Account parentAccount = [SELECT Id FROM Account WHERE Name = 'Parent Company' LIMIT 1];

        GWS_ParentChildInteractions_KCS dataSource = new GWS_ParentChildInteractions_KCS();

        // Create a SmartListApexSourceGetPage object
        smartLists.SmartListApexSourceGetPage params = new smartLists.SmartListApexSourceGetPage().withScope('everything').withFilter('').withParentIdField('AccountId').withParentId(parentAccount.Id).withSortField('').withSortDirection('asc').withOffset(0).withPageSize(10);
        smartLists.SmartListApexSourceGetPage negativeParams = new smartLists.SmartListApexSourceGetPage().withScope('everything').withFilter('').withParentIdField('').withParentId('').withSortField('').withSortDirection('asc').withOffset(0).withPageSize(10);
        
        // Call the getPage method
        Test.startTest();
        List<Map<String, Object>> result = dataSource.getPage(params);
        List<Map<String, Object>> negativeScenarioresult = dataSource.getPage(negativeParams);
        Test.stopTest();

        // Assert the result
        System.assertEquals(1, result.size(), 'Expected one event record');
        System.assertEquals(0, negativeScenarioresult.size(), 'Expected empty record');
        Map<String, Object> eventRecord = result[0];
        System.assertEquals('Child Event', eventRecord.get('Subject'), 'Incorrect event subject');
    }

    /**
     * @description getRecord method
     * @param Id
     */
	@IsTest
    static void testGetRecord() {
        Account childAccount = [SELECT Id FROM Account WHERE Name = 'Child Company' LIMIT 1];
        Event childEvent = [SELECT Id FROM Event WHERE Subject = 'Child Event' LIMIT 1];

       	GWS_ParentChildInteractions_KCS dataSource = new GWS_ParentChildInteractions_KCS();

        // Call the getRecord method
        Test.startTest();
        List<Map<String, Object>> result = dataSource.getRecord(childAccount.Id);
        Test.stopTest();

        // Assert the result
        System.assertEquals(1, result.size(), 'Expected one event record');
        Map<String, Object> eventRecord = result[0];
        System.assertEquals('Child Event', eventRecord.get('Subject'), 'Incorrect event subject');
    }
}