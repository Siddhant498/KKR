@isTest(SeeAllData=false)
public class Test_SearchPortfolioDealsRestResource {
    private static CT_PE__Project__c testDeal;
    @testSetup static void setupData(){
        testDeal = new CT_PE__Project__c(Name='Test Deal1', CT_PE__STATUS__c = 'Portfolio');
        insert testDeal;
    }
    
    private static void reloadData(){
        testDeal = [select id from CT_PE__Project__c where Name = '%Test%' AND  CT_PE__STATUS__c = 'Portfolio' limit 1];
    }
    
    static testMethod void testdoGet() {

    //do request
    RestRequest req = new RestRequest(); 
    RestResponse res = new RestResponse();

    req.requestURI = '/services/apexrest/SearchPortfolioDeals?';  

        req.httpMethod = 'GET';
        req.params.put('query','%Test%');
        req.params.put('limit','10');
        req.params.put('offset','0');
        RestContext.request = req;
        RestContext.response = res;
            
        Test.startTest();
        SearchPortfolioDealsRestResource.doGet();
        Test.stopTest();

        System.debug('>> Response:'+res.responseBody.toString() );
        String testBlob = res.responseBody.toString();
        System.assert(testBlob.contains('Test Deal1'));
    }

}