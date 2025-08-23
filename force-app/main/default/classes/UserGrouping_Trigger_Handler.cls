/**
 * Created by duytran on 10/1/18.
 */

public without sharing class UserGrouping_Trigger_Handler {
    public void processUserGroupings(List<User_Grouping__c> oldList, List<User_Grouping__c> newList) {
        Map<Id,Grouping__c> groupingMap = new Map<Id,Grouping__c>([
            SELECT Id, Name, Public_Group_Id__c FROM Grouping__c
        ]);

        Set<Id> userIds = new Set<Id>();
        if (oldList != null && !oldList.isEmpty()) {
            for (User_Grouping__c ug : oldList) {
                userIds.add(ug.OwnerId);
            }
        }
        if (newList != null && !newList.isEmpty()) {
            for (User_Grouping__c ug : newList) {
                userIds.add(ug.OwnerId);
            }
        }

        assignPublicGroupToUsers(JSON.serialize(userIds));
    }

    @future
    public static void assignPublicGroupToUsers(String userIdsJSON) {
        Set<Id> userIds = (Set<Id>)JSON.deserialize(userIdsJSON, Set<Id>.class);
        if (userIds == null || userIds.isEmpty()) return;

        Map<Id,Set<Id>> expectedGroupMap = new Map<Id,Set<Id>>();
        for (User_Grouping__c ug : [SELECT Id, OwnerId, Grouping__r.Public_Group_Id__c FROM User_Grouping__c WHERE OwnerId IN :userIds]) {
            if (expectedGroupMap.get(ug.OwnerId) == null) expectedGroupMap.put(ug.OwnerId, new Set<Id>());
            expectedGroupMap.get(ug.OwnerId).add(ug.Grouping__r.Public_Group_Id__c);
        }

        List<Group> groupingGroups = [SELECT Id, DeveloperName FROM Group WHERE DeveloperName LIKE 'Grouping%'];
        System.debug('Grouping Public Group size: ' + groupingGroups.size());

        List<GroupMember> deleteGroupMembers = new List<GroupMember>();
        for (GroupMember gm : [
            SELECT Id, UserOrGroupId, GroupId FROM GroupMember
            WHERE UserOrGroupId IN :userIds AND GroupId IN :groupingGroups
        ]) {
            if (expectedGroupMap.get(gm.UserOrGroupId) != null) {
                if (!expectedGroupMap.get(gm.UserOrGroupId).remove(gm.GroupId)) {
                    deleteGroupMembers.add(gm);
                }
            } else {
                deleteGroupMembers.add(gm);
            }
        }

        List<GroupMember> insertGroupMembers = new List<GroupMember>();
        for (Id userId : expectedGroupMap.keySet()) {
            for (Id groupId : expectedGroupMap.get(userId)) {
                insertGroupMembers.add(new GroupMember(UserOrGroupId = userId, GroupId = groupId));
            }
        }

        if (!deleteGroupMembers.isEmpty()) delete deleteGroupMembers;
        if (!insertGroupMembers.isEmpty()) insert insertGroupMembers;
    }
}