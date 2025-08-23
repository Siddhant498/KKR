/*********************************************************************************************
 * @description       : test class for GenericRestResource
 * @created by Mahesh Dbariya  Mahesh.Dobariya@consultant.kkr.com    Plus-1662    03-17-2024
 * Modifications Log
 * Date         Modified by                               Modification
 * 03-21-2024   mahesh.dobariya@consultant.kkr.com   -    Plus-1662
 * 04-15-2024   mahesh.dobariya@consultant.kkr.com   -    Plus-1922
 */

@isTest
public class GenericRestResourceTest {
    @testSetup static void testDataFactory() {
    
    }

	@isTest public static void testGetContactByEmail() {
        Account acc = new account();
        acc.Name = 'LastNameAcc1';
        acc.CPGC_Institution_Type__c = '106218';
        acc.GWS_Account__c = 'IBD';
        insert acc;
        
        Contact con1 = new Contact();
        con1.LastName='LNtest1111';
        con1.CT_PE__Email_3__c='invalid@invalid.invalid11';
        con1.CPG_Type__c = 'Financial Advisor';
        con1.AccountId = acc.id;
        insert con1;
        String userEmail = 'invalid@invalid.invalid11';
        List<Contact> con = [SELECT Id,CT_PE__Email_3__c FROM Contact WHERE CT_PE__Email_3__c = :userEmail];
        // Set up a test request
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestUri = URL.getOrgDomainURL().toExternalForm() +'/services/apexrest/GenericGetRestResource';
        req.httpMethod = 'GET';
        req.addParameter('contactIdentifier', con[0].CT_PE__Email_3__c);
        req.addParameter('leadSource', 'contactVerify');
        RestContext.request = req;
        RestContext.response = res;
        // Call the method to test
        Test.startTest();
            GenericRestResource.doGet();
        	System.assertEquals(200, res.statusCode);
       
        	req.addParameter('contactIdentifier', con[0].Id);
        	GenericRestResource.doGet();
        	System.assertEquals(200, res.statusCode);
        
        	req.addParameter('contactIdentifier', 'invalid@invalid.invalid111');
        	GenericRestResource.doGet();
        	System.assertEquals(401, res.statusCode);
       
        	req.addParameter('contactIdentifier', +'0037c00001Ftey123R');
        	GenericRestResource.doGet();
        	System.assertEquals(401, res.statusCode);
       
            req.addParameter('leadSource', 'contactVerify1');
        	GenericRestResource.doGet();
        	System.assertEquals(400, res.statusCode);
	
        Test.stopTest();
        
        
    }
}