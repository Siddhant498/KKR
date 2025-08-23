/**
* @author          : Mahesh Dobariya
* @createdDate     : 06-15-2024
* @Class       : BatchApex_GWStoKCS_Interactions_Test
* @Last Modified: 07-17-2024 - Mahesh Dobariya - Added Country in KCS_Activity__c
* @Last Modified: 09-23-2024 - Mahesh Dobariya - Plus-2554
**/

@isTest
@JsonAccess(serializable='always' deserializable='always')
public class BatchApex_GWStoKCS_Interactions_Test {

    @TestSetup
    static void setupTestData() {
        
        Test.startTest();
        
        // Run the batch job
        BatchApex_GWStoKCS_Interactions batchJob = new BatchApex_GWStoKCS_Interactions();
        Id batchJobId = Database.executeBatch(batchJob);
        
        // Force the job to complete
        Test.stopTest();
        // Create test data
        // Create a DateTime instance for yesterday
        DateTime tomorrowDateTime = DateTime.now().addDays(+1);
		
        // Create test Accounts (Accounts)
        List<Account> testAccounts = new List<Account>();
        Account testAccount = new Account(Name = 'Test Account BillingCountry', BillingCountry = 'United States', RecordTypeId = '0121H000001eXOFQA2');
        testAccounts.add(testAccount);
        Account testAccount1 = new Account(Name = 'Test Account1 HQ_Country__c', HQ_Country__c = 'India',RecordTypeId = '0121H000001eXOFQA2');
        testAccounts.add(testAccount1);
        Account testAccount2 = new Account(Name = 'Test Account No Country',RecordTypeId = '0121H000001eXOFQA2');
        testAccounts.add(testAccount2);
        
        insert testAccounts;
        
		// Create test Contacts (Contacts)
        List<Contact> testContacts = new List<Contact>();
        Contact testContact = new Contact(LastName = 'Test Contact Internal', AccountId = testAccounts[0].Id, RecordTypeId = '0121H000001NDOzQAO', MailingCountry = 'Korea (South)');	
        testContacts.add(testContact);
        Contact testContact1 = new Contact(LastName = 'Test Contact1 External', AccountId = testAccounts[1].Id, RecordTypeId = '0121H000001NDOyQAO');
        testContacts.add(testContact1);
        Contact testContact2 = new Contact(LastName = 'Test Contact FA', AccountId = testAccounts[0].Id, RecordTypeId = '0125a000000ZkbdAAC');
        testContacts.add(testContact2);
        Contact testContact3 = new Contact(LastName = 'Test Contact Internal 1', AccountId = testAccounts[2].Id, RecordTypeId = '0121H000001NDOzQAO', Country__c = 'Pakistan');	
        testContacts.add(testContact3);
        Contact testContact4 = new Contact(LastName = 'Test Contact Internal 2', AccountId = testAccounts[2].Id, RecordTypeId = '0121H000001NDOzQAO', MailingCountry = 'India');	
        testContacts.add(testContact4);
        Contact testContact5 = new Contact(LastName = 'Test Contact Internal 3', AccountId = testAccounts[2].Id, RecordTypeId = '0121H000001NDOzQAO', OtherCountry = 'India');	
        testContacts.add(testContact5);
        
        insert testContacts;	
        
        
        // Create and insert Opportunity
        Opportunity opp = new Opportunity(Name = 'Test Opportunity',StageName = 'Prospecting',CloseDate = Date.today().addDays(30),AccountId = testAccount.Id);
        
        // Create and insert CT_PE__Fund__c
        CT_PE__Fund__c gwsFund = new CT_PE__Fund__c( Name = 'Test Fund GWS', Appian_ID__c = '123456789');
        
        // Create and insert KCS_Fund_Product__c
        KCS_Fund_Product__c kcsFund = new KCS_Fund_Product__c( Name = 'Test Fund KCS', KCS_Appian_ID__c = '123456789');
        
     
        insert opp;
        insert gwsFund;
        insert kcsFund;

		
        // Create a list to hold the accounts
        List<CT_PE__Activity__c> lstActivities = new List<CT_PE__Activity__c>();
        
        // Create 3 Account objects and add them to the list
        for (Integer i = 1; i <= 3; i++) {           
             CT_PE__Activity__c testActivity = new CT_PE__Activity__c(
                Interaction_Type_CPG__c = 'Event / Meeting',
                Country_CPGC_Legacy__c = 'United States',
                Interaction_Sub_Type__c = 'Meeting (Conference Call)',
                CT_PE__Start_Date_Time__c =  tomorrowDateTime ,
                CT_PE__End_Date_Time__c = tomorrowDateTime.addHours(1),
                Name = 'TestGWSInteraction'+i
        	 );
             lstActivities.add(testActivity);
        }
        CT_PE__Activity__c testActivity4 = new CT_PE__Activity__c(
                Interaction_Type_CPG__c = '',
                Country_CPGC_Legacy__c = '',
                Interaction_Sub_Type__c = 'Meeting (Conference Call)',
                CT_PE__Start_Date_Time__c = tomorrowDateTime ,
                CT_PE__End_Date_Time__c = tomorrowDateTime.addHours(1),
                Name = 'TestGWSInteraction4',
            	CT_PE__Related_Opportunity_List__c = 'TestOpp4'
        	 );
             lstActivities.add(testActivity4);
        
        CT_PE__Activity__c testActivity5 = new CT_PE__Activity__c(
                Interaction_Type_CPG__c = 'Event / Meeting',
                Country_CPGC_Legacy__c = '',
                Interaction_Sub_Type__c = '',
                CT_PE__Start_Date_Time__c = tomorrowDateTime ,
                CT_PE__End_Date_Time__c = tomorrowDateTime.addHours(1),
                Name = 'TestGWSInteraction5'
        	 );
             lstActivities.add(testActivity5);
        
        CT_PE__Activity__c testActivity6 = new CT_PE__Activity__c(
                Interaction_Type_CPG__c = '',
                Country_CPGC_Legacy__c = '',
                Interaction_Sub_Type__c = '',
                CT_PE__Start_Date_Time__c = tomorrowDateTime ,
                //CT_PE__End_Date_Time__c = tomorrowDateTime.addHours(1),
                Name = 'TestGWSInteraction6',
            	CT_PE__Related_Opportunity_List__c = 'TestOpp6'
        	 );
             lstActivities.add(testActivity6);
         CT_PE__Activity__c testActivity7 = new CT_PE__Activity__c(
                Interaction_Type_CPG__c = '',
                Country_CPGC_Legacy__c = '',
                Interaction_Sub_Type__c = '',
                //CT_PE__Start_Date_Time__c = tomorrowDateTime,
                CT_PE__End_Date_Time__c = tomorrowDateTime.addHours(1),
                Name = 'TestGWSInteraction7'
        	 );
             lstActivities.add(testActivity7);

        insert lstActivities;
        delete lstActivities[2];

        List<CT_PE__Activity_Link__c> lstActivityLinks = new List<CT_PE__Activity_Link__c>();
		CT_PE__Activity_Link__c testActivityLinkCon = new CT_PE__Activity_Link__c(
			CT_PE__Activity__c = lstActivities[0].id,
            CT_PE__Contact__c = testContacts[1].id
        );
        lstActivityLinks.add(testActivityLinkCon);
		
		CT_PE__Activity_Link__c testActivityLinkAcc = new CT_PE__Activity_Link__c(
			CT_PE__Activity__c = lstActivities[0].id,
			CT_PE__Account__c = testAccounts[0].id
        );
        lstActivityLinks.add(testActivityLinkAcc);
        
		CT_PE__Activity_Link__c testActivityLinkFund = new CT_PE__Activity_Link__c(
			CT_PE__Activity__c = lstActivities[0].id,
            CT_PE__Fund__c = gwsFund.id
        );
        lstActivityLinks.add(testActivityLinkFund);
        
        CT_PE__Activity_Link__c testActivityLinkOpp = new CT_PE__Activity_Link__c(
			CT_PE__Activity__c = lstActivities[0].id,
            CT_PE__Opportunity__c = opp.id
        );
        lstActivityLinks.add(testActivityLinkOpp);
        
        CT_PE__Activity_Link__c testActivityLinkAccHQCountry = new CT_PE__Activity_Link__c(
			CT_PE__Activity__c = lstActivities[5].id,
            CT_PE__Account__c = testAccounts[1].id
        );
        lstActivityLinks.add(testActivityLinkAccHQCountry); 
        
        CT_PE__Activity_Link__c testActivityLinkCountry1 = new CT_PE__Activity_Link__c(
			CT_PE__Activity__c = lstActivities[3].id,
            CT_PE__Employee__c = testContacts[3].id
        );
        lstActivityLinks.add(testActivityLinkCountry1); 
        
        CT_PE__Activity_Link__c testActivityLinkCountry2 = new CT_PE__Activity_Link__c(
			CT_PE__Activity__c = lstActivities[1].id,
            CT_PE__Employee__c = testContacts[4].id
        );
        lstActivityLinks.add(testActivityLinkCountry2); 
        
        CT_PE__Activity_Link__c testActivityLinkCountry3 = new CT_PE__Activity_Link__c(
			CT_PE__Activity__c = lstActivities[4].id,
            CT_PE__Employee__c = testContacts[5].id
        );
        lstActivityLinks.add(testActivityLinkCountry3);
        
        CT_PE__Activity_Link__c testActivityLinkCountry4 = new CT_PE__Activity_Link__c(
			CT_PE__Activity__c = lstActivities[5].id,
            CT_PE__Employee__c = testContacts[0].id
        );
        lstActivityLinks.add(testActivityLinkCountry4);
        
        CT_PE__Activity_Link__c testActivityLinkOpp2 = new CT_PE__Activity_Link__c(
			CT_PE__Activity__c = lstActivities[5].id,
            CT_PE__Opportunity__c = opp.id
        );
        lstActivityLinks.add(testActivityLinkOpp2);
        
        insert lstActivityLinks;
        
        List<KCS_Activity__c> lstKcsActivities = new List<KCS_Activity__c>();
        KCS_Activity__c testKcsActivity = new KCS_Activity__c(
			KCS_Meeting_Type__c = 'Meeting',
            KCS_Country__c = 'United States',
            KCS_Meeting_Format__c = 'Meeting (Virtual)',
			KCS_ActivityDate__c =tomorrowDateTime,
			KCS_End_Date_Time__c = tomorrowDateTime,
            GWS_Interaction_ID__c = lstActivities[0].id,
			Name = 'TestKCSInteraction'
        );
        lstKcsActivities.add(testKcsActivity);
        KCS_Activity__c testKcsActivityDelete = new KCS_Activity__c(
			KCS_Meeting_Type__c = 'Meeting',
            KCS_Country__c = 'United States',
            KCS_Meeting_Format__c = 'Meeting (Virtual)',
			KCS_ActivityDate__c =tomorrowDateTime,
			KCS_End_Date_Time__c = tomorrowDateTime,
            GWS_Interaction_ID__c = lstActivities[2].id,
			Name = 'TestKCSInteraction'
        );
        lstKcsActivities.add(testKcsActivityDelete);
        
        insert lstKcsActivities;
        
        List<Event> lstKcsEvents = new List<Event>();
        Event testKcsEventAcc = new Event(
			Activity_Extension__c = lstKcsActivities[0].ID,
            Subject = lstKcsActivities[0].Name,
            StartDateTime = lstKcsActivities[0].KCS_ActivityDate__c,
            DurationInMinutes = 30,
            WhatId = testAccount.id
        );
        
        Event testKcsEventFund = new Event(
			Activity_Extension__c = lstKcsActivities[0].ID,
            Subject = lstKcsActivities[0].Name,
            StartDateTime = lstKcsActivities[0].KCS_ActivityDate__c,
            DurationInMinutes = 30,
            WhatId = kcsFund.id
        );
        lstKcsEvents.add(testKcsEventFund);
        insert lstKcsEvents;

        CT_PE__System_Batch_Job__c objBatchSetting = new CT_PE__System_Batch_Job__c();
        objBatchSetting.Name = 'ActivitytoKCS';
        objBatchSetting.CT_PE__Active__c = true;
        objBatchSetting.CT_PE__Job_Parameters__c = '{"WhereClause" : "WHERE LastModifiedDate = Today All ROWS"}';
        objBatchSetting.CT_PE__Apex_Class__c = 'BatchApex_GWStoKCS_Interactions';
        objBatchSetting.CT_PE__Frequency_Minutes__c = 1440;
        objBatchSetting.CT_PE__Batch_Iterator_Type__c = 'Query Locator';
        insert objBatchSetting;


    }

    @isTest
    static void testBatchExecution() {
        List<CT_PE__Activity__c> gwsAct = [select  id, name from CT_PE__Activity__c limit 10];
        
        // Start the test
        Test.startTest();
		
        // Create and execute the batch
        BatchApex_GWStoKCS_Interactions batchJob = new BatchApex_GWStoKCS_Interactions();
        batchJob.systemBatchJobName = 'ActivitytoKCS';
        String res = Database.executeBatch(batchJob);

        // Stop the test
        Test.stopTest();
        
        List<KCS_Activity__c> kcsAct = [select  id, name, GWS_Interaction_ID__c from KCS_Activity__c where GWS_Interaction_ID__c = :gwsAct[0].id];
        
        Assert.areNotEqual(kcsAct, Null, 'Its not null means batch created records' ); // Succeeds
    }

}