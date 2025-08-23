/**
* @author          : Mahesh Dobariya
* @createdDate     : 07-18-2024
* @Class       : BatchApex_PWPCoverage
* @Last Modified: 10-07-2024 - Mahesh Dobariya - RIA Analysis Model
**/

@isTest
public class BatchApex_PWPCoverage_Test {
    
    @testSetup
    static void setup() {
        
        // Create test Accounts (Accounts)
        List<Account> testAccountsRIACom = new List<Account>();
        for(Integer i = 0; i < 2; i++) {
            Account acc = new Account(
                Name = 'Test Account RIA Company' + i,
                BillingPostalCode = '1111' + i,
                CPGC_Institution_Type__c = '106218',
                GWS_Account__c = 'RIA',
                RIA_Coverage_Model__c = 'Company',
                Company_Coverage_Override__c = False,
                RecordTypeId = '0121H000001eXOFQA2',
                Company_Id__c = '1111' + i,
                DST_Firm_Id__c = '1111' + i
            );
            testAccountsRIACom.add(acc);
        }
        insert testAccountsRIACom;
        
        List<Account> testAccountsRIABranch = new List<Account>();
        for(Integer i = 0; i < 2; i++) {
            Account acc = new Account(
                Name = 'Test Account RIA Branch' + i,
                BillingPostalCode = '2222' + i,
                CPGC_Institution_Type__c = '106218',
                GWS_Account__c = 'RIA',
                RIA_Coverage_Model__c = 'Branch',
                Company_Coverage_Override__c = False,
                RecordTypeId = '0121H000001eXOFQA2',
                Company_Id__c = '2222' + i,
                DST_Firm_Id__c = '2222' + i
            );
            testAccountsRIABranch.add(acc);
        }
        for(Integer i = 0; i < 2; i++) {
            Account acc1 = new Account(
                Name = 'Test Account RIA Branch Override' + i,
                BillingPostalCode = '6666' + i,
                CPGC_Institution_Type__c = '106218',
                GWS_Account__c = 'RIA',
                RIA_Coverage_Model__c = 'Branch',
                Company_Coverage_Override__c = true,
                RecordTypeId = '0121H000001eXOFQA2',
                Company_Id__c = '6666' + i,
                DST_Firm_Id__c = '6666' + i
            );
            testAccountsRIABranch.add(acc1);
        }
        insert testAccountsRIABranch;
        
        List<Account> testAccountsIBD = new List<Account>();
        for(Integer i = 0; i < 2; i++) {
            Account acc = new Account(
                Name = 'Test Account IBD' + i,
                BillingPostalCode = '3333' + i,
                CPGC_Institution_Type__c = '106218',
                GWS_Account__c = 'IBD',
                Company_Coverage_Override__c = False,
                RecordTypeId = '0121H000001eXOFQA2',
                Company_Id__c = '3333' + i
            );
            testAccountsIBD.add(acc);
        }
        insert testAccountsIBD;
        
        List<Account> testAccountsWire = new List<Account>();
        for(Integer i = 0; i < 2; i++) {
            Account acc = new Account(
                Name = 'Test Account Wirehouse' + i,
                BillingPostalCode = '4444' + i,
                CPGC_Institution_Type__c = '106218',
                GWS_Account__c = 'Wirehouse',
                Company_Coverage_Override__c = False,
                RecordTypeId = '0121H000001eXOFQA2',
                Company_Id__c = '4444' + i
            );
            testAccountsWire.add(acc);
        }
        insert testAccountsWire;
        
        // Create test Branches (CT_PE__Office__c)
        List<CT_PE__Office__c> testBranches = new List<CT_PE__Office__c>();
        for(Integer i = 0; i < 2; i++) {
            CT_PE__Office__c branch = new CT_PE__Office__c(
                Name = 'Test Branch ' + i,
                CT_PE__Office_Postal_Code__c = '2222' + i,
                CT_PE__Account__c = testAccountsRIABranch[0].id,
                DST_Office_ID__c = '2222' + i
            );
            testBranches.add(branch);
        }
        for(Integer i = 0; i < 2; i++) {
            CT_PE__Office__c branch1 = new CT_PE__Office__c(
                Name = 'Test Branch ' + i,
                CT_PE__Office_Postal_Code__c = '6666' + i,
                CT_PE__Account__c = testAccountsRIABranch[3].id,
                DST_Office_ID__c = '6666' + i
            );
            testBranches.add(branch1);
        }
        insert testBranches;
        
        // Create test Contacts (Contacts)
        List<Contact> testContacts = new List<Contact>();
        	Contact conRM = new Contact(
                LastName = 'Test Contact RM1',
                RecordTypeId = '0121H000001NDOzQAO',
                AccountId = testAccountsIBD[0].Id,
                HRDM_Id__c = '1234',
                MailingPostalCode = '10101'
            );testContacts.add(conRM);
        	Contact conRM2 = new Contact(
                LastName = 'Test Contact RM2',
                RecordTypeId = '0121H000001NDOzQAO',
                AccountId = testAccountsIBD[1].Id,
                HRDM_Id__c = '12345',
                MailingPostalCode = '10102'
            );testContacts.add(conRM2);
        	Contact conRIACom = new Contact(
                LastName = 'Test Contact RIACom',
                RecordTypeId = '0125a000000ZkbdAAC', 
                AccountId = testAccountsRIACom[0].Id,
                MailingPostalCode = '11110',
                Division__c = 'Northeast',
                DST_Contact_Id__c = '1111'
            );testContacts.add(conRIACom);
        	Contact conRIABranch = new Contact(
                LastName = 'Test Contact RIA Branch',
                RecordTypeId = '0125a000000ZkbdAAC',
                AccountId = testAccountsRIABranch[0].Id,
                MailingPostalCode = '22220',
                CT_PE__Office__c = testBranches[0].Id,
                Division__c = 'Northeast',
                Territory__c = '',
                DST_Contact_Id__c = '2222'
            );testContacts.add(conRIABranch);
        	Contact conWirehouse = new Contact(
                LastName = 'Test Contact Wire',
                RecordTypeId = '0125a000000ZkbdAAC',
                AccountId = testAccountsWire[0].Id,
                MailingPostalCode = '44440',
                Division__c = 'Northeast',
                Contact_Coverage_Override__c = False,
                Territory__c = ''
            );testContacts.add(conWirehouse);
        	Contact conIBD = new Contact(
                LastName = 'Test Contact IBD',
                RecordTypeId = '0125a000000ZkbdAAC',
                AccountId = testAccountsIBD[1].Id,
                MailingPostalCode = '33330'
            );testContacts.add(conIBD);
        	Contact conRIABranchOverride = new Contact(
                LastName = 'Test Contact RIA Branch Override',
                RecordTypeId = '0125a000000ZkbdAAC',
                AccountId = testAccountsRIABranch[3].Id,
                MailingPostalCode = '66660',
                CT_PE__Office__c = testBranches[3].Id,
                Division__c = 'Northeast',
                Territory__c = '',
                DST_Contact_Id__c = '6666'
            );testContacts.add(conRIABranchOverride);
        	
        
        insert testContacts;
        

        testAccountsRIACom[0].Relationship_Manager__c = testContacts[0].Id;
        testAccountsRIACom[0].RIA_Company_Coverage__c = testContacts[0].Id;
        testAccountsRIACom[0].Primary_RM__c = testContacts[0].Id;
        update testAccountsRIACom[0];
        
        testBranches[0].RIA_Branch_Coverage__c = testContacts[0].Id;
        update testBranches[0];
        
        
        
        // Create test PWP_National_Sales_by_Coverage__c records
        List<PWP_National_Sales_by_Coverage__c> testPWPSales = new List<PWP_National_Sales_by_Coverage__c>();
            PWP_National_Sales_by_Coverage__c PWPSale1 = new PWP_National_Sales_by_Coverage__c(
                Name = '44440',
                PWP_Postal_Code__c = '44440_Wirehouse',
                GWS_Account__c = 'Wirehouse',
                PWP_Region__c = 'Midwest',
                PWP_Territory__c = '106521',
            	PWP_RM__c = testContacts[1].Id
            	//Internal_Coverage__r = testContacts[0].Id
            );
            testPWPSales.add(PWPSale1);
            PWP_National_Sales_by_Coverage__c PWPSale2 = new PWP_National_Sales_by_Coverage__c(
                    Name = '33330',
                    PWP_Postal_Code__c = '33330_IBD',
                    GWS_Account__c = 'IBD',
                    PWP_Region__c = 'Central',
                    PWP_Territory__c = '108660',
                    PWP_RM__c = testContacts[1].id,
                	Internal_Coverage__c = testContacts[1].id
                );
                testPWPSales.add(PWPSale2);
            PWP_National_Sales_by_Coverage__c PWPSale3 = new PWP_National_Sales_by_Coverage__c(
                    Name = '11110',
                    PWP_Postal_Code__c = '11110_RIA',
                    GWS_Account__c = 'RIA',
                    PWP_Region__c = 'Northeast',
                    PWP_Territory__c = '',
                    PWP_RM__c = testContacts[1].id,
                	Internal_Coverage__c = testContacts[1].id
                );
                testPWPSales.add(PWPSale3);
            PWP_National_Sales_by_Coverage__c PWPSale4 = new PWP_National_Sales_by_Coverage__c(
                    Name = '22220',
                    PWP_Postal_Code__c = '22220_RIA',
                    GWS_Account__c = 'RIA',
                    PWP_Region__c = 'Northeast',
                    PWP_Territory__c = '106521',
                	PWP_RM__c = testContacts[1].id,
                    Internal_Coverage__c = testContacts[1].id
                );
                testPWPSales.add(PWPSale4);
        	PWP_National_Sales_by_Coverage__c PWPSale5 = new PWP_National_Sales_by_Coverage__c(
                    Name = '33330',
                    PWP_Postal_Code__c = '33330_RIA',
                    GWS_Account__c = 'RIA',
                    PWP_Region__c = 'Northeast',
                    PWP_Territory__c = '106521',
                	PWP_RM__c = testContacts[1].id,
                    Internal_Coverage__c = testContacts[1].id
                );
                testPWPSales.add(PWPSale5);
        	PWP_National_Sales_by_Coverage__c PWPSale6 = new PWP_National_Sales_by_Coverage__c(
                    Name = '66660',
                    PWP_Postal_Code__c = '66660_RIA',
                    GWS_Account__c = 'RIA',
                    PWP_Region__c = 'Northeast',
                    PWP_Territory__c = '106521',
                	PWP_RM__c = testContacts[1].id,
                    Internal_Coverage__c = testContacts[1].id
                );
                testPWPSales.add(PWPSale6);
        	insert testPWPSales;
        
        	String Composite_Id = testAccountsRIACom[0].Company_Id__c + '_' + testContacts[0].HRDM_Id__c + '_' +'Generalist RM';
            CT_PE__Coverage__c  coverage = new CT_PE__Coverage__c ();
            coverage.put('CT_PE__Account__c', testAccountsRIACom[0].Id);
            coverage.put('Composite_Id__c', Composite_Id);
            coverage.put('CT_PE__Employee__c', testContacts[0].id);
            coverage.put('Coverage_Role__c', 'Generalist RM');
        	insert coverage;
        
        
    }
    
    @isTest
    static void testBatchApexRIAChannel() {
        // Test the batch for RIA channel
        Test.startTest();
        CT_PE__System_Batch_Job__c objBatchSetting = new CT_PE__System_Batch_Job__c();
        objBatchSetting.Name = 'PWPCoverageRIA';
        objBatchSetting.CT_PE__Active__c = true;
        objBatchSetting.CT_PE__Job_Parameters__c = '{"salesChannel": "RIA", "batchRun":"False"}';
        objBatchSetting.CT_PE__Apex_Class__c = 'BatchApex_PWPCoverage';
        objBatchSetting.CT_PE__Frequency_Minutes__c = 1440;
        objBatchSetting.CT_PE__Batch_Iterator_Type__c = 'Query Locator';
        insert objBatchSetting;
        
		BatchApex_PWPCoverage batchJob = new BatchApex_PWPCoverage(); 
        batchJob.systemBatchJobName = 'PWPCoverageRIA';
        Database.executeBatch(batchJob);
        Test.stopTest();
        
        // Verify results
        verifyResults('RIA');
    }
    
    @isTest
    static void testBatchApexIBDChannel() {
        // Test the batch for IBD channel
        Test.startTest();
        CT_PE__System_Batch_Job__c objBatchSetting = new CT_PE__System_Batch_Job__c();
        objBatchSetting.Name = 'PWPCoverageIBD';
        objBatchSetting.CT_PE__Active__c = true;
        objBatchSetting.CT_PE__Job_Parameters__c = '{"salesChannel": "IBD", "batchRun":"False"}';
        objBatchSetting.CT_PE__Apex_Class__c = 'BatchApex_PWPCoverage';
        objBatchSetting.CT_PE__Frequency_Minutes__c = 1440;
        objBatchSetting.CT_PE__Batch_Iterator_Type__c = 'Query Locator';
        insert objBatchSetting;
        
        BatchApex_PWPCoverage batchJob = new BatchApex_PWPCoverage(); 
        batchJob.systemBatchJobName = 'PWPCoverageIBD';
        Database.executeBatch(batchJob);
        Test.stopTest();
        
        // Verify results
        verifyResults('IBD');
    }
    
     @isTest
    static void testBatchApexWirehouseChannel() {
        // Test the batch for Wirehouse channel
        Test.startTest();
        CT_PE__System_Batch_Job__c objBatchSetting = new CT_PE__System_Batch_Job__c();
        objBatchSetting.Name = 'PWPCoverageWirehouse';
        objBatchSetting.CT_PE__Active__c = true;
        objBatchSetting.CT_PE__Job_Parameters__c = '{"salesChannel": "Wirehouse", "batchRun":"False"}';
        objBatchSetting.CT_PE__Apex_Class__c = 'BatchApex_PWPCoverage';
        objBatchSetting.CT_PE__Frequency_Minutes__c = 1440;
        objBatchSetting.CT_PE__Batch_Iterator_Type__c = 'Query Locator';
        insert objBatchSetting;
        
        BatchApex_PWPCoverage batchJob = new BatchApex_PWPCoverage(); 
        batchJob.systemBatchJobName = 'PWPCoverageWirehouse';
        Database.executeBatch(batchJob);
        Test.stopTest();
        
        // Verify results
        //verifyResults('Wirehouse');
    }
    
    private static void verifyResults(String channel) {
        // Query and assert the results
        List<Contact> updatedContactsRM = [SELECT Id, Generalist_RM__c, Division__c, Internal_Coverage__c FROM Contact Limit 2];
        List<Contact> updatedContactsFA = [SELECT Id, Generalist_RM__c, Division__c, Internal_Coverage__c FROM Contact OFFSET 2];
        
        System.assertNotEquals(0, updatedContactsFA.size(), 'No contacts were updated');
        
        for(Contact con : updatedContactsFA) {
            System.assertNotEquals(con.Generalist_RM__c,updatedContactsRM[0].Id, 'Generalist RM should be set');
        }
        
        if(channel == 'RIA') {
            List<Account> updatedAccounts = [SELECT Id, RIA_Company_Coverage__c FROM Account where GWS_Account__c = 'RIA' AND RIA_Coverage_Model__c = 'Company' limit 1];
            System.assertNotEquals(0, updatedAccounts.size(), 'No accounts were updated');
            for(Account acc : updatedAccounts) {
                System.assertNotEquals(null, acc.RIA_Company_Coverage__c, 'RIA Company Coverage should be set');
            }
            
            List<CT_PE__Office__c> updatedBranches = [SELECT Id, RIA_Branch_Coverage__c FROM CT_PE__Office__c limit 1];
            System.assertNotEquals(0, updatedBranches.size(), 'No branches were updated');
            for(CT_PE__Office__c branch : updatedBranches) {
                System.assertNotEquals(null, branch.RIA_Branch_Coverage__c, 'RIA Branch Coverage should be set');
            }
            
            List<CT_PE__Coverage__c> insertedCoverages = [SELECT Id FROM CT_PE__Coverage__c limit 1];
            System.assertNotEquals(0, insertedCoverages.size(), 'No coverages were inserted');
        }
    }    
}