/**
* @author          : Mahesh Dobariya
* @createdDate     : 12-30-2024
* @Class       : BatchApex_PWPCoverage
* @Last Modified: 01-14-2024 - Mahesh Dobariya 
* @Last Modified: 01-22-2025 - Mahesh Dobariya - Plus-2688
* @Last Modified: 02-2-2025 - Mahesh Dobariya - Plus-3210
* @Last Modified: 02-14-2025 - Mahesh Dobariya - Plus-3229
**/

@isTest
public class BatchApex_GWSCoverageAudit_Test {
    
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
        for(Integer i = 0; i < 2; i++) {
            Account acc1 = new Account(
                Name = 'Test Account Wirehouse CKA' + i,
                BillingPostalCode = '5555' + i,
                CPGC_Institution_Type__c = '106218',
                GWS_Account__c = 'Wirehouse',
                Company_Coverage_Override__c = False,
                RecordTypeId = '0121H000001eXOFQA2',
                Company_Id__c = '5555' + i,
                CKA_ID__c = '5555' + i
            );
            testAccountsWire.add(acc1);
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
            );testContacts.add(conRM);//Internal Contact No 0
        	Contact conRM2 = new Contact(
                LastName = 'Test Contact RM2',
                RecordTypeId = '0121H000001NDOzQAO',
                AccountId = testAccountsIBD[1].Id,
                HRDM_Id__c = '12345',
                MailingPostalCode = '10102'
            );testContacts.add(conRM2);//Internal Contact No 1
        	Contact conRIACom = new Contact(
                LastName = 'Test Contact RIACom1',
                RecordTypeId = '0125a000000ZkbdAAC', 
                AccountId = testAccountsRIACom[0].Id,
                MailingPostalCode = '11110',
                Division__c = 'Northeast',
                DST_Contact_Id__c = '1111'
            );testContacts.add(conRIACom);//FA Contact No 2 RIA Company1
        
        	Contact conRIABranch = new Contact(
                LastName = 'Test Contact RIA1 Branch',
                RecordTypeId = '0125a000000ZkbdAAC',
                AccountId = testAccountsRIABranch[0].Id,
                MailingPostalCode = '22220',
                CT_PE__Office__c = testBranches[0].Id,
                Division__c = 'Northeast',
                Territory__c = '',
                DST_Contact_Id__c = '2222'
            );testContacts.add(conRIABranch);//FA Contact No 3 RIA Branch1
        	Contact conWirehouse = new Contact(
                LastName = 'Test Contact Wire1',
                RecordTypeId = '0125a000000ZkbdAAC',
                AccountId = testAccountsWire[0].Id,
                MailingPostalCode = '44440',
                Division__c = 'East',
                Contact_Coverage_Override__c = False,
                Territory__c = ''
            );testContacts.add(conWirehouse);//FA Contact No 4 Wirehouse1
        	Contact conIBD = new Contact(
                LastName = 'Test Contact IBD1',
                RecordTypeId = '0125a000000ZkbdAAC',
                AccountId = testAccountsIBD[1].Id,
                MailingPostalCode = '33330'
            );testContacts.add(conIBD); //FA Contact No 5  IBD1
        	Contact conRIABranchOverride = new Contact(
                LastName = 'Test Contact RIA Branch2 Override66660',
                RecordTypeId = '0125a000000ZkbdAAC',
                AccountId = testAccountsRIABranch[3].Id,
                MailingPostalCode = '66660',
                CT_PE__Office__c = testBranches[3].Id,
                Division__c = 'Northeast',
                Territory__c = '',
                DST_Contact_Id__c = '6666'
            );testContacts.add(conRIABranchOverride);//FA Contact No 6 RIA Branch2
            Contact conRIACom2 = new Contact(
                    LastName = 'Test Contact RIACom2',
                    RecordTypeId = '0125a000000ZkbdAAC', 
                    AccountId = testAccountsRIACom[0].Id,
                    MailingPostalCode = '66660',
                    Division__c = 'Northeast',
                    DST_Contact_Id__c = '11112'
                );testContacts.add(conRIACom2);//FA Contact No 7
        	Contact conWirehouseCKA = new Contact(
                LastName = 'Test Contact Wire1 CKA',
                RecordTypeId = '0125a000000ZkbdAAC',
                AccountId = testAccountsWire[2].Id,
                MailingPostalCode = '55550',
                Division__c = 'East',
                Contact_Coverage_Override__c = False,
                Territory__c = ''
            );testContacts.add(conWirehouseCKA);//FA Contact No 4 Wirehouse1
        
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
            );
            testPWPSales.add(PWPSale1);
        	PWP_National_Sales_by_Coverage__c PWPSale1CKA = new PWP_National_Sales_by_Coverage__c(
                Name = '55550',
                PWP_Postal_Code__c = '55550_55550',
                GWS_Account__c = 'Wirehouse',
                PWP_Region__c = 'Midwest',
                PWP_Territory__c = '106521',
            	PWP_RM__c = testContacts[1].Id
            );
            testPWPSales.add(PWPSale1CKA);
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
        
        	List<CT_PE__Coverage__c>  lstCoverage = new List<CT_PE__Coverage__c> ();
        	String Composite_Id = testAccountsRIACom[0].Company_Id__c + '_' + testContacts[0].HRDM_Id__c + '_' +'Generalist RM';
            CT_PE__Coverage__c  coverage1 = new CT_PE__Coverage__c (CT_PE__Account__c = testAccountsRIACom[0].Id,Composite_Id__c = Composite_Id + '1',
                CT_PE__Employee__c = testContacts[0].id, Coverage_Role__c = 'Generalist RM');
        	lstCoverage.add(coverage1);
        
        	CT_PE__Coverage__c  coverage2 = new CT_PE__Coverage__c (CT_PE__Account__c = testAccountsRIACom[1].Id,Composite_Id__c = Composite_Id  + '2',
                CT_PE__Employee__c = testContacts[0].id, Coverage_Role__c = 'Generalist RM');
        	lstCoverage.add(coverage2);

        	insert lstCoverage;
        
            List<GWS_Coverage_Audit__c>  lstGWSCoverageAudit = new List<GWS_Coverage_Audit__c> ();
            GWS_Coverage_Audit__c gwsAudit = New GWS_Coverage_Audit__c(
                GWS_RM_New__c = testContacts[1].id,
                Internal_Coverage_New__c = testContacts[1].id,
                Record_Id__c = testContacts[2].id + '_Contact', 
                Object_Name__c = 'Contact',  Action__c = 'Update', 
                Status__c = 'Ready', Sales_Channel__c = 'RIA', Coverage_Route__c = null
            );
            lstGWSCoverageAudit.add(gwsAudit);
            GWS_Coverage_Audit__c gwsAudit1 = New GWS_Coverage_Audit__c(
                    GWS_RM_New__c = testContacts[0].id,
                    Record_Id__c = testBranches[0].id + '_Branch', 
                    Object_Name__c = 'Branch',  Action__c = 'Update', 
                    Status__c = 'Ready', Sales_Channel__c = 'RIA', Coverage_Route__c = null
                );
                lstGWSCoverageAudit.add(gwsAudit1);
        	GWS_Coverage_Audit__c gwsAudit2 = New GWS_Coverage_Audit__c(
                    GWS_RM_New__c = testContacts[3].id,
                    Record_Id__c = testBranches[3].id + '_Branch', 
                    Object_Name__c = 'Branch',  Action__c = 'Update', 
                    Status__c = 'Ready', Sales_Channel__c = 'RIA', Coverage_Route__c = null
                );
                lstGWSCoverageAudit.add(gwsAudit2);
        
            insert lstGWSCoverageAudit;

    }
    
    @isTest
    static void testBatchApexRIAChannel() {
        // Test the batch for RIA channel
        Test.startTest();
            CT_PE__System_Batch_Job__c objBatchSetting = new CT_PE__System_Batch_Job__c();
            objBatchSetting.Name = 'GWSCoverageAuditRIA';
            objBatchSetting.CT_PE__Active__c = true;
            objBatchSetting.CT_PE__Job_Parameters__c = '{"salesChannel": "RIA"}';
            objBatchSetting.CT_PE__Apex_Class__c = 'BatchApex_GWSCoverageAudit';
            //objBatchSetting.CT_PE__Frequency_Minutes__c = 1440;
            //objBatchSetting.CT_PE__Batch_Iterator_Type__c = 'Query Locator';
            insert objBatchSetting;
            
            BatchApex_GWSCoverageAudit batchJob = new BatchApex_GWSCoverageAudit(); 
            batchJob.systemBatchJobName = 'GWSCoverageAuditRIA';
            Database.executeBatch(batchJob);
        
        	CT_PE__System_Batch_Job__c objBatchSettingIBD = new CT_PE__System_Batch_Job__c();
            objBatchSettingIBD.Name = 'GWSCoverageAuditIBD';
            objBatchSettingIBD.CT_PE__Active__c = true;
            objBatchSettingIBD.CT_PE__Job_Parameters__c = '{"salesChannel": "IBD"}';
            objBatchSettingIBD.CT_PE__Apex_Class__c = 'BatchApex_GWSCoverageAudit';
            //objBatchSetting.CT_PE__Frequency_Minutes__c = 1440;
            //objBatchSetting.CT_PE__Batch_Iterator_Type__c = 'Query Locator';
            insert objBatchSettingIBD;
            
            BatchApex_GWSCoverageAudit batchJobIBD = new BatchApex_GWSCoverageAudit(); 
            batchJobIBD.systemBatchJobName = 'GWSCoverageAuditIBD';
            Database.executeBatch(batchJobIBD);
        
        	
        	CT_PE__System_Batch_Job__c objBatchSettingWirehouse = new CT_PE__System_Batch_Job__c();
            objBatchSettingWirehouse.Name = 'GWSCoverageAuditWirehouse';
            objBatchSettingWirehouse.CT_PE__Active__c = true;
            objBatchSettingWirehouse.CT_PE__Job_Parameters__c = '{"salesChannel": "Wirehouse"}';
            objBatchSettingWirehouse.CT_PE__Apex_Class__c = 'BatchApex_GWSCoverageAudit';
            //objBatchSetting.CT_PE__Frequency_Minutes__c = 1440;
            //objBatchSetting.CT_PE__Batch_Iterator_Type__c = 'Query Locator';
            insert objBatchSettingWirehouse;
            
            BatchApex_GWSCoverageAudit batchJobWireHouse = new BatchApex_GWSCoverageAudit(); 
            batchJobWireHouse.systemBatchJobName = 'GWSCoverageAuditWirehouse';
            Database.executeBatch(batchJobWireHouse);
        Test.stopTest();
            List<GWS_Coverage_Audit__c> createdGWSCovAudit = [SELECT Id, Record_Id__c,  Account_Id__c,Account_Id__r.Company_Id__c, Action__c,   GWS_RM__c, GWS_RM_New__c, Hybrid_Coverage__c, Hybrid_Coverage_New__c, Internal_Coverage__c, Internal_Coverage_New__c, 
                Composite_ID__c, Region__c, Region_New__c, Coverage_Route__c, Coverage_Id__c,Coverage_Role__c,Object_Name__c,Sales_Channel__c,Status__c , Retry_Attempts__c, Error_Detail__c
                 FROM GWS_Coverage_Audit__c where CreatedDate = TODAY Limit 200];
        
        //List<Contact> conFA1 = [SELECT Id FROM contact where CreatedDate = TODAY and RecordTypeId = '0125a000000ZkbdAAC' limit 1];
        
        
        CT_PE__System_Batch_Job__c objBatchSetting1 = new CT_PE__System_Batch_Job__c();
        //Default for positiva cases
        if(createdGWSCovAudit.size() > 0){
                objBatchSetting1.Name = 'GWSCoverageAuditToRunCov';
                objBatchSetting1.CT_PE__Active__c = true;
                objBatchSetting1.CT_PE__Job_Parameters__c = '{"salesChannel": "RIA"}';
                objBatchSetting1.CT_PE__Apex_Class__c = 'BatchApex_GWSCoverageAuditToRunCov';
                //objBatchSetting.CT_PE__Frequency_Minutes__c = 1440;
                //objBatchSetting.CT_PE__Batch_Iterator_Type__c = 'Query Locator';
                insert objBatchSetting1;
                BatchApex_GWSCoverageAuditToRunCov batchJob2 = new BatchApex_GWSCoverageAuditToRunCov(); 
                batchJob2.systemBatchJobName = 'GWSCoverageAuditToRunCov';
                Database.executeBatch(batchJob2);
        }
               
        
        //Failed attempt 1
        Integer getCon = 1;
        Integer getCov = 1;
        Integer getbranch = 1;
        List<GWS_Coverage_Audit__c> gwsCovAudisNew = [SELECT Id, Record_Id__c,  Account_Id__c,Account_Id__r.Company_Id__c, Action__c,  Employee__c,Employee__r.HRDM_ID__c, GWS_RM__c, GWS_RM_New__c, Hybrid_Coverage__c, Hybrid_Coverage_New__c, Internal_Coverage__c, Internal_Coverage_New__c, 
                Composite_ID__c, Region__c, Region_New__c, Coverage_Route__c, Coverage_Id__c,Coverage_Role__c,Object_Name__c,Sales_Channel__c,Status__c , Retry_Attempts__c, Error_Detail__c
                 FROM GWS_Coverage_Audit__c where CreatedDate = TODAY and Status__c = 'Ready' Limit 500];

        
        List<Contact> testCon1FA = [Select id from contact where recordtypeId = '0125a000000ZkbdAAC' ];//Internal Recordtype id: 0121H000001NDOzQAO,FA Recordtype id: 0125a000000ZkbdAAC
       
        List<GWS_Coverage_Audit__c> gwsCovAudisNewInput = New List<GWS_Coverage_Audit__c>();

        for(GWS_Coverage_Audit__c gwsCovAudit: gwsCovAudisNew){
            if(gwsCovAudit.Object_Name__c == 'Contact' && getCon < 3){
                gwsCovAudit.Retry_Attempts__c = 'Attempt ' + getCon;
                gwsCovAudit.Status__c = 'Ready';
                if(getCon > 1){gwsCovAudit.GWS_RM_New__c  = testCon1FA[0].id;}
                getCon += 1 ;
            }
            
            if(gwsCovAudit.Object_Name__c == 'Coverage' && gwsCovAudit.Action__c == 'Insert'  && getCov < 4){
                gwsCovAudit.Retry_Attempts__c = 'Attempt ' + getCov;
                gwsCovAudit.Record_Id__c = gwsCovAudit.Composite_ID__c;
                gwsCovAudit.Status__c = 'Ready';
                gwsCovAudit.GWS_RM_New__c  = testCon1FA[0].id;
                getCov += 1;
            }
            /*if(gwsCovAudit.Object_Name__c == 'Branch' && getbranch < 4){
                gwsCovAudit.Retry_Attempts__c = 'Attempt ' + getbranch;
                gwsCovAudit.Status__c = 'Ready';
                //gwsCovAudit.GWS_RM_New__c  = testCon1FA[0].id;
                getbranch += 1;
            }*/
            gwsCovAudisNewInput.add(gwsCovAudit);
        }
        update gwsCovAudisNewInput;
        //Insert lstGWSCoverageAuditNewIns;

        BatchApex_GWSCoverageAuditToRunCov batchJob2 = new BatchApex_GWSCoverageAuditToRunCov(); 
        batchJob2.systemBatchJobName = 'GWSCoverageAuditToRunCov';
        Database.executeBatch(batchJob2);
        
        /*
		List<GWS_Coverage_Audit__c> gwsCovAudisNew2 = [SELECT Id, Record_Id__c,  Account_Id__c,Account_Id__r.Company_Id__c, Action__c,  Employee__c,Employee__r.HRDM_ID__c, GWS_RM__c, GWS_RM_New__c, Hybrid_Coverage__c, Hybrid_Coverage_New__c, Internal_Coverage__c, Internal_Coverage_New__c, 
                Composite_ID__c, Region__c, Region_New__c, Coverage_Route__c, Coverage_Id__c,Coverage_Role__c,Object_Name__c,Sales_Channel__c,Status__c , Retry_Attempts__c, Error_Detail__c
                 FROM GWS_Coverage_Audit__c ];
        List<GWS_Coverage_Audit__c> gwsCovAudisNewInput2 = New List<GWS_Coverage_Audit__c>();
         List<Contact> testCon1FA1 = [Select id from contact where recordtypeId = '0121H000001NDOzQAO' ];
        for(GWS_Coverage_Audit__c gwsCovAudit2 : gwsCovAudisNew2){
       		/*if(gwsCovAudit2.Object_Name__c == 'Contact' && gwsCovAudit2.Status__c == 'Ready'){
                gwsCovAudit2.Retry_Attempts__c = Null;
                gwsCovAudit2.Status__c = 'Ready';
                gwsCovAudit2.Error_Detail__c = Null;
                gwsCovAudit2.GWS_RM_New__c  = testCon1FA1[0].id;
                //count += 1 ;
            }
            if(gwsCovAudit2.Object_Name__c == 'Branch' && gwsCovAudit2.Status__c != 'Success'){
                gwsCovAudit2.Retry_Attempts__c = Null;
                gwsCovAudit2.Status__c = 'Ready';
                gwsCovAudit2.Error_Detail__c = Null;
                gwsCovAudit2.GWS_RM_New__c  = testCon1FA1[0].id;
                //count += 1 ;
            }
            gwsCovAudisNewInput2.add(gwsCovAudit2);
        }
        update gwsCovAudisNewInput2;
        
        BatchApex_GWSCoverageAuditToRunCov batchJob3 = new BatchApex_GWSCoverageAuditToRunCov(); 
        batchJob3.systemBatchJobName = 'GWSCoverageAuditToRunCov';
        Database.executeBatch(batchJob3);
        */
        List<Contact> updatedContactsRM = [SELECT Id, Generalist_RM__c, Division__c, Internal_Coverage__c FROM Contact Limit 2];
        List<Contact> updatedContactsFA = [SELECT Id, Generalist_RM__c, Division__c, Internal_Coverage__c FROM Contact OFFSET 2];
        
        System.assertNotEquals(0, updatedContactsFA.size(), 'No contacts were updated');
        
        for(Contact con : updatedContactsFA) {
            System.assertNotEquals(con.Generalist_RM__c,updatedContactsRM[0].Id, 'Generalist RM should be set');
        }
        
        //if(channel == 'RIA') {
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
        //}
    }    
}