@isTest(SeeAllData=false)
public class TEST_DealRestResource {
    private static Account testAccount;
    private static CT_PE__Project__c testProject;
    @testSetup static void setupData(){
        testAccount = new Account(Name='Test Account');
        insert testAccount;

        testProject = new CT_PE__Project__c(
                Name = 'Test Project',
                CT_PE__Account__c = testAccount.Id
        );
        insert testProject;
    }
    
    private static void reloadData(){
        testProject = [select id from CT_PE__Project__c where Name = 'Test Project' limit 1];
    }
    
    static testMethod void testdoGet(){
        reloadData();
        String id = testProject.Id;
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/Deal/' + testProject.Id;
        req.httpMethod = 'GET';
        RestContext.request = req;
        RestContext.response = res;
                System.debug('Log' + testProject.Id);

        Test.startTest();
        DealRestResource.doGet();
        Test.stopTest();
        
        
        System.debug('Log' );
        String testBlob = res.responseBody.toString();
        
        System.assert(testBlob.contains('Test Project'));
    }
}