@isTest
public class TEST_New_PM_Note_Ctrl {
    static testMethod void test_getPMR(){
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator'];
        User testUser = new User(
                TimeZoneSidKey='America/New_York', LocaleSidKey='en_US', EmailEncodingKey='ISO-8859-1',
                LanguageLocaleKey='en_US', ProfileId=p.Id, User_Visibility__c = 'Private',
                FirstName='Test_FN', LastName='Test_LN',
                Username='testfntestln@test.com', Email='testfntestln@test.com', Alias='testfnln',
                CommunityNickname='testfnln'
        );
        insert testUser;

        Account testAccount = new Account(Name = 'Test Account', RecordTypeId=Schema.SObjectType.Account.getRecordTypeInfosByName().get('CKA').getRecordTypeId());
        insert testAccount;

        List<Contact> testContacts = new List<Contact>();
        List<Contact> testAssistants = new List<Contact>();
        for (Integer i = 1; i < 5; i++) {
            String postfix = i + '' + i + '' + i;
            testContacts.add(new Contact(
                    FirstName = 'Test_' + postfix, LastName = 'LN_Test_' + postfix, AccountId = testAccount.Id,
                    Email = 'testcontact' + postfix + '@test.com', Current_Employee__c = true,
                    Send_IC_Meeting_Request_Emails__c = true, CT_PE__Employee_User__c = testUser.Id, Title = 'Member',
                    RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId()
            ));
            testAssistants.add(new Contact(
                    FirstName = 'Test_' + postfix, LastName = 'Assistant_Test_' + postfix, AccountId = testAccount.Id,
                    Email = 'testassistant' + postfix + '@test.com', Send_IC_Meeting_Request_Emails__c = true, Current_Employee__c = true,
                    RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId()
            ));
        }
        insert testContacts;
        insert testAssistants;

        List<Contact_Assistant__c> relationshipList = new List<Contact_Assistant__c>();
        for (Integer i = 0; i < testContacts.size(); i++) {
            relationshipList.add(new Contact_Assistant__c(
                    Contact__c = testContacts[i].Id, Assistant__c = testAssistants[i].Id
            ));
        }
        insert relationshipList;

        Date targetMeetingDate =  Date.today().addDays(7);
        List<IC_Meeting_Day__c> testMeetingDays = new List<IC_Meeting_Day__c>();
        for (Integer i = 1; i < 5; i++) {
            testMeetingDays.add(new IC_Meeting_Day__c(
                    Name = 'Test Meeting Day', IC_Meeting_Date__c = Date.today().addDays(i * 7),
                    Day_Group__c = 'Group 1;Group 2', Force_Pending_Period__c = (i > 3)
            ));
        }
        insert testMeetingDays;

        List<Partner_Meeting_Group__c> testMeetingGroups = new List<Partner_Meeting_Group__c>();
        for (Integer i = 1; i <= 3; i++) {
            testMeetingGroups.add(new Partner_Meeting_Group__c(
                    Name = 'AAA_' + i, Default_Day_Group__c = 'Group 1',
                    Earliest_Start_Time_EST__c = Time.newInstance(0,0,0,0),
                    Order__c = i
            ));
            testMeetingGroups.add(new Partner_Meeting_Group__c(
                    Name = 'BBB_' + i, Default_Day_Group__c = 'Group 1',
                    Earliest_Start_Time_EST__c = Time.newInstance(7,0,0,0),
                    Order__c = i + 5
            ));
            testMeetingGroups.add(new Partner_Meeting_Group__c(
                    Name = 'CCC_' + i, Default_Day_Group__c = 'Group 2',
                    Earliest_Start_Time_EST__c = Time.newInstance(14,0,0,0),
                    Order__c = i + 10
            ));
        }
        insert testMeetingGroups;

        CT_PE__Project__c testProject = new CT_PE__Project__c(
                Name = 'Test Project',
                RecordTypeId = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Core').getRecordTypeId()
        );
        insert testProject;

        List<CT_PE__Project_Team_Member__c> testMembers = new List<CT_PE__Project_Team_Member__c>();
        for (Integer i = 0; i < testContacts.size() - 2; i++) {
            testMembers.add(new CT_PE__Project_Team_Member__c(
                    CT_PE__Project__c = testProject.Id,
                    CT_PE__Team_Member__c = testContacts[i].Id
            ));
        }
        insert testMembers;

        System.runAs(testUser) {
            List<Partner_Meeting_Request__c> testRequests = new List<Partner_Meeting_Request__c>();
            Integer count = 0;
            for (IC_Meeting_Day__c testDay : testMeetingDays) {
                testRequests.add(new Partner_Meeting_Request__c(
                        Partner_Meeting_Group__c = testMeetingGroups[0].Id,
                    	Partner_Meeting_Groups__c = 'European PE Partners Discussion',
                        Meeting_Day__c = testDay.Id,
                        Presenter_Ids__c = testContacts[testContacts.size()-1].Id,
                        Deal__c = testProject.Id
                ));
                count++;
            }
            insert testRequests;
        }
        
        //test controller
        Map<String,String> sending = new Map<String,String>();
        Map<String,String> response_Request = new Map<String,String>();
        
        List<Partner_Meeting_Request__c> testRequests = [
                SELECT Id, Meeting_Date__c, Partner_Meeting_Group__r.Order__c, Partner_Meeting_Group__r.Earliest_Start_Time_EST__c,
                        Presenter_Ids__c, Meeting_Day__c
                FROM Partner_Meeting_Request__c
                ORDER BY Partner_Meeting_Group__r.Order__c
        ];
        Test.startTest();
        sending.put('recordId', testRequests[0].id);
        response_Request = New_PM_Note_Ctrl.initialize(sending);
        Test.stopTest();
        System.debug('the id found is ===' + response_Request.get('recordId'));
        //System.assertEquals(testRequests[0].id, response_Request.get('recordId'));
    }
}