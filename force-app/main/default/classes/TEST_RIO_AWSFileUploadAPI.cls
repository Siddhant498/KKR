@isTest
private class TEST_RIO_AWSFileUploadAPI {

     @isTest static void testCallout() {
         
        Account ubs = new Account(Name='UBS Wealth Management');
        ubs.RecordTypeId = [SELECT Id FROM RecordType WHERE sObjectType = 'Account' AND Name = 'CKA' LIMIT 1].Id;
        insert ubs;
         
         CT_PE__Fund__c globalImpactII = new CT_PE__Fund__c(Name ='Global Impact II', Display_Fund_on_Transaction_Loader__c = 'Trades');
        insert globalImpactII;
        
        String fileDataStr = 'Advisor__c,Credit_RM__c,Amount__c,Number_of_Commitments__c,Trade_Date__c,SystemGenerated_Trade_Date__c,Trade_Type__c,Fund__c,Company_Platform__c \n' +
        ',,50000,10,10/25/2023,10/15/2023,Sale,' + globalImpactII.id + ',' +ubs.id + ' \n' +
        ',,50000,09,09/09/2023,09/08/2023,Sale, ahsksls ,' +ubs.id + ' \n' +
        ',,50000,10,05/30/2023,09/20/2023,Sale,,' +ubs.id + ' \n'; 
        ContentVersion testContentVersion = new ContentVersion(); 
        testContentVersion.Title = 'Transaction_Loading_Trades'; 
        testContentVersion.PathOnClient = '/' + testContentVersion.Title + '.csv'; 
        Blob bodyBlob = Blob.valueOf(fileDataStr); 
        testContentVersion.VersionData = bodyBlob; 
        testContentVersion.origin = 'H';
        insert testContentVersion;
         
        Intake_form_files__c objIntakeForm = new Intake_form_files__c();
         objIntakeForm.File_Name__c = 'Del_PermID';
         objIntakeForm.Error__c = 'test';
         objIntakeForm.Response_Code__c = 'test';
         objIntakeForm.Content_Version_Id__c = testContentVersion.id;
         objIntakeForm.File_URL__c ='https://file-upload-api-non-prod-bucket-poc.s3.us-east-1.amazonaws.com/a6S7c000003tpBEEAY/Capture.png?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Content-Sha256=UNSIGNED-PAYLOAD&X-Amz-Credential=ASIASHKWXJZXZEW4V6T5%2F20240502%2Fus-east-1%2Fs3%2Faws4_request&X-Amz-Date=20240502T202119Z&X-Amz-Expires=3600&X-Amz-Security-Token=IQoJb3JpZ2luX2VjEA0aCXVzLWVhc3QtMSJGMEQCIC1UEO5DGWf1%2FIDcIYHSJGCV1tLFseOeGy1ruVAyzb22AiBhvGNjSuX8wdi6%2FXL27NVhhmceUrjk8UBbMmq8XbCtQCqRAwhlEAAaDDE1MzE5MDA5MjM5OSIMVmw30wVnTdrHxkD%2BKu4Cy4EIKxg9R8Yt4VZjzjOY59hKfiVls21ts70ugM0WWuZ2CL2hpKrLdWqrgwuuMW4B70SDF9pBpP9tPSQhqH2%2FnvUOAxuadqGcNIYOnR9mz71GTWpbkGfWbpl3ms%2BzERnoECR4NzXdR%2BJmqEbPRKmX%2BllWPELfnn%2BVQjeQmkRTlOEG%2FAwWN1gFFpvCEY%2B3aJRhgvB7bftYAT6L5kCweIk%2Bh%2F73swEOL3CQiHqr6gPzbmmWGg%2FtZyH1oPGZtMISqtE2AMNbQkDZP8QTwqgbSVDfF4FaAGDF2BtFJ1f5Xmpwy4I2020mUuSGh20VY9sGFxgyTmBoQf8ZeXHzDZqUylAhg6sdS938%2ByAD3nPiaCu6uRLl9ieOTPrAPm6SCnw3m4TyoDJtPbfrXblHoB3Qo%2Bi3QndSc%2FX83UmNUdllSebDC3PQWx1HlWm6DsvyAucCm9LDcKGRGGEWfHJEvjOztwsLfzbuNV0LS4u86Byn4w8PML7rz7EGOp4BlnY12OT4b52ao4vhcG09Dk0TYLvK7Whpii%2BIz68pLhOXL60s6MTeM9pjWpky3SaPTWW3OFdk6bEgv4LhbeQvYD0IKY7DmJpRPoEIM%2Bzq5whggNLmR0NsUuhS1HGpFLZcbPEO8QcEEx1VMyjsyhNcFwRJjsJC9wvdiAdyKhW09f5Lx5ehS6kKNEjv9RV08swnOM%2FxXlKbTFkqylLUdaA%3D&X-Amz-Signature=3c40ae9972c67afd8a596e4b5ff87b5e447d1433a4964037792a47dcf50bebc3&X-Amz-SignedHeaders=host&x-id=GetObject' ;
         objIntakeForm.File_Type__c = 'png';
         objIntakeForm.File_URL_Error__c  = 'test';  
         objIntakeForm.Name = 'test';
         insert objIntakeForm;
         

         HttpResponse mockResponse = new HttpResponse();
         mockResponse.setBody('{ "FundInvestornamesamelist.xlsx": "testFileName"},"files": "testResponse", "access_token":"12345"}');
         mockResponse.setStatusCode(200);
         //mockResponse.setHeader('Content-Type', 'application/json');     
         Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(mockResponse));
        List<String> fileNames = new List<String>();
         for(Intake_form_files__c iff : [Select id,File_Name__c,File_Type__c from Intake_form_files__c]) {
            fileNames.add(iff.Id+'/'+iff.File_Name__c+'.'+iff.File_Type__c);
        }
         
        // File_Upload_Details__c objFileUploadDet = new File_Upload_Details__c(Name = 'AWS File Upload Token',Access_Token__c ='testAccessToken');
        // insert objFileUploadDet;
         Test.startTest();
         /*AWSFileUploadAPI.getTokenFromCS();
         AWSFileUploadAPI.updateTokeninCS('testAccessToken');*/
         Test.setMock(HttpCalloutMock.class, new FileUploadMock());
         //RIO_AWSFileUploadAPI.uploadFile();
         Map<String,Object> ss=RIO_AWSFileUploadAPI.toGetFileURL(fileNames);
       
         Test.stopTest();
     }
     
       @isTest static void testCallout_Neg() {
         
        Account ubs = new Account(Name='UBS Wealth Management');
        ubs.RecordTypeId = [SELECT Id FROM RecordType WHERE sObjectType = 'Account' AND Name = 'CKA' LIMIT 1].Id;
        insert ubs;
         
         CT_PE__Fund__c globalImpactII = new CT_PE__Fund__c(Name ='Global Impact II', Display_Fund_on_Transaction_Loader__c = 'Trades');
        insert globalImpactII;
        
        String fileDataStr = 'Advisor__c,Credit_RM__c,Amount__c,Number_of_Commitments__c,Trade_Date__c,SystemGenerated_Trade_Date__c,Trade_Type__c,Fund__c,Company_Platform__c \n' +
        ',,50000,10,10/25/2023,10/15/2023,Sale,' + globalImpactII.id + ',' +ubs.id + ' \n' +
        ',,50000,09,09/09/2023,09/08/2023,Sale, ahsksls ,' +ubs.id + ' \n' +
        ',,50000,10,05/30/2023,09/20/2023,Sale,,' +ubs.id + ' \n'; 
        ContentVersion testContentVersion = new ContentVersion(); 
        testContentVersion.Title = 'Transaction_Loading_Trades'; 
        testContentVersion.PathOnClient = '/' + testContentVersion.Title + '.csv'; 
        Blob bodyBlob = Blob.valueOf(fileDataStr); 
        testContentVersion.VersionData = bodyBlob; 
        testContentVersion.origin = 'H';
        insert testContentVersion;
         
        Intake_form_files__c objIntakeForm = new Intake_form_files__c();
         objIntakeForm.File_Name__c = 'Del_PermID';
         objIntakeForm.Error__c = 'test';
         objIntakeForm.Response_Code__c = 'test';
         objIntakeForm.Content_Version_Id__c = testContentVersion.id;
         objIntakeForm.File_URL__c ='https://file-upload-api-non-prod-bucket-poc.s3.us-east-1.amazonaws.com/a6S7c000003tpBEEAY/Capture.png?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Content-Sha256=UNSIGNED-PAYLOAD&X-Amz-Credential=ASIASHKWXJZXZEW4V6T5%2F20240502%2Fus-east-1%2Fs3%2Faws4_request&X-Amz-Date=20240502T202119Z&X-Amz-Expires=3600&X-Amz-Security-Token=IQoJb3JpZ2luX2VjEA0aCXVzLWVhc3QtMSJGMEQCIC1UEO5DGWf1%2FIDcIYHSJGCV1tLFseOeGy1ruVAyzb22AiBhvGNjSuX8wdi6%2FXL27NVhhmceUrjk8UBbMmq8XbCtQCqRAwhlEAAaDDE1MzE5MDA5MjM5OSIMVmw30wVnTdrHxkD%2BKu4Cy4EIKxg9R8Yt4VZjzjOY59hKfiVls21ts70ugM0WWuZ2CL2hpKrLdWqrgwuuMW4B70SDF9pBpP9tPSQhqH2%2FnvUOAxuadqGcNIYOnR9mz71GTWpbkGfWbpl3ms%2BzERnoECR4NzXdR%2BJmqEbPRKmX%2BllWPELfnn%2BVQjeQmkRTlOEG%2FAwWN1gFFpvCEY%2B3aJRhgvB7bftYAT6L5kCweIk%2Bh%2F73swEOL3CQiHqr6gPzbmmWGg%2FtZyH1oPGZtMISqtE2AMNbQkDZP8QTwqgbSVDfF4FaAGDF2BtFJ1f5Xmpwy4I2020mUuSGh20VY9sGFxgyTmBoQf8ZeXHzDZqUylAhg6sdS938%2ByAD3nPiaCu6uRLl9ieOTPrAPm6SCnw3m4TyoDJtPbfrXblHoB3Qo%2Bi3QndSc%2FX83UmNUdllSebDC3PQWx1HlWm6DsvyAucCm9LDcKGRGGEWfHJEvjOztwsLfzbuNV0LS4u86Byn4w8PML7rz7EGOp4BlnY12OT4b52ao4vhcG09Dk0TYLvK7Whpii%2BIz68pLhOXL60s6MTeM9pjWpky3SaPTWW3OFdk6bEgv4LhbeQvYD0IKY7DmJpRPoEIM%2Bzq5whggNLmR0NsUuhS1HGpFLZcbPEO8QcEEx1VMyjsyhNcFwRJjsJC9wvdiAdyKhW09f5Lx5ehS6kKNEjv9RV08swnOM%2FxXlKbTFkqylLUdaA%3D&X-Amz-Signature=3c40ae9972c67afd8a596e4b5ff87b5e447d1433a4964037792a47dcf50bebc3&X-Amz-SignedHeaders=host&x-id=GetObject' ;
         objIntakeForm.File_Type__c = 'png';
         objIntakeForm.File_URL_Error__c  = 'test';  
         objIntakeForm.Name = 'test';
         insert objIntakeForm;
        List<String> fileNames = new List<String>();
         for(Intake_form_files__c iff : [Select id,File_Name__c,File_Type__c from Intake_form_files__c]) {
            fileNames.add(iff.Id+'/'+iff.File_Name__c+'.'+iff.File_Type__c);
        }
         
        // File_Upload_Details__c objFileUploadDet = new File_Upload_Details__c(Name = 'AWS File Upload Token',Access_Token__c ='testAccessToken');
        // insert objFileUploadDet;
         Test.startTest();
         /*AWSFileUploadAPI.getTokenFromCS();
         AWSFileUploadAPI.updateTokeninCS('testAccessToken');*/
         Test.setMock(HttpCalloutMock.class, new FileUploadMockNeg());
         //RIO_AWSFileUploadAPI.uploadFile();
         Map<String,Object> ss=RIO_AWSFileUploadAPI.toGetFileURL(fileNames);
       
         Test.stopTest();
     }
    public class FileUploadMock implements HttpCalloutMock{
    public HttpResponse respond(HttpRequest req){
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type','application/json');
        if (req.getEndpoint().contains('amazonaws.com/prod/poc')) {
            res.setBody('{"access_token":"12345", "FundInvestornamesamelist.xlsx":"test"}');
            res.setStatusCode(200);  
        } else {
            res.setBody('{"access_token":"12345"}');
            res.setStatusCode(200);
        }
        return res;
    }
}
     public class FileUploadMockNeg implements HttpCalloutMock{
    public HttpResponse respond(HttpRequest req){
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type','application/json');
        if (req.getEndpoint().contains('amazonaws.com/prod/poc')) {
            res.setBody('{"accesstoken":"12345", "FundInvestornamesamelist.xlsx":"test"}');
            res.setStatusCode(300);  
        } else {
            res.setBody('{"accesstoken":"12345"}');
            res.setStatusCode(300);
        }
        return res;
    }
}
 private class MockHttpResponseGenerator implements HttpCalloutMock {
        private HttpResponse response;
        public MockHttpResponseGenerator(HttpResponse response) {
            this.response = response;
        }
        public HttpResponse respond(HttpRequest req) {
            return response;
        }
    }
}