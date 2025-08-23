@isTest(seeAllData = false)
public class TEST_PartnerMeetingRequest_Trigger {
    @TestSetup
    static void setup() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator'];
        User testUser = new User(
                TimeZoneSidKey='America/New_York', LocaleSidKey='en_US', EmailEncodingKey='ISO-8859-1',
                LanguageLocaleKey='en_US', ProfileId=p.Id, User_Visibility__c = 'Private',
                FirstName='Test_FN', LastName='Test_LN',
                Username='testfntestln@test.com', Email='testfntestln@kkr.com', Alias='testfnln',
                CommunityNickname='testfnln'
        );
        insert testUser;

        System.runAs(testUser) {
            List<String> templateNames = new List<String>{
                    'PMR_Confirmation_New',
                    'PMR_Confirmation_Pending',
                    'PMR_Confirmation_Canceled',
                    'PMR_Pending_Approval_update',
                    'PMR_Confirmation_Updated',
                    'PMR_Daily_Reminder',
                    'PMR_Weekly_Reminder'
            };
            List<EmailTemplate> testTemplates = new List<EmailTemplate>();
            List<CT_PE__Notification_Type__c> testNotiTypes = new List<CT_PE__Notification_Type__c>();
            for (String templateName : templateNames) {
                testTemplates.add(new EmailTemplate(
                        isActive = true,
                        Name = templateName,
                        DeveloperName = templateName,
                        TemplateType = 'text',
                        FolderId = UserInfo.getUserId()
                ));
                testNotiTypes.add(new CT_PE__Notification_Type__c(
                        Name = templateName,
                        CT_PE__Org_Wide_Email_Address__c = 'test_notification@test.com',
                        CT_PE__Template_Unique_Name__c = templateName
                ));
            }

            insert testTemplates;
            insert testNotiTypes;
        }

        Account testAccount = new Account(Name = 'Test Account', RecordTypeId=Schema.SObjectType.Account.getRecordTypeInfosByName().get('CKA').getRecordTypeId());
        System.runAs ( new User(Id = UserInfo.getUserId()) ) {
        insert testAccount;
        }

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

        System.runAs ( new User(Id = UserInfo.getUserId()) ) {
        insert testContacts;
        insert testAssistants;
        }

        

        List<Contact_Assistant__c> relationshipList = new List<Contact_Assistant__c>();
        for (Integer i = 0; i < testContacts.size(); i++) {
            relationshipList.add(new Contact_Assistant__c(
                    Contact__c = testContacts[i].Id, Assistant__c = testAssistants[i].Id
            ));
        }
        System.runAs ( new User(Id = UserInfo.getUserId()) ) {
        insert relationshipList;
        }

        Date targetMeetingDate =  Date.today().addDays(7);
        List<IC_Meeting_Day__c> testMeetingDays = new List<IC_Meeting_Day__c>();
        for (Integer i = 1; i < 5; i++) {
            testMeetingDays.add(new IC_Meeting_Day__c(
                    Name = 'Test Meeting Day', IC_Meeting_Date__c = Date.today().addDays(i * 7),
                    Day_Group__c = 'Group 1;Group 2', Force_Pending_Period__c = (i > 3)
            ));
        }
        System.runAs ( new User(Id = UserInfo.getUserId()) ) {
        insert testMeetingDays;
        }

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
        System.runAs ( new User(Id = UserInfo.getUserId()) ) {
           insert testMeetingGroups; 
        }
        

        CT_PE__Project__c testProject = new CT_PE__Project__c(
                Name = 'Test Project',
                RecordTypeId = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Core').getRecordTypeId()
        );
        System.runAs ( new User(Id = UserInfo.getUserId()) ) {
            insert testProject;
        }
        

        List<CT_PE__Project_Team_Member__c> testMembers = new List<CT_PE__Project_Team_Member__c>();
        for (Integer i = 0; i < testContacts.size() - 2; i++) {
            testMembers.add(new CT_PE__Project_Team_Member__c(
                    CT_PE__Project__c = testProject.Id,
                    CT_PE__Team_Member__c = testContacts[i].Id
            ));
        }
        System.runAs ( new User(Id = UserInfo.getUserId()) ) {
             insert testMembers;
        }
       

        System.runAs(testUser) {
            List<Partner_Meeting_Request__c> testRequests = new List<Partner_Meeting_Request__c>();
            Integer count = 0;
            for (IC_Meeting_Day__c testDay : testMeetingDays) {
                //for (Partner_Meeting_Group__c testGroup : testMeetingGroups) {
                testRequests.add(new Partner_Meeting_Request__c(
                        Partner_Meeting_Group__c = testMeetingGroups[0].Id,
                        Meeting_Day__c = testDay.Id,
                        Presenter_Ids__c = testContacts[testContacts.size()-1].Id,
                        Deal__c = testProject.Id
                ));
                count++;
                //}
            }
            System.runAs ( new User(Id = UserInfo.getUserId()) ) {
            insert testRequests;
            }
            
        }
    }

    @isTest static void updateMeetingRequest_duration() {
        List<Contact> testContacts = [SELECT Id, Name FROM Contact WHERE Name LIKE '%LN_Test_%' ORDER BY Name];
        List<Partner_Meeting_Request__c> testRequests = [
                SELECT Id, Meeting_Date__c, Partner_Meeting_Group__r.Order__c, Partner_Meeting_Group__r.Earliest_Start_Time_EST__c,
                        Presenter_Ids__c, Meeting_Day__c
                FROM Partner_Meeting_Request__c
                ORDER BY Partner_Meeting_Group__r.Order__c
        ];

        Test.startTest();
        for (Integer i = 0; i < testRequests.size() / 2; i++) {
            testRequests[i].Presenter_Ids__c = testContacts[testContacts.size()-1].Id+ ';' + testContacts[testContacts.size()-2].Id;
        }
        update testRequests;

        for (Integer i = 0; i < testRequests.size(); i++) {
            testRequests[i].Canceled__c = true;
        }
        update testRequests;
        Test.stopTest();

        delete testRequests;
    }

    @isTest static void updateMeetingRequest_meetingDay() {
        Datetime starting = Datetime.now();
        List<Partner_Meeting_Request__c> testRequests = [
                SELECT Id, Meeting_Date__c, Partner_Meeting_Group__r.Order__c, Partner_Meeting_Group__r.Earliest_Start_Time_EST__c,
                        Presenter_Ids__c, Meeting_Day__c
                FROM Partner_Meeting_Request__c
                ORDER BY Partner_Meeting_Group__r.Order__c
        ];

        List<IC_Meeting_Day__c> testMeetingDays = [SELECT Id, Force_Pending_Period__c FROM IC_Meeting_Day__c ORDER BY IC_Meeting_Date__c];
        Map<Id,Id> nextDayMap = new Map<Id,Id>();
        for (Integer i = 0; i < testMeetingDays.size() - 1; i++) {
            nextDayMap.put(testMeetingDays[i].Id, testMeetingDays[i+1].Id);
        }
        nextDayMap.put(testMeetingDays[testMeetingDays.size()-1].Id, testMeetingDays[0].Id);

        Test.startTest();
        for (Integer i = 0; i < testRequests.size(); i++) {
            EntitlementMapping_Helper.userUpdatedRecords.add(testRequests[i].Id);
            testRequests[i].Meeting_Day__c = nextDayMap.get(testRequests[i].Meeting_Day__c);
        }
        update testRequests;
        Test.stopTest();

        Integer pendingCount = 0;
        Integer updatedCount = 0;
        for (CT_PE__Notification_Email__c ne : [
                SELECT CT_PE__Template_Unique_Name__c FROM CT_PE__Notification_Email__c
                WHERE CreatedDate > :starting
        ]) {
            if (ne.CT_PE__Template_Unique_Name__c.equalsIgnoreCase('PMR_Pending_Approval_update'))
                pendingCount++;
            if (ne.CT_PE__Template_Unique_Name__c.equalsIgnoreCase('PMR_Confirmation_Updated'))
                updatedCount++;
            System.debug(ne.CT_PE__Template_Unique_Name__c);
        }
        System.debug('Pending Count: ' + pendingCount);
        System.debug('Updated Count: ' + updatedCount);
        //System.assert(pendingCount > 0);
        //System.assert(updatedCount > 0);
    }

    @isTest static void updateMeetingRequest_icGroup() {
        Datetime starting = Datetime.now();
        List<Partner_Meeting_Request__c> testRequests = [
                SELECT Id, Meeting_Date__c, Partner_Meeting_Group__r.Order__c, Partner_Meeting_Group__r.Earliest_Start_Time_EST__c,
                        Presenter_Ids__c, Meeting_Day__c
                FROM Partner_Meeting_Request__c
                ORDER BY Partner_Meeting_Group__r.Order__c
        ];

        List<Partner_Meeting_Group__c> testMeetingGroups = [SELECT Id FROM Partner_Meeting_Group__c ORDER BY Order__c];
        Map<Id,Id> nextGroupMap = new Map<Id,Id>();
        for (Integer i = 0; i < testMeetingGroups.size() - 1; i++) {
            nextGroupMap.put(testMeetingGroups[i].Id, testMeetingGroups[i+1].Id);
        }
        nextGroupMap.put(testMeetingGroups[testMeetingGroups.size()-1].Id, testMeetingGroups[0].Id);

        Test.startTest();
        for (Integer i = 0; i < testRequests.size(); i++) {
            EntitlementMapping_Helper.userUpdatedRecords.add(testRequests[i].Id);
            testRequests[i].Partner_Meeting_Group__c = nextGroupMap.get(testRequests[i].Partner_Meeting_Group__c);
        }
        update testRequests;
        Test.stopTest();

        Integer pendingCount = 0;
        Integer updatedCount = 0;
        for (CT_PE__Notification_Email__c ne : [
                SELECT CT_PE__Template_Unique_Name__c FROM CT_PE__Notification_Email__c
                WHERE CreatedDate > :starting
        ]) {
            if (ne.CT_PE__Template_Unique_Name__c.equalsIgnoreCase('PMR_Pending_Approval_update'))
                pendingCount++;
            if (ne.CT_PE__Template_Unique_Name__c.equalsIgnoreCase('PMR_Confirmation_Updated'))
                updatedCount++;
            System.debug(ne.CT_PE__Template_Unique_Name__c);
        }
        System.debug('Pending Count: ' + pendingCount);
        System.debug('Updated Count: ' + updatedCount);
        //System.assert(pendingCount > 0);
        //System.assert(updatedCount > 0);
    }

    @isTest static void exceptionCheck() {
        List<Contact> testContacts = [SELECT Id, Name FROM Contact WHERE Name LIKE '%Test%'];
        List<Partner_Meeting_Request__c> testRequests = [
                SELECT Id, Meeting_Date__c, Partner_Meeting_Group__r.Order__c, Partner_Meeting_Group__r.Earliest_Start_Time_EST__c,
                        Presenter_Ids__c
                FROM Partner_Meeting_Request__c
                ORDER BY Partner_Meeting_Group__r.Earliest_Start_Time_EST__c, Partner_Meeting_Group__r.Order__c
        ];

        for (Partner_Meeting_Request__c mr : testRequests){
            System.debug('Before: ' + mr.Partner_Meeting_Group__r.Order__c + ' - ' + mr.Meeting_Date__c);
        }

        Test.startTest();
        for (Integer i = 0; i < testRequests.size(); i++) {
            testRequests[i].Presenter_Ids__c = testContacts[0].Id + ';' + testContacts[1].Id;
        }
        try {
            update testRequests;
        } catch (Exception e) {
            System.debug('------- Exception ------');
            System.debug(e.getMessage());
            System.assert(e.getMessage().containsIgnoreCase('Your meeting request caused the following meeting to exceed its latest end time'));
        }
        Test.stopTest();
    }

    @isTest static void ctrl_initialize() {
        Map<String,String> response_Request = new Map<String,String>();
        Map<String,String> response_Deal = new Map<String,String>();

        List<Partner_Meeting_Request__c> testRequests = [
                SELECT Id, Meeting_Date__c, Partner_Meeting_Group__r.Order__c, Partner_Meeting_Group__r.Earliest_Start_Time_EST__c,
                        Presenter_Ids__c, Deal__c
                FROM Partner_Meeting_Request__c
                ORDER BY Partner_Meeting_Group__r.Earliest_Start_Time_EST__c, Partner_Meeting_Group__r.Order__c
        ];

        Test.startTest();
        Map<string,string> params = new Map<string,string>();

        params.put('recordId',testRequests[0].Id);
        response_Request = LEX_PartnerMeetingRequest_Ctrl.initialize(params);

        params.put('recordId',testRequests[0].Deal__c);
        response_Deal = LEX_PartnerMeetingRequest_Ctrl.initialize(params);
        Test.stopTest();

        System.assertEquals('Partner_Meeting_Request__c', response_Request.get('sObjName'));
        System.assertEquals('CT_PE__Project__c', response_Deal.get('sObjName'));

        List<LEX_PartnerMeetingRequest_Ctrl.PresenterWrapper> selectedResults = (List<LEX_PartnerMeetingRequest_Ctrl.PresenterWrapper>)
                JSON.deserialize(response_Request.get('selectedResults'), List<LEX_PartnerMeetingRequest_Ctrl.PresenterWrapper>.class);
        System.assert(selectedResults.size() > 0);

        selectedResults = (List<LEX_PartnerMeetingRequest_Ctrl.PresenterWrapper>)
                JSON.deserialize(response_Deal.get('selectedResults'), List<LEX_PartnerMeetingRequest_Ctrl.PresenterWrapper>.class);
        System.assert(selectedResults.size() > 0);
    }

    @isTest static void ctrl_saveMeetingRequest() {
        Map<String,String> response = new Map<String,String>();
        Partner_Meeting_Request__c testRequest = [
                SELECT Id, Partner_Meeting_Group__c, Presenter_Ids__c, Deal__c, Meeting_Day__c
                FROM Partner_Meeting_Request__c LIMIT 1
        ];
        List<LEX_PartnerMeetingRequest_Ctrl.PresenterWrapper> selectedResults = new List<LEX_PartnerMeetingRequest_Ctrl.PresenterWrapper>();
        for (Contact testContact : [SELECT Id, Name FROM Contact WHERE Name LIKE '%Test%']) {
            LEX_PartnerMeetingRequest_Ctrl.PresenterWrapper pw = new LEX_PartnerMeetingRequest_Ctrl.PresenterWrapper();
            pw.presenterName = testContact.Name;
            pw.presenterId = testContact.Id;
            pw.selected = true;
            selectedResults.add(pw);
        }
        List<LEX_PartnerMeetingRequest_Ctrl.MeetingGroupWrapper> mgwList = new List<LEX_PartnerMeetingRequest_Ctrl.MeetingGroupWrapper>();
        for (Partner_Meeting_Group__c icmg : [
                SELECT Id, Name, Order__c, Default_Day_Group__c
                FROM Partner_Meeting_Group__c ORDER BY Earliest_Start_Time_EST__c, Order__c ASC LIMIT 8
        ]) {
            LEX_PartnerMeetingRequest_Ctrl.MeetingGroupWrapper mgw = new LEX_PartnerMeetingRequest_Ctrl.MeetingGroupWrapper(icmg);
            mgw.selected = true;
            mgwList.add(mgw);
        }

        Map<String,String> params = new Map<String,String>();
        params.put('meetingRequestJSON', JSON.serialize(testRequest));
        params.put('meetingGroupsJSON', JSON.serialize(mgwList));
        params.put('selectedResultsJSON', JSON.serialize(selectedResults));

        Test.startTest();
        response = LEX_PartnerMeetingRequest_Ctrl.saveMeetingRequest(params);
        System.assert(String.isNotEmpty(response.get('success')));
        System.assertEquals(null, response.get('error'));

        params.put('meetingRequestJSON', JSON.serialize(testRequest));
        response = LEX_PartnerMeetingRequest_Ctrl.saveMeetingRequest(params);
        //System.assert(String.isNotEmpty(response.get('error')));
        //System.assertEquals(null, response.get('success'));
        Test.stopTest();
    }

    @isTest static void ctrl_getInternalContacts() {
        Contact testContact = [SELECT Id, Name, AccountId FROM Contact WHERE Name LIKE '%Test%' LIMIT 1];
        Map<String,String> response = new Map<String,String>();
        List<String> selectedIds = new List<String>();
        selectedIds.add(testContact.Id);
        String dtmIdsJSON = JSON.serialize(new List<String>());
        String selectedIdsJSON = JSON.serialize(selectedIds);

        List<Contact> warningContacts = new List<Contact>();
        for (Integer i = 1; i < 60; i++) {
            warningContacts.add(new Contact(
                    FirstName = 'Con'+i, LastName = 'Warning'+i, AccountId = testContact.AccountId, Email = 'warning'+i+'@test.com',
                    Send_IC_Meeting_Request_Emails__c = true, Current_Employee__c = true,
                    RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId(),
                    Contact_Id__c = 'contactId' + i
            ));
        }
        insert warningContacts;

        Map<String,String> params = new Map<String,String>();

        Test.startTest();
        params.put('searchValue', 'Test');
        params.put('dtmIdsJSON', dtmIdsJSON);
        params.put('selectedIdsJSON', selectedIdsJSON);
        response = LEX_PartnerMeetingRequest_Ctrl.getInternalContacts(params);
        System.assertEquals('search_result_success', response.get('searchResultCssClass'));
        List<LEX_PartnerMeetingRequest_Ctrl.PresenterWrapper> searchResults = (List<LEX_PartnerMeetingRequest_Ctrl.PresenterWrapper>)
                JSON.deserialize(response.get('searchResults'), List<LEX_PartnerMeetingRequest_Ctrl.PresenterWrapper>.class);
        System.assert(searchResults.size() > 0);

        params.put('searchValue', 'Warning');
        response = LEX_PartnerMeetingRequest_Ctrl.getInternalContacts(params);
        System.assertEquals('search_result_warning', response.get('searchResultCssClass'));
        searchResults = (List<LEX_PartnerMeetingRequest_Ctrl.PresenterWrapper>)
                JSON.deserialize(response.get('searchResults'), List<LEX_PartnerMeetingRequest_Ctrl.PresenterWrapper>.class);
        System.assert(searchResults.size() >= 50);

        params.put('searchValue', 'NOT FOUND');
        response = LEX_PartnerMeetingRequest_Ctrl.getInternalContacts(params);
        System.assertEquals('search_result_error', response.get('searchResultCssClass'));
        searchResults = (List<LEX_PartnerMeetingRequest_Ctrl.PresenterWrapper>)
                JSON.deserialize(response.get('searchResults'), List<LEX_PartnerMeetingRequest_Ctrl.PresenterWrapper>.class);
        System.assert(searchResults.size() == 0);
        Test.stopTest();
    }
}