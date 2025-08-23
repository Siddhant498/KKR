public without sharing class ContactUtility {
    
    public static List<Contact> initializeGAContacts() {
        // Query Contacts with GA_IC_Meeting_Invitee__c = true
        return [SELECT Id, Name FROM Contact WHERE GA_IC_Meeting_Invitee__c = True];
    }
}