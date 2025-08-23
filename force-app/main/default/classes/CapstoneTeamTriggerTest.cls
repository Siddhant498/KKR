@isTest
public class CapstoneTeamTriggerTest {

    @testSetup
    static void setupTestData() {
        // Create test Engagements
        engagement__c eng1 = new engagement__c(Name = 'Engagement 1');
        engagement__c eng2 = new engagement__c(Name = 'Engagement 2');
        insert new List<engagement__c>{eng1, eng2};

        // Create Capstone Team records related to the engagements
        Account objAccount = new Account(Name = 'Test Account');
        insert objAccount;
        Contact newcontact = new Contact(
        	FirstName = 'Hey',
        	LastName = 'Last'
        );
        insert newcontact;
        Contact contact1 = [SELECT Id FROM Contact LIMIT 1];
        capstone_team__c team1 = new capstone_team__c(
            engagement__c = eng1.Id,
            contact__c = contact1.Id,
            team_lead__c = false
        );
        capstone_team__c team2 = new capstone_team__c(
            engagement__c = eng2.Id,
            contact__c = contact1.Id,
            team_lead__c = false
        );
        insert new List<capstone_team__c>{team1, team2};
    }

    @isTest
    static void testInsertWithTeamLead() {
        System.debug('testing insert');
        // Retrieve the Engagement record
        engagement__c eng1 = [SELECT Id, Capstone_Lead__c FROM engagement__c WHERE Name = 'Engagement 1' LIMIT 1];

        // Verify initial state
        System.assertEquals(null, eng1.Capstone_Lead__c);

        // Insert a Capstone Team with team_lead__c = true
        Contact contact1 = [SELECT Id FROM Contact LIMIT 1];
        capstone_team__c teamLead = new capstone_team__c(
            engagement__c = eng1.Id,
            contact__c = contact1.Id,
            team_lead__c = true
        );
        insert teamLead;

        // Verify that Capstone_Lead__c is updated on the Engagement
        eng1 = [SELECT Id, Capstone_Lead__c FROM engagement__c WHERE Id = :eng1.Id];
        System.assertEquals(contact1.Id, eng1.Capstone_Lead__c);
    }
	/**
    @isTest
    static void testUpdateTeamLead() {
        System.debug('testing update');
        // Retrieve the Engagement record
        engagement__c eng2 = [SELECT Id, Capstone_Lead__c FROM engagement__c WHERE Name = 'Engagement 2' LIMIT 1];

        // Insert a Capstone Team with team_lead__c = true
        Contact contact1 = [SELECT Id FROM Contact LIMIT 1];
        capstone_team__c teamLead = new capstone_team__c(
            engagement__c = eng2.Id,
            contact__c = contact1.Id,
            team_lead__c = true
        );
        insert teamLead;

        // Verify the Capstone_Lead__c is set
        eng2 = [SELECT Id, Capstone_Lead__c FROM engagement__c WHERE Id = :eng2.Id];
        System.assertEquals(contact1.Id, eng2.Capstone_Lead__c);

        // Update the Capstone Team to remove the team_lead__c flag
        teamLead.team_lead__c = false;
        update teamLead;

        // Verify the Capstone_Lead__c is cleared
        eng2 = [SELECT Id, Capstone_Lead__c FROM engagement__c WHERE Id = :eng2.Id];
        System.assertEquals(null, eng2.Capstone_Lead__c);
    }**/

    @isTest
    static void testDeleteTeamLead() {
        System.debug('testing delete');
        // Insert an Engagement with a Team Lead
        engagement__c eng3 = new engagement__c(Name = 'Engagement 3');
        insert eng3;

        Contact contact1 = [SELECT Id FROM Contact LIMIT 1];
        capstone_team__c teamLead = new capstone_team__c(
            engagement__c = eng3.Id,
            contact__c = contact1.Id,
            team_lead__c = true
        );
        insert teamLead;

        // Verify that Capstone_Lead__c is set
        eng3 = [SELECT Id, Capstone_Lead__c FROM engagement__c WHERE Id = :eng3.Id];
        System.assertEquals(contact1.Id, eng3.Capstone_Lead__c);

        // Delete the Team Lead
        delete teamLead;

        // Verify that Capstone_Lead__c is cleared
        eng3 = [SELECT Id, Capstone_Lead__c FROM engagement__c WHERE Id = :eng3.Id];
        System.assertEquals(null, eng3.Capstone_Lead__c);
    }
}