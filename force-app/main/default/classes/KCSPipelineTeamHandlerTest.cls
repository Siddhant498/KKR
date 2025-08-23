@isTest
public class KCSPipelineTeamHandlerTest {

    @isTest
    static void testAddNewPipelineTeam() {
        // 1. Create test Opportunities
        Opportunity opp1 = new Opportunity(
            Name = 'Test Opportunity 1',
            StageName = 'Prospecting',
            CloseDate = Date.today()
        );
        insert opp1;
        
        Opportunity opp2 = new Opportunity(
            Name = 'Test Opportunity 2',
            StageName = 'Prospecting',
            CloseDate = Date.today(),
            KCS_Previous_Fund_Vintage_Pipeline_ID__c = opp1.id
        );
        insert opp2;
        
        // 2. Create test OpportunityTeamMember for Vintage pipeline
        OpportunityTeamMember otm1 = new OpportunityTeamMember(
            OpportunityId = opp1.Id,
            TeamMemberRole = 'Investor',
            UserId = UserInfo.getUserId() // Using current user as a placeholder
        );
        
        OpportunityTeamMember otm2 = new OpportunityTeamMember(
            OpportunityId = opp1.Id,
            TeamMemberRole = 'Investor',
            UserId = UserInfo.getUserId() // Using current user as a placeholder
        );
        
        insert new List<OpportunityTeamMember>{otm1, otm2};
            
        Pipeline_Regional_Split__c PSR1 = new Pipeline_Regional_Split__c(Pipeline__c = opp1.id, Sales_Channel__c = 'GWS AMER - Canada', Territory__c = 'GWS AMER - Canada');
        
        Pipeline_Regional_Split__c PSR2 = new Pipeline_Regional_Split__c(Pipeline__c = opp1.id, Sales_Channel__c = 'GWS AMER - LatAm', Territory__c = 'GWS AMER - LatAm');
        
        insert new List<Pipeline_Regional_Split__c>{PSR1, PSR2};
        
        // 3. Create input parameters for the invocable method
        KCSPipelineTeamHandler.inputParameters input = new KCSPipelineTeamHandler.inputParameters();
        input.NewPipelineList = new List<Opportunity>{opp2};
        input.VintagePipelineTeamList = new List<OpportunityTeamMember>{otm1, otm2};
        input.vintagePipelineRegionalSplit = new List<Pipeline_Regional_Split__c>{PSR1,PSR2};
        
        // 4. Mock the invocable method call
        Test.startTest();
        
        // Call the invocable method using a list of input parameters
        KCSPipelineTeamHandler.AddNewPipelineTeam(new List<KCSPipelineTeamHandler.inputParameters>{input});
        
        Test.stopTest();
        
        // 5. Assert the expected results
        // Verify that OpportunityTeamMember records were inserted (cloned)
        List<OpportunityTeamMember> newOtmList = [SELECT OpportunityId, TeamMemberRole FROM OpportunityTeamMember WHERE OpportunityId IN :new List<Id>{opp1.Id, opp2.Id}];
        
        System.assertEquals(2, newOtmList.size(), 'There should be two OpportunityTeamMember records created.');
        
        // Ensure that OpportunityId is correctly cloned to new Opportunity
        for (OpportunityTeamMember otm : newOtmList) {
            if (otm.OpportunityId == opp1.Id) {
                System.assertEquals(opp1.Id, otm.OpportunityId, 'OpportunityId should be cloned correctly.');
            } else if (otm.OpportunityId == opp2.Id) {
                System.assertEquals(opp2.Id, otm.OpportunityId, 'OpportunityId should be cloned correctly.');
            }
        }
    }
}