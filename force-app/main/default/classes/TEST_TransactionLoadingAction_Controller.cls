@isTest
public class TEST_TransactionLoadingAction_Controller {
    
    private static void setDataSetup(){
        
        //Platform 
        Account ubs = new Account(Name='UBS Wealth Management');
        ubs.CPGC_Institution_Type__c = 'Endowment'; // KS1-4535 - Changing CPGC_Institution_Type__c from Institutional to Endowment.
        ubs.RecordTypeId = getCKARecordTypeID();
        insert ubs;
        
        Account MorganStanley = new Account(Name='Morgan Stanley Wealth Management');
        MorganStanley.RecordTypeId = getCKARecordTypeID();
        //insert MorganStanley;
        
        Account BAML = new Account(Name='Merrill Wealth Management and Bank of America Private Bank');
        BAML.RecordTypeId = getCKARecordTypeID();
        //insert BAML;
        
        //Funds
        CT_PE__Fund__c KREST = new CT_PE__Fund__c(Name ='KKR Real Estate Select Trust',Display_Fund_on_Transaction_Loader__c = 'Books');
        insert KREST;
        
        CT_PE__Fund__c KCOP = new CT_PE__Fund__c(Name ='KKR Credit Opportunities Portfolio',Display_Fund_on_Transaction_Loader__c = 'Books');
        //insert KCOP; 
        
        CT_PE__Fund__c globalImpactII = new CT_PE__Fund__c(Name ='Global Impact II', Display_Fund_on_Transaction_Loader__c = 'Trades');
        insert globalImpactII;
        
        String booksDataStr = 'Platform__c,Fund__c \n'+ubs.Id+','+KREST.Id+'\n';
        
        //ContentVersion
        ContentVersion testBookContentVersion = new ContentVersion(); 
        testBookContentVersion.Title = 'Transaction_Loading_Books'; 
        testBookContentVersion.PathOnClient = '/' + testBookContentVersion.Title + '.csv'; 
        Blob bodyBooksBlob = Blob.valueOf(booksDataStr); 
        testBookContentVersion.VersionData = bodyBooksBlob; 
        testBookContentVersion.origin = 'H';
        insert testBookContentVersion;
        
        
        String fileDataStr = 'Advisor__c,Credit_RM__c,Amount__c,Number_of_Commitments__c,Trade_Date__c,SystemGenerated_Trade_Date__c,Trade_Type__c,Fund__c,Company_Platform__c \n' +
        ',,50000,10,10/25/2023,10/15/2023,Sale,' + globalImpactII.id + ',' +ubs.id + ' \n' +
        ',,50000,09,09/09/2023,09/08/2023,Sale, ahsksls ,' +ubs.id + ' \n' +
        ',,50000,10,05/30/2023,09/20/2023,Sale,,' +ubs.id + ' \n';
        
        //List<CT_PE__Fund__c> testFund = [SELECT Id,Display_Fund_on_Transaction_Loader__c FROM CT_PE__Fund__c where Display_Fund_on_Transaction_Loader__c includes ('Trades') LIMIT 1];
        
        //ContentVersion
        ContentVersion testContentVersion = new ContentVersion(); 
        testContentVersion.Title = 'Transaction_Loading_Trades'; 
        testContentVersion.PathOnClient = '/' + testContentVersion.Title + '.csv'; 
        Blob bodyBlob = Blob.valueOf(fileDataStr); 
        testContentVersion.VersionData = bodyBlob; 
        testContentVersion.origin = 'H';
        insert testContentVersion;
        
         
        //Contacts
        Contact FAContact1 = new Contact();        
        FAContact1.FirstName='UBS1 Test Contact First';
        FAContact1.LastName='UBS1 Test Contact Last';
        FAContact1.CT_PE__Nickname__c='UBS1 Test Class Contact';
        FAContact1.RecordTypeId = getFAContactRecordTypeID();      
        FAContact1.Portal_Email__c='UBS1IFTest@iftestthisiatest.com';
        FAContact1.AccountId =ubs.id;
        FAContact1.Contact_Id__c = '1234';
        insert FAContact1;
        
        Contact FAContact2 = new Contact();        
        FAContact2.FirstName='UBS2 Test Contact First';
        FAContact2.LastName='UBS2 Test Contact Last';
        FAContact2.CT_PE__Nickname__c='UBS2 Test Class Contact';
        FAContact2.RecordTypeId = getFAContactRecordTypeID();      
        FAContact2.Portal_Email__c='UBS2IFTest@iftestthisiatest.com';
        FAContact2.AccountId =ubs.Id;
        FAContact2.Contact_Id__c = '12345';
        insert FAContact2;
        
        //attribute group
        Attribute_Group__c ag = new Attribute_Group__c();
        ag.name  = 'PWP Target List';
        insert ag;
        
        Attribute_Group__c ag1 = new Attribute_Group__c();
        ag1.name  = 'PWP Target List Child';
        ag1.parent__c = ag.id;
        insert ag1;
        
        //Contact Attribute Type
        Contact_Attribute_Type__c cat = new Contact_Attribute_Type__c ();
        cat.name = 'Dynasty Target List Test';
        cat.Active__c = true;
        cat.Source__c = 'CPG';
        cat.Attribute_Id__c = 54321;
        cat.Attribute_Group__c = ag1.id;
        insert cat;
       
        Contact_Attribute__c ca = new Contact_Attribute__c();
        ca.Name = '1234_54321';
        ca.CompositeKey__c = '1234_54321';
        ca.Active__c = false;
        ca.Contact__c= FAContact1.Id;
        ca.Contact_Attribute_Type__c = cat.id;
        ca.Source__c = 'CPG';
        insert ca;
        
        String fileDataStrContAtt = 'Id \n' + FAContact1.id + ' \n' ;
        //ContentVersion
        ContentVersion testContentVersionContAtt = new ContentVersion(); 
        testContentVersionContAtt.Title = 'Transaction_Loading_ConAtt'; 
        testContentVersionContAtt.PathOnClient = '/' + testContentVersionContAtt.Title + '.csv'; 
        Blob bodyBlobContAtt = Blob.valueOf(fileDataStrContAtt); 
        testContentVersionContAtt.VersionData = bodyBlobContAtt; 
        testContentVersionContAtt.origin = 'H';
        insert testContentVersionContAtt;
                
        String fileDataStrContAtt2 = 'Id \n' + FAContact2.id + ' \n' ;
        //ContentVersion
        ContentVersion testContentVersionContAtt2 = new ContentVersion(); 
        testContentVersionContAtt2.Title = 'Transaction_Loading_ConAtt2'; 
        testContentVersionContAtt2.PathOnClient = '/' + testContentVersionContAtt2.Title + '.csv'; 
        Blob bodyBlobContAtt2 = Blob.valueOf(fileDataStrContAtt2); 
        testContentVersionContAtt2.VersionData = bodyBlobContAtt2; 
        testContentVersionContAtt2.origin = 'H';
        insert testContentVersionContAtt2;

    }
    
    @isTest
    public static void testcreateContactAttributes() {
        
        setDataSetup();
        List<Contact_Attribute_Type__c> cat = [Select Id from Contact_Attribute_Type__c where name  = 'Dynasty Target List Test'];
        
        ContentVersion testContentVersionContAtt1 = [SELECT Id FROM ContentVersion where title  = 'Transaction_Loading_ConAtt' LIMIT 1];
        String contentDocIdContAtt = [SELECT contentdocumentid FROM contentversion WHERE id =: testContentVersionContAtt1.id].contentdocumentid;
        List<Id> fileIdsContAtt = new List<Id>();
        fileIdsContAtt.add(contentDocIdContAtt);
        
        ContentVersion testContentVersionContAtt2 = [SELECT Id FROM ContentVersion where title  = 'Transaction_Loading_ConAtt2' LIMIT 1];
        String contentDocIdContAtt2 = [SELECT contentdocumentid FROM contentversion WHERE id =: testContentVersionContAtt2.id].contentdocumentid;
        
        List<Attribute_Group__c> attGroup = [Select Id from Attribute_Group__c where name  = 'PWP Target List'];
        
        List<Id> fileIdsContAtt2 = new List<Id>();
        fileIdsContAtt2.add(contentDocIdContAtt2);
        
        Test.startTest();
        	Map<String, String> result6 = TransactionLoadingAction_Controller.getAttributeType(attGroup[0].Id);
        	Map<String, String> result5 = TransactionLoadingAction_Controller.createContactAttributes(fileIdsContAtt2, cat[0].Id, 'Untag');
        	Map<String, String> result = TransactionLoadingAction_Controller.createContactAttributes(fileIdsContAtt, cat[0].Id, 'Insert');
        	Map<String, String> result2 = TransactionLoadingAction_Controller.createContactAttributes(fileIdsContAtt2, cat[0].Id, 'Insert');
        	Map<String, String> result3 = TransactionLoadingAction_Controller.createContactAttributes(fileIdsContAtt, cat[0].Id, 'Insert');
        	Map<String, String> result4 = TransactionLoadingAction_Controller.createContactAttributes(fileIdsContAtt, cat[0].Id, 'Untag');
        
        	
        Test.stopTest();
        System.assertEquals(2, result.size());
        System.assertEquals(2, result2.size());
        System.assertEquals(1, result3.size());
        System.assertEquals(2, result4.size());
        System.assertEquals(1, result5.size());
        System.assertEquals(2, result6.size());
        
    }
    
    private static string getCKARecordTypeID(){
        return [SELECT Id FROM RecordType WHERE sObjectType = 'Account' AND Name = 'CKA' LIMIT 1].Id;        
    }
    
    private static string getTransactionLoadingRecordTypeID(){
        return [SELECT Id FROM RecordType WHERE sObjectType = 'Bulk_Action__c' AND Name = 'Transaction Loading' LIMIT 1].Id;        
    }
    
    private static string getFAContactRecordTypeID(){
        return [SELECT Id FROM RecordType WHERE sObjectType = 'Contact' AND Name = 'FA Contact' LIMIT 1].Id;        
    }
    
    @isTest
    public static void testInitialize() {
        
        setDataSetup();
        
        Test.startTest();
        TransactionLoadingAction_Controller transloadAction = new TransactionLoadingAction_Controller();
        Map<String, String> result = TransactionLoadingAction_Controller.initialize();
        Test.stopTest();
    }
    
    @IsTest
    public static void testCreateNewBulkAction() {
        setDataSetup();
        Account testAccount1 = [SELECT Id FROM Account LIMIT 1];
        
        ContentVersion testContentVersion = [SELECT Id,Title,PathOnClient,VersionData,origin FROM ContentVersion where title = 'Transaction_Loading_Trades' LIMIT 1];
        String contentDocId = [SELECT contentdocumentid FROM contentversion WHERE id =: testContentVersion.id].contentdocumentid;
        
        ContentDocumentLink testContentDocumentLink = new ContentDocumentLink();
        testContentDocumentLink.LinkedEntityId = testAccount1.id;
        testContentDocumentLink.contentdocumentid = contentDocId;
        testContentDocumentLink.ShareType = 'I';
        testContentDocumentLink.Visibility = 'AllUsers'; 
        insert testContentDocumentLink;
        
        Bulk_Action__c bulkAction = new Bulk_Action__c(Transaction_Type__c= 'Trades', As_of_Date__c= Date.valueOf('2024-02-20'), Content_Version_Id__c = testContentVersion.id, Document_Id__c = testContentDocumentLink.id);
		
        List<Id> fileIds = new List<Id>();
        fileIds.add(contentDocId);
        
        String bulkActionJSON = JSON.serialize(bulkAction);
        String asOfDateJSON = JSON.serialize(Date.today());
        
        Test.startTest();
        Map<String,String> result = TransactionLoadingAction_Controller.createNewBulkAction(fileIds, bulkActionJSON, asOfDateJSON);
        Test.stopTest();
        
        
        System.assertEquals(1, result.size());
        Bulk_Action__c insertedBulkAction = (Bulk_Action__c) JSON.deserialize(result.get('bulkAction'), Bulk_Action__c.class);
        System.assertNotEquals(null, insertedBulkAction.Id);
    }
    
    
    @isTest
    public static void testSubmitFile() {
        
        setDataSetup();
        
        Account testAccount = [SELECT Id FROM Account LIMIT 1];
        
        CT_PE__Fund__c testFund = [SELECT Id FROM CT_PE__Fund__c LIMIT 1];
        
        ContentVersion testContentVersion = new ContentVersion(); 
        testContentVersion.Title = 'Header_Picture1'; 
        testContentVersion.PathOnClient = '/' + testContentVersion.Title + '.jpg'; 
        Blob bodyBlob = Blob.valueOf('Unit Test ContentVersion Body'); 
        testContentVersion.VersionData = bodyBlob; 
        testContentVersion.origin = 'H';
        insert testContentVersion;
        
        String contentDocId = [SELECT contentdocumentid FROM contentversion WHERE id =: testContentVersion.id].contentdocumentid;
        
        ContentDocumentLink testContentDocumentLink = new ContentDocumentLink();
        testContentDocumentLink.LinkedEntityId = testAccount.id;
        testContentDocumentLink.contentdocumentid = contentDocId;
        testContentDocumentLink.ShareType = 'I';
        testContentDocumentLink.Visibility = 'AllUsers'; 
        insert testContentDocumentLink;  
        
        Bulk_Action__c bulkAction = new Bulk_Action__c(
            Platform__c = testAccount.Id,
            As_of_Date__c = Date.today(),
            Transaction_Type__c = 'Books', 
            Content_Version_Id__c = testContentVersion.id,
            Fund__c = testFund.Id
        );
        insert bulkAction;
        
        //setDataSetup();

        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setStatusCode(200);
        mockResponse.setBody('Test response body');

        Test.setMock(HttpCalloutMock.class, new MockTransactionLoadingAction(mockResponse));

        Test.startTest();
        Map<String, String> result = TransactionLoadingAction_Controller.submitFile(JSON.serialize(bulkAction), 'TestAccessToken');
        Test.stopTest();

        System.assertEquals(0, result.size()); // Response map should be empty in this case
    }
    @IsTest
    public static void testCreateNewBulkActionForBooks() {
        setDataSetup();
        Account testAccount1 = [SELECT Id FROM Account LIMIT 1];
        
        ContentVersion testContentVersion = [SELECT Id,Title,PathOnClient,VersionData,origin FROM ContentVersion where title = 'Transaction_Loading_Books' LIMIT 1];
        String contentDocId = [SELECT contentdocumentid FROM contentversion WHERE id =: testContentVersion.id].contentdocumentid;
        
        ContentDocumentLink testContentDocumentLink = new ContentDocumentLink();
        testContentDocumentLink.LinkedEntityId = testAccount1.id;
        testContentDocumentLink.contentdocumentid = contentDocId;
        testContentDocumentLink.ShareType = 'I';
        testContentDocumentLink.Visibility = 'AllUsers'; 
        insert testContentDocumentLink;
        
        Bulk_Action__c bulkAction = new Bulk_Action__c(Transaction_Type__c= 'Books', As_of_Date__c= Date.valueOf('2024-02-20'), Content_Version_Id__c = testContentVersion.id, Document_Id__c = testContentDocumentLink.id);
		
        List<Id> fileIds = new List<Id>();
        fileIds.add(contentDocId);
        
        String bulkActionJSON = JSON.serialize(bulkAction);
        String asOfDateJSON = JSON.serialize(Date.today());
        
        Test.startTest();
        Map<String,String> result = TransactionLoadingAction_Controller.createNewBulkAction(fileIds, bulkActionJSON, asOfDateJSON);
        Test.stopTest();     
        System.assertEquals(1, result.size());
    }
    
}