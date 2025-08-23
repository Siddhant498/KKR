@isTest
private class Test_RIO_PerseusContactUpdateAPI {
    private static String getCKARecordTypeID() {
        return [SELECT Id FROM RecordType WHERE SobjectType = 'Account' AND Name = 'CKA' LIMIT 1].Id;
    }
    static testMethod void testCreateUpdateChangeRequest(){
        
          Account loserAccount = new Account(
                    RecordTypeId = getCKARecordTypeID(),
                    Name = 'HUGE LOSER',
                    Type = 'Investment Bank',
                    Website = 'www.loser.org/mif/',
                    CurrencyIsoCode = 'USD',
                    CT_PE__Data_Governance_Status__c = 'New',
                    CT_PE__Migration_Source__c = 'KKR_RIO',
                    Company_Id__c = '12345');
            insert loserAccount;
        
        Contact objCon = new Contact(LastName = 'TestContact',Contact_Id__c = '12345',AccountId = loserAccount.Id);
        insert objCon;
        
        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        
        RIO_PerseusContactUpdateAPI.PostRequestBody requestBody = new RIO_PerseusContactUpdateAPI.PostRequestBody();
        requestBody.secondaryPhone = 'testPhone';
        
        
        request.requestUri ='/services/apexrest/api/Account/12345';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueOf(JSON.serialize(requestBody));
      
        RestContext.request = request;
        RestContext.response = response;
        
        Test.startTest();
        RIO_PerseusContactUpdateAPI.CreateUpdateChangeRequest();
        Test.stopTest();
    }
	static testMethod void testCreateUpdateChangeRequest_1(){
        
        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        
        RIO_PerseusContactUpdateAPI.PostRequestBody requestBody = new RIO_PerseusContactUpdateAPI.PostRequestBody();
        requestBody.secondaryPhone = 'testPhone';
        request.requestUri ='/services/apexrest/api/Account';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueOf(JSON.serialize(requestBody));
      
        RestContext.request = request;
        RestContext.response = response;
        
        Test.startTest();
        RIO_PerseusContactUpdateAPI.CreateUpdateChangeRequest();
        Test.stopTest();
    }
    static testMethod void testCreateUpdateChangeRequest_2(){
        
        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        
        RIO_PerseusContactUpdateAPI.PostRequestBody requestBody = new RIO_PerseusContactUpdateAPI.PostRequestBody();
        requestBody.secondaryPhone = null;
        request.requestUri = '/';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueOf(JSON.serialize(requestBody));
      
        RestContext.request = request;
        RestContext.response = response;
        
        Test.startTest();
        RIO_PerseusContactUpdateAPI.CreateUpdateChangeRequest();
        Test.stopTest();
    }
}