/********************************************************************
 * Story: KS1-1378 - Built as part of KCS MVP
 * Date: 17/6/2024
 *
 * Description: Apex controller for managing Opportunity Team Members in Salesforce Lightning Web Components.
 * Provides methods to fetch, save, and delete Opportunity Team Members associated with a specific Opportunity.
 ********************************************************************/

public without sharing class KCS_OpportunityTeamController {
    
    @AuraEnabled(cacheable=true)
    public static List<OpportunityTeamMember> fetchOpportunityTeamMembers(Id opportunityId) {
        try {
            return [SELECT Id, User.Name, User.FirstName, User.LastName, TeamMemberRole, OpportunityId FROM OpportunityTeamMember WHERE OpportunityId = :opportunityId];
        } catch (Exception e) {
            KCSExceptionHandler.logException(e, 'KCS_OpportunityTeamController', 'Apex Controller');
            return new List<OpportunityTeamMember>();
        }
    }
    
    @AuraEnabled
    public static void saveOpportunityTeamMembers(Id opportunityId, List<OpportunityTeamMember> teamMembers) {
        try {
            List<OpportunityTeamMember> existingMembers = fetchOpportunityTeamMembers(opportunityId);
            List<OpportunityTeamMember> membersToDelete = new List<OpportunityTeamMember>();
            List<OpportunityTeamMember> membersToInsert = new List<OpportunityTeamMember>();
            List<OpportunityTeamMember> membersToUpdate = new List<OpportunityTeamMember>();

            // Map to store existing members for efficient lookup
            Map<Id, OpportunityTeamMember> existingMemberMap = new Map<Id, OpportunityTeamMember>();
            for(OpportunityTeamMember existingMember : existingMembers) {
                existingMemberMap.put(existingMember.Id, existingMember);
            }

            // Add new members to the list to be inserted
            for(OpportunityTeamMember member : teamMembers) {
                if(!existingMemberMap.containsKey(member.Id)) {
                    membersToInsert.add(member);
                } else {
                    OpportunityTeamMember existingMember = existingMemberMap.get(member.Id);
                    if(member.UserId != existingMember.UserId || member.TeamMemberRole != existingMember.TeamMemberRole) {
                        membersToUpdate.add(member);
                    }
                }
            }

            // Delete marked members
            if(!membersToDelete.isEmpty()) {
                delete membersToDelete;
            }

            // Insert new members
            if(!membersToInsert.isEmpty()) {
                insert membersToInsert;
            }

            // Update existing members
            if(!membersToUpdate.isEmpty()) {
                update membersToUpdate;
            }
        } catch (Exception e) {
            KCSExceptionHandler.logException(e, 'KCS_OpportunityTeamController', 'Apex Controller');
        }
    }
    
    @AuraEnabled
    public static void deleteOpportunityTeamMember(List<Id> teamMemberIds) {
        try {
            //KS1-3443
            Set<Id> oppIds = new Set<Id> ();
            // Query for OpportunityTeamMember records based on the provided IDs
            List<OpportunityTeamMember> membersToDelete = [SELECT Id, OpportunityId FROM OpportunityTeamMember WHERE Id IN :teamMemberIds];
            //Start KS1-3443
            for(OpportunityTeamMember otm : membersToDelete){
                oppIds.add(otm.OpportunityId);
            }
            //End KS1-3443
            // Delete the OpportunityTeamMember records
            delete membersToDelete;
            //KS1-3443 call updateOpportunity method to update KCS_Pipeline_Team__c
            updateOpportunity(oppIds);
        } catch (Exception e) {
            KCSExceptionHandler.logException(e, 'KCS_OpportunityTeamController', 'Apex Controller');
        }
    }
    
    //KS1-3443 update opportunity
    public static void updateOpportunity(Set<Id> oppIds) {
        try {
            List<Opportunity> oppToUpdate = new List<Opportunity> ();
            //Query Opportunty with Opportunity Team Members 
            List<Opportunity> oppList = [SELECT Id, KCS_Pipeline_Team__c, (Select Id from OpportunityTeamMembers) FROM Opportunity WHERE Id IN :oppIds];
            for(Opportunity opp : oppList){
                //check opportunity team member size. If size is zero, assign KCS_Pipeline_Team__c to blank value.
                if(opp.OpportunityTeamMembers.size() == 0){
                	opp.KCS_Pipeline_Team__c = '';
                    oppToUpdate.add(opp);
                }
            }
            //check oppToUpdate size and update.
            if(!oppToUpdate.isEmpty()){
            	update oppToUpdate;
            }
        } catch (Exception e) {
            KCSExceptionHandler.logException(e, 'KCS_OpportunityTeamController', 'Apex Controller');
        }
    }
}