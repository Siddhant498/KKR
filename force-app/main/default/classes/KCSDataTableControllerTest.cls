@isTest
public class KCSDataTableControllerTest {

    @isTest
    public static void testGetPipelineRecordsfromInvestments() {
        // Step 1: Setup mock data
        Id recordTypeId = KCSDataTableController.getRecordTypeIdByName('Opportunity', 'KCS_Investor');
                
        // Create Account records
        Account acc1 = new Account();
        acc1.Name = 'KKR'; //used this name to avoid validation 
        acc1.CPGC_Institution_Type__c = '491';
        acc1.Territory__c = '107822';
            
        Account acc2 = new Account();
        acc2.Name = 'KKR 1'; 
        acc2.CPGC_Institution_Type__c = '491';
        acc2.Territory__c = '107822';
            
        insert new List<Account>{ acc1, acc2 };

        // Create Opportunity records (acting as the pipeline)
        Opportunity opp1 = new Opportunity(
            Name = 'Opportunity 1',
            AccountId = acc1.Id,
            StageName = 'Interest',
            CloseDate = Date.today().addDays(30),
            KCS_High_Opportunity_Amount_Est__c = 100000,
            KCS_Low_Opportunity_Amount_Est__c = 50000,
            recordtypeId = recordTypeId
        );
        Opportunity opp2 = new Opportunity(
            Name = 'Opportunity 2',
            AccountId = acc2.Id,
            StageName = 'Interest',
            CloseDate = Date.today().addDays(60),
            KCS_High_Opportunity_Amount_Est__c = 200000,
            KCS_Low_Opportunity_Amount_Est__c = 100000,
            recordtypeId = recordTypeId
        );
        insert new List<Opportunity>{ opp1, opp2 };

        // Create KCS_Fund_Product__c record
        KCS_Fund_Product__c fundProduct = new KCS_Fund_Product__c(KCS_RRR__c = 10);
        insert fundProduct;
        
        // Create KCS_Product_Close_Dates__c record
        KCS_Product_Close_Dates__c productCloseDate = new KCS_Product_Close_Dates__c(KCS_Product__c=fundProduct.id, KCS_Product_Close_Date__c = Date.today().addDays(30));
        insert productCloseDate;
        
        // Create two users for OpportunityTeamMember creation
        User user1 = new User(
            Username = 'testuser111@kkr.com',
            Email = 'testuser1@kkr.com',
            Alias = 'user1',
            LastName = 'testuser1',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
        
        User user2 = new User(
            Username = 'testuser112@kkr.com',
            Email = 'testuser2@kkr.com',
            Alias = 'user2',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LastName = 'testuser2',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
        
        insert new List<User>{ user1, user2 };

        // Create OpportunityTeamMember records for opp1
        OpportunityTeamMember teamMember1 = new OpportunityTeamMember(
            OpportunityId = opp1.Id,
            UserId = user1.Id,
            TeamMemberRole = 'Credit RM'
        );
        
        OpportunityTeamMember teamMember2 = new OpportunityTeamMember(
            OpportunityId = opp1.Id,
            UserId = user2.Id,
            TeamMemberRole = 'Generalist RM'
        );
        
        insert new List<OpportunityTeamMember>{ teamMember1, teamMember2 };

        // Prepare InputParametersList
        KCSDataTableController.InputParametersList inputParams = new KCSDataTableController.InputParametersList();
        inputParams.pipelineList = new List<Opportunity>{ opp1, opp2 };
        inputParams.StageName = 'Interest';
        inputParams.ProductId = fundProduct.Id;
        inputParams.ProductCloseDateId = productCloseDate.Id;

        // Step 2: Start Test execution
        Test.startTest();
        List<KCSDataTableController.SetPipelineList> result = KCSDataTableController.getPipelineRecordsfromVintageProduct(new List<KCSDataTableController.InputParametersList>{ inputParams });
        Test.stopTest();
        
        // Step 3: Assert the result
        System.assertEquals(2, result[0].oppList.size(), 'There should be 2 pipelines returned.');
        System.assertEquals(2, result[0].vintagePipelineTeam.size(), 'There should be 2 vintage pipeline team members.');
    }
}