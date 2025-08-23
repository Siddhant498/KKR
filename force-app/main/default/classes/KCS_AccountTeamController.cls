/********************************************************************
 * Story: KS1-1378 - Built as part of KCS MVP
 * Date: 17/6/2024
 *
 * Description: Apex controller for managing Account Team Members in Salesforce Lightning Web Components.
 * Provides methods to fetch, save, and delete Account Team Members associated with a specific Account.
 ********************************************************************/

public without sharing class KCS_AccountTeamController {
    
    @AuraEnabled(cacheable=true)
    public static List<AccountTeamMember> fetchAccountTeamMembers(Id accountId) {
        try {
            return [SELECT Id, User.Name, User.FirstName, User.LastName, TeamMemberRole, KCS_Secondary_Role__c, AccountId FROM AccountTeamMember WHERE AccountId = :accountId];
        } catch (Exception e) {
            KCSExceptionHandler.logException(e, 'KCS_AccountTeamController', 'Apex Controller');
            return new List<AccountTeamMember>();
        }
    }
    
    @AuraEnabled
    public static void saveAccountTeamMembers(Id accountId, List<AccountTeamMember> teamMembers) {
        try {
            List<AccountTeamMember> existingMembers = fetchAccountTeamMembers(accountId);
            List<AccountTeamMember> membersToDelete = new List<AccountTeamMember>();
            List<AccountTeamMember> membersToInsert = new List<AccountTeamMember>();
            List<AccountTeamMember> membersToUpdate = new List<AccountTeamMember>();

            // Map to store existing members for efficient lookup
            Map<Id, AccountTeamMember> existingMemberMap = new Map<Id, AccountTeamMember>();
            for(AccountTeamMember existingMember : existingMembers) {
                existingMemberMap.put(existingMember.Id, existingMember);
            }

            // Add new members to the list to be inserted
            for(AccountTeamMember member : teamMembers) {
                if(!existingMemberMap.containsKey(member.Id)) {
                    membersToInsert.add(member);
                } else {
                    AccountTeamMember existingMember = existingMemberMap.get(member.Id);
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
            KCSExceptionHandler.logException(e, 'KCS_AccountTeamController', 'Apex Controller');
        }
    }
    
   @AuraEnabled
public static void deleteAccountTeamMember(List<Id> teamMemberIds) {
    try {
        // Query for AccountTeamMember records based on the provided IDs
        List<AccountTeamMember> membersToDelete = [SELECT Id, AccountId FROM AccountTeamMember WHERE Id IN :teamMemberIds];

        // Collect Account Ids from AccountTeamMember records
        Set<Id> accountIds = new Set<Id>();
        for (AccountTeamMember atm : membersToDelete) {
            accountIds.add(atm.AccountId);
        }

        // Delete the AccountTeamMember records
        delete membersToDelete;

        // Map to track if all AccountTeamMember records are deleted for each Account
        Map<Id, Boolean> accountAllDeletedMap = new Map<Id, Boolean>();

        for (Id accId : accountIds) {
            accountAllDeletedMap.put(accId, true);
        }

        // Check if any Account still has associated AccountTeamMember records
        for (AccountTeamMember atm : [SELECT Id, AccountId FROM AccountTeamMember WHERE AccountId IN :accountIds]) {
            accountAllDeletedMap.put(atm.AccountId, false);
        }

        // Update Account fields to blank (empty values) only if all related AccountTeamMember records are deleted
        List<Account> accountsToUpdate = new List<Account>();
        for (Id accId : accountAllDeletedMap.keySet()) {
            if (accountAllDeletedMap.get(accId)) {
                // Fetch the Account record
                Account acc = new Account(Id = accId);

                // Update fields to blank (empty values)
                acc.Relationship_Manager__c = null;
                acc.Primary_RM__c = null;
                acc.Specialist_RM_Credit__c = null;
                acc.Specialist_RM_RE__c = null;
                acc.Additional_Coverage__c = null;
                acc.Relationship_Manager_RTF__c = null;

                accountsToUpdate.add(acc);
            }
        }

        // Update the account records
        update accountsToUpdate;

    } catch (Exception e) {
        KCSExceptionHandler.logException(e, 'KCS_AccountTeamController', 'Apex Controller');
    }
}

}