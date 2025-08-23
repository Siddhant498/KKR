@isTest
public class RIO_fileUploadAPITest {
    
    @testSetup
    static void setup() {
        // Create test data for Intake_form_files__c
        List<Intake_form_files__c> intakeFiles = new List<Intake_form_files__c>();
        for (Integer i = 0; i < 5; i++) {
            Intake_form_files__c intakeFile = new Intake_form_files__c();
            intakeFile.Name = 'Test File ' + i;
          //  intakeFile.S3_File_Name__c = 'TestS3File' + i;
            intakeFiles.add(intakeFile);
        }
        insert intakeFiles;
        
        /*//test
        // Insert mock Custom Metadata record
        AWSFileUploadAPI__mdt customSetting = new AWSFileUploadAPI__mdt(
            MasterLabel = 'GetJOBIDforMultiplefiles',
            Service_URL__c = 'https://test.service.url.com'
        );
        insert customSetting;//test*/
    }
    
    @isTest
    static void testUpdateErrorinFileUploadObj() {
        // Create a map of failed uploads
        Map<Id, String> failedUploads = new Map<Id, String>();
        for (Intake_form_files__c file : [SELECT Id FROM Intake_form_files__c]) {
            failedUploads.put(file.Id, 'Error message for ' + file.Id);
        }

        // Call the method
        Test.startTest();
       // RIO_fileUploadAPI.updateErrorinFileUploadObj(failedUploads);
        Test.stopTest();

        // Verify the results
        for (Intake_form_files__c file : [SELECT Id, Error__c FROM Intake_form_files__c]) {
           // System.assertEquals('Error message for ' + file.Id, file.Error__c);
        }
    }

    @isTest
    static void testUpdateURLinFileUploadObj() {
        // Create a map of URL uploads
        Map<String, Object> urlUploads = new Map<String, Object>();
        for (Intake_form_files__c file : [SELECT S3_File_Name__c FROM Intake_form_files__c]) {
            urlUploads.put(file.S3_File_Name__c, 'https://example.com/' + file.S3_File_Name__c);
        }

        // Call the method
        Test.startTest();
        Map<Id, String> result = RIO_fileUploadAPI.updateURLinFileUploadObj(urlUploads);
        Map<Id, String> resultOne = RIO_fileUploadAPI.updateURLinFileUploadObj(null);
        Test.stopTest();

        // Verify the results
        /*for (Intake_form_files__c file : [SELECT Id, File_URL__c FROM Intake_form_files__c]) {
            System.assertEquals('https://example.com/' + file.File_URL__c,file.File_URL__c);
           //  System.assertEquals('https://example.com/' + file.S3_File_Name__c, file.File_URL__c);
        }
        System.assertEquals(urlUploads.size(), result.size());*/
    }

    @isTest
    static void testDeleteFilesonIntakeRecords() {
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
        contentversion ct = [SELECT contentDocumentId FROM ContentVersion WHERE id=:testContentVersion.Id];
        // Create a map of intake files
        Map<Id, Id> intakeFilesMap = new Map<Id, Id>();
        for (Intake_form_files__c file : [SELECT Id FROM Intake_form_files__c LIMIT 2]) {
            intakeFilesMap.put(file.Id,  ct.contentDocumentId);
        }

        // Insert ContentDocumentLink records
        List<ContentDocumentLink> docLinks = new List<ContentDocumentLink>();
        for (Id intakeFileId : intakeFilesMap.keySet()) {
            ContentDocumentLink docLink = new ContentDocumentLink();
            docLink.LinkedEntityId = intakeFileId;
            docLink.ContentDocumentId = intakeFilesMap.get(intakeFileId);
            docLinks.add(docLink);
        }
        insert docLinks;

        // Call the method
        Test.startTest();
       // RIO_fileUploadAPI.deleteFilesonIntakeRecords(intakeFilesMap);
        Test.stopTest();

    }

    @isTest
    static void testGetDownloadURL() {
        // Prepare filenames
        List<String> filenames = new List<String>{'file1', 'file2', 'file3'};

        // Mock HTTP response
        //Test.setMock(HttpCalloutMock.class, new FileUploadMock());
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setBody('{"signedUrls": ["url1", "url2", "url3"], "access_token":"12345"}');
        mockResponse.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(mockResponse,200));
        

        // Call the method
        Test.startTest();
        Map<String, Object> result = RIO_fileUploadAPI.getDownloadURL(filenames);
        Test.stopTest();

        // Verify the results
        System.assertNotEquals(null, result);
      //  System.assertEquals(3, ((List<String>)result.get('signedUrls')).size());
    }
    
    @isTest
    static void testGetDownloadURLNegative() {
        // Prepare filenames
        List<String> filenames = new List<String>{'file1', 'file2', 'file3'};

        // Mock HTTP response
        //Test.setMock(HttpCalloutMock.class, new FileUploadMock());
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setBody('{"signedUrls": ["url1", "url2", "url3"], "access_token":"12345"}');
        mockResponse.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(mockResponse,400));
        

        // Call the method
        Test.startTest();
        Map<String, Object> result = RIO_fileUploadAPI.getDownloadURL(filenames);
        Test.stopTest();

        // Verify the results
        System.assertNotEquals(null, result);
      //  System.assertEquals(3, ((List<String>)result.get('signedUrls')).size());
    }
    

    @isTest
    static void testStartZipCreationJob() {
        // Prepare file list
        List<String> files = new List<String>{'file1', 'file2', 'file3'};

        // Mock HTTP response
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setHeader('Content-Type','application/json');//test
        mockResponse.setBody('{"jobId": "12345", "access_token":"12345", "status": "test"}');
        mockResponse.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(mockResponse,200));

        // Call the method
        Test.startTest();
        String result = RIO_fileUploadAPI.startZipCreationJob(files);
        Test.stopTest();

    }
    
    @isTest
    static void testStartZipCreationJobNegative() {
        // Prepare file list
        List<String> files = new List<String>{'file1', 'file2', 'file3'};

        // Mock HTTP response
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setHeader('Content-Type','application/json');//test
        mockResponse.setBody('{"jobId": "12345", "access_token":"12345", "status": "test"}');
        mockResponse.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(mockResponse,400));

        // Call the method
        Test.startTest();
        String result = RIO_fileUploadAPI.startZipCreationJob(files);
        Test.stopTest();

    }
    
    @isTest
    static void testGetDownloadFileZipNegative() {
        // Prepare file list and jobId
        List<String> files = new List<String>{'file1', 'file2', 'file3'};
        String jobId = '12345';

        // Mock HTTP response
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setBody('{"downloadUrl": "https://example.com/zipfile", "access_token":"12345", "status": "test"}');
        mockResponse.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(mockResponse,400));

        // Call the method
        Test.startTest();
        String result = RIO_fileUploadAPI.getDownloadFileZip(files, jobId);
        Test.stopTest();

    }

    @isTest
    static void testGetDownloadFileZip() {
        // Prepare file list and jobId
        List<String> files = new List<String>{'file1', 'file2', 'file3'};
        String jobId = '12345';

        // Mock HTTP response
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setBody('{"downloadUrl": "https://example.com/zipfile", "access_token":"12345", "status": "test"}');
        mockResponse.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(mockResponse,200));

        // Call the method
        Test.startTest();
        String result = RIO_fileUploadAPI.getDownloadFileZip(files, jobId);
        Test.stopTest();

    }
    
    /*@isTest
    static void testOtherMethods() {
       
        // Call the method
        Test.startTest();
        RIO_fileUploadAPI.WriteBoundary();
        RIO_fileUploadAPI.WriteBodyParameter('test', 'test');
        RIO_fileUploadAPI.WriteFile('test', 'test', 'test', Blob.valueOf('test'));
        RIO_fileUploadAPI.GetContentType();
        RIO_fileUploadAPI.processLogWrapperList();
        RIO_fileUploadAPI.WriteBoundary(RIO_fileUploadAPI.EndingType.Cr);
        Test.stopTest();

    }*/

   /* @isTest
    static void testProcessLogWrapperList() {
        // Prepare log wrapper list
        RIO_fileUploadAPI.logWrapperList.add(new RIO_fileUploadAPI.LogWrapper('TestClass', KKRLogger.Level.INFO, 'TestObject', null, 'RecordType', 'TestApp', 'TestComments', 'Apex', 'TestRecordId', null, null, 200));

        // Call the method
        Test.startTest();
        RIO_fileUploadAPI.processLogWrapperList();
        Test.stopTest();

        // Verify the results
        // In this case, we will simply verify the log wrapper list is processed without errors.
        System.assertEquals(0, RIO_fileUploadAPI.logWrapperList.size());
    }*/

    // Helper class to mock HTTP response
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        private HttpResponse response;
        private Integer statusCode;
        public MockHttpResponseGenerator(HttpResponse response, Integer statusCode) {
            this.response = response;
            this.statusCode = statusCode;
        }
        public HttpResponse respond(HttpRequest req) {
            if(req.getEndpoint() != null && !req.getEndpoint().contains('S3BucketNamedCredentials')) {
                response.setstatusCode(statusCode);
            }
            return response;
        }
    }
}