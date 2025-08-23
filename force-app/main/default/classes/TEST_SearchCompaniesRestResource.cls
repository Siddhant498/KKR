@isTest
public class TEST_SearchCompaniesRestResource {
    private static Account testAccount;
    @testSetup static void setupData(){
        testAccount = new Account(Name='Test Account1', RecordTypeId='0121H000001NDOrQAO');
        insert testAccount;
    }
    
    static testMethod void testdoGet() {

    //do request
    RestRequest req = new RestRequest(); 
    RestResponse res = new RestResponse();

    req.requestURI = '/services/apexrest/SearchCompanies?';  

        req.httpMethod = 'GET';
        req.params.put('query','%Test Account1%');
        req.params.put('limit','10');
        req.params.put('offset','0');
        RestContext.request = req;
        RestContext.response = res;
            
        Test.startTest();
        SearchCompaniesRestResource.doGet();
        Test.stopTest();

        System.debug('>> Response:'+res.responseBody.toString() );
        String testBlob = res.responseBody.toString();
        System.assert(testBlob.contains('Test Account1'));
    }

}