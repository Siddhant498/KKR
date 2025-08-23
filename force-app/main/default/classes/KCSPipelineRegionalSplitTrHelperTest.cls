/* Bhargava V created for ks1-3000 Feb-17-2025.

KCS_PipelineRegionalSplitTrigger
KCS_PipelineRegTrgHandler
KCSPipelineRegionalSplitTrHelper

  */
@isTest
public class KCSPipelineRegionalSplitTrHelperTest {
    
     @TestSetup
    public static void testData() {
         RecordType opptyRecordType = [select Id from RecordType where SobjectType='Opportunity' and Name='Investor'];
      
        Opportunity testOpp = new Opportunity(Name = 'Test OPP',RecordTypeId=opptyRecordType.id, StageName = 'Prospecting', CloseDate = Date.today());
        insert testOpp;

        Opportunity testOpp2 = new Opportunity(Name = 'Test OPP2',RecordTypeId=opptyRecordType.id, StageName = 'Prospecting', CloseDate = Date.today());
        insert testOpp2;
        
        List<Pipeline_Regional_Split__c> terSplitList = new List<Pipeline_Regional_Split__c>();

        // Calling TestDataFactory class method for creating a territory split record
        TestDataFactory.createTerritorySplit(testOpp , 'DPT', 'DPT', True);
        TestDataFactory.createTerritorySplit(testOpp , 'US FC', 'US - FC', True);
        
        
        TestDataFactory.createTerritorySplit(testOpp2 , 'DPT', 'DPT', True);
        TestDataFactory.createTerritorySplit(testOpp2 , 'US FC', 'US - FC', True);
          //  testOpp.KCS_Territory__c = 'DPT;US - FC';
           // update testOpp;
       
    }
        @isTest
    public static void testaddcreateTersplit() {
        
            // Call the method to test
             Profile KCSRMprofile = [SELECT Id FROM Profile WHERE Name = 'KCS-RM'];
        UserRole userRole = [SELECT Id, Name FROM UserRole WHERE DeveloperName = 'Private_Wealth'];
        User kcsrmtestingUser = new User(
                Username = 'kcsrmuser001@kkr.com.invalid',
                LastName = 'kcsrmuser',
                FirstName = 'CT00',
                Email = 'kcsrmuser001@kkr.com.invalid',
                Alias = 'kcsrm001',
                IsActive = true,
                TimeZoneSidKey = 'Europe/London',
                UserRoleId = userRole.Id,
                EmailEncodingKey = 'ISO-8859-1',
                DefaultCurrencyIsoCode = 'USD',
                CurrencyIsoCode = 'USD',
                ProfileId = KCSRMprofile.Id,
                LanguageLocaleKey = 'en_US',
                LocaleSidKey = 'en_US'
               );
        insert kcsrmtestingUser;
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE PermissionSet.Name = 'Contact_Merge' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment(PermissionSetId = ps.Id, AssigneeId = kcsrmtestingUser.Id);
        insert psa;
             user userkcsrm = [SELECT Id, Name FROM User WHERE Username = 'kcsrmuser001@kkr.com.invalid'];
            System.runAs(userkcsrm) {
                Test.startTest();
                RecordType kcsRecordType = [select Id from RecordType where SobjectType='Opportunity' and Name='Investor'];
                Opportunity testOpp3 = new Opportunity(Name = 'Test OPP3',RecordTypeId=kcsRecordType.id, StageName = 'Prospecting', CloseDate = Date.today());
                insert testOpp3;
                
                Pipeline_Regional_Split__c terSplit = new Pipeline_Regional_Split__c();
                terSplit.Pipeline__c = testOpp3.Id;
                terSplit.Sales_Channel__c = 'DPT';
                terSplit.Territory__c = 'DPT';
                
                insert terSplit;
                
                 Pipeline_Regional_Split__c terSplit1 = new Pipeline_Regional_Split__c();
                terSplit1.Pipeline__c = testOpp3.Id;
                terSplit1.Sales_Channel__c = 'US FC';
                terSplit1.Territory__c = 'US - FC';
                // testOpp.KCS_Territory__c = 'DPT;US - FC';
                insert terSplit1;
                
                Test.stopTest();
                
                opportunity opp =[select id,KCS_Territory__c,KCS_Credited_Sales_Channel__c from Opportunity where name ='Test OPP3' and KCS_Territory__c!= null LIMIT 1];
                
                System.assertEquals('US - FC;DPT', opp.KCS_Territory__c, 'Territory get updated');  
                System.assertEquals('DPT;US FC', opp.KCS_Credited_Sales_Channel__c, 'Territory get updated');  
            }
    
    }
        @isTest
    public static void testdeleteTersplit() {
        opportunity opprec1 =[select id,KCS_Territory__c,KCS_Credited_Sales_Channel__c from Opportunity where name ='Test OPP' and KCS_Territory__c!= null LIMIT 1];
        
        Pipeline_Regional_Split__c ptrr =[select id from Pipeline_Regional_Split__c where Pipeline__c=:opprec1.id and  Territory__c = 'DPT'];

            // Call the method to test
        Test.startTest();
   
            delete ptrr;
        
        Test.stopTest();

          opportunity opp =[select id,KCS_Territory__c,KCS_Credited_Sales_Channel__c from Opportunity where name ='Test OPP'  LIMIT 1];
       
        System.assertEquals('US - FC', opp.KCS_Territory__c, 'Territory get updated');
        System.assertEquals('US FC', opp.KCS_Credited_Sales_Channel__c, 'Sales Channel get updated');  
       
    
    }

      @isTest
     public static void testdeleteTersplitAll() {
         RecordType opptyRecordType = [select Id from RecordType where SobjectType='Opportunity' and Name='Investor'];
         
         Opportunity testOppdeleteall = new Opportunity(Name = 'Test OPPAll',RecordTypeId=opptyRecordType.id, StageName = 'Prospecting', CloseDate = Date.today());
         insert testOppdeleteall;

          opportunity oppall =[select id,KCS_Territory__c from Opportunity where name ='Test OPPall'  LIMIT 1];
       
         System.assertEquals(null, oppall.KCS_Territory__c, 'KCS Territory is null');  
       
    
    }

}