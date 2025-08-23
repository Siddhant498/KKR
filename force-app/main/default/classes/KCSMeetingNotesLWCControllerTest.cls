@isTest
public class KCSMeetingNotesLWCControllerTest {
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
        KCS_Fund_Product__c prod = new KCS_Fund_Product__c(Name = 'Test Prod');
        insert prod;
        Opportunity opp = new Opportunity(
            Name = 'Test Prod',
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
        
        List<Event> evtlist = new List<Event>();
        Id cpgRecTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('CPG Contact').getRecordTypeId();
        Id internalRecTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId();
        //these contacts not increasing the coverage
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
           // WhoId = con1.Id, //'0037j000011QSHBAA4'
            Subject = 'Testing',
            ActivityDateTime = System.Now(),
            DurationInMinutes = 5
            //CurrencyIsoCode = 'USD - U.S.Dollar'
        );
        evtlist.add(t1);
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
        insert evtlist;
    }
    
    @isTest
    static void testActivityInsert() {
        List<String> emlList = new List<String>();
        emlList.add('testuser@example.com');
        Account acc = [Select Id, Name From Account Where Name = 'KKR' Limit 1];
        Contact cnt1 = [select id, name, Email From Contact Where LastName = 'Test Conn1' limit 1];
        Contact cnt2 = [select id, name, Email From Contact Where LastName = 'Test Conn' limit 1];
        Opportunity opp = [select id, Name, AccountId from Opportunity Where Name like '%Test%' limit 1];
        KCS_fund_Product__c pdt = [select Id, Name from KCS_fund_Product__c where Name = 'Test Prod' limit 1];
        KCS_Activity__c act = [Select id,KCS_Notes__c,Name,KCS_Meeting_Type__c,KCS_Meeting_Format__c,KCS_ActivityDate__c,KCS_Country__c from KCS_Activity__c Where Name = 'test Subject' limit 1];
        
        List<KCSMeetingNotesWrapper> wrprlist = new List<KCSMeetingNotesWrapper>();
        wrprlist.add(new KCSMeetingNotesWrapper(acc.id,acc.Name,'','',''));
        wrprlist.add(new KCSMeetingNotesWrapper(cnt1.id,cnt1.Name,'Internal',cnt1.Email,''));
        wrprlist.add(new KCSMeetingNotesWrapper(cnt2.id,cnt2.Name,'External',cnt2.Email,''));
        wrprlist.add(new KCSMeetingNotesWrapper(opp.id,opp.Name,'','',opp.AccountId));
        wrprlist.add(new KCSMeetingNotesWrapper(pdt.id,pdt.Name,'','',''));
        Test.startTest();
        String actId = KCSMeetingNotesLWCController.createActivity(null,null,JSON.serialize(wrprlist),JSON.serialize(act),emlList,'','Publish');
        Test.stopTest();
        Assert.isNotNull(actId,'Activity Not Created');
    }
    @isTest
    static void testActivityRemoveRelation() {
        List<String> emlList = new List<String>();
        emlList.add('testuser@example.com');
        Account acc = [Select Id, Name From Account Where Name = 'KKR' Limit 1];
        KCS_Activity__c act = [Select id,KCS_Notes__c,Name,KCS_Meeting_Type__c,KCS_Meeting_Format__c,KCS_ActivityDate__c from KCS_Activity__c Where Name = 'test Subject' limit 1];
        List<String> deleteList = new List<String>();
        deleteList.add(acc.Id);
        List<KCSMeetingNotesWrapper> wrprlist = new List<KCSMeetingNotesWrapper>();
        Test.startTest();
        wrprlist.add(new KCSMeetingNotesWrapper(acc.id,acc.Name,'','',''));
        String actId = KCSMeetingNotesLWCController.createActivity(act.id,deleteList,'','',emlList,'','Publish');
        Test.stopTest();
        List<Event> evt = [Select Id from Event where WhatId = :acc.Id ];
        Assert.areEqual(0,evt.size(),'Activity Not Created');
    }
    
    @isTest
    static void testGetRelatedRecords() {
        
        KCS_Activity__c act = [Select id from KCS_Activity__c Where Name = 'test Subject' limit 1];
        Event evt = [Select Id from Event where Subject = 'Testing1' limit 1];
        List<KCSMeetingNotesLWCController.SObjectResult> sObjectLit1 = new List<KCSMeetingNotesLWCController.SObjectResult>();
        List<KCSMeetingNotesLWCController.SObjectResult> sObjectLit2 = new List<KCSMeetingNotesLWCController.SObjectResult>();
        List<KCSMeetingNotesLWCController.SObjectResult> sObjectLit3 = new List<KCSMeetingNotesLWCController.SObjectResult>();
        List<KCSMeetingNotesLWCController.SObjectResult> sObjectLit = new List<KCSMeetingNotesLWCController.SObjectResult>();
        Test.startTest();
        sObjectLit1 = KCSMeetingNotesLWCController.getRelatedRecords(act.Id,'Account','');
        sObjectLit2 =  KCSMeetingNotesLWCController.getRelatedRecords(act.Id,'Contact','Internal');
        sObjectLit3 = KCSMeetingNotesLWCController.getRelatedRecords(act.Id,'Opportunity','');
        KCSMeetingNotesLWCController.fetchActivityRecordId(evt.Id);
        Test.stopTest();
        Assert.isNotNull(sObjectLit1);
        Assert.isNotNull(sObjectLit2);
        Assert.isNotNull(sObjectLit3);
        
    }
    
    @isTest
    static void testgetAttendeesAccount() {
        String resourceContent = '';
        List<KCSMeetingNotesLWCController.SObJectResult> sObjList = new List<KCSMeetingNotesLWCController.SObJectResult>();
        StaticResource sr = [SELECT Body FROM StaticResource WHERE Name = 'KCSOutlookAttendeeToSalesforce'];
        Blob content = sr.Body;
        resourceContent = content.toString();
        sObjList = KCSMeetingNotesLWCController.getAttendeesAccount(resourceContent);
        Assert.areEqual(1,sObjList.size(),'No Account Found');
    }
    
    @isTest
    static void testgetOpenOpportunities() {
        List<KCS_Activity__c> act = [Select id from KCS_Activity__c Where Name = 'test Subject' limit 1];
        List<Opportunity> opptyList = new List<Opportunity>();
        if(!act.isEmpty()){
            opptyList = KCSMeetingNotesLWCController.getOpenOpportunities(act[0].Id);
        }
        Assert.areEqual(1,opptyList.size(),'No opportunity found');
        
    }
    
    @isTest
    static void testOpportunitySave() {
        List<Opportunity> opptyList = new List<Opportunity>();
        String msg;
        opptyList = [Select Id, Name From Opportunity Where Name like '%Test Prod'];
        if(opptyList.Size() > 0)
        opptyList[0].Name = 'Updated';
        KCSMeetingNotesLWCController.updateOpportunities(opptyList);
        msg = KCSMeetingNotesLWCController.hanndleSave(opptyList);
        //Assert.areEqual('Success',msg,'Opportunity not updated');
    }
    
    // START : KS1-3026 Changes
    /**
     * @description Method to test the identifyAndFetchUserDetails method
     */
    @isTest
    static void testIdentifyAndFetchUserDetails() {
        String userEmail = 'testuser@kkr.com.invalid';
        List<User> contactUserList = [SELECT Id, Name FROM User WHERE Email =: userEmail];
        Test.startTest();
        String usrId = KCSMeetingNotesLWCController.identifyAndFetchUserDetails(userEmail);
        System.Assert.areEqual(true, usrId.equals(contactUserList[0].Id), 'Contact exists in the system and the user will be the host of the meeting.');
        Test.stopTest();
    }

    /**
     * @description Method to test the identifyAndFetchUserDetails method
     */
    @isTest
    static void testIdentifyAndFetchDefaultUserDetails() {
        Test.starttest();
        String usrId = KCSMeetingNotesLWCController.identifyAndFetchUserDetails('abc123QWERTY@gmail.com');
        System.Assert.areEqual(true, usrId.equals(UserInfo.getUserId()), 'Logged in user is considered as Host on interaction as there is no internal contact exists with this email address.');
        Test.stopTest();
    }
    // END : KS1-3026 Changes
}