@isTest(SeeAllData=false)
public with sharing class TEST_ContactAssociation_Handler {

    private static testMethod void TEST_cloneGroupContactPermissions() {

        Account testAccount = new Account(Name='KKR');
        insert testAccount;

        Contact groupContact = new Contact(LastName = 'Test Group Contact', AccountId=testAccount.Id, Group_Contact__c=true);
        Contact individualContact1 = new Contact(LastName = 'Test Individual Contact 1', AccountId=testAccount.Id);
        Contact individualContact2 = new Contact(LastName = 'Test Individual Contact 2', AccountId=testAccount.Id);
        insert new List<Contact>{groupContact, individualContact1, individualContact2};

        CT_PE__Permission__c permission1 = new CT_PE__Permission__c(CT_PE__Contact__c=groupContact.Id, CT_PE__Alert_Status__c='Active');
        insert new List<CT_PE__Permission__c>{permission1};

        Contact_Association__c contactAssociation1 = new Contact_Association__c(Group_Contact__c=groupContact.Id, Individual_Contact__c=individualContact1.Id, Clone_Permissions__c=true);
        Contact_Association__c contactAssociation2 = new Contact_Association__c(Group_Contact__c=groupContact.Id, Individual_Contact__c=individualContact2.Id, Clone_Permissions__c=true);
        insert new List<Contact_Association__c>{contactAssociation1, contactAssociation2};
    }
}