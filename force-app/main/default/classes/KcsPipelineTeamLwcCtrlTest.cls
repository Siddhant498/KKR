@isTest
public class KcsPipelineTeamLwcCtrlTest {

    @testSetup
    static void setupData() {
        // Create an Account
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        // Create Users
        User testUser1 = new User(
            FirstName = 'Pipeline', 
            LastName = 'User1', 
            Email = 'testuser1@kkr.com',
            Username = 'testuser1@test.com' + System.currentTimeMillis(),
            Alias = 'tuser1',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id,
            LanguageLocaleKey = 'en_US'
        );
        User testUser2 = new User(
            FirstName = 'Pipeline', 
            LastName = 'User2', 
            Email = 'testuser2@kkr.com',
            Username = 'testuser2@test.com' + System.currentTimeMillis(),
            Alias = 'tuser2',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id,
            LanguageLocaleKey = 'en_US'
        );
        insert new List<User> { testUser1, testUser2 };

        // Create Account Team Members
        AccountTeamMember teamMember1 = new AccountTeamMember(
            AccountId = testAccount.Id,
            UserId = testUser1.Id,
            TeamMemberRole = 'Credit RM'
        );
        AccountTeamMember teamMember2 = new AccountTeamMember(
            AccountId = testAccount.Id,
            UserId = testUser2.Id,
            TeamMemberRole = 'Credit RM'
        );
        insert new List<AccountTeamMember> { teamMember1, teamMember2 };

        // Create Opportunity
        Opportunity testOpportunity = new Opportunity(
            Name = 'Test Opportunity',
            AccountId = testAccount.Id,
            CloseDate = System.today().addDays(30),
            StageName = 'Prospecting'
        );
        insert testOpportunity;
    }

    @isTest
    static void testGetAccountTeamMembers() {
        Account testAccount = [SELECT Id FROM Account LIMIT 1];
        
        Test.startTest();
        // Call the controller method
        List<AccountTeamMember> result = KcsPipelineTeamLwcCtrl.getAccountTeamMembers(testAccount.Id);
        Test.stopTest();
        
        // Assertions
        System.assertEquals(2, result.size(), 'There should be 2 account team members');
        System.assertEquals('Credit RM', result[0].TeamMemberRole, 'The first team member role should be "Credit RM"');
    }


    @isTest
    static void testGetUserNameById() {
        User testUser = [SELECT Id FROM User WHERE LastName = 'User1' LIMIT 1];
        
        Test.startTest();
        // Call the method to get the username by ID
        String userName = KcsPipelineTeamLwcCtrl.getUserNameById(testUser.Id);
        Test.stopTest();

        // Assertions
        System.assertNotEquals(null, userName, 'The username should not be null');
        System.assertEquals('Pipeline User1', userName, 'The username should be "Pipeline User1"');
    }

    @isTest
    static void testGetTeamRolePicklistValues() {
        Test.startTest();
        // Call the method to get picklist values
        List<String> result = KcsPipelineTeamLwcCtrl.getTeamRolePicklistValues();
        Test.stopTest();

        // Assertions
        System.assertNotEquals(0, result.size(), 'Picklist values should be returned');
        System.assert(result.contains('Credit RM'), 'Picklist values should contain "Credit RM"');
    }
   

    @isTest
    static void testSaveOpportunityTeamMembersFlow() {
        Opportunity testOpportunity = [SELECT Id FROM Opportunity LIMIT 1];

        // Create a JSON string for UserOpportunityRole
        List<KcsPipelineTeamLwcCtrl.UserOpportunityRole> userRoles = new List<KcsPipelineTeamLwcCtrl.UserOpportunityRole>();

        KcsPipelineTeamLwcCtrl.UserOpportunityRole userRole1 = new KcsPipelineTeamLwcCtrl.UserOpportunityRole();
        userRole1.userId = [SELECT Id FROM User WHERE LastName = 'User1' LIMIT 1].Id;
        userRole1.teamMemberRole = 'Credit RM';
        userRoles.add(userRole1);

        KcsPipelineTeamLwcCtrl.UserOpportunityRole userRole2 = new KcsPipelineTeamLwcCtrl.UserOpportunityRole();
        userRole2.userId = [SELECT Id FROM User WHERE LastName = 'User2' LIMIT 1].Id;
        userRole2.teamMemberRole = 'Credit RM';
        userRoles.add(userRole2);

        // Serialize the user roles to JSON
        String userRolesJson = JSON.serialize(userRoles);

        // Prepare input for the Invocable method
        List<KcsPipelineTeamLwcCtrl.SaveTeamMembersInput> inputList = new List<KcsPipelineTeamLwcCtrl.SaveTeamMembersInput>();
        KcsPipelineTeamLwcCtrl.SaveTeamMembersInput input = new KcsPipelineTeamLwcCtrl.SaveTeamMembersInput();
        input.opportunityId = testOpportunity.Id;
        input.userRolesJson = userRolesJson;
        inputList.add(input);

        Test.startTest();
        // Call the Invocable method
        KcsPipelineTeamLwcCtrl.saveOpportunityTeamMembersFlow(inputList);
        Test.stopTest();

        // Verify records were created
        List<OpportunityTeamMember> opportunityTeamMembers = [
            SELECT Id, UserId, TeamMemberRole 
            FROM OpportunityTeamMember 
            WHERE OpportunityId = :testOpportunity.Id
        ];

        // Assertions
        System.assertEquals(2, opportunityTeamMembers.size(), 'There should be 2 Opportunity Team Members created through flow');
        System.assertEquals('Credit RM', opportunityTeamMembers[0].TeamMemberRole, 'The first member should have the Sales role');
    }
}