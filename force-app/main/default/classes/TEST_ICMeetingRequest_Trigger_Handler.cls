/**
 * Created by duytran on 2/13/19.
 * Coverage:
 *      ICMeetingRequest_Trigger_Handler
 *      LEX_ICMeetingRequest_Ctrl
 */
@isTest(seeAllData = false)
public class TEST_ICMeetingRequest_Trigger_Handler {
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
                        Day_Group__c = 'Group 1;Group 2', Force_Pending_Period__c = true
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
            }
            insert testMeetingGroups;

            CT_PE__Project__c testProject = new CT_PE__Project__c(
                    Name = 'Test Project',
                    RecordTypeId = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Core').getRecordTypeId()
            );
            insert testProject;

            List<IC_Meeting_Request__c> testRequests = new List<IC_Meeting_Request__c>();
            for (IC_Meeting_Day__c testDay : testMeetingDays) {
                testRequests.add(new IC_Meeting_Request__c(
                        IC_Meeting_Group__c = testMeetingGroups[0].Id,
                        IC_Meeting_Day__c = testDay.Id,
                        Time_Requested_Reason__c = 'Test Reason',
                        Time_Requested__c = '60 Minutes',
                        Presenter_Ids__c = testContacts[0].Id,
                        Other_Invitee_Ids__c = testContacts[1].Id,
                        Project__c = testProject.Id
                ));
            }
            insert testRequests;
        }
    }

    @isTest
    static void testMeetingRequestCreation() {
        List<IC_Meeting_Request__c> requests = [SELECT Id FROM IC_Meeting_Request__c];
        System.assertEquals(4, requests.size(), 'Should have 4 meeting requests created in setup');
    }

    @isTest
    static void testPendingApprovalLogic() {
        List<IC_Meeting_Request__c> requests = [SELECT Id, Pending_Approval__c FROM IC_Meeting_Request__c];
        for (IC_Meeting_Request__c req : requests) {
            req.Pending_Approval__c = true;
        }
        update requests;

        List<IC_Meeting_Request__c> updatedRequests = [SELECT Id, Pending_Approval__c FROM IC_Meeting_Request__c];
        for (IC_Meeting_Request__c req : updatedRequests) {
            System.assertEquals(true, req.Pending_Approval__c, 'Pending Approval should be true for all requests');
        }
    }
}