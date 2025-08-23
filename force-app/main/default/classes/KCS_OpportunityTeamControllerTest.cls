@isTest
private class KCS_OpportunityTeamControllerTest {
    @isTest
    static void testFetchOpportunityTeamMembers() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'KCS-RM' LIMIT 1];
        
        // Create test data
        Opportunity testOpportunity = new Opportunity(Name = 'Test Opportunity', StageName = 'Prospecting', CloseDate = Date.today());
        insert testOpportunity;
        
        // Generate a unique username
        String uniqueUsername = 'test_' + DateTime.now().getTime() + '@kkr.com';
        
        User testUser = new User(FirstName = 'Test', LastName = 'User', Email = uniqueUsername,
                                 Alias = 'tuser', Username = uniqueUsername,
                                 CommunityNickname = 'testuser', TimeZoneSidKey = 'GMT',
                                 LocaleSidKey = 'en_US', EmailEncodingKey = 'UTF-8',
                                 LanguageLocaleKey = 'en_US', ProfileId = p.Id);
        insert testUser;
        
        OpportunityTeamMember testTeamMember = new OpportunityTeamMember(OpportunityId = testOpportunity.Id, UserId = testUser.Id, TeamMemberRole = 'Test Role');
        insert testTeamMember;
        
        // Call the method to test
        Test.startTest();
        List<OpportunityTeamMember> result = KCS_OpportunityTeamController.fetchOpportunityTeamMembers(testOpportunity.Id);
        Test.stopTest();
        
        // Verify the result
        System.assertEquals(1, result.size(), 'Number of Pipeline Team Members fetched should be 1');
        System.assertEquals(testUser.FirstName + ' ' + testUser.LastName, result[0].User.FirstName + ' ' + result[0].User.LastName, 'Pipeline Team Member User Name should match');
        System.assertEquals('Test Role', result[0].TeamMemberRole, 'Pipeline Team Member Role should match');
    }
    
    @isTest
    static void testSaveOpportunityTeamMembers() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'KCS-RM' LIMIT 1];
        
        // Create test data
        Opportunity testOpportunity = new Opportunity(Name = 'Test Opportunity', StageName = 'Prospecting', CloseDate = Date.today());
        insert testOpportunity;
        
        // Generate a unique username
        String uniqueUsername = 'test_' + DateTime.now().getTime() + '@kkr.com';
        
        User testUser = new User(FirstName = 'Test', LastName = 'User', Email = uniqueUsername,
                                 Alias = 'tuser', Username = uniqueUsername,
                                 CommunityNickname = 'testuser', TimeZoneSidKey = 'GMT',
                                 LocaleSidKey = 'en_US', EmailEncodingKey = 'UTF-8',
                                 LanguageLocaleKey = 'en_US', ProfileId = p.Id);
        insert testUser;
        
        OpportunityTeamMember testTeamMember = new OpportunityTeamMember(OpportunityId = testOpportunity.Id, UserId = testUser.Id, TeamMemberRole = 'Test Role');
        insert testTeamMember;
        
        // Update team member
        testTeamMember.TeamMemberRole = 'Updated Role';
        
        // Call the method to test
        Test.startTest();
        KCS_OpportunityTeamController.saveOpportunityTeamMembers(testOpportunity.Id, new List<OpportunityTeamMember>{ testTeamMember });
        Test.stopTest();
        
        // Verify the result
        OpportunityTeamMember updatedTeamMember = [SELECT TeamMemberRole FROM OpportunityTeamMember WHERE Id = :testTeamMember.Id];
        System.assertEquals('Updated Role', updatedTeamMember.TeamMemberRole, 'Opportunity Team Member Role should be updated');
    }
    
    @isTest
    static void testDeleteOpportunityTeamMember() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'KCS-RM' LIMIT 1];
        
        // Create test data
        Opportunity testOpportunity = new Opportunity(Name = 'Test Opportunity', StageName = 'Prospecting', CloseDate = Date.today());
        insert testOpportunity;
        
        // Generate a unique username
        String uniqueUsername = 'test_' + DateTime.now().getTime() + '@kkr.com';
        
        User testUser = new User(FirstName = 'Test', LastName = 'User', Email = uniqueUsername,
                                 Alias = 'tuser', Username = uniqueUsername,
                                 CommunityNickname = 'testuser', TimeZoneSidKey = 'GMT',
                                 LocaleSidKey = 'en_US', EmailEncodingKey = 'UTF-8',
                                 LanguageLocaleKey = 'en_US', ProfileId = p.Id);
        insert testUser;
        
        OpportunityTeamMember testTeamMember = new OpportunityTeamMember(OpportunityId = testOpportunity.Id, UserId = testUser.Id, TeamMemberRole = 'Test Role');
        insert testTeamMember;
        
        // Call the method to test
        Test.startTest();
        KCS_OpportunityTeamController.deleteOpportunityTeamMember(new List<Id>{ testTeamMember.Id });
        Test.stopTest();
        
        // Verify the result
        List<OpportunityTeamMember> remainingTeamMembers = [SELECT Id FROM OpportunityTeamMember WHERE OpportunityId = :testOpportunity.Id];
        System.assertEquals(0, remainingTeamMembers.size(), 'Opportunity Team Member should be deleted');
    }
    
    

        @isTest
    static void testDeleteOpportunityTeamMemberCatchBlock() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'KCS-RM' LIMIT 1];
        
        // Create test data
        Opportunity testOpportunity = new Opportunity(Name = 'Test Opportunity', StageName = 'Prospecting', CloseDate = Date.today());
        insert testOpportunity;
        
        // Generate a unique username
        String uniqueUsername = 'test_' + DateTime.now().getTime() + '@kkr.com';
        
        User testUser = new User(FirstName = 'Test', LastName = 'User', Email = uniqueUsername,
                                 Alias = 'tuser', Username = uniqueUsername,
                                 CommunityNickname = 'testuser', TimeZoneSidKey = 'GMT',
                                 LocaleSidKey = 'en_US', EmailEncodingKey = 'UTF-8',
                                 LanguageLocaleKey = 'en_US', ProfileId = p.Id);
        insert testUser;
        
        OpportunityTeamMember testTeamMember = new OpportunityTeamMember(OpportunityId = testOpportunity.Id, UserId = testUser.Id, TeamMemberRole = 'Test Role');
        insert testTeamMember;
        
        // Call the method to test
        Test.startTest();
        KCS_OpportunityTeamController.deleteOpportunityTeamMember(null);
        Test.stopTest();
        
        // Verify the result
        List<OpportunityTeamMember> remainingTeamMembers = [SELECT Id FROM OpportunityTeamMember WHERE OpportunityId = null];
        //System.assertEquals(0, remainingTeamMembers.size(), 'Opportunity Team Member should be deleted');
    }
        @isTest
    static void testFetchOpportunityTeamMembersCatchBlock() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'KCS-RM' LIMIT 1];
        
        // Create test data
        Opportunity testOpportunity = new Opportunity(Name = 'Test Opportunity', StageName = 'Prospecting', CloseDate = Date.today());
        insert testOpportunity;
        
        // Generate a unique username
        String uniqueUsername = 'test_' + DateTime.now().getTime() + '@kkr.com';
        
        User testUser = new User(FirstName = 'Test', LastName = 'User', Email = uniqueUsername,
                                 Alias = 'tuser', Username = uniqueUsername,
                                 CommunityNickname = 'testuser', TimeZoneSidKey = 'GMT',
                                 LocaleSidKey = 'en_US', EmailEncodingKey = 'UTF-8',
                                 LanguageLocaleKey = 'en_US', ProfileId = p.Id);
        insert testUser;
        
        OpportunityTeamMember testTeamMember = new OpportunityTeamMember(OpportunityId = testOpportunity.Id, UserId = testUser.Id, TeamMemberRole = 'Test Role');
        insert testTeamMember;
        
        // Call the method to test
        Test.startTest();
        List<OpportunityTeamMember> result = KCS_OpportunityTeamController.fetchOpportunityTeamMembers(null);
        Test.stopTest();
        
    }
    
    @isTest
    static void testSaveOpportunityTeamMembersCatchBlock() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'KCS-RM' LIMIT 1];
        
        // Create test data
        Opportunity testOpportunity = new Opportunity(Name = 'Test Opportunity', StageName = 'Prospecting', CloseDate = Date.today());
        insert testOpportunity;
        
        // Generate a unique username
        String uniqueUsername = 'test_' + DateTime.now().getTime() + '@kkr.com';
        
        User testUser = new User(FirstName = 'Test', LastName = 'User', Email = uniqueUsername,
                                 Alias = 'tuser', Username = uniqueUsername,
                                 CommunityNickname = 'testuser', TimeZoneSidKey = 'GMT',
                                 LocaleSidKey = 'en_US', EmailEncodingKey = 'UTF-8',
                                 LanguageLocaleKey = 'en_US', ProfileId = p.Id);
        insert testUser;
        
        OpportunityTeamMember testTeamMember = new OpportunityTeamMember(OpportunityId = testOpportunity.Id, UserId = testUser.Id, TeamMemberRole = 'Test Role');
        insert testTeamMember;
        
        // Update team member
        testTeamMember.TeamMemberRole = 'Updated Role';
        
        // Call the method to test
        Test.startTest();
        KCS_OpportunityTeamController.saveOpportunityTeamMembers(testOpportunity.Id, new List<OpportunityTeamMember>{ null });
        Test.stopTest();
        
        // Verify the result
        OpportunityTeamMember updatedTeamMember = [SELECT TeamMemberRole FROM OpportunityTeamMember WHERE Id = :testTeamMember.Id];
    }
    
}