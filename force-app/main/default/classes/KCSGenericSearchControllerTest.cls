@isTest
public class KCSGenericSearchControllerTest {
    @testSetup
    public static void preparedata(){
         User newUser = new User();
        newUser.FirstName = 'Test';
        newUser.LastName = 'User';
        newUser.Username = 'testuse00r@kkr.com.invalid';
        newUser.Email = 'testuser@kkr.com.invalid';
        newUser.Alias = 'kcsuser';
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
        // START : KS1-2151 Changes
        prod.KCS_AKA_Name_s__c = 'Test';
        prod.KCS_Asset_Class__c = 'PE';
        // END : KS1-2151 Changes
        insert prod;
        Opportunity opp = new Opportunity(
            Name = 'Test Opp',
            KCS_Product__c = prod.Id,
            StageName = 'Diligence (40%)',
            AccountId = acc.Id,
            CloseDate = system.today()
        );
        insert opp;
       
        
        List<Event> evtlist = new List<Event>();
        Id cpgRecTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('CPG Contact').getRecordTypeId();
        Id internalRecTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId();
        //these contacts not increasing the coverage
        List<Contact> conlis =  new List<Contact>();
        contact con = new contact(
            RecordtypeId = cpgRecTypeId,
            LastName = 'Test Conn',
            Email = 'testuser@kkr.com.invalid',
            AccountId = acc.Id
        );
        conlis.add(con);
        contact con1 = new contact(
            RecordtypeId = internalRecTypeId,
            LastName = 'Test Conn1',
            Email = 'testt@ga.com',
            AccountId = acc.Id
        );
        conlis.add(con1);
        insert conlis;
        
     
    }
    
     @isTest
    static void testgetResults() {
        
        List<User> usr = [Select Id from User Where Alias = 'kcsuser'];
        Account acc = [Select Id From Account Where Name = 'KKR' Limit 1];
        Contact cnt = [select id From Contact Where LastName = 'Test Conn1' limit 1];
        Opportunity opp = [select id From Opportunity Where AccountId = :acc.Id limit 1];
       // System.RunAs(usr[0]){
        Test.startTest();
        List<KCSGenericSearchController.SObJectResult> sObjList1 = KCSGenericSearchController.getResults('Contact','Name','Test',null,'Internal',null);
        List<KCSGenericSearchController.SObJectResult> sObjList2 = KCSGenericSearchController.getResults('Account','Name','KKR',null,'',null);
        List<KCSGenericSearchController.SObJectResult> sObjList8 = KCSGenericSearchController.getResults('KCS_Fund_Product__c','Name','Test',null,'',null); // KS1-2151 Changes
        List<KCSGenericSearchController.SObJectResult> sObjList3 = KCSGenericSearchController.getCurrentUser(usr[0].Id);
        
         List<KCSGenericSearchController.SObJectResult> sObjList4 = KCSGenericSearchController.getResultsOfRecords(acc.Id);
         List<KCSGenericSearchController.SObJectResult> sObjList5 = KCSGenericSearchController.getResultsOfRecords(cnt.Id);
         List<KCSGenericSearchController.SObJectResult> sObjList6 = KCSGenericSearchController.getResultsOfRecords(opp.Id);
        List<KCSGenericSearchController.SObJectResult> sObjList7 = KCSGenericSearchController.getRelatedProduct(opp.Id);
        String attType = KCSGenericSearchController.getAttendeeType(cnt.id);
        
        String objName = KCSGenericSearchController.getObjectName(acc.Id);
         Test.stopTest();
        Assert.areEqual('Account',objName);
        Assert.areEqual(1,sObjList1.Size());
        Assert.areEqual(1,sObjList2.Size());
        Assert.areEqual(1,sObjList3.Size());
        Assert.areEqual('Internal',attType);
        Assert.areEqual(1,sObjList7.Size());
        }
       
   // }
    
      @isTest
    static void testgetAttendees() {
        String resourceContent = '';
        List<KCSGenericSearchController.SObJectResult> sObjList = new List<KCSGenericSearchController.SObJectResult>();
        StaticResource sr = [SELECT Body FROM StaticResource WHERE Name = 'KCSOutlookAttendeeToSalesforce'];
        Blob content = sr.Body;
        resourceContent = content.toString();
        sObjList = KCSGenericSearchController.getAttendees(resourceContent,'External');
        Assert.areEqual(1,sObjList.size(),'No Attendee found');
    }
    
     @isTest
    static void testPipelineAutoPopulation() {
        List<String> accList = new List<String>();
        List<String> prdtList = new List<String>();
        List<String> oppList = new List<String>();
        List<KCSGenericSearchController.SObJectResult> sObjList = new List<KCSGenericSearchController.SObJectResult>();
        Account acc = [Select Id From Account Where Name = 'KKR' Limit 1];
        accList.add(acc.Id);
        
        KCS_Fund_Product__c pdt = [select id From KCS_Fund_Product__c Where Name = 'Test Prod' limit 1];
        prdtList.add(pdt.Id);
       
        Test.startTest();
        sObjList = KCSGenericSearchController.getAccPrdtRelatedOpp(accList,prdtList,oppList);
        Test.stopTest();
        Assert.areEqual(1,sObjList.size(),'Pipeline not found');
        
        sObjList = new List<KCSGenericSearchController.SObJectResult>();
        Opportunity opp = [select id From Opportunity Where AccountId = :acc.Id limit 1];
        oppList.add(opp.id);
        sObjList = KCSGenericSearchController.removeAccPrdtRelatedOpp(acc.Id,oppList);
        Assert.areEqual(1,sObjList.size(),'Pipeline not found to remove');
    }
      
}