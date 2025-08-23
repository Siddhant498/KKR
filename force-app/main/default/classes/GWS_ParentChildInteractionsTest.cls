/**
 * @description Test class for GWS_ParentChildInteractions_CTPE class
 * @author      (Ness Digital Engineering)
 * @CreatedDate July 4, 2025
 */
@IsTest
public class GWS_ParentChildInteractionsTest {

    /**
     * @description Method to create test data for the test class
     */
    @testSetup
    static void setupTestData() {
        
        Id cpgContactRTId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('CPG_Contact').getRecordTypeId();
        Map<String, Schema.RecordTypeInfo> mapInteractionRecordTypeInfo = new Map<String, RecordTypeInfo>(Schema.SObjectType.CT_PE__Activity__c.getRecordTypeInfosByDeveloperName());
        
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
        
        //create a interaction record
        CT_PE__Activity__c interaction = new CT_PE__Activity__c(
                OwnerId = UserInfo.getUserId(),
                Name = 'MeepMeep',
                CT_PE__Start_Date_Time__c = System.now(),
                CT_PE__End_Date_Time__c = System.now() + 1,
                Interaction_Sub_Type__c = 'Meeting (Video Conference)',
                Interaction_Type_CPG__c = 'Event / Meeting',
                RecordTypeId = mapInteractionRecordTypeInfo.get('Meeting').getRecordTypeId()
        );
        insert interaction;
       
        //create a interaction Link record
        CT_PE__Activity_Link__c link = new CT_PE__Activity_Link__c(
                CT_PE__Account__c = childAccount.Id,
                CT_PE__Activity__c = interaction.Id
        );
        insert link;
    }
    
	/**
     * @description getPage method
     */
	@IsTest
    static void testGetPage() {
        
        Account parentAccount = [SELECT Id FROM Account WHERE Name = 'Parent Company' LIMIT 1];

        GWS_ParentChildInteractions_CTPE dataSource = new GWS_ParentChildInteractions_CTPE();

        // Create a SmartListApexSourceGetPage object
        smartLists.SmartListApexSourceGetPage params = new smartLists.SmartListApexSourceGetPage().withScope('everything').withFilter('').withParentIdField('AccountId').withParentId(parentAccount.Id).withSortField('').withSortDirection('asc').withOffset(0).withPageSize(10);
        smartLists.SmartListApexSourceGetPage negativeParams = new smartLists.SmartListApexSourceGetPage().withScope('everything').withFilter('').withParentIdField('').withParentId('').withSortField('').withSortDirection('asc').withOffset(0).withPageSize(10);
        
        // Call the getPage method
        Test.startTest();
        List<Map<String, Object>> result = dataSource.getPage(params);
        List<Map<String, Object>> negativeScenarioresult = dataSource.getPage(negativeParams);
        Test.stopTest();

        // Assert the result
        System.assertEquals(1, result.size(), 'Expected one activity link record');
        System.assertEquals(0, negativeScenarioresult.size(), 'Expected empty record');
    }

    /**
     * @description getRecord method
     * @param Id
     */
	@IsTest
    static void testGetRecord() {
        Account childAccount = [SELECT Id FROM Account WHERE Name = 'Child Company' LIMIT 1];
        CT_PE__Activity_Link__c activityLink = [SELECT Id FROM CT_PE__Activity_Link__c WHERE CT_PE__Account__c =:childAccount.Id LIMIT 1];

       	GWS_ParentChildInteractions_CTPE dataSource = new GWS_ParentChildInteractions_CTPE();

        // Call the getRecord method
        Test.startTest();
        List<Map<String, Object>> result = dataSource.getRecord(childAccount.Id);
        Test.stopTest();

        // Assert the result
        System.assertEquals(1, result.size(), 'Expected one activity link record');
    }    
}