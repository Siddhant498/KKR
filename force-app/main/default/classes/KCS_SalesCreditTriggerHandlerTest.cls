/**
* @description Test class for KCS_SalesCreditTriggerHandler class
* @Author (Ness Digital Engineering)
* @CreatedDate: 12 March 2025 
*/
@isTest
public with sharing class KCS_SalesCreditTriggerHandlerTest {
    /**
	* @description Testing the apex method for updating the KCS Count of Credited RM & KCS Count of Credited Territory on Sales Record
	*/
    @isTest
    static void updateRMAndTerritory(){
        Test.startTest();
        KCS_Setting__c setting = new KCS_Setting__c(Name = 'sales_trigger', Enable__c = true);
        insert setting;
        
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('CKA').getRecordTypeId();
        Id contactrecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Internal_Contact').getRecordTypeId();
        
        List<Account> accounts = TestDataFactory.createAccount(1, false);
        accounts[0].RecordTypeId = accountRecordTypeId;
        insert accounts;
        
        Contact contact = TestDataFactory.createContact(accounts[0], false);
        contact.RecordTypeId = contactrecordTypeId;
        contact.Portal_Email__c = 'test@rio.com';
        insert contact;
        
        Sales__c sales = TestDataFactory.createSales();
        sales.CompositeKey__c = 'INSTI_EPISODIC__123456678123asd';
        update sales;
        List<Sales_Credit__c> salesCreditList = new List<Sales_Credit__c>();
        Sales_Credit__c sCredit = TestDataFactory.createSalesCredit(sales.Id, contact.Id, '', '');
        sCredit.CompositeKey__c = 'INSTI_EPISODIC__123123123';
        Sales_Credit__c sCredit1 = TestDataFactory.createSalesCredit(sales.Id, contact.Id, 'GWS AMER - Wires', 'GWS AMER - Midwest');
        sCredit1.CompositeKey__c = 'INSTI_EPISODIC__123123123ADSQWERT';
        salesCreditList.add(sCredit);
        salesCreditList.add(sCredit1);
        update salesCreditList;
        Test.stopTest();
        
        Sales__c updatedSales = [SELECT Id,KCS_Count_of_Credited_RM__c,KCS_Count_Of_Credited_Territory__c FROM Sales__c LIMIT 1];
        
        // Verify the result
        System.assertEquals(2,updatedSales.KCS_Count_of_Credited_RM__c,'Expected same count RM Value');
        System.assertEquals(1,updatedSales.KCS_Count_Of_Credited_Territory__c,'Expected Same count Territory Value');
        
        Sales_Credit__c delSalesCredit = [SELECT Id FROM Sales_Credit__c WHERE RM__c = :contact.Id LIMIT 1];
        delete delSalesCredit;
        
        Sales__c afterDeletedSales = [SELECT Id,KCS_Count_of_Credited_RM__c,KCS_Count_Of_Credited_Territory__c FROM Sales__c LIMIT 1];
        
        // Verify the result
        System.assertEquals(1,afterDeletedSales.KCS_Count_of_Credited_RM__c,'Expected same count RM Value');
        System.assertEquals(1,afterDeletedSales.KCS_Count_Of_Credited_Territory__c,'Expected Same count Territory Value');
    }
}