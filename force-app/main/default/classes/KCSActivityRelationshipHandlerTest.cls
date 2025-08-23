@isTest
public class KCSActivityRelationshipHandlerTest {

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
            Name = 'Test Opp',
            KCS_Product__c = prod.Id,
            StageName = 'Diligence (40%)',
            AccountId = acc.Id,
            CloseDate = system.today()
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
            WhoId = con1.Id, //'0037j000011QSHBAA4'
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
    static void testIntRelationships() {
        list<KCS_Activity__c> actlist = [Select Id From KCS_Activity__c where Name = 'test Subject'];
        Test.startTest();
        KCSActivityRelationshipHandler.RelatedRecordsWrapper wrpr = KCSActivityRelationshipHandler.queryTaskRelationships(actlist[0].Id);
        Test.stopTest();
        Assert.AreEqual(1,wrpr.relatedAccounts.Size());
        Assert.AreEqual(1,wrpr.relatedOpportunities.size());
        Assert.AreEqual(1,wrpr.relatedFundProducts.size());
    }
    
}