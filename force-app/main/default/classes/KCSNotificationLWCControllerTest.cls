@isTest
public class KCSNotificationLWCControllerTest {
    
    @testSetup
    public static void preparedata(){
         User newUser = new User();
        newUser.FirstName = 'Test';
        newUser.LastName = 'User';
        newUser.Username = 'testuse00r@kkr.com.invalid';
        newUser.Email = 'testuser@kkr.com.invalid';
        newUser.Alias = 'tuser';
        newUser.CommunityNickname = 'testuser';
        newUser.ProfileId = [SELECT Id FROM Profile WHERE Name = 'KCS-Product Strategy' LIMIT 1].Id;
        newUser.EmailEncodingKey = 'UTF-8';
        newUser.LanguageLocaleKey = 'en_US';
        newUser.LocaleSidKey = 'en_US';
        newUser.TimeZoneSidKey = 'America/Los_Angeles';
        Insert newUser;
        
     Account acc = new Account();
        acc.Name = 'KKR'; //used this name to avoid validation 
        acc.CPGC_Institution_Type__c = '491';
        acc.HQ_Country__c = 'India';
        insert acc;
        
        AccountTeamMember newMember = new AccountTeamMember();
        newMember.AccountId = acc.Id;
        newMember.UserId = newUser.Id;
        newMember.TeamMemberRole = 'Credit RM';        
        insert newMember;
        
        Id cpgRecTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('CPG Contact').getRecordTypeId();
        Id internalRecTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId();
        List<Contact> conlis =  new List<Contact>();
        contact con = new contact(
            RecordtypeId = cpgRecTypeId,
            LastName = 'Test Conn',
            Email = 'test@ga.com',
            AccountId = acc.Id //'0017j000012QW3PAAW'
        );
        conlis.add(con);
        contact con1 = new contact(
            RecordtypeId = internalRecTypeId,
            LastName = 'Test Conn1',
            Email = 'testuser@kkr.com.invalid',
            AccountId = acc.Id //'0017j000012QW3PAAW'
        );
        conlis.add(con1);
        insert conlis;
        
         KCS_Activity__c act = new KCS_Activity__c();
        act.KCS_Notes__c = 'test';
        act.Name = 'test Subject';
        act.KCS_Meeting_Type__c = 'Call';
        act.KCS_Meeting_Format__c = 'Phone Call (Inbound)';
        act.KCS_ActivityDate__c = System.Now();
        act.KCS_Country__c = 'India';
        insert act;
        
         Event t = new Event(//acccount
            Activity_Extension__c = act.Id, 
            WhatId = acc.Id, 
            WhoId = conlis[0].Id, 
            Subject = 'Testing1',
            DurationInMinutes = 5,
             KCS_Attendee_Type__c = 'Internal',
            ActivityDateTime = System.Now()
        );
        insert t;
        
        KCS_Notification_List__c nt = new KCS_Notification_List__c();
        nt.KCS_Interaction_Notes__c = act.id;
        nt.Notification_Email__c = 'testuser@kkr.com.invalid';
        nt.KCS_RecordId__c = conlis[0].Id;
        insert nt;
    }
    
     @isTest
    static void testgetAttendees() {
        
        List<Account> acc = [Select Id From Account Where Name = 'KKR'];
        Contact cnt = [select id, name, Email From Contact Where LastName = 'Test Conn1' limit 1];
        
         List<KCSMeetingNotesWrapper> wrprlist = new List<KCSMeetingNotesWrapper>();
         wrprlist.add(new KCSMeetingNotesWrapper(cnt.id,cnt.Name,'Internal',cnt.Email,''));
        
        KCSNotificationLWCController.getCoverageTeam(acc[0].id);
        List<Contact> cntList = KCSNotificationLWCController.searchContacts('Test');
        KCSNotificationLWCController.getIntAttendees(JSON.serialize(wrprlist));
        KCSNotificationLWCController.getProjectLotusAtt();
        List<KCSNotificationLWCController.CoverageTeamWrapperDemo> intAttWrpr = KCSNotificationLWCController.getContactDetails(cnt.id);
        Assert.areEqual(1,cntList.size(), 'Internal Attendee not found');
        Assert.areEqual(1,intAttWrpr.size(), 'Internal Attendee not found');
    }
    
     @isTest
    static void testgetRelatedNotificationListRecords() {
        List<KCS_Activity__c> act = new List<KCS_Activity__c>();
        act = [Select Id From KCS_Activity__c Where Name = 'test Subject'];
        List<KCSNotificationLWCController.NotificationWrapper> listOfContact = KCSNotificationLWCController.getRelatedNotificationListRecords(act[0].Id);
        Assert.areEqual(1,listOfContact.size(), 'Internal Attendee not found');
    }
    
     @isTest
    static void testgetInternalAtt() {
        List<KCS_Activity__c> act = new List<KCS_Activity__c>();
        act = [Select Id From KCS_Activity__c Where Name = 'test Subject'];
        List<Contact> listOfContact = KCSNotificationLWCController.getInternalAtt(act[0].Id);
        Assert.areEqual(1,listOfContact.size(), 'Internal Attendee not found');
    }
    
     @isTest
    static void testpublishNotes() {
        List<KCS_Activity__c> act = new List<KCS_Activity__c>();
        List<String> emailList = new List<String>();
        emailList.add('test@ga.com');
        act = [Select Id From KCS_Activity__c Where Name = 'test Subject'];
        Boolean isPublished = KCSNotificationLWCController.publishNotes(emailList, act[0].Id);
        Assert.areEqual(true,isPublished,'Publish Failed');
    }

}