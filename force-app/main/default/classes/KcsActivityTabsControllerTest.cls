@isTest
public class KcsActivityTabsControllerTest {
    @IsTest
    public static void testActivityTabs() {
        /*User newUser = new User();
        newUser.FirstName = 'Test';
        newUser.LastName = 'User';
        newUser.Username = 'testuse00r@kkr.com.invalid';
        newUser.Email = 'testuser@kkr.com.invalid';
        newUser.Alias = 'tuser';
        newUser.CommunityNickname = 'testuser';
        newUser.ProfileId = [SELECT Id FROM Profile WHERE Name = 'KCS-Business Strategy' LIMIT 1].Id;
        newUser.EmailEncodingKey = 'UTF-8';
        newUser.LanguageLocaleKey = 'en_US';
        newUser.LocaleSidKey = 'en_US';
        newUser.TimeZoneSidKey = 'America/Los_Angeles';
        Insert newUser;*/
        Date today = system.today();
        List<Account> acclis = new List<Account>();
        Account acc = new Account();
        acc.Name = 'KKR'; //used this name to avoid validation 
        acc.CPGC_Institution_Type__c = '491';
        acc.HQ_Country__c = 'India';
        acclis.add(acc);
        Account acc1 = new Account();
        acc1.Name = 'KKR'; //used this name to avoid validation 
        acc1.CPGC_Institution_Type__c = '491';
        acc1.HQ_Country__c = 'India';
        acclis.add(acc1);
        insert acclis;
        KCS_Fund_Product__c prod = new KCS_Fund_Product__c(Name = 'Test Prod');
        insert prod;
        Opportunity opp = new Opportunity(
            Name = 'Test Opp',
            KCS_Product__c = prod.Id,
            StageName = 'Diligence (40%)',
            AccountId = acc.Id,
            CloseDate = system.today(),
            RecordtypeId =  Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Investor').getRecordTypeId()
        );
        insert opp;
        KCS_Activity__c act = new KCS_Activity__c();
        act.KCS_Notes__c = 'test';
        act.Name = 'test Subject';
        act.KCS_Meeting_Type__c = 'Call';
        act.KCS_Meeting_Format__c = 'Phone Call (Inbound)';
        act.KCS_ActivityDate__c = System.Now();
        act.KCS_Country__c = 'India';
        insert act;
             //added for ks1-3322
         KCS_Activity__c actfordele = new KCS_Activity__c();
        actfordele.KCS_Notes__c = 'test actfordele';
        actfordele.Name = 'test Subject actfordele';
        actfordele.KCS_Meeting_Type__c = 'Call';
        actfordele.KCS_Meeting_Format__c = 'Phone Call (Inbound)';
        actfordele.KCS_ActivityDate__c = System.Now();
        actfordele.KCS_Country__c = 'India';
        insert actfordele;
        
        KCS_Notification_List__c Emails = new KCS_Notification_List__c();
        emails.KCS_Interaction_Notes__c = act.Id;
        emails.Notification_Email__c = 'test@gmail.com';
        insert emails;
        
        List<Event> evtlist = new List<Event>();
        Id cpgRecTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('CPG Contact').getRecordTypeId();
        Id internalRecTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId();
        //these contacts not increasing the coverage
        List<Contact> conlis =  new List<Contact>();
        contact con = new contact(
            RecordtypeId = cpgRecTypeId,
            LastName = 'Test Conn',
            Email = 'test@ga.com',
            AccountId = acc.Id, //'0017j000012QW3PAAW'
            Portal_Email__c = 'test@test.com' // Added as per KS1-3593 17/04/2025
        );
        conlis.add(con);
        contact con1 = new contact(
            RecordtypeId = internalRecTypeId,
            LastName = 'Test Conn1',
            Email = 'testuser@kkr.com.invalid',
            AccountId = acc.Id, //'0017j000012QW3PAAW'
            Portal_Email__c = 'test@test.com' // Added as per KS1-3593 17/04/2025
        );
        conlis.add(con1);
        insert conlis;
        
        Event t = new Event(//acccount
            Activity_Extension__c = act.Id,  //'a6Z7j000000HUk8EAG'
            WhatId = acc.Id, //'0017j000012QW3PAAW'
            WhoId = con.Id, //'0037j0000116yn9AAA'
            Subject = 'Testing1',
            DurationInMinutes = 5,
            ActivityDateTime = System.Now()
            
            //CurrencyIsoCode = 'USD - U.S.Dollar'
        );
        evtlist.add(t);
        Event t1 = new Event(//Opp
            Activity_Extension__c = act.Id, //'a6Z7j000000HUk8EAG', 
            WhatId = opp.Id, //'0067j00000Cp3HnAAJ', 
            WhoId = con1.Id, //'0037j000011QSHBAA4'
            Subject = 'Testing',
            ActivityDateTime = System.Now(),
            DurationInMinutes = 5
            //CurrencyIsoCode = 'USD - U.S.Dollar'
        );
        evtlist.add(t1);
        Event t4 = new Event(//Opp
            Activity_Extension__c = act.Id, //'a6Z7j000000HUk8EAG', 
            WhatId = acc.Id, 
            WhoId = con1.Id, //'0037j000011QSHBAA4'
            Subject = 'Testing',
            ActivityDateTime = System.Now()-1,
            DurationInMinutes = 5
            //CurrencyIsoCode = 'USD - U.S.Dollar'
        );
        evtlist.add(t4);
        Event t2 = new Event(//kcs fund product
            Activity_Extension__c = act.Id, // 'a6Z7j000000HUk8EAG', 
            WhatId = prod.Id, //'a6Y7j000000JO14EAG', 
            Subject = 'Testing',
            DurationInMinutes = 5,
            ActivityDateTime = System.Now()
            //CurrencyIsoCode = 'USD - U.S.Dollar'
        );
        evtlist.add(t2);
        Event t3 = new Event(//contact
            Activity_Extension__c = act.Id,
            WhoId = con1.Id,
            Subject = 'Testing',
            KCS_Attendee_Type__c = 'Internal',
            DurationInMinutes = 5,
            ActivityDateTime = System.Now()
            
        );
        evtlist.add(t3);
               //added for ks1-3322
         Event t5 = new Event(//kcs fund product
            Activity_Extension__c = actfordele.Id, // 'a6Z7j000000HUk8EAG', 
            WhatId = prod.Id, //'a6Y7j000000JO14EAG', 
            Subject = 'Testing',
            DurationInMinutes = 5,
            ActivityDateTime = System.Now()
        );
         evtlist.add(t5);
        
        insert evtlist;
        
        List<Task> tsklist = new List<Task>();
        Task tsk = new Task();
        tsk.WhatId = acc.id;
        tsk.ActivityDate = today;
        tsk.Subject = 'Email: hello';
        tsk.Status = 'Open';
        tsklist.add(tsk);
        Task tsk1 = new Task();
        tsk1.WhatId = acc.id;
        tsk1.RecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByName().get('KCS').getRecordTypeId();
        tsk1.ActivityDate = today;
        tsk1.Subject = 'Testing hello';
        tsk1.Status = 'Open';
        tsklist.add(tsk1);
        Task tsk2 = new Task();
        tsk2.WhatId = acc.id;
        tsk2.RecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByName().get('KCS').getRecordTypeId();
        tsk2.ActivityDate = today;
        tsk2.Subject = 'Testing hello';
        tsk2.Status = 'Completed';
        tsklist.add(tsk2);
        Insert tsklist;
        
        Kcs_Comment__c cmt = new Kcs_Comment__c();
        cmt.Title__c = 'Testing Comment';
        cmt.Comment_Date__c = system.today();
        cmt.Comment_Type__c = 'Comment';
        cmt.Company__c = acc.id;
        cmt.Comment_URL__c = 'https://www.salesforce.com/';
        insert cmt;
        
        
        
        Test.startTest();
        KcsActivityTabsController.getActivities(acc.Id,System.today(),2);
        //KcsClientCommunicationCtrl.getPastEmails(acc.Id, today, 10, 0);
        //KcsClientCommunicationCtrl.getPastEvents(acc.Id, today, 10, 0);
        //KcsClientCommunicationCtrl.getUpcomingEvents(acc.Id, today, 10, 0);
        //for empty records condition
        KcsClientCommunicationCtrl.getPastEmails(acc1.Id, today, 10, 0);
        KcsClientCommunicationCtrl.getAllEvents(acc1.Id, today, 10, 0,'');
        KcsClientCommunicationCtrl.getUpcomingEvents(acc1.Id, today, 10, 0,'');
        KcsClientCommunicationCtrl.getRelatedComments(acc1.Id, 10, 0,'');
        //KcsTasksDatatableCtrl.getPastTasks(acc.Id, today, 10, 0);
        //KcsTasksDatatableCtrl.getUpcomingTasks(acc.Id, today, 10, 0);
        KcsTasksDatatableCtrl.getPastTasks(acc1.Id, today, 10, 0);
        KcsTasksDatatableCtrl.getUpcomingTasks(acc1.Id, today, 10, 0);
        KcsTasksDatatableCtrl.updateTasks(tsklist);
        KcsClientCommunicationCtrl.interactionEmailList(act.Id);
        KcsClientCommunicationCtrl.getinteractiondetails(act.Id);//added for ks1-3322
        KcsClientCommunicationCtrl.kcsdeleteinteraction(actfordele.Id);//added for ks1-3322
        //KcsClientCommunicationCtrl.getInteractionTypeOptions();
        //Test.stopTest();
        
        //Test.startTest();
        
        Map<String, Object> pastEmailsResult = KcsClientCommunicationCtrl.getPastEmails(acc.Id, today, 10, 0);
        Map<String, Object> allEventsResult = KcsClientCommunicationCtrl.getAllEvents(acc.Id, today, 10, 0,'');
        Map<String, Object> upcomingEventsResult = KcsClientCommunicationCtrl.getUpcomingEvents(acc.Id, today, 10, 0,'');
        List<Map<String, String>> interactionTypeOptions = KcsClientCommunicationCtrl.getInteractionTypeOptions();
        List<Map<String, String>> commentTypeOptions = KcsClientCommunicationCtrl.getCommentTypeOptions();
        List<String> metadataResults = KcsClientCommunicationCtrl.getProducts();
        Map<String, Object> commentsResult = KcsClientCommunicationCtrl.getRelatedComments(acc.Id, 10, 0,'');
        Map<String, Object> pastTasksResult = KcsTasksDatatableCtrl.getPastTasks(acc.Id, today, 10, 0);
        Map<String, Object> upcomingTasksResult = KcsTasksDatatableCtrl.getUpcomingTasks(acc.Id, today, 10, 0);
        
        // Assertions
        System.assertEquals(1, pastEmailsResult.get('totalPastEmails'), 'Total past emails should be 1');
        System.assertEquals(2, allEventsResult.get('totalAllEvents'), 'Total past events should be 1');
        System.assertEquals(1, upcomingEventsResult.get('totalUpcomingEvents'), 'Total upcoming events should be 1');
        System.assertNotEquals(0, interactionTypeOptions.size(), 'Interaction type options should not be empty');
        System.assertNotEquals(0, commentTypeOptions.size(), 'Comment type options should not be empty');
        System.assertEquals(1, commentsResult.get('totalComments'), 'Total Comments should be 1');
        System.assertEquals(1, pastTasksResult.get('totalPastTasks'), 'Total past emails should be 1');
        System.assertEquals(1, upcomingTasksResult.get('totalUpcomingTasks'), 'Total past emails should be 1');
        system.assert(metadataResults.size() > 0, 'Expected custom metadata should not be empty');
        Test.stopTest();
    
        
    
    }
}