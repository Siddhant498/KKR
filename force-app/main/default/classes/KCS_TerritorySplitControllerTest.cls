/**
 * @description Test class for KCS_TerritorySplitController
 * @Author Shital Chavan
 * @CreatedDate: 07 Feb 2025 
 */
@isTest
public with sharing class KCS_TerritorySplitControllerTest {
 
    /**
     * @description Creating a test data for Opportunity and Territory Split 
     */
    @TestSetup
    public static void testData() {
        Opportunity testOpp = new Opportunity(Name = 'Test OPP', StageName = 'Prospecting', CloseDate = Date.today());
        insert testOpp;

        List<Pipeline_Regional_Split__c> terSplitList = new List<Pipeline_Regional_Split__c>();

        // Calling TestDataFactory class method for creating a territory split record
        TestDataFactory.createTerritorySplit(testOpp , 'DPT', 'DPT', True);
        TestDataFactory.createTerritorySplit(testOpp , 'US FC', 'US - FC', True);
            testOpp.KCS_Territory__c = 'DPT;US - FC';
            update testOpp;
    }

    /**
     * @description Testing the apex method for fetching territory split
     */
    @isTest
    static void fetchTerritorySplitTest(){
        opportunity opp =[select id,KCS_Territory__c from Opportunity where name ='Test OPP' LIMIT 1];
        
        // Call the method to test
        Test.startTest();
        List<Pipeline_Regional_Split__c> result = KCS_TerritorySplitController.fetchTerritorySplit(opp.Id);
        Test.stopTest();

        // Verify the results
        System.assertEquals(2, result.size(), 'Number of Pipeline Territory Split fetched should be 2');
    }

    /**
     * @description Testing the apex method for Saving territory split
     */
    @IsTest
    static void saveTerritorySplitTest(){
   
        opportunity opp =[select id,KCS_Territory__c from Opportunity where name ='Test OPP' LIMIT 1];
      
        list<Pipeline_Regional_Split__c> terriListAdd = new list<Pipeline_Regional_Split__c>();
       
        // Calling TestDataFactory class method for territory split record
        Pipeline_Regional_Split__c terrAdd = TestDataFactory.createTerritorySplit(opp , 'GWS AMER - Canada', 'GWS AMER - Canada', False);
        terriListAdd.add(terrAdd);

        list<Pipeline_Regional_Split__c> terriListDelete = new list<Pipeline_Regional_Split__c>();

        // Calling TestDataFactory class method for territory split record
        Pipeline_Regional_Split__c terrDelete = TestDataFactory.createTerritorySplit(opp , 'DPT', 'DPT', False);
        terriListDelete.add(terrDelete);

        // Call the method to test
        Test.startTest();
            boolean result1 = KCS_TerritorySplitController.saveTerritorySplit(opp.Id, terriListDelete);
            boolean result2 = KCS_TerritorySplitController.saveTerritorySplit(opp.Id, terriListAdd);
        Test.stopTest();

        System.assertEquals(true, result1, 'Territory Split is duplicate');
        System.assertEquals(false, result2, 'Territory Split should not be duplicate');       
    }

    /**
     * @description Testing the apex method for deleting territory split
     */
    @IsTest
    static void deleteTerritorySplitTest(){
        opportunity opp =[select id,KCS_Territory__c from Opportunity where name ='Test OPP' and KCS_Territory__c!= null LIMIT 1];
       
        list<Pipeline_Regional_Split__c> terSplit = [SELECT Id,Territory__c,Pipeline__c FROM Pipeline_Regional_Split__c where Territory__c='DPT' and Pipeline__c =:opp.Id LIMIT 1];

        // Call the method to test
        Test.startTest();
        KCS_TerritorySplitController.deleteTerritorySplit(new List<Id>{ terSplit[0].Id });
        Test.stopTest();

        List<Pipeline_Regional_Split__c> remainingTerritorySplit = [SELECT Id, Territory__c, Pipeline__c FROM Pipeline_Regional_Split__c WHERE Pipeline__c = :opp.Id];
       
        System.assertEquals(1, remainingTerritorySplit.size(), 'Territory Split should be deleted');
        System.assertEquals('US - FC', remainingTerritorySplit[0].Territory__c, 'Territory get updated');     
    }

     /**
     * @description Testing the apex method catch block for deleting territory split
     */
    @isTest
    static void testDeleteTerritorySplitCatchBlock() {
        opportunity opp =[select id from Opportunity where name ='Test OPP' LIMIT 1];
        Pipeline_Regional_Split__c terSplit = [SELECT Id FROM Pipeline_Regional_Split__c where Sales_Channel__c='DPT' LIMIT 1];
       
        // Call the method to test
        Test.startTest();
        KCS_TerritorySplitController.deleteTerritorySplit(null);
        Test.stopTest();
        List<Pipeline_Regional_Split__c> remainingTerritory = [SELECT Id FROM Pipeline_Regional_Split__c WHERE Pipeline__c = null];
    }

    /**
     * @description Testing the apex method catch block for fetching territory split
     */
    @isTest
    static void testFetchTerritorySplitCatchBlock() {
        Id oppId = null;
        opportunity opp =[select id from Opportunity where name ='Test OPP' LIMIT 1];
        list<Pipeline_Regional_Split__c> terSplit = [SELECT Id FROM Pipeline_Regional_Split__c where Pipeline__c =: opp.Id LIMIT 1];

        // Call the method to test
        Test.startTest();
        List<Pipeline_Regional_Split__c> result = KCS_TerritorySplitController.fetchTerritorySplit(oppId);
        Test.stopTest();
        List<Pipeline_Regional_Split__c> TerritoryRecord = [SELECT Id FROM Pipeline_Regional_Split__c WHERE Pipeline__c = null];    
    }

    /**
     * @description Testing the apex method catch block for Saving territory split
     */
    @isTest
    static void testSaveTerritorySplitCatchBlock() {
        opportunity opp =[select id from Opportunity where name ='Test OPP' LIMIT 1];
        list<Pipeline_Regional_Split__c> terSplit = [SELECT Id FROM Pipeline_Regional_Split__c where Sales_Channel__c='DPT' LIMIT 1];

        // Call the method to test
        Test.startTest();
        KCS_TerritorySplitController.saveTerritorySplit(opp.Id, new List<Pipeline_Regional_Split__c>{ null });
        Test.stopTest();  
    }
}