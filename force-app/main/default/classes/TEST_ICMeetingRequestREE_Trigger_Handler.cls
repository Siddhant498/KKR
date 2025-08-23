@isTest(seeAllData = false)
public class TEST_ICMeetingRequestREE_Trigger_Handler {
    @TestSetup
    static void setup() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator'];
        User testUser = new User(
                TimeZoneSidKey='America/New_York', LocaleSidKey='en_US', EmailEncodingKey='ISO-8859-1',
                LanguageLocaleKey='en_US', ProfileId=p.Id, User_Visibility__c = 'Private',
                FirstName='Test_FN', LastName='Test_LN',
                Username='testfntestln@kkr.com.invalid', Email='testfntestln@kkr.com.invalid', Alias='testfnln',
                CommunityNickname='testfnln'
        );
        insert testUser;

        System.runAs(testUser) {
            List<String> templateNames = new List<String>{
                    'ICMR_Confirmation_New',
                    'ICMR_Confirmation_Pending',
                    'ICMR_Confirmation_Canceled',
                    'ICMR_Pending_Approval_update',
                    'ICMR_Confirmation_Updated',
                    'ICMR_Daily_Reminder',
                    'ICMR_Weekly_Reminder'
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

        Id idRecType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('CKA').getRecordTypeId();
        Account testAccount = new Account(Name = 'Test Account', RecordTypeId=idRecType);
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

        List<IC_Meeting_Group__c> testMeetingGroups = new List<IC_Meeting_Group__c>();
        for (Integer i = 1; i <= 3; i++) {
            testMeetingGroups.add(new IC_Meeting_Group__c(
                    Name = 'AAA_' + i, Default_Day_Group__c = 'Group 1',
                    Earliest_Start_Time__c = Time.newInstance(0,0,0,0),
                    Order__c = i
            ));
            testMeetingGroups.add(new IC_Meeting_Group__c(
                    Name = 'BBB_' + i, Default_Day_Group__c = 'Group 1',
                    Earliest_Start_Time__c = Time.newInstance(7,0,0,0),
                    Order__c = i + 5
            ));
            testMeetingGroups.add(new IC_Meeting_Group__c(
                    Name = 'CCC_' + i, Default_Day_Group__c = 'Group 2',
                    Earliest_Start_Time__c = Time.newInstance(14,0,0,0),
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
            List<IC_Meeting_Request__c> testRequests = new List<IC_Meeting_Request__c>();
            Integer count = 0;
            for (IC_Meeting_Day__c testDay : testMeetingDays) {
                //for (IC_Meeting_Group__c testGroup : testMeetingGroups) {
                testRequests.add(new IC_Meeting_Request__c(
                        IC_Meeting_Group__c = testMeetingGroups[0].Id,
                        IC_Meeting_Day__c = testDay.Id,
                        Time_Requested_Reason__c = 'Test Reason',
                        Time_Requested__c = Math.mod(count, 2) == 0 ? '30 Minutes' : '60 Minutes',
                        Presenter_Ids__c = testContacts[testContacts.size()-1].Id,
                        Other_Invitee_Ids__c = testContacts[testContacts.size()-1].Id,
                        Project__c = testProject.Id
                ));
                count++;
                //}
            }
            insert testRequests;
        }
    }

    @isTest static void updateMeetingRequest_duration() {
        List<Contact> testContacts = [SELECT Id, Name FROM Contact WHERE Name LIKE '%LN_Test_%' ORDER BY Name];
        List<IC_Meeting_Request__c> testRequests = [
                SELECT Id, Meeting_Date__c, IC_Meeting_Group__r.Order__c, IC_Meeting_Group__r.Earliest_Start_Time__c,
                        Presenter_Ids__c, Other_Invitee_Ids__c, IC_Meeting_Day__c
                FROM IC_Meeting_Request__c
                ORDER BY IC_Meeting_Group__r.Order__c
        ];

        Test.startTest();
        for (Integer i = 0; i < testRequests.size() / 2; i++) {
            testRequests[i].Time_Requested__c = '60 Minutes';
            testRequests[i].Presenter_Ids__c = testContacts[testContacts.size()-1].Id+ ';' + testContacts[testContacts.size()-2].Id;
            testRequests[i].Other_Invitee_Ids__c = testContacts[testContacts.size()-1].Id+ ';' + testContacts[testContacts.size()-2].Id;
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
        List<IC_Meeting_Request__c> testRequests = [
                SELECT Id, Meeting_Date__c, IC_Meeting_Group__r.Order__c, IC_Meeting_Group__r.Earliest_Start_Time__c,
                        Presenter_Ids__c, Other_Invitee_Ids__c, IC_Meeting_Day__c
                FROM IC_Meeting_Request__c
                ORDER BY IC_Meeting_Group__r.Order__c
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
            testRequests[i].IC_Meeting_Day__c = nextDayMap.get(testRequests[i].IC_Meeting_Day__c);
        }
        update testRequests;
        Test.stopTest();

        Integer pendingCount = 0;
        Integer updatedCount = 0;
        for (CT_PE__Notification_Email__c ne : [
                SELECT CT_PE__Template_Unique_Name__c FROM CT_PE__Notification_Email__c
                WHERE CreatedDate > :starting
        ]) {
            if (ne.CT_PE__Template_Unique_Name__c.equalsIgnoreCase('ICMR_Pending_Approval_update'))
                pendingCount++;
            if (ne.CT_PE__Template_Unique_Name__c.equalsIgnoreCase('ICMR_Confirmation_Updated'))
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
        List<IC_Meeting_Request__c> testRequests = [
                SELECT Id, Meeting_Date__c, IC_Meeting_Group__r.Order__c, IC_Meeting_Group__r.Earliest_Start_Time__c,
                        Presenter_Ids__c, Other_Invitee_Ids__c, IC_Meeting_Day__c
                FROM IC_Meeting_Request__c
                ORDER BY IC_Meeting_Group__r.Order__c
        ];

        List<IC_Meeting_Group__c> testMeetingGroups = [SELECT Id FROM IC_Meeting_Group__c ORDER BY Order__c];
        Map<Id,Id> nextGroupMap = new Map<Id,Id>();
        for (Integer i = 0; i < testMeetingGroups.size() - 1; i++) {
            nextGroupMap.put(testMeetingGroups[i].Id, testMeetingGroups[i+1].Id);
        }
        nextGroupMap.put(testMeetingGroups[testMeetingGroups.size()-1].Id, testMeetingGroups[0].Id);

        Test.startTest();
        for (Integer i = 0; i < testRequests.size(); i++) {
            EntitlementMapping_Helper.userUpdatedRecords.add(testRequests[i].Id);
            testRequests[i].IC_Meeting_Group__c = nextGroupMap.get(testRequests[i].IC_Meeting_Group__c);
        }
        update testRequests;
        Test.stopTest();

        Integer pendingCount = 0;
        Integer updatedCount = 0;
        for (CT_PE__Notification_Email__c ne : [
                SELECT CT_PE__Template_Unique_Name__c FROM CT_PE__Notification_Email__c
                WHERE CreatedDate > :starting
        ]) {
            if (ne.CT_PE__Template_Unique_Name__c.equalsIgnoreCase('ICMR_Pending_Approval_update'))
                pendingCount++;
            if (ne.CT_PE__Template_Unique_Name__c.equalsIgnoreCase('ICMR_Confirmation_Updated'))
                updatedCount++;
            System.debug(ne.CT_PE__Template_Unique_Name__c);
        }
        System.debug('Pending Count: ' + pendingCount);
        System.debug('Updated Count: ' + updatedCount);
        //System.assert(pendingCount > 0);
        //System.assert(updatedCount > 0);
    }

    @isTest static void exceptionCheck() {
        List<IC_Meeting_Group__c> testGroups = [SELECT Id, Earliest_Start_Time__c FROM IC_Meeting_Group__c];
        for (IC_Meeting_Group__c g : testGroups) {
            g.Latest_End_Time__c = g.Earliest_Start_Time__c;
        }
        update testGroups;

        List<Contact> testContacts = [SELECT Id, Name FROM Contact WHERE Name LIKE '%Test%'];
        List<IC_Meeting_Request__c> testRequests = [
                SELECT Id, Meeting_Date__c, IC_Meeting_Group__r.Order__c, IC_Meeting_Group__r.Earliest_Start_Time__c,
                        Presenter_Ids__c, Other_Invitee_Ids__c,
                (SELECT Id, Employee__c FROM IC_Meeting_Request_Team_Members__r)
                FROM IC_Meeting_Request__c
                ORDER BY IC_Meeting_Group__r.Earliest_Start_Time__c, IC_Meeting_Group__r.Order__c
        ];

        for (IC_Meeting_Request__c mr : testRequests){
            System.debug('Before: ' + mr.IC_Meeting_Group__r.Order__c + ' - ' + mr.Meeting_Date__c);
        }

        Test.startTest();
        for (Integer i = 0; i < testRequests.size(); i++) {
            testRequests[i].Time_Requested__c = '60 Minutes';
            testRequests[i].Presenter_Ids__c = testContacts[0].Id + ';' + testContacts[1].Id;
            testRequests[i].Other_Invitee_Ids__c = testContacts[0].Id + ';' + testContacts[1].Id;
        }
        try {
            update testRequests;
        } catch (Exception e) {
            System.debug('------- Exception ------');
            System.debug(e.getMessage());
            System.assert(e.getMessage().containsIgnoreCase('Your meeting request caused the following meeting to exceed its latest end time'));
        }
        try {
            BatchApex_MeetingRequestChanges batchJob = new BatchApex_MeetingRequestChanges();
            batchJob.setEmailType(null);
            database.executebatch(batchJob, 400);
        } catch (Exception e) {
            System.debug('------- Exception ------');
            System.debug(e.getMessage());
            System.assert(true);
        }
        Test.stopTest();
    }

    @isTest static void ctrl_initialize() {
        Map<String,String> response_Request = new Map<String,String>();
        Map<String,String> response_Deal = new Map<String,String>();

        List<IC_Meeting_Request__c> testRequests = [
                SELECT Id, Meeting_Date__c, IC_Meeting_Group__r.Order__c, IC_Meeting_Group__r.Earliest_Start_Time__c,
                        Presenter_Ids__c, Other_Invitee_Ids__c, Project__c,
                (SELECT Id, Employee__c FROM IC_Meeting_Request_Team_Members__r)
                FROM IC_Meeting_Request__c
                ORDER BY IC_Meeting_Group__r.Earliest_Start_Time__c, IC_Meeting_Group__r.Order__c
        ];

        Test.startTest();
        Map<string,string> params = new Map<string,string>();

        params.put('recordId',testRequests[0].Id);
        response_Request = LEX_ICMeetingRequest_REE_Ctrl.initialize(params);

        params.put('recordId',testRequests[0].Project__c);
        response_Deal = LEX_ICMeetingRequest_REE_Ctrl.initialize(params);
        Test.stopTest();

        System.assertEquals('IC_Meeting_Request__c', response_Request.get('sObjName'));
        System.assertEquals('CT_PE__Project__c', response_Deal.get('sObjName'));

        List<LEX_ICMeetingRequest_REE_Ctrl.PresenterWrapper> selectedResults = (List<LEX_ICMeetingRequest_REE_Ctrl.PresenterWrapper>)
                JSON.deserialize(response_Request.get('selectedResults'), List<LEX_ICMeetingRequest_REE_Ctrl.PresenterWrapper>.class);
        System.assert(selectedResults.size() > 0);

        selectedResults = (List<LEX_ICMeetingRequest_REE_Ctrl.PresenterWrapper>)
                JSON.deserialize(response_Deal.get('selectedResults'), List<LEX_ICMeetingRequest_REE_Ctrl.PresenterWrapper>.class);
        System.assert(selectedResults.size() > 0);
    }

    @isTest static void ctrl_saveMeetingRequest() {
        Map<String,String> response = new Map<String,String>();
        IC_Meeting_Request__c testRequest = [
                SELECT Id, IC_Meeting_Group__c, Presenter_Ids__c, Other_Invitee_Ids__c, Project__c, IC_Meeting_Day__c,
                        Time_Requested__c, Time_Requested_Reason__c
                FROM IC_Meeting_Request__c LIMIT 1
        ];
        List<LEX_ICMeetingRequest_REE_Ctrl.PresenterWrapper> selectedResults = new List<LEX_ICMeetingRequest_REE_Ctrl.PresenterWrapper>();
        for (Contact testContact : [SELECT Id, Name, Title FROM Contact WHERE Name LIKE '%Test%']) {
            LEX_ICMeetingRequest_REE_Ctrl.PresenterWrapper pw = new LEX_ICMeetingRequest_REE_Ctrl.PresenterWrapper();
            pw.presenterName = testContact.Name;
            pw.presenterId = testContact.Id;
            pw.selected = true;
            selectedResults.add(pw);
        }
        List<LEX_ICMeetingRequest_REE_Ctrl.PresenterWrapper> selectedResultsOther = new List<LEX_ICMeetingRequest_REE_Ctrl.PresenterWrapper>();
        for (Contact testContact : [SELECT Id, Name, Title FROM Contact WHERE Name LIKE '%Test%' limit 1]) {
            LEX_ICMeetingRequest_REE_Ctrl.PresenterWrapper pw = new LEX_ICMeetingRequest_REE_Ctrl.PresenterWrapper();
            pw.presenterName = testContact.Name;
            pw.presenterId = testContact.Id;
            pw.selected = true;
            selectedResultsOther.add(pw);
        }
        List<LEX_ICMeetingRequest_REE_Ctrl.MeetingGroupWrapper> mgwList = new List<LEX_ICMeetingRequest_REE_Ctrl.MeetingGroupWrapper>();
        for (IC_Meeting_Group__c icmg : [
                SELECT Id, Name, Order__c, Default_Day_Group__c
                FROM IC_Meeting_Group__c ORDER BY Earliest_Start_Time__c, Order__c ASC LIMIT 8
        ]) {
            LEX_ICMeetingRequest_REE_Ctrl.MeetingGroupWrapper mgw = new LEX_ICMeetingRequest_REE_Ctrl.MeetingGroupWrapper(icmg);
            mgw.selected = true;
            mgwList.add(mgw);
        }

        CT_PE__XN_Option__c newXNOption = new CT_PE__XN_Option__c();
        insert newXNOption;

        Map<String,String> params = new Map<String,String>();
        params.put('meetingRequestJSON', JSON.serialize(testRequest));
        params.put('meetingGroupsJSON', JSON.serialize(mgwList));
        params.put('selectedResultsJSON', JSON.serialize(selectedResults));
        params.put('selectedResultsOtherJSON', JSON.serialize(selectedResultsOther));
        params.put('currentTags', JSON.serialize('[' + newXNOption.Id + ']'));

        Test.startTest();
        response = LEX_ICMeetingRequest_REE_Ctrl.saveMeetingRequest(params);
        System.assert(String.isNotEmpty(response.get('success')));
        System.assertEquals(null, response.get('error'));

        testRequest.Number_of_External_Attendees__c = 1;
        params.put('meetingRequestJSON', JSON.serialize(testRequest));
        response = LEX_ICMeetingRequest_REE_Ctrl.saveMeetingRequest(params);
        System.assert(String.isNotEmpty(response.get('error')));
        System.assertEquals(null, response.get('success'));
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
        response = LEX_ICMeetingRequest_REE_Ctrl.getInternalContacts(params);
        System.assertEquals('search_result_success', response.get('searchResultCssClass'));
        List<LEX_ICMeetingRequest_REE_Ctrl.PresenterWrapper> searchResults = (List<LEX_ICMeetingRequest_REE_Ctrl.PresenterWrapper>)
                JSON.deserialize(response.get('searchResults'), List<LEX_ICMeetingRequest_REE_Ctrl.PresenterWrapper>.class);
        System.assert(searchResults.size() > 0);

        params.put('searchValue', 'Warning');
        response = LEX_ICMeetingRequest_REE_Ctrl.getInternalContacts(params);
        System.assertEquals('search_result_warning', response.get('searchResultCssClass'));
        searchResults = (List<LEX_ICMeetingRequest_REE_Ctrl.PresenterWrapper>)
                JSON.deserialize(response.get('searchResults'), List<LEX_ICMeetingRequest_REE_Ctrl.PresenterWrapper>.class);
        System.assert(searchResults.size() >= 50);

        params.put('searchValue', 'NOT FOUND');
        response = LEX_ICMeetingRequest_REE_Ctrl.getInternalContacts(params);
        System.assertEquals('search_result_error', response.get('searchResultCssClass'));
        searchResults = (List<LEX_ICMeetingRequest_REE_Ctrl.PresenterWrapper>)
                JSON.deserialize(response.get('searchResults'), List<LEX_ICMeetingRequest_REE_Ctrl.PresenterWrapper>.class);
        System.assert(searchResults.size() == 0);
        Test.stopTest();
    }

    @isTest static void batch_MeetingRequestChanges_Notification() {
        List<IC_Meeting_Request__c> testRequests = [
                SELECT Id, Meeting_Date__c, IC_Meeting_Group__r.Order__c, IC_Meeting_Group__r.Earliest_Start_Time__c,
                        Presenter_Ids__c, Other_Invitee_Ids__c, IC_Meeting_Day__c
                FROM IC_Meeting_Request__c
                ORDER BY IC_Meeting_Group__r.Earliest_Start_Time__c, IC_Meeting_Group__r.Order__c
        ];

        List<IC_Meeting_Day__c> testMeetingDays = [SELECT Id, Force_Pending_Period__c FROM IC_Meeting_Day__c ORDER BY IC_Meeting_Date__c];
        Map<Id,Id> nextDayMap = new Map<Id,Id>();
        for (Integer i = 0; i < testMeetingDays.size() - 1; i++) {
            nextDayMap.put(testMeetingDays[i].Id, testMeetingDays[i+1].Id);
        }
        nextDayMap.put(testMeetingDays[testMeetingDays.size()-1].Id, testMeetingDays[0].Id);

        for (Integer i = 0; i < testRequests.size(); i++) {
            testRequests[i].Time_Requested__c = '60 Minutes';
            testRequests[i].IC_Meeting_Day__c = nextDayMap.get(testRequests[i].IC_Meeting_Day__c);
        }
        update testRequests;

        Test.startTest();
        BatchApex_MeetingRequestChanges batchJob = new BatchApex_MeetingRequestChanges();
        batchJob.setEmailType('ICMR_Weekly_Reminder');
        database.executebatch(batchJob, 200);

        batchJob.setEmailType('ICMR_Daily_Reminder');
        database.executebatch(batchJob, 200);
        Test.stopTest();

        List<CT_PE__Notification_Email__c> notifications = [
                SELECT Id, CT_PE__Target_Id__c, CT_PE__To_Addresses__c, CT_PE__CC_Addresses__c, CT_PE__What_Id__c,
                        CT_PE__Template_Unique_Name__c, CT_PE__Delivery_Status__c
                FROM CT_PE__Notification_Email__c
        ];
        System.assert(!notifications.isEmpty());
    }

    @isTest static void schedule_MeetingRequestChanges_Notification() {
        Test.startTest();
        BatchSchedule_MeetingRequestChanges daily = new BatchSchedule_MeetingRequestChanges('ICMR_Daily_Reminder');
        daily.execute(null);
        BatchSchedule_MeetingRequestChanges weekly = new BatchSchedule_MeetingRequestChanges('ICMR_Weekly_Reminder');
        Test.stopTest();
        System.assertEquals('0 0 17 ? * MON-FRI', daily.getCronEXP());
    }
}