/*
Created for ks1-3000, To display terrioty split recors in LWC componet.
Date:06/02/2025 
authour: bhagavaram v
Testclass:KcsTerritorysplitLwcCtrltest
*/
@isTest
public class KcsTerritorysplitLwcCtrltest {
    @testSetup
    static void setupData() {
        // Create an Account
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        Opportunity testOpportunity = new Opportunity(
            Name = 'Test Opportunity',
            AccountId = testAccount.Id,
            CloseDate = System.today().addDays(30),
            StageName = 'Prospecting'
        );
        insert testOpportunity;

    }
    @isTest
    static void testsaveTerritorysplitFlow() {
        
    Opportunity testOpportunity = [SELECT Id FROM Opportunity LIMIT 1];

        // Create a JSON string for UserOpportunityRole
        
        List<KcsTerritorysplitLwcCtrl.territoryspiltwrapper> territoryspiltrecs = new List<KcsTerritorysplitLwcCtrl.territoryspiltwrapper>();
        
        KcsTerritorysplitLwcCtrl.territoryspiltwrapper territoryspilt1= new KcsTerritorysplitLwcCtrl.territoryspiltwrapper();
        territoryspilt1.SalesChannel='GWS AMER - Wires';
        territoryspilt1.Territory='GWS AMER - Midwest';
        territoryspiltrecs.add(territoryspilt1);

        KcsTerritorysplitLwcCtrl.territoryspiltwrapper territoryspilt2= new KcsTerritorysplitLwcCtrl.territoryspiltwrapper();
        territoryspilt2.SalesChannel='GWS AMER - Wires';
        territoryspilt2.Territory='GWS AMER - South Central';
        territoryspiltrecs.add(territoryspilt2);

         // Serialize the user roles to JSON
        String territoryspiltrecsJson = JSON.serialize(territoryspiltrecs);

        // Prepare input for the Invocable method
        List<KcsTerritorysplitLwcCtrl.SaveterritoryspiltInput> inputList = new List<KcsTerritorysplitLwcCtrl.SaveterritoryspiltInput>();
        KcsTerritorysplitLwcCtrl.SaveterritoryspiltInput input = new KcsTerritorysplitLwcCtrl.SaveterritoryspiltInput();
        input.opportunityId = testOpportunity.Id;
        input.territoryspiltrecs = territoryspiltrecsJson;
        inputList.add(input);

        Test.startTest();
        // Call the Invocable method
        
        KcsTerritorysplitLwcCtrl.saveTerritorysplitFlow(inputList);
        Test.stopTest();

        // Verify records were created
        List<Pipeline_Regional_Split__c> TerritorysplitMembers = [
            SELECT id,name,CreatedDate,Territory__c, Sales_Channel__c,Pipeline__c 
            FROM Pipeline_Regional_Split__c 
            WHERE Pipeline__c = :testOpportunity.Id
        ];

        // Assertions
        System.assertEquals(2, TerritorysplitMembers.size(), 'There should be 2 Territory Split records created through flow');
        System.assertEquals('GWS AMER - Wires', TerritorysplitMembers[0].Sales_Channel__c, 'The  first territory Split records should have the Sales Channel');

    }

}