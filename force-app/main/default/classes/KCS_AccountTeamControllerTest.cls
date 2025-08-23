@isTest
private class KCS_AccountTeamControllerTest {

    @isTest
    static void testFetchAccountTeamMembers() {
        // Create a profile for testing
        Profile p = [SELECT Id FROM Profile WHERE Name = 'KCS-RM' LIMIT 1];

        // Create test data - Account
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        // Create a unique username
        String uniqueUsername = 'test_' + DateTime.now().getTime() + '@kkr.com';

        // Create a test user
        User testUser = new User(FirstName = 'Test', LastName = 'User', Email = uniqueUsername,
                                 Alias = 'tuser', Username = uniqueUsername,
                                 CommunityNickname = 'testuser', TimeZoneSidKey = 'GMT',
                                 LocaleSidKey = 'en_US', EmailEncodingKey = 'UTF-8',
                                 LanguageLocaleKey = 'en_US', ProfileId = p.Id);
        insert testUser;

        // Create test data - AccountTeamMember
        AccountTeamMember testTeamMember = new AccountTeamMember(AccountId = testAccount.Id, UserId = testUser.Id, TeamMemberRole = 'Test Role');
        insert testTeamMember;

        // Call the method to test
        Test.startTest();
        List<AccountTeamMember> result = KCS_AccountTeamController.fetchAccountTeamMembers(testAccount.Id);
        Test.stopTest();

        // Verify the result
        System.assertEquals(1, result.size(), 'Number of Account Team Members fetched should be 1');
        System.assertEquals(testUser.FirstName + ' ' + testUser.LastName, result[0].User.FirstName + ' ' + result[0].User.LastName, 'Account Team Member User Name should match');
        System.assertEquals('Test Role', result[0].TeamMemberRole, 'Account Team Member Role should match');
    }

    @isTest
    static void testSaveAccountTeamMembers() {
        // Create a profile for testing
        Profile p = [SELECT Id FROM Profile WHERE Name = 'KCS-RM' LIMIT 1];

        // Create test data - Account
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        // Create a unique username
        String uniqueUsername = 'test_' + DateTime.now().getTime() + '@kkr.com';

        // Create a test user
        User testUser = new User(FirstName = 'Test', LastName = 'User', Email = uniqueUsername,
                                 Alias = 'tuser', Username = uniqueUsername,
                                 CommunityNickname = 'testuser', TimeZoneSidKey = 'GMT',
                                 LocaleSidKey = 'en_US', EmailEncodingKey = 'UTF-8',
                                 LanguageLocaleKey = 'en_US', ProfileId = p.Id);
        insert testUser;

        // Create test data - AccountTeamMember
        AccountTeamMember testTeamMember = new AccountTeamMember(AccountId = testAccount.Id, UserId = testUser.Id, TeamMemberRole = 'Test Role');
        insert testTeamMember;

        // Update team member
        testTeamMember.TeamMemberRole = 'Updated Role';

        // Call the method to test
        Test.startTest();
        KCS_AccountTeamController.saveAccountTeamMembers(testAccount.Id, new List<AccountTeamMember>{ testTeamMember });
        Test.stopTest();

        // Verify the result
        AccountTeamMember updatedTeamMember = [SELECT TeamMemberRole FROM AccountTeamMember WHERE Id = :testTeamMember.Id];
        System.assertEquals('Updated Role', updatedTeamMember.TeamMemberRole, 'Account Team Member Role should be updated');
    }

    @isTest
    static void testDeleteAccountTeamMember() {
        // Create a profile for testing
        Profile p = [SELECT Id FROM Profile WHERE Name = 'KCS-RM' LIMIT 1];

        // Create test data - Account
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        // Create a unique username
        String uniqueUsername = 'test_' + DateTime.now().getTime() + '@kkr.com';

        // Create a test user
        User testUser = new User(FirstName = 'Test', LastName = 'User', Email = uniqueUsername,
                                 Alias = 'tuser', Username = uniqueUsername,
                                 CommunityNickname = 'testuser', TimeZoneSidKey = 'GMT',
                                 LocaleSidKey = 'en_US', EmailEncodingKey = 'UTF-8',
                                 LanguageLocaleKey = 'en_US', ProfileId = p.Id);
        insert testUser;

        // Create test data - AccountTeamMember
        AccountTeamMember testTeamMember = new AccountTeamMember(AccountId = testAccount.Id, UserId = testUser.Id, TeamMemberRole = 'Test Role');
        insert testTeamMember;

        // Call the method to test
        Test.startTest();
        KCS_AccountTeamController.deleteAccountTeamMember(new List<Id>{ testTeamMember.Id });
        Test.stopTest();

        // Verify the result
        List<AccountTeamMember> remainingTeamMembers = [SELECT Id FROM AccountTeamMember WHERE AccountId = :testAccount.Id];
        System.assertEquals(0, remainingTeamMembers.size(), 'Account Team Member should be deleted');
    }

    @isTest
    static void testFetchAccountTeamMembersCatchBlock() {
        // Create a profile for testing
        Profile p = [SELECT Id FROM Profile WHERE Name = 'KCS-RM' LIMIT 1];

        // Create test data - Account
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        // Call the method to test
        Test.startTest();
        List<AccountTeamMember> result = KCS_AccountTeamController.fetchAccountTeamMembers(null);
        Test.stopTest();

        // No assertions needed for this catch block test
    }

    @isTest
    static void testSaveAccountTeamMembersCatchBlock() {
        // Create a profile for testing
        Profile p = [SELECT Id FROM Profile WHERE Name = 'KCS-RM' LIMIT 1];

        // Create test data - Account
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        // Call the method to test
        Test.startTest();
        KCS_AccountTeamController.saveAccountTeamMembers(testAccount.Id, new List<AccountTeamMember>{ null });
        Test.stopTest();

        // No assertions needed for this catch block test
    }

    @isTest
    static void testDeleteAccountTeamMemberCatchBlock() {
        // Create a profile for testing
        Profile p = [SELECT Id FROM Profile WHERE Name = 'KCS-RM' LIMIT 1];

        // Create test data - Account
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        // Call the method to test
        Test.startTest();
        KCS_AccountTeamController.deleteAccountTeamMember(null);
        Test.stopTest();

        // No assertions needed for this catch block test
    }
}