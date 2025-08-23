@isTest
public class TEST_REST_REC_Deals {
    static testMethod void test_getDeals(){
        Id dealRecordType = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Real Estate Credit - Direct Lending').getRecordTypeId();
        Account company = new Account(Name='TestAccount');
        insert company;
        CT_PE__Project__c deal = new CT_PE__Project__c();
        deal.REC_Status__c = '2. Quoted / Term Sheet';
        deal.RecordtypeId = dealRecordType;
        deal.Name = 'TestDeal';
        deal.BU__c = 'Real Estate Credit';
        deal.IP_REC__c = 'No';
        deal.Grossed_Book_Yield__c = 1;
        deal.Sponsor_Key_Person__c = 'Michelle M';
        deal.As_Is_LTV__c = 11.2;
        deal.CD_REC__c = System.today();
        deal.Industry_Team__c = 'Real Estate';
        deal.IT_REC__c = 'Stabilized Senior Loan';
        deal.Senior_LIBOR_Floor__c = 11.2;
        deal.CT_PE__Account__c = company.Id;
        insert deal;
        Id dealRecordType2 = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Real Estate Credit - Direct Lending').getRecordTypeId();
        Account company2 = new Account(Name='TestAccount');
        insert company2;
        CT_PE__Project__c deal2 = new CT_PE__Project__c();
        deal2.REC_Status__c = '2. Quoted / Term Sheet';
        deal2.RecordtypeId = dealRecordType;
        deal2.Name = 'TestDeal';
        deal2.BU__c = 'Real Estate Credit';
        deal2.IP_REC__c = 'No';
        deal2.Sponsor_Key_Person__c = 'Michelle M';
        deal2.As_Is_LTV__c = 11.2;
        deal2.Senior_LIBOR_Floor__c = 11.2;
        deal2.Grossed_Book_Yield__c = 1;
        deal2.CD_REC__c = System.today();
        deal2.Industry_Team__c = 'Real Estate';
        deal2.IT_REC__c = 'Stabilized Senior Loan';
        deal2.CT_PE__Account__c = company.Id;
        insert deal2;
        
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        String instanceUrl = System.Url.getSalesforceBaseUrl().toExternalForm();
        
        req.requestURI = instanceUrl+'services/apexrest/REC_Deals/';
        
        req.addHeader('Content-Type', 'application/json');
        req.httpMethod = 'GET';
        req.requestBody = Blob.valueof('{}');
        req.addParameter('RECType', 'Loan,Security,Shadow');
		req.addParameter('statusNames', 'Circled,Quoted+TermSheet,Active,Preview,Shadow,Portfolio,Ex-Portfolio');
        
        RestContext.request = req;
    	RestContext.response= res;
        
        Test.startTest();
        List<CT_PE__Project__c> deals = REST_REC_Deals.getDeals();
        System.debug('how many deals in list? == '+deals.size());
        Test.stopTest();
        
        System.assert(deals.size()>0);
        System.assertEquals(2, deals.size());
    }
}