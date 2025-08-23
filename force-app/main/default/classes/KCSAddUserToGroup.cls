public class KCSAddUserToGroup implements Database.Batchable<SObject>,  Schedulable {

    // Define the Approval Group Developer Name
    private static final String APPROVAL_GROUP_NAME = 'KCS_Business_Strategy_Approval_Group';
    private Id approvalGroupId;
    
    private Set<Id> setKcsAdminUserIds = new Set<Id>();

    // Constructor to initialize the group Id
    public KCSAddUserToGroup() {
        
        //KCS_Admin Permissionset User Ids //KS1-4259
        List<PermissionSetAssignment> lstPermissionSetAssignment = [ SELECT AssigneeId FROM PermissionSetAssignment WHERE PermissionSet.Name = 'KCS_Admin' ];
        for( PermissionSetAssignment objPermissionSetAssignment : lstPermissionSetAssignment ){
            setKcsAdminUserIds.add(objPermissionSetAssignment.AssigneeId);
        }
        
        // Query to get the Group Id
        approvalGroupId = [SELECT Id FROM Group WHERE DeveloperName = :APPROVAL_GROUP_NAME LIMIT 1].Id;
    }

    // Start method
    public Database.QueryLocator start(Database.BatchableContext bc) {
        // Query to find users with the specified profiles
        return Database.getQueryLocator([
            SELECT Id
            FROM User
            WHERE IsActive = True AND ( Profile.Name = 'System Administrator' OR Id IN: setKcsAdminUserIds )
        ]);
    }

    // Execute method
    public void execute(Database.BatchableContext bc, List<User> scope) {
        Set<Id> userIds = new Set<Id>();
        for (User user : scope) {
            userIds.add(user.Id);
        }

        // Check if users are already in the approval group
        Set<Id> existingUserIds = new Set<Id>();
        List<GroupMember> existingMembers = [
            SELECT UserOrGroupId
            FROM GroupMember
            WHERE GroupId = :approvalGroupId
              AND UserOrGroupId IN :userIds
        ];

        for (GroupMember member : existingMembers) {
            existingUserIds.add(member.UserOrGroupId);
        }

        // Add users who are not in the group yet
        List<GroupMember> newMembers = new List<GroupMember>();
        for (Id userId : userIds) {
            if (!existingUserIds.contains(userId)) {
                newMembers.add(new GroupMember(GroupId = approvalGroupId, UserOrGroupId = userId));
            }
        }

        // Insert new members
        if (!newMembers.isEmpty()) {
            try{
                insert newMembers;
            }Catch(Exception e){
            	KCSExceptionHandler.logException(e,'KCSAddUserToGroup','Apex Controller');
        	}
            //insert newMembers;
        }
    }

    // Finish method
    public void finish(Database.BatchableContext bc) {
        // You can add any post-processing logic here if needed
    }
    
    // Execute method for the Schedulable interface
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new KCSAddUserToGroup(), 200);
    }
}