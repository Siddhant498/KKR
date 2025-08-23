/**
 * Created by duytran on 9/14/18.
 */

public without sharing class UserPublicGroupException_Trigger_Handler {

    public void regenerateGroupMember(List<User_Public_Group_Exception__c> upgeList) {
        Set<Id> userIdSet = new Set<Id>();
        String userIdsString = '';
        for (User_Public_Group_Exception__c upge : upgeList) {
            userIdsString += upge.User__c + ';';
        }
        userIdsString.removeEnd(';');

        if (String.isNotBlank(userIdsString)) {
            User_Trigger_Handler.generateGroupMembers_Async(userIdsString);
        }
    }
}