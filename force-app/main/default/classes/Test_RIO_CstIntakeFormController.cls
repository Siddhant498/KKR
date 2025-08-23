@IsTest
private class Test_RIO_CstIntakeFormController {
    @TestSetup
    private static void DataSetUp(){
        
       
        List<Account> lstOfAccounts = new List<Account>();
        Account objAccount = new Account(Name='KKR', CKA_ID__c='1');
        lstOfAccounts.add(objAccount);
        insert lstOfAccounts;

        List<Contact> lstOfContacts = new List<Contact>();
        Id contRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId();
        Id intakeFormRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Intake Form').getRecordTypeId();
        Contact objContact = new Contact(FirstName='Test', LastName='Contact 1', AccountId=objAccount.Id, Deleted__c=false, Archived__c=false,recordTypeId = contRecordTypeId, email='test@gmail.com');
        lstOfContacts.add(objContact);
        Contact objContactOne = new Contact(FirstName='Test', LastName='Contact 2', AccountId=objAccount.Id, Deleted__c=false, Archived__c=false,recordTypeId = contRecordTypeId);
        lstOfContacts.add(objContactOne);
        insert lstOfContacts;
        
         Case caseObj1 = new Case(AccountId=objAccount.Id);
         caseObj1.Email__c = 'test@email1.com';
         insert caseobj1;

        Case caseObj = new Case(AccountId=objAccount.Id);
        caseObj.recordtypeId = intakeFormRecordTypeId;
       caseObj.Requested_For__c = objContactOne.id;
       caseObj.Department__c = 'testDept';
       caseObj.Email__c = 'test@email.com';
       caseObj.Status__c = 'Discard (Draft)';
       //caseObj.Status__c = 'Mailing Sent - Open';
       caseObj.Document_Type__c = 'test';
       caseObj.Document_SubType__c = 'test';
       caseObj.Posting_Mailing_Type__c ='test';
       caseObj.Attachment_File_Link_Pathway__c = 'test';
       caseObj.Mailing_Template__c ='test';
       caseObj.Due_Date__c = System.today();
       caseObj.Subject_Line__c = 'test';
       caseObj.Meeting_Date__c = System.today();
       caseObj.Effective_Date__c = system.today();
       caseObj.Title__c = 'test';
       caseObj.Contact_Details__c = 'test';
       //caseObj.Body__c = 'test';
       caseObj.Request_Name__c = 'test';
       caseObj.Request_Due_Date__c = System.today();
       caseObj.Priority_Level__c = 'test';
        caseObj.Level__c = 'test';
        caseObj.Request_Type__c = 'test';
       // caseObj.Request_Type__c ='Mailing Only';
        caseObj.Cut_Ups__c = true;
        caseObj.Comments__c = 'test';
         caseObj.Report_date__c = system.today();
         caseObj.Period_Date__c = system.today();
         caseObj.Product_Name__c = 'test';
         caseObj.Amount_Called__c = 'test';
         caseObj.Amount_Received__c = 'test';
         caseObj.Commitment_Currency__c = 'test';
         caseObj.Last_4_Account__c = 'test';
         caseObj.Free_Text__c = 'test';
          caseObj.PortCo_Name__c = 'test';
         caseObj.Deal_Name__c = 'test';
         caseObj.Amount_Under_Over_funded__c = 'test';
          caseObj.Bank__c = 'test';
          caseObj.Batch_URLs__c = 'test';
          caseObj.Posted_Date_Time__c = system.today();
           caseObj.Batch_IDs__c = 'test';
           caseObj.Campaign_URL__c = 'test';
            caseObj.Mailed_Date_Time__c = System.today();
           caseObj.Portal_Type__c = 'test';
            //caseObj.Private_Footnote__c = 'Yes';
            // caseObj.Opt_Out_Language__c = 'Yes';
           // caseObj.Regulatory_Disclosure__c = 'Yes';
            caseObj.Additional_Watchers__c = null;
            caseObj.Distributors__c = null;
            caseObj.RIO_Funds__c = 'test' ;
            caseObj.RIO_Investors__c = null;
        insert caseObj;
        
        List<ContentVersion> lstOfVersions = new List<ContentVersion>();
        ContentVersion contentVersionObj = new ContentVersion();
        contentVersionObj.Title = 'Testing';
        contentVersionObj.PathOnClient = 'Testing';
        contentVersionObj.VersionData = EncodingUtil.base64Decode('Testing Attached Body');
        lstOfVersions.add(contentVersionObj);
        insert lstOfVersions; 

        List<Additional_Watchers__c> lstOfWatchers = new List<Additional_Watchers__c>();
        Additional_Watchers__c aWatcher = new Additional_Watchers__c();
        aWatcher.Name = 'Testing';
        lstOfWatchers.add(aWatcher);
        insert lstOfWatchers;
        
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
         //objIntakeForm.Inquiry__c = '';
         objIntakeForm.Error__c = 'test';
         //objIntakeForm.S3_File_Name__c = 'test'; 
         objIntakeForm.Response_Code__c = 'test';
         objIntakeForm.Document_Id__c    = testContentVersion.id;
         objIntakeForm.Content_Version_Id__c = testContentVersion.id;
         objIntakeForm.File_URL__c ='https://file-upload-api-non-prod-bucket-poc.s3.us-east-1.amazonaws.com/a6S7c000003tpBEEAY/Capture.png?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Content-Sha256=UNSIGNED-PAYLOAD&X-Amz-Credential=ASIASHKWXJZXZEW4V6T5%2F20240502%2Fus-east-1%2Fs3%2Faws4_request&X-Amz-Date=20240502T202119Z&X-Amz-Expires=3600&X-Amz-Security-Token=IQoJb3JpZ2luX2VjEA0aCXVzLWVhc3QtMSJGMEQCIC1UEO5DGWf1%2FIDcIYHSJGCV1tLFseOeGy1ruVAyzb22AiBhvGNjSuX8wdi6%2FXL27NVhhmceUrjk8UBbMmq8XbCtQCqRAwhlEAAaDDE1MzE5MDA5MjM5OSIMVmw30wVnTdrHxkD%2BKu4Cy4EIKxg9R8Yt4VZjzjOY59hKfiVls21ts70ugM0WWuZ2CL2hpKrLdWqrgwuuMW4B70SDF9pBpP9tPSQhqH2%2FnvUOAxuadqGcNIYOnR9mz71GTWpbkGfWbpl3ms%2BzERnoECR4NzXdR%2BJmqEbPRKmX%2BllWPELfnn%2BVQjeQmkRTlOEG%2FAwWN1gFFpvCEY%2B3aJRhgvB7bftYAT6L5kCweIk%2Bh%2F73swEOL3CQiHqr6gPzbmmWGg%2FtZyH1oPGZtMISqtE2AMNbQkDZP8QTwqgbSVDfF4FaAGDF2BtFJ1f5Xmpwy4I2020mUuSGh20VY9sGFxgyTmBoQf8ZeXHzDZqUylAhg6sdS938%2ByAD3nPiaCu6uRLl9ieOTPrAPm6SCnw3m4TyoDJtPbfrXblHoB3Qo%2Bi3QndSc%2FX83UmNUdllSebDC3PQWx1HlWm6DsvyAucCm9LDcKGRGGEWfHJEvjOztwsLfzbuNV0LS4u86Byn4w8PML7rz7EGOp4BlnY12OT4b52ao4vhcG09Dk0TYLvK7Whpii%2BIz68pLhOXL60s6MTeM9pjWpky3SaPTWW3OFdk6bEgv4LhbeQvYD0IKY7DmJpRPoEIM%2Bzq5whggNLmR0NsUuhS1HGpFLZcbPEO8QcEEx1VMyjsyhNcFwRJjsJC9wvdiAdyKhW09f5Lx5ehS6kKNEjv9RV08swnOM%2FxXlKbTFkqylLUdaA%3D&X-Amz-Signature=3c40ae9972c67afd8a596e4b5ff87b5e447d1433a4964037792a47dcf50bebc3&X-Amz-SignedHeaders=host&x-id=GetObject' ;
         objIntakeForm.File_Type__c = 'png';
         objIntakeForm.File_URL_Error__c  = 'test';  
         objIntakeForm.Name = 'test';
        objIntakeForm.Inquiry__c = caseObj.id;
         insert objIntakeForm;
       /* Intake_form_files__c res1 = [select id,document_Id__c from Intake_form_files__c where document_Id__c =: objIntakeForm.Document_Id__c ];
        String docRes = res1.Document_Id__c;
        Test.startTest();
        RIO_CstIntakeFormController.toGetFileURLs(docRes);
        Test.stopTest();*/
        // Set mock callout class 

    }
    
    @isTest
    private static void deleteFile() {
        ContentVersion con = [SELECT Id FROM ContentVersion WHERE Title='Transaction_Loading_Trades' LIMIT 1];
        RIO_CstIntakeFormController.toDeleteFile(con.Id);
    }
    
    @isTest
    private static void toGetFileURLsTest (){
        
        List<Intake_form_files__c>  res1 = [select id,document_Id__c,file_name__c from Intake_form_files__c where file_name__c ='Del_PermID' LIMIT 1];
        List<String> docIds = new List<String>{ res1[0].document_Id__c };
        Map<String,Object> result = RIO_CstIntakeFormController.toGetFileURLs(docIds);
    }
    
    @isTest
    private static void updateIntakeFormFileRecordsTest(){
        List<case> cIds = [select id,email__c from case where Email__c = 'test@email1.com' LIMIT 1];
        String cId;
        if (!cIds.isEmpty()) {
            cId = cIds[0].Id;
        }
        List<Intake_form_files__c>  res1 = [select id,document_Id__c,file_name__c from Intake_form_files__c where file_name__c ='Del_PermID' LIMIT 1];
        List<String> docIds = new List<String>{ res1[0].document_Id__c };
            
        RIO_CstIntakeFormController.updateIntakeFormFileRecords(cId,docIds);
        
    }

    @isTest
    private static void successUploadfileTest(){
        List<case> cIds = [select id,email__c from case where Email__c = 'test@email1.com' LIMIT 1];
        String cId;
        if (!cIds.isEmpty()) {
            cId = cIds[0].Id;
        }
        List<Intake_form_files__c>  res1 = [select id,document_Id__c,file_name__c from Intake_form_files__c where file_name__c ='Del_PermID' LIMIT 1];
        //List<String> docIds = new List<String>{ res1[0].document_Id__c };
        String docId;
        if (!res1.isEmpty()) {
            docId = res1[0].document_Id__c;
        }
        
        RIO_CstIntakeFormController.successUploadfile(cId,docId);
    }  
    
    @isTest
    private static void errorInUploadFileTest(){
        List<case> cIds = [select id,email__c from case where Email__c = 'test@email.com' LIMIT 1];
        String cId;
        if (!cIds.isEmpty()) {
            cId = cIds[0].Id;
        }
        List<Intake_form_files__c>  res1 = [select id,document_Id__c,file_name__c,error__c from Intake_form_files__c where file_name__c ='Del_PermID' LIMIT 1];
        String docId;
        if (!res1.isEmpty()) {
            docId = res1[0].document_Id__c;
        }
        
        RIO_CstIntakeFormController.errorInUploadFile(cId,docId,'test');
    } 
 
    @IsTest
    private static void pickListValuesTest(){
        Test.startTest();
        Map<String,List<String>> mapOfValues = new Map<String,List<String>>();
       // mapOfValues = RIO_CstIntakeFormController.getPicklistValues();
        List<sObject> lstOfRecords = RIO_CstIntakeFormController.fetchLookUpData('Testing','Contact');
       // List<sObject> lstOfGroups = RIO_CstIntakeFormController.fetchPublicGroupsData('Testing','Group');
        List<sObject> lstOfWatchers = RIO_CstIntakeFormController.fetchAdditionalWatchers('Testing','Additional_Watchers__c');
        Boolean flag = RIO_CstIntakeFormController.fetchLoggedInUserQueue();
        List<sObject> lstOfContacts = RIO_CstIntakeFormController.getContactList('Testing');
        Test.stopTest();
    }
    @IsTest
    private static void createIntakeFormFileRecordsTest(){
        List<String> lstOfIds = new List<String>();
        Test.startTest();
        Case caseRecord = [SELECT Id from Case where email__c ='test@email.com'];
        for(ContentVersion contentVersionObj : [SELECT Id From ContentVersion]){
            lstOfIds.add(contentVersionObj.Id);
        }
        
        lstOfIds.add('test.doc');
        
        RIO_CstIntakeFormController.createIntakeFormFileRecords(lstOfIds,caseRecord.Id,'');
        //RIO_CstIntakeFormController.callFileUploadAPI(lstOfIds);
        Test.stopTest();
        System.assert(lstOfIds != null);
    }
    
    @IsTest
    private static void getDownloadFileDataTest(){
        List<Id> lstOfIds = new List<Id>();
        Test.startTest();
        Case caseRecord = [SELECT Id from Case where email__c ='test@email.com'];
        for(ContentVersion contentVersionObj : [SELECT Id From ContentVersion WHERE Title = 'Transaction_Loading_Trades']){
            lstOfIds.add(contentVersionObj.Id);
        }
        RIO_CstIntakeFormController.getDownloadFileData(caseRecord.Id,lstOfIds[0],'');
        //RIO_CstIntakeFormController.callFileUploadAPI(lstOfIds);
        Test.stopTest();
    }
    
    @IsTest
    private static void getDownloadFileDataTestOne(){
        List<Id> lstOfIds = new List<Id>();
        Test.startTest();
        Case caseRecord = [SELECT Id from Case where email__c ='test@email.com'];
        for(ContentVersion contentVersionObj : [SELECT Id From ContentVersion WHERE Title = 'Transaction_Loading_Trades']){
            lstOfIds.add(contentVersionObj.Id);
        }
        RIO_CstIntakeFormController.getDownloadFileData(null,lstOfIds[0],'');
        //RIO_CstIntakeFormController.callFileUploadAPI(lstOfIds);
        Test.stopTest();
    }
    
    @IsTest
    private static void negativeTest(){
        Test.startTest();
        RIO_CstIntakeFormController.fetchLookUpData('','');
        RIO_CstIntakeFormController.fetchAdditionalWatchers('','');
        RIO_CstIntakeFormController.getCaseDetails('');
        Test.stopTest();
    }
    
        @IsTest
    private static void getCaseDetailsTest(){        
        Test.startTest();
        Case caseRecord = [SELECT Id from Case where email__c ='test@email1.com'];        
        RIO_CstIntakeFormController.getCaseDetails(caseRecord.Id);
        RIO_CstIntakeFormController.getCaseDetails('test');
        RIO_CstIntakeFormController.fetchLoggedInUser();
        RIO_CstIntakeFormController.fetchLoggedInUserContactDetails('testContact');
        RIO_CstIntakeFormController.fetchLoggedInUserContactDetails('');
        List<ContentDocument> cdList = [select id from ContentDocument] ;
      //  RIO_CstIntakeFormController.deleteFiles(cdList[0].id);
      //  
      List<Intake_form_files__c> FormIds = [Select Id, File_Name__c, File_URL__c, Document_Id__c, File_Type__c,Intake_Form_Data__c from Intake_form_files__c Where Inquiry__c =:caseRecord.id //Document_Id__c =:documentIds //
                            and File_Upload_Status__c = 'Success' and isDeleted__c = false limit 1];
        String formId;
        if (!formIds.isEmpty()) {
    formId = formIds[0].Intake_Form_Data__c; // Access the first element and its field
} else {
    formId = null;
}
        
        RIO_CstIntakeFormController.getUploadedFileData (caseRecord.id,formId);
        RIO_CstIntakeFormController.addComments (caseRecord.id);   
        List<ContentVersion> listOfCVs = [SELECT Id FROM ContentVersion] ;
        RIO_CstIntakeFormController.startZipCreationJob(New List<String> {listOfCVs[0].id});
        RIO_CstIntakeFormController.fileZip fzip = new RIO_CstIntakeFormController.fileZip();
        RIO_CstIntakeFormController.getDownloadFileZip(New List<RIO_CstIntakeFormController.fileZip> {fzip}, '');
       // RIO_CstIntakeFormController.isFileSizeExceeded(New List<String> {listOfCVs[0].id});
       RIO_CstIntakeFormController.getUploadedFileData (caseRecord.id,'');
        Test.stopTest();        
    }
    
    
        //
        //
        //
        //getUploadedFileData
        //
        //
        //callFileUploadAPI   
    
    @IsTest
    private static void wrapperTest(){
        Test.startTest();
        List<Id> aWatcherLst = new List<Id>();
        List<Id> contactLst = new List<Id>();
        Case caseRecord = [ SELECT Id, Owner.Name,DPT_Processing_Assignee__c,RIO_Processing_Assignee__c,Subject, Requested_For__c, Department__c, Email__c, Status__c, Document_Type__c, Document_SubType__c, Posting_Mailing_Type__c, Attachment_File_Link_Pathway__c, Mailing_Template__c, Due_Date__c, Subject_Line__c, Meeting_Date__c, Effective_Date__c, Title__c, Contact_Details__c,
                           //Body__c, 
                           Request_Name__c, Request_Due_Date__c, Priority_Level__c, Level__c, Request_Type__c, Cut_Ups__c, Comments__c, RecordtypeId, Report_date__c, Period_Date__c, Product_Name__c, Amount_Called__c, Amount_Received__c, Commitment_Currency__c
                           , Last_4_Account__c, Free_Text__c, PortCo_Name__c, Deal_Name__c, Amount_Under_Over_funded__c, Bank__c,
                           Batch_URLs__c,
                           Posted_Date_Time__c, Batch_IDs__c, Campaign_URL__c, 
                           Mailed_Date_Time__c, Portal_Type__c
                            ,Regulatory_Disclosure__c, Private_Footnote__c, Opt_Out_Language__c,Additional_Watchers__c,Distributors__c,RIO_Funds__c,RIO_Investors__c,Case_Number_frm__c
                         from Case where email__c = 'test@email.com'];
        case caseRecord1 = [Select id from case where email__c ='test@email1.com'];
        //Id caseRecordId;
        Additional_Watchers__c aWatcher = [SELECT Id FROM Additional_Watchers__c Limit 1];
        aWatcherLst.add(aWatcher.Id);
        Contact contactObj = [SELECT Id From Contact Limit 1];
        contactLst.add(contactObj.Id);
        RIO_CstIntakeFormController.CustomCaseWrapper caseWrapper = new RIO_CstIntakeFormController.CustomCaseWrapper(caseRecord);
        caseWrapper.requestedFor = 'Testing';
        caseWrapper.department = 'Testing';
        caseWrapper.email = 'test@gmail.com';
        caseWrapper.status = 'Mailing Sent - Open';
        caseWrapper.documentType = 'Testing';
        caseWrapper.documentSubType = 'Testing';
        caseWrapper.postalType = 'Testing';
        caseWrapper.attachmentFile = 'Testing';
        caseWrapper.mailingTemplate = 'Testing';
        caseWrapper.dueDate = Date.newInstance(2025, 01, 01);
        caseWrapper.subjectLine = 'Testing';
        caseWrapper.meetingDate =  Date.newInstance(2025, 01, 01);
        caseWrapper.effeciveDate =  Date.newInstance(2025, 01, 01);
        caseWrapper.title = 'Testing';
        caseWrapper.contactDetails = 'Testing';
        caseWrapper.body = 'Testing';
        caseWrapper.requestName = 'Testing';
        caseWrapper.requestDueDate = Date.newInstance(2025, 01, 01);
        caseWrapper.priorityLevel = 'Testing';
        caseWrapper.level = 'Testing';
        caseWrapper.requestType = 'Testing';
        caseWrapper.cutUps = 'Yes';
        caseWrapper.comments = 'Testing';
        caseWrapper.reportDate = Date.newInstance(2025, 01, 01);
        caseWrapper.periodDate = Date.newInstance(2025, 01, 01);
        caseWrapper.productName = 'Testing';
        caseWrapper.amountCalled = 'Testing';
        caseWrapper.amountReceived = '20';
        caseWrapper.commitmentCurrency = '230';
        caseWrapper.last4Account = '891';
        caseWrapper.freeText = 'Testing';
        caseWrapper.portCoName = 'Testing';
        caseWrapper.dealName = 'Testing';
        caseWrapper.amountUnderFunded = '20';
        caseWrapper.bank = 'Testing';
        caseWrapper.batchURLs = 'Testing';
        caseWrapper.postedDate = Date.newInstance(2025, 01, 01);
        caseWrapper.batchIds = 'Testing';
        caseWrapper.campaignUrl = 'Testing';
        caseWrapper.mailedDateTime = Datetime.newInstance(2025, 01, 01, 01, 01, 01);
        caseWrapper.portalType = 'Testing';
        caseWrapper.privateFootNote  = 'Yes';
        caseWrapper.optOutLanguage = 'No';
        caseWrapper.regulatoryDisclosure = 'No';
        caseWrapper.watcherIds = aWatcherLst;
        caseWrapper.distributionIds = contactLst;
        caseWrapper.dptProcessingAssignee =   'Testing';
        caseWrapper.rioProcessingAssignee =  'Testing';
        String wrap = JSON.serialize(caseWrapper);
        
        Admin_Console__c adminConsole = new Admin_Console__c();
        adminConsole.Department__c = 'Testing';
        adminConsole.DocumentType_Name__c = 'Testing';
        adminConsole.Document_SubType_Name__c = 'Testing';
        adminConsole.Rio_Mailing_Template_s__c = 'Testing';
        adminConsole.Rio_Mailing_Template_Name__c = 'Testing';
        
        insert adminConsole;
        
        List<Intake_form_files__c>  res1 = [select id,document_Id__c,file_name__c from Intake_form_files__c where file_name__c ='Del_PermID' LIMIT 1];
        List<String> docIds = new List<String>{ res1[0].document_Id__c };
            
        List<Case> lstOfCases = RIO_CstIntakeFormController.insertCase(wrap,caseRecord1.Id,docIds,null);
        Boolean flag = RIO_CstIntakeFormController.hasEditPermissions();
        
        List<Admin_Console__c> lstAdmins = RIO_CstIntakeFormController.getAdminConsoleList('Testing');
        List<Case> lstOfCases1One = RIO_CstIntakeFormController.insertCase(wrap, '',docIds,null);
        Test.StopTest();
    }  
    
    @isTest 
    private static void testcallFileUploadAPI(){
        
         Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator'];
        List<User> testUsers = new List<User>();
        testUsers.add(new User(
                TimeZoneSidKey='America/New_York', LocaleSidKey='en_US', EmailEncodingKey='ISO-8859-1',
                LanguageLocaleKey='en_US', ProfileId=p.Id, User_Visibility__c = 'Private',
                FirstName='TestFN1', LastName='TestLN1', IsActive = TRUE,
                Username='11111consultant@kkr.com', Email='1232consultant@kkr.com', Alias='fn1ln1',
                CommunityNickname='fn1ln1'
        ));
        insert testUsers; 
        
        contentversion objCV = [Select id from contentversion limit 1];
        //RIO_CstIntakeFormController.callFileUploadAPI(new List<Id>{objCV.id});
        List<Case> caseList = [Select id FROM Case];
        //RIO_CstIntakeFormController.isFileSizeExceeded(new List<Id>{objCV.id});
        //RIO_CstIntakeFormController.getOwnerList('test','User');
       // RIO_CstIntakeFormController.toGetFileURLs(caseList[0].id);
        RIO_CstIntakeFormController.getUserList('test');
         Map<Object, Object> logData = new Map<Object,Object>();    
         logData.put('url','tetUrl');
         logData.put('statusText','testTest');
         logData.put(400,400);
         object testObj = (Object) logData;
        
         RIO_CstIntakeFormController.processFileUploadLogger(New List<Object>{testObj},caseList[0].id,'');
         /*List<Id> lstOfIds = new String();
         Case caseRecord = [SELECT Id from Case where email__c ='test@email1.com'];
         for(ContentVersion contentVersionObj : [SELECT Id From ContentVersion]){
            lstOfIds.add(contentVersionObj.Id);
         }
         RIO_CstIntakeFormController.getDownloadFileData(caseList[0].id,lstOfIds);*/
       
        
    }
    @isTest
    public static void TestsaveComments() {
         Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator'];
        List<User> testUsers = new List<User>();
        testUsers.add(new User(
                TimeZoneSidKey='America/New_York', LocaleSidKey='en_US', EmailEncodingKey='ISO-8859-1',
                LanguageLocaleKey='en_US', ProfileId=p.Id, User_Visibility__c = 'Private',
                FirstName='TestFN1', LastName='TestLN1', IsActive = TRUE,
                Username='11111consultant@kkr.com', Email='1232consultant@kkr.com', Alias='fn1ln1',
                CommunityNickname='fn1ln1'
        ));
        insert testUsers; 
        Case caseRecord = [ SELECT Id, Owner.Name,DPT_Processing_Assignee__c,RIO_Processing_Assignee__c,Subject, Requested_For__c, Department__c, Email__c, Status__c, Document_Type__c, Document_SubType__c, Posting_Mailing_Type__c, Attachment_File_Link_Pathway__c, Mailing_Template__c, Due_Date__c, Subject_Line__c, Meeting_Date__c, Effective_Date__c, Title__c, Contact_Details__c,
                           //Body__c, 
                           Request_Name__c, Request_Due_Date__c, Priority_Level__c, Level__c, Request_Type__c, Cut_Ups__c, Comments__c, RecordtypeId, Report_date__c, Period_Date__c, Product_Name__c, Amount_Called__c, Amount_Received__c, Commitment_Currency__c
                           , Last_4_Account__c, Free_Text__c, PortCo_Name__c, Deal_Name__c, Amount_Under_Over_funded__c, Bank__c,
                           Batch_URLs__c,
                           Posted_Date_Time__c, Batch_IDs__c, Campaign_URL__c, 
                           Mailed_Date_Time__c, Portal_Type__c
                            ,Regulatory_Disclosure__c, Private_Footnote__c, Opt_Out_Language__c,Additional_Watchers__c,Distributors__c,RIO_Funds__c,RIO_Investors__c,Case_Number_frm__c
                         from Case where email__c = 'test@email.com'];
        RIO_CstIntakeFormController.saveComments(caseRecord.Id,'Comment','');
        
    }
    @isTest
    public static void toDeleteFileTest() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator'];
        List<User> testUsers = new List<User>();
        testUsers.add(new User(
                TimeZoneSidKey='America/New_York', LocaleSidKey='en_US', EmailEncodingKey='ISO-8859-1',
                LanguageLocaleKey='en_US', ProfileId=p.Id, User_Visibility__c = 'Private',
                FirstName='TestFN1', LastName='TestLN1', IsActive = TRUE,
                Username='11111consultant@kkr.com', Email='1232consultant@kkr.com', Alias='fn1ln1',
                CommunityNickname='fn1ln1'
        ));
        insert testUsers; 
        Case caseRecord = [ SELECT Id, Owner.Name,DPT_Processing_Assignee__c,RIO_Processing_Assignee__c,Subject, Requested_For__c, Department__c, Email__c, Status__c, Document_Type__c, Document_SubType__c, Posting_Mailing_Type__c, Attachment_File_Link_Pathway__c, Mailing_Template__c, Due_Date__c, Subject_Line__c, Meeting_Date__c, Effective_Date__c, Title__c, Contact_Details__c,
                           //Body__c, 
                           Request_Name__c, Request_Due_Date__c, Priority_Level__c, Level__c, Request_Type__c, Cut_Ups__c, Comments__c, RecordtypeId, Report_date__c, Period_Date__c, Product_Name__c, Amount_Called__c, Amount_Received__c, Commitment_Currency__c
                           , Last_4_Account__c, Free_Text__c, PortCo_Name__c, Deal_Name__c, Amount_Under_Over_funded__c, Bank__c,
                           Batch_URLs__c,
                           Posted_Date_Time__c, Batch_IDs__c, Campaign_URL__c, 
                           Mailed_Date_Time__c, Portal_Type__c
                            ,Regulatory_Disclosure__c, Private_Footnote__c, Opt_Out_Language__c,Additional_Watchers__c,Distributors__c,RIO_Funds__c,RIO_Investors__c,Case_Number_frm__c
                         from Case where email__c = 'test@email.com'];
        System.runAs(testUsers[0]){
        Intake_form_files__c objIntakeForm = new Intake_form_files__c();
         objIntakeForm.File_Name__c = 'Del_PermID';
         //objIntakeForm.Inquiry__c = '';
         objIntakeForm.Error__c = 'test';
         //objIntakeForm.S3_File_Name__c = 'test'; 
         objIntakeForm.Response_Code__c = 'test';
         objIntakeForm.File_URL__c ='https://file-upload-api-non-prod-bucket-poc.s3.us-east-1.amazonaws.com/a6S7c000003tpBEEAY/Capture.png?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Content-Sha256=UNSIGNED-PAYLOAD&X-Amz-Credential=ASIASHKWXJZXZEW4V6T5%2F20240502%2Fus-east-1%2Fs3%2Faws4_request&X-Amz-Date=20240502T202119Z&X-Amz-Expires=3600&X-Amz-Security-Token=IQoJb3JpZ2luX2VjEA0aCXVzLWVhc3QtMSJGMEQCIC1UEO5DGWf1%2FIDcIYHSJGCV1tLFseOeGy1ruVAyzb22AiBhvGNjSuX8wdi6%2FXL27NVhhmceUrjk8UBbMmq8XbCtQCqRAwhlEAAaDDE1MzE5MDA5MjM5OSIMVmw30wVnTdrHxkD%2BKu4Cy4EIKxg9R8Yt4VZjzjOY59hKfiVls21ts70ugM0WWuZ2CL2hpKrLdWqrgwuuMW4B70SDF9pBpP9tPSQhqH2%2FnvUOAxuadqGcNIYOnR9mz71GTWpbkGfWbpl3ms%2BzERnoECR4NzXdR%2BJmqEbPRKmX%2BllWPELfnn%2BVQjeQmkRTlOEG%2FAwWN1gFFpvCEY%2B3aJRhgvB7bftYAT6L5kCweIk%2Bh%2F73swEOL3CQiHqr6gPzbmmWGg%2FtZyH1oPGZtMISqtE2AMNbQkDZP8QTwqgbSVDfF4FaAGDF2BtFJ1f5Xmpwy4I2020mUuSGh20VY9sGFxgyTmBoQf8ZeXHzDZqUylAhg6sdS938%2ByAD3nPiaCu6uRLl9ieOTPrAPm6SCnw3m4TyoDJtPbfrXblHoB3Qo%2Bi3QndSc%2FX83UmNUdllSebDC3PQWx1HlWm6DsvyAucCm9LDcKGRGGEWfHJEvjOztwsLfzbuNV0LS4u86Byn4w8PML7rz7EGOp4BlnY12OT4b52ao4vhcG09Dk0TYLvK7Whpii%2BIz68pLhOXL60s6MTeM9pjWpky3SaPTWW3OFdk6bEgv4LhbeQvYD0IKY7DmJpRPoEIM%2Bzq5whggNLmR0NsUuhS1HGpFLZcbPEO8QcEEx1VMyjsyhNcFwRJjsJC9wvdiAdyKhW09f5Lx5ehS6kKNEjv9RV08swnOM%2FxXlKbTFkqylLUdaA%3D&X-Amz-Signature=3c40ae9972c67afd8a596e4b5ff87b5e447d1433a4964037792a47dcf50bebc3&X-Amz-SignedHeaders=host&x-id=GetObject' ;
         objIntakeForm.File_Type__c = 'png';
         objIntakeForm.File_URL_Error__c  = 'test';  
         objIntakeForm.Name = 'test';
        objIntakeForm.Inquiry__c = caseRecord.id;
         insert objIntakeForm;
        RIO_CstIntakeFormController.toDeleteFile(objIntakeForm.Id);
            
        }
    }
    @isTest
    public static void toDeleteAllTest() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator'];
        List<User> testUsers = new List<User>();
        testUsers.add(new User(
                TimeZoneSidKey='America/New_York', LocaleSidKey='en_US', EmailEncodingKey='ISO-8859-1',
                LanguageLocaleKey='en_US', ProfileId=p.Id, User_Visibility__c = 'Private',
                FirstName='TestFN1', LastName='TestLN1', IsActive = TRUE,
                Username='11111consultant@kkr.com', Email='1232consultant@kkr.com', Alias='fn1ln1',
                CommunityNickname='fn1ln1'
        ));
        insert testUsers; 
        Case caseRecord = [ SELECT Id, Owner.Name,DPT_Processing_Assignee__c,RIO_Processing_Assignee__c,Subject, Requested_For__c, Department__c, Email__c, Status__c, Document_Type__c, Document_SubType__c, Posting_Mailing_Type__c, Attachment_File_Link_Pathway__c, Mailing_Template__c, Due_Date__c, Subject_Line__c, Meeting_Date__c, Effective_Date__c, Title__c, Contact_Details__c,
                           //Body__c, 
                           Request_Name__c, Request_Due_Date__c, Priority_Level__c, Level__c, Request_Type__c, Cut_Ups__c, Comments__c, RecordtypeId, Report_date__c, Period_Date__c, Product_Name__c, Amount_Called__c, Amount_Received__c, Commitment_Currency__c
                           , Last_4_Account__c, Free_Text__c, PortCo_Name__c, Deal_Name__c, Amount_Under_Over_funded__c, Bank__c,
                           Batch_URLs__c,
                           Posted_Date_Time__c, Batch_IDs__c, Campaign_URL__c, 
                           Mailed_Date_Time__c, Portal_Type__c
                            ,Regulatory_Disclosure__c, Private_Footnote__c, Opt_Out_Language__c,Additional_Watchers__c,Distributors__c,RIO_Funds__c,RIO_Investors__c,Case_Number_frm__c
                         from Case where email__c = 'test@email.com'];
        System.runAs(testUsers[0]){
        Intake_form_files__c objIntakeForm = new Intake_form_files__c();
         objIntakeForm.File_Name__c = 'Del_PermID';
         //objIntakeForm.Inquiry__c = '';
         objIntakeForm.Error__c = 'test';
         //objIntakeForm.S3_File_Name__c = 'test'; 
         objIntakeForm.Response_Code__c = 'test';
         objIntakeForm.File_URL__c ='https://file-upload-api-non-prod-bucket-poc.s3.us-east-1.amazonaws.com/a6S7c000003tpBEEAY/Capture.png?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Content-Sha256=UNSIGNED-PAYLOAD&X-Amz-Credential=ASIASHKWXJZXZEW4V6T5%2F20240502%2Fus-east-1%2Fs3%2Faws4_request&X-Amz-Date=20240502T202119Z&X-Amz-Expires=3600&X-Amz-Security-Token=IQoJb3JpZ2luX2VjEA0aCXVzLWVhc3QtMSJGMEQCIC1UEO5DGWf1%2FIDcIYHSJGCV1tLFseOeGy1ruVAyzb22AiBhvGNjSuX8wdi6%2FXL27NVhhmceUrjk8UBbMmq8XbCtQCqRAwhlEAAaDDE1MzE5MDA5MjM5OSIMVmw30wVnTdrHxkD%2BKu4Cy4EIKxg9R8Yt4VZjzjOY59hKfiVls21ts70ugM0WWuZ2CL2hpKrLdWqrgwuuMW4B70SDF9pBpP9tPSQhqH2%2FnvUOAxuadqGcNIYOnR9mz71GTWpbkGfWbpl3ms%2BzERnoECR4NzXdR%2BJmqEbPRKmX%2BllWPELfnn%2BVQjeQmkRTlOEG%2FAwWN1gFFpvCEY%2B3aJRhgvB7bftYAT6L5kCweIk%2Bh%2F73swEOL3CQiHqr6gPzbmmWGg%2FtZyH1oPGZtMISqtE2AMNbQkDZP8QTwqgbSVDfF4FaAGDF2BtFJ1f5Xmpwy4I2020mUuSGh20VY9sGFxgyTmBoQf8ZeXHzDZqUylAhg6sdS938%2ByAD3nPiaCu6uRLl9ieOTPrAPm6SCnw3m4TyoDJtPbfrXblHoB3Qo%2Bi3QndSc%2FX83UmNUdllSebDC3PQWx1HlWm6DsvyAucCm9LDcKGRGGEWfHJEvjOztwsLfzbuNV0LS4u86Byn4w8PML7rz7EGOp4BlnY12OT4b52ao4vhcG09Dk0TYLvK7Whpii%2BIz68pLhOXL60s6MTeM9pjWpky3SaPTWW3OFdk6bEgv4LhbeQvYD0IKY7DmJpRPoEIM%2Bzq5whggNLmR0NsUuhS1HGpFLZcbPEO8QcEEx1VMyjsyhNcFwRJjsJC9wvdiAdyKhW09f5Lx5ehS6kKNEjv9RV08swnOM%2FxXlKbTFkqylLUdaA%3D&X-Amz-Signature=3c40ae9972c67afd8a596e4b5ff87b5e447d1433a4964037792a47dcf50bebc3&X-Amz-SignedHeaders=host&x-id=GetObject' ;
         objIntakeForm.File_Type__c = 'png';
         objIntakeForm.File_URL_Error__c  = 'test';  
         objIntakeForm.Name = 'test';
        objIntakeForm.Inquiry__c = caseRecord.id;
         insert objIntakeForm;
            RIO_CstIntakeFormController.startDeleteAll(new List<String>{objIntakeForm.Id});
            RIO_CstIntakeFormController.fileZip f=new RIO_CstIntakeFormController.fileZip();
            f.id='';
            f.fileId='';
            f.fileName='Name';
            f.urlLink='url';
            f.docId='';
            f.type='';
        }
    }
}