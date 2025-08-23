@IsTest(SeeAllData=false)
public class KCSAddUserToGroupTest {
    @IsTest
    public static void testAddUserToPublicGroup() {
        Profile sysAdminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        Profile BusinessProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        
        User sysAdminUser = new User(
            Alias = 'sysadmin',
            Email = 'sysadmin@kkr.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Admin',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = sysAdminProfile.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'sysadminSandesh@kkr.com'
        );
        insert sysAdminUser;
        
        // Check if the approval group already exists
        Group approvalGroup = [SELECT Id FROM Group WHERE DeveloperName = 'KCS_Business_Strategy_Approval_Group' LIMIT 1];

        if (approvalGroup == null) {
            // Create approval group if it doesn't exist
            approvalGroup = new Group(
                Name = 'KCS Business Strategy Approval Group',
                DeveloperName = 'KCS_Business_Strategy_Approval_Group',
                Type = 'Regular'
            );
            insert approvalGroup;
        }

        
        Test.startTest();
        	/*KCSAddUserToGroup batch = new KCSAddUserToGroup();
        	Database.executeBatch(batch);*/
            String jobId = System.schedule('Test KCSAddUserToGroupScheduler', '0 0 0 1 1 ? 2026', new KCSAddUserToGroup());
            List<GroupMember> groupMembers = [SELECT Id, UserOrGroupId FROM GroupMember WHERE GroupId = :approvalGroup.Id];
        	
        Test.stopTest();
        
    }

}