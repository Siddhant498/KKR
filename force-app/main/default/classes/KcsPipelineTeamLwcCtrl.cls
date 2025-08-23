public with sharing class KcsPipelineTeamLwcCtrl {

    @AuraEnabled(cacheable=true)
    public static List<AccountTeamMember> getAccountTeamMembers(Id accountId) {
        return [
            SELECT UserId, User.Name, TeamMemberRole 
            FROM AccountTeamMember 
            WHERE AccountId = :accountId
        ];
    }


    @AuraEnabled(cacheable=true)
    public static String getUserNameById(Id userId) {
        User user = [SELECT Id, Name FROM User WHERE Id = :userId LIMIT 1];
        return user != null ? user.Name : null;
    }

    @AuraEnabled(cacheable=true)
    public static List<String> getTeamRolePicklistValues() {
        Schema.DescribeFieldResult fieldResult = OpportunityTeamMember.TeamMemberRole.getDescribe();
        List<Schema.PicklistEntry> picklistEntries = fieldResult.getPicklistValues();
        List<String> picklistValues = new List<String>();
        for (Schema.PicklistEntry entry : picklistEntries) {
            picklistValues.add(entry.getLabel());
        }
        return picklistValues;
    }

 
     // Define an Invocable method for Flow
     //@AuraEnabled
     @InvocableMethod(label='Save Opportunity Team Members' description='Save Opportunity Team Members based on input JSON')
     public static void saveOpportunityTeamMembersFlow(List<SaveTeamMembersInput> inputList) {
         if (inputList.isEmpty() || String.isBlank(inputList[0].userRolesJson)) {
             return; // Exit if no input data provided
         }
         
         SaveTeamMembersInput inputData = inputList[0];
         
         // Deserialize JSON input
         List<UserOpportunityRole> userRoles = (List<UserOpportunityRole>) JSON.deserialize(
             inputData.userRolesJson, List<UserOpportunityRole>.class);
 
         // Create OpportunityTeamMember records
         List<OpportunityTeamMember> teamMembers = new List<OpportunityTeamMember>();
         for (UserOpportunityRole userRole : userRoles) {
             teamMembers.add(new OpportunityTeamMember(
                 OpportunityId = inputData.opportunityId,
                 UserId = userRole.userId,
                 TeamMemberRole = userRole.teamMemberRole
             ));
         }
 
         // Insert records
         try{
             if (!teamMembers.isEmpty()) {
             	insert teamMembers;
         	}
         }
         Catch(Exception ex){
            KCSExceptionHandler.logException(ex,'KcsPipelineTeamLwcCtrl','Apex Controller');
        }
         
     }
     
     // Inner class to represent the structure of input JSON
     public class UserOpportunityRole {
         public Id userId;
         public String teamMemberRole;
     }
 
     // Wrapper class for Invocable method inputs
     public class SaveTeamMembersInput {
         @InvocableVariable(required=true)
         public Id opportunityId;
 
         @InvocableVariable(required=true)
         public String userRolesJson; // JSON string of selected team members
     }
 
}