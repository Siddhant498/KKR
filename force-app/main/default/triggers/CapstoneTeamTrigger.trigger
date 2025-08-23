trigger CapstoneTeamTrigger on capstone_team__c (before insert, before update, before delete, after delete) {

    Set<Id> engagementIdsToUpdate = new Set<Id>();
    Map<Id, Id> engagementToTeamLeadContact = new Map<Id, Id>();

    if (Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate)) {
        for (capstone_team__c team : Trigger.new) {
            if (team.team_lead__c == true && team.engagement__c != null) {
                // Track the engagement to be updated and assign contact to team lead
                engagementIdsToUpdate.add(team.engagement__c);
                engagementToTeamLeadContact.put(team.engagement__c, team.contact__c);
            }
        }
    }

    if (Trigger.isAfter && Trigger.isDelete) {
        for (capstone_team__c team : Trigger.old) {
            if (team.team_lead__c == true && team.engagement__c != null) {
                engagementIdsToUpdate.add(team.engagement__c);
            }
        }
    }

    // Update Engagements when team_lead__c is true or after a delete
    if (!engagementIdsToUpdate.isEmpty()) {
        List<engagement__c> engagements = [SELECT Id, Capstone_Lead__c, 
                                            (SELECT Id, contact__c, team_lead__c FROM Capstone_Team__r)
                                           FROM Engagement__c 
                                           WHERE Id IN :engagementIdsToUpdate];

        List<engagement__c> engagementsToUpdate = new List<engagement__c>();

        for (engagement__c engagement : engagements) {
            Boolean foundOtherLead = false;
            Id leadContactId = null;

            // Loop through all related Capstone Teams to find if any have team_lead__c set to true
            for (capstone_team__c team : engagement.Capstone_Team__r) {
                if (team.team_lead__c == true) {
                    foundOtherLead = true;
                    leadContactId = team.contact__c;
                    break;
                }
            }

            if (!foundOtherLead && engagementToTeamLeadContact.containsKey(engagement.Id)) {
                leadContactId = engagementToTeamLeadContact.get(engagement.Id);
            }

            engagement.Capstone_Lead__c = leadContactId;
            engagementsToUpdate.add(engagement);
        }

        // Perform the update on the engagements
        if (!engagementsToUpdate.isEmpty()) {
            update engagementsToUpdate;
        }
    }
}