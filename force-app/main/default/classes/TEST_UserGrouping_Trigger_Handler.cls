@isTest(seeAllData = false)
public class TEST_UserGrouping_Trigger_Handler {
    
    @TestSetup
    static void setup() {
        // Insert Groups (Setup Object)
        List<Group> testGroups = new List<Group>();
        for (Integer i = 1; i < 5; i++) {
            testGroups.add(new Group(Name = 'Test PG ' + i, DeveloperName = 'Grouping_Test_PG_' + i, Type = 'Regular'));
        }
        insert testGroups;

        // Dynamically Fetch Profile
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];

        // Use System.runAs to insert Users (Setup Object)
        User testSysAdmin = new User(
            FirstName = 'Sys', LastName = 'Admin', 
            Email = 'sysadmin@kkr.com.invalid', 
            Username = 'sysadmin' + DateTime.now().getTime() + '@kkr.com.invalid', 
            Alias = 'sysadm', 
            CommunityNickname = 'sysadmin',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/New_York', 
            LocaleSidKey = 'en_US', 
            EmailEncodingKey = 'UTF-8', 
            LanguageLocaleKey = 'en_US', 
            IsActive = TRUE
        );
        insert testSysAdmin;

        System.runAs(testSysAdmin) {
            List<User> testUsers = new List<User>();
            for (Integer i = 1; i <= 2; i++) {
                testUsers.add(new User(
                    FirstName = 'TestFN' + i, 
                    LastName = 'TestLN' + i, 
                    Email = 'testuser' + i + '@kkr.com.invalid', 
                    Username = 'testuser' + i + DateTime.now().getTime() + '@kkr.com.invalid', 
                    Alias = 'tuser' + i, 
                    CommunityNickname = 'testuser' + i,
                    ProfileId = p.Id,
                    TimeZoneSidKey = 'America/New_York', 
                    LocaleSidKey = 'en_US', 
                    EmailEncodingKey = 'UTF-8', 
                    LanguageLocaleKey = 'en_US', 
                    IsActive = TRUE
                ));
            }
            insert testUsers;
        }

        // Insert Grouping__c (Custom Object - Non-Setup)
        List<Grouping__c> testGroupings = new List<Grouping__c>();
        for (Group g : testGroups) {
            testGroupings.add(new Grouping__c(Name = g.Name, Public_Group_Id__c = g.Id));
        }
        insert testGroupings;
    }

    @isTest
    static void test_ProcessUserGroupings_Insert() {
        List<Grouping__c> testGroupings = [SELECT Id FROM Grouping__c];
        List<User> testUsers = [SELECT Id FROM User WHERE Alias LIKE 'tuser%'];
        List<Group> testGroups = [SELECT Id FROM Group WHERE DeveloperName LIKE 'Grouping_Test_PG_%'];

        List<User_Grouping__c> testUserGroupings = new List<User_Grouping__c>();
        testUserGroupings.add(new User_Grouping__c(OwnerId = testUsers[0].Id, Grouping__c = testGroupings[0].Id));
        testUserGroupings.add(new User_Grouping__c(OwnerId = testUsers[0].Id, Grouping__c = testGroupings[1].Id));
        testUserGroupings.add(new User_Grouping__c(OwnerId = testUsers[1].Id, Grouping__c = testGroupings[2].Id));
        testUserGroupings.add(new User_Grouping__c(OwnerId = testUsers[1].Id, Grouping__c = testGroupings[3].Id));

        Test.startTest();
        insert testUserGroupings;
        Test.stopTest();
        
        List<GroupMember> actualResult = [
            SELECT Id, UserOrGroupId, GroupId 
            FROM GroupMember 
            WHERE UserOrGroupId IN :testUsers AND GroupId IN :testGroups
        ];
        System.assertEquals(4, actualResult.size(), 'Expected 4 GroupMember records to be created.');
    }

    @isTest
    static void test_ProcessUserGroupings_Update() {
        List<Grouping__c> testGroupings = [SELECT Id FROM Grouping__c];
        List<User> testUsers = [SELECT Id FROM User WHERE Alias LIKE 'tuser%'];
        List<Group> testGroups = [SELECT Id FROM Group WHERE DeveloperName LIKE 'Grouping_Test_PG_%'];

        List<User_Grouping__c> testUserGroupings = new List<User_Grouping__c>();
        testUserGroupings.add(new User_Grouping__c(OwnerId = testUsers[0].Id, Grouping__c = testGroupings[0].Id));
        testUserGroupings.add(new User_Grouping__c(OwnerId = testUsers[0].Id, Grouping__c = testGroupings[1].Id));
        testUserGroupings.add(new User_Grouping__c(OwnerId = testUsers[1].Id, Grouping__c = testGroupings[2].Id));
        testUserGroupings.add(new User_Grouping__c(OwnerId = testUsers[1].Id, Grouping__c = testGroupings[3].Id));
        insert testUserGroupings;

        Test.startTest();
        testUserGroupings[0].Grouping__c = testGroupings[3].Id;
        testUserGroupings[1].Grouping__c = testGroupings[2].Id;
        testUserGroupings[2].Grouping__c = testGroupings[1].Id;
        testUserGroupings[3].Grouping__c = testGroupings[0].Id;
        update testUserGroupings;
        Test.stopTest();
        
        List<GroupMember> actualResult = [
            SELECT Id, UserOrGroupId, GroupId 
            FROM GroupMember 
            WHERE UserOrGroupId IN :testUsers AND GroupId IN :testGroups
        ];
        System.assertEquals(4, actualResult.size(), 'Expected 4 GroupMember records after update.');
    }

    @isTest
    static void test_ProcessUserGroupings_Delete() {
        List<Grouping__c> testGroupings = [SELECT Id FROM Grouping__c];
        List<User> testUsers = [SELECT Id FROM User WHERE Alias LIKE 'tuser%'];
        List<Group> testGroups = [SELECT Id FROM Group WHERE DeveloperName LIKE 'Grouping_Test_PG_%'];

        List<User_Grouping__c> testUserGroupings = new List<User_Grouping__c>();
        testUserGroupings.add(new User_Grouping__c(OwnerId = testUsers[0].Id, Grouping__c = testGroupings[0].Id));
        testUserGroupings.add(new User_Grouping__c(OwnerId = testUsers[0].Id, Grouping__c = testGroupings[1].Id));
        testUserGroupings.add(new User_Grouping__c(OwnerId = testUsers[1].Id, Grouping__c = testGroupings[2].Id));
        testUserGroupings.add(new User_Grouping__c(OwnerId = testUsers[1].Id, Grouping__c = testGroupings[3].Id));
        insert testUserGroupings;

        Test.startTest();
        delete testUserGroupings;
        Test.stopTest();
        
        List<GroupMember> actualResult = [
            SELECT Id, UserOrGroupId, GroupId 
            FROM GroupMember 
            WHERE UserOrGroupId IN :testUsers AND GroupId IN :testGroups
        ];
        System.assertEquals(0, actualResult.size(), 'Expected 0 GroupMember records after delete.');
    }
}