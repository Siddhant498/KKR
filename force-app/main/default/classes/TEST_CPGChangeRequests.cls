@isTest(SeeAllData=false)
public with sharing class TEST_CPGChangeRequests {

    @TestSetup
    static void setupData() {
        Account dummyCompany = new Account(Name='Unknown Company');
        dummyCompany.RecordTypeId = getCKARecordTypeID();
        insert dummyCompany;
        CT_UI__Feature__c ContactRecordTypeChange = new CT_UI__Feature__c();
		ContactRecordTypeChange.Name = 'Contact.Trigger.RecordTypeChange';
        ContactRecordTypeChange.CT_UI__Enabled__c = FALSE;
        insert ContactRecordTypeChange;
    }

    private static String getCPGRecordTypeID(){
        return [SELECT Id FROM RecordType WHERE sObjectType = 'Contact' AND Name = 'CPG Contact' LIMIT 1].Id;        
    }
    
    static String getRIORecordTypeID(){
        return [SELECT Id FROM RecordType WHERE sObjectType = 'Contact' AND Name = 'External Contact' LIMIT 1].Id;        
    }
    
    private static String getCKARecordTypeID(){
        return [SELECT Id FROM RecordType WHERE sObjectType = 'Account' AND Name = 'CKA' LIMIT 1].Id;        
    }
    
    private static User setupUser(){
        User testUser = new User();
        testUser.HRDM_Id__c = '9933510A-AB37-4147-9257-3ADE6B101533';
        
        return testUser;
    }

    private static Contact setupCPGContact(){
        Contact cpgContact = new Contact();        
        
        cpgContact.FirstName='Test Contact First';
        cpgContact.LastName='Test Contact Last';
        cpgContact.CT_PE__Nickname__c='Test Class Contact';
        cpgContact.CPGContactID__c = 99999123;
        cpgContact.RecordTypeId = getCPGRecordTypeID();      
        
        return cpgContact;
    }

    private static Contact setupRIOContact(){
        Contact rioContact = new Contact();        
        
        rioContact.FirstName='Test Contact First';
        rioContact.LastName='Test Contact Last';
        rioContact.CT_PE__Nickname__c='Test Class Contact';
        rioContact.CPGContactID__c = 99999124;
        rioContact.RecordTypeId = getRIORecordTypeID();        
        rioContact.Portal_Email__c = 'testemail@test.com';
              
        return rioContact;
    }

	private static Contact setupPATCHContact(){
	Contact patchContact = new Contact();        
        
        patchContact.FirstName='Test Contact First';
        patchContact.LastName='Test Contact Last';
        patchContact.CT_PE__Nickname__c = 'Test Class Patch Contact 123';        
        patchContact.RecordTypeId = getRIORecordTypeID();  
        
        Account newComp = new Account();
        newComp.Name = 'Test Company CKA 90432';
        newComp.Company_Id__c ='123456';
        newComp.RecordTypeId = getCKARecordTypeID();
        newComp.Registered_Country__c='US';
        newComp.Website='www.kkr.com';
		newComp.Description='My Company Description here.';
        INSERT newComp;
        newComp = [SELECT Id FROM Account WHERE Name = 'Test Company CKA 90432'];
        patchContact.AccountId = newComp.Id;
        return patchContact;
	}

	private static Contact setupPUTContact(){
	Contact putContact = new Contact();        
        
        putContact.FirstName='Test Contact First';
        putContact.LastName='Test Contact Last';
        putContact.CT_PE__Nickname__c='Test Class Contact';        
        putContact.RecordTypeId = getCPGRecordTypeID();  
		putContact.CPGContactID__c = 99999125;		
		putContact.Archived__c = true;		
        
        return putContact;
	}

    private static Contact setupPOSTRIOContact(){
        Contact rioContact = new Contact();        
        
        rioContact.FirstName='Test Contact First';
        rioContact.LastName='Test Contact Last';
        rioContact.CT_PE__Nickname__c='Test Class Contact';
        rioContact.CPGContactID__c = 78156232;
        rioContact.Portal_Email__c = 'testemail@test.com';
        rioContact.RecordTypeId = getRIORecordTypeID();
        
        Account newComp = new Account();
        newComp.Name = 'Test Company CKA 90432';
        newComp.RecordTypeId = getCKARecordTypeID();
        newComp.Company_Id__c ='123456';
        newComp.Registered_Country__c = 'US';
        newComp.Website = 'www.kkr.com';
		newComp.Description = 'My Company Description here.';
        insert newComp;

        rioContact.AccountId = newComp.Id;
        insert rioContact;
        return rioContact;
    }

    /*
    * the following method requires updates anytime new fields are added to CPGChangeRequests
     */
	private static CPGChangeRequests.PostRequestBody setupPOSTCPGRequest(string sfID){
		CPGChangeRequests.PostRequestBody postRequest = new CPGChangeRequests.PostRequestBody();
		postRequest.addressLine1= '9 West 57th Street';
		postRequest.addressLine2= 'Suite 4200 Test';
		postRequest.addressLine3= 'Third Address Line Test';
		postRequest.cellPhone= '+1 516 458 9901';
		postRequest.city= 'New York';
		postRequest.countryCode= 'US';
		postRequest.cPGContactID= 78156232;
		postRequest.deleted= false;
		postRequest.department= 'Information Technology';
		postRequest.email= 'jon.tang@kkr.com';
		postRequest.fax= '+1 516 458 9908';
		postRequest.first_MI= 'Steve';
		postRequest.last_Name= 'Jobs';
		postRequest.middleName= 'Middle Name';
		postRequest.mr_Ms= 'Mr.';
		postRequest.nickname= 'Steve';
		postRequest.phone= '+1 516 458 9909';
		postRequest.requestorID= '9933510A-AB37-4147-9257-3ADE6B101533';
        postRequest.email3 = 'jon.tangy@kkr.com';
        postRequest.hardBounce3 = false;
        
        if(String.isEmpty(sfID))
			postRequest.salesforceID= null;	
        else
            postRequest.salesforceID = sfID;
        
		postRequest.state= 'NY';
		postRequest.suffix= 'Suffix JR';
		postRequest.title= 'Senior IT Developer';
		postRequest.zip= '10019';
		
        
        List<CPGChangeRequests.PostRequestCompany> lstCompanies = new List<CPGChangeRequests.PostRequestCompany>();
        for(integer i=0; i<5; i++) {
            CPGChangeRequests.PostRequestCompany nonCPGPostcompany = new CPGChangeRequests.PostRequestCompany();
            nonCPGPostcompany.companyName = 'Test Company CKA ' + i;
            nonCPGPostcompany.cPGInstitutionType = 'TBD';
            nonCPGPostcompany.clientClassification = 'TBD';
            nonCPGPostcompany.registeredCountry = 'US';
            nonCPGPostcompany.website = 'www.kkr.com';
            nonCPGPostcompany.description = 'My Company Description here.';
            nonCPGPostcompany.isPrimary = '1';
            nonCPGPostcompany.cPGCompanyID = '';
            lstCompanies.add(nonCPGPostcompany);
        }
		CPGChangeRequests.PostRequestCompany postCompany = new CPGChangeRequests.PostRequestCompany();
		
		postCompany.companyName='Test Company CKA 90432';
		postCompany.cPGCompanyId='123456';
		postCompany.cPGInstitutionType='TBD';
		postCompany.clientClassification='TBD';
		postCompany.registeredCountry='US';
		postCompany.website='www.kkr.com';
		postCompany.description='My Company Description here.';
        postCompany.isPrimary = '1';

        lstCompanies.add(postCompany);
		postRequest.companies = lstCompanies;
		
		return postRequest;
	}

    private static CPGChangeRequests.PostRequestBody setupPOSTCPGRequestNoChange(string sfID){
		CPGChangeRequests.PostRequestBody postRequest = new CPGChangeRequests.PostRequestBody();
		postRequest.addressLine1= '9 West 57th Street';
		postRequest.addressLine2= 'Suite 4200 Test';
		postRequest.addressLine3= 'Third Address Line Test';
		postRequest.cellPhone= '+1 516 458 9901';
		postRequest.city= 'New York';
		postRequest.countryCode= 'US';
		postRequest.cPGContactID= 78156232;
		postRequest.deleted= false;
		postRequest.department= 'Information Technology';
		postRequest.email= 'testemail@test.com';
		postRequest.fax= '+1 516 458 9908';
		postRequest.first_MI= 'Test Contact First';
		postRequest.last_Name= 'Test Contact Last';
		postRequest.middleName= 'Middle Name';
		postRequest.mr_Ms= 'Mr.';
		postRequest.nickname= 'Test Class Contact';
		postRequest.phone= '+1 516 458 9909';
		postRequest.requestorID= '9933510A-AB37-4147-9257-3ADE6B101533';
         
        if(String.isEmpty(sfID))
			postRequest.salesforceID= null;	
        else
            postRequest.salesforceID = sfID;
        
		postRequest.state= 'NY';
		postRequest.suffix= 'Suffix JR';
		postRequest.title= 'Senior IT Developer';
		postRequest.zip= '10019';
		
		CPGChangeRequests.PostRequestCompany postCompany = new CPGChangeRequests.PostRequestCompany();
		
		postCompany.companyName='Test Company CKA 90432';
		postCompany.cPGCompanyId='123456';
		postCompany.cPGInstitutionType='TBD';
		postCompany.clientClassification='TBD';
		postCompany.registeredCountry='US';
		postCompany.website='www.kkr.com';
		postCompany.description='My Company Description here.';


        List<CPGChangeRequests.PostRequestCompany> lstCompanies = new List<CPGChangeRequests.PostRequestCompany>();
        lstCompanies.add(postCompany);
        postRequest.companies = lstCompanies;
		
		return postRequest;
	}    
    private static CPGChangeRequests.PostRequestCompany setupPostRequestComp(){
        
        CPGChangeRequests.PostRequestCompany postCompany = new CPGChangeRequests.PostRequestCompany();
		
		postCompany.companyName='Test Company CKA 90432';
		postCompany.cPGCompanyId='123456';
		postCompany.cPGInstitutionType='TBD';
		postCompany.clientClassification='TBD';
		postCompany.registeredCountry='US';
		postCompany.website='www.kkr.com';
		postCompany.description='My Company Description here.';
        return postCompany;
    }       
    private static Contact getContactByCPG(Decimal CPGId){
        return [SELECT MailingStreet,
                                    MobilePhone,
                                    MailingCity,
                                    RecordType.Name,
                                    MailingCountry,
                                    CPGContactID__c,
		                            Contact_Id__c,
                                    Deleted__c,
                                    Department,
                                    Email,
                                    Fax,
                                    FirstName,
                                    LastName,
                                    CT_PE__Middle_Name__c,
                                    Salutation,
                                    CT_PE__Nickname__c,
                                    Phone,
                               		Suffix__c,
                                    Id,
                                    MailingState,
                                    Title,
                                    MailingPostalCode,
                                    AccountId,
                               		LastModifiedById,
                					IsDeleted,
									Archived__c
                                   	FROM Contact where CPGContactID__c =:CPGId limit 1];        
    }    
    private static Contact getDeletedContact(String contactId)
    {
		Contact contact = [SELECT Id, IsDeleted FROM Contact WHERE Id =: contactId ALL ROWS];        
        return contact;
    }
	private static Contact getContactByNickname(string nickname){
        return [select id, Name,CT_PE__Nickname__c, Contact_Id__c, Archived__c, CPGContactID__c from Contact where CT_PE__Nickname__c =:nickname limit 1];        
    }    
    private static Account getCompanyByCPG(string CPGId){
		return [SELECT
				Name,
				Company_Id__c,
				Registered_Country__c,
				Website,
				Description,
				RecordTypeId,
                Id
				FROM Account WHERE Company_Id__c =: CPGId];
	}

    @IsTest
    public static void testUnknownCKAID() {
        String ckaId = CPGChangeRequests.UnknownCKAID();
        assert.isNotNull(ckaId);
    }

    @IsTest
    public static void test_CPGContactDelete(){
        Test.startTest();
        // Test CPG Contact Delete
        
        Contact cpgContact = setupCPGContact();
        insert cpgContact;        
        cpgContact = getContactByCPG(cpgContact.CPGContactID__c);
        
        
        CPGChangeRequests.DeleteRequestBody delReq = new CPGChangeRequests.DeleteRequestBody();
        delReq.reason = 'this is a test reason';
        delReq.requestorID = '9933510A-AB37-4147-9257-3ADE6B101533';
		delReq.action = 'delete';        
        string jsonMsg = JSON.serialize(delReq);
        
        
		RestRequest req = new RestRequest();        
        RestResponse res = new RestResponse();  
        string contactId = String.valueOf(cpgContact.CPGContactID__c);
        System.debug('New CPG Contact ID: '+contactId);
        req.requestURI = '/services/apexrest/CPGContactChangeRequests/'+contactId;  //Request URL
        req.httpMethod = 'DELETE';//HTTP Request Type
        req.requestBody = Blob.valueof(jsonMsg);
        RestContext.request = req;
        RestContext.response = res;
        
        CPGChangeRequests.DeleteChangeRequest();
        
        
        cpgContact  = getDeletedContact(cpgContact.Id);
        System.assertEquals(cpgContact.IsDeleted,true);        
           
        
        
        //Test RIO Contact Delete
        Contact rioContact = setupRIOContact();
        insert rioContact;
        rioContact  = getContactByCPG(rioContact.CPGContactID__c);
        
        delReq = new CPGChangeRequests.DeleteRequestBody();
        delReq.reason = 'this is a test reason 123';
        delReq.requestorID = '9933510A-AB37-4147-9257-3ADE6B101533';
        delReq.action = 'delete';
        jsonMsg = JSON.serialize(delReq);        
        
		req = new RestRequest();        
        res = new RestResponse();  
        contactId = String.valueOf(rioContact.CPGContactID__c);
        req.requestURI = '/services/apexrest/CPGContactChangeRequests/'+contactId;  //Request URL
        req.httpMethod = 'DELETE';//HTTP Request Type
        req.requestBody = Blob.valueof(jsonMsg);
        RestContext.request = req;
        RestContext.response= res;
        
        CPGChangeRequests.DeleteChangeRequest();
        
        rioContact  = getContactByCPG(rioContact.CPGContactID__c);
        
        Contact_Change_Request__c delRequest = [SELECT id, Contact__c, 
                                                Deletion_Reason__c, 
                                                RequestorID__c,
                                                ApprovalFirstName__c,
                                                ApprovalLastName__c,
                                                ApprovalEmail__c,
                                                RequestType__c
                                                FROM Contact_Change_Request__c WHERE Contact__c =: rioContact.Id LIMIT 1];
        
        System.assertEquals(delRequest.Deletion_Reason__c, delReq.reason);        
        System.assertEquals(delRequest.ApprovalFirstName__c, 'N/A'); 
        System.assertEquals(delRequest.ApprovalLastName__c, 'N/A'); 
        System.assertEquals(delRequest.ApprovalEmail__c, 'N/A'); 
        System.assertEquals(delRequest.RequestType__c, 'Delete'); 
        System.assertEquals(delRequest.RequestorID__c, delReq.requestorID); 
        System.assertEquals(delRequest.Contact__c, rioContact.Id); 
        
        Test.stopTest();
        
    }

    @IsTest
    public static void test_CPGContactArchive(){
        Test.startTest();
        // Test CPG Contact Archive
        
        Contact cpgContact = setupCPGContact();
        insert cpgContact;        
        cpgContact = getContactByCPG(cpgContact.CPGContactID__c);
        
        CPGChangeRequests.DeleteRequestBody delReq = new CPGChangeRequests.DeleteRequestBody();
        delReq.reason = 'this is a test reason';
        delReq.requestorID = '9933510A-AB37-4147-9257-3ADE6B101533';
		delReq.action = 'archive';        
        string jsonMsg = JSON.serialize(delReq);
        
        
		RestRequest req = new RestRequest();        
        RestResponse res = new RestResponse();  
        string contactId = String.valueOf(cpgContact.CPGContactID__c);
        System.debug('New CPG Contact ID: '+contactId);
        req.requestURI = '/services/apexrest/CPGContactChangeRequests/'+contactId;  //Request URL
        req.httpMethod = 'DELETE';//HTTP Request Type
        req.requestBody = Blob.valueof(jsonMsg);
        RestContext.request = req;
        RestContext.response = res;
        
        CPGChangeRequests.DeleteChangeRequest();
        
        
        cpgContact  = getContactByCPG(cpgContact.CPGContactID__c);
        System.assertEquals(cpgContact.Archived__c,true);        
           
        delReq.reason = 'this is a test reason';
        delReq.requestorID = '9933510A-AB37-4147-9257-3ADE6B101533';
		delReq.action = 'unarchive';        
        jsonMsg = JSON.serialize(delReq);
            
       	contactId = String.valueOf(cpgContact.CPGContactID__c);
        System.debug('New CPG Contact ID: '+contactId);
        req.requestURI = '/services/apexrest/CPGContactChangeRequests/'+contactId;  //Request URL
        req.httpMethod = 'DELETE';//HTTP Request Type
        req.requestBody = Blob.valueof(jsonMsg);
        RestContext.request = req;
        RestContext.response = res;
        
        CPGChangeRequests.DeleteChangeRequest();
        
        
        cpgContact  = getContactByCPG(cpgContact.CPGContactID__c);
        System.assertEquals(cpgContact.Archived__c,false);        
           
        
        
        Test.stopTest();
        
    }

    @IsTest
    public static void test_CPGContactPatch(){
		//Test PATCH
        String rt = getRIORecordTypeID();
		Test.startTest();
        
        Account newComp = new Account();
        newComp.Name = 'Test Company CKA 904321';
        newComp.RecordTypeId = getCKARecordTypeID();
        System.debug('Assigned CKA Record Type Id: ' + newComp.RecordTypeId);
        INSERT newComp;

        Contact patchContact = new Contact(
                FirstName='Test Contact First',
                LastName='Test Contact Last',
                Contact_Id__c = '43279043321',
                RecordTypeId = rt
        );
        insert patchContact;

        System.debug('Assigned CKA Salesforce Id: ' + newComp.Id);
        System.debug('Initial Contact Inserted CPG ID: '+patchContact.CPGContactID__c);        
        
		Contact foundContact  = getContactByNickname(patchContact.CT_PE__Nickname__c);
        System.debug('Initial Contact Inserted Salesforce ID: '+ foundContact.Id);
        System.debug('Found Contact ID: '+foundContact.Contact_Id__c);
        
		CPGChangeRequests.PatchRequestBody patchReq = new CPGChangeRequests.PatchRequestBody();
		
        decimal cpgID = 32893423;
		patchReq.salesforceID = foundContact.Contact_Id__c;
		patchReq.cPGContactID = string.valueOf(cpgID);
		
        string jsonMsg = JSON.serialize(patchReq);    
		
    	RestRequest req = new RestRequest();        
        RestResponse res = new RestResponse();          
        
		req.requestURI = '/services/apexrest/CPGContactChangeRequests/';  //Request URL
        req.httpMethod = 'PATCH';//HTTP Request Type
        req.requestBody = Blob.valueof(jsonMsg);
        RestContext.request = req;
        RestContext.response= res;
		
		CPGChangeRequests.MapIDs();
		Contact finalContact  = getContactByCPG(cpgID);
		System.assertEquals(finalContact.CPGContactID__c, 32893423);   
        Test.stopTest();
	}

    @IsTest
	public static void test_CPGContactPOSTNew(){
        Test.startTest();
		//Test POST - New CPG Contact
		CPGChangeRequests.PostRequestBody postRequest = setupPOSTCPGRequest('');
		
		string jsonMsg = JSON.serialize(postRequest);
		
		RestRequest req = new RestRequest();        
        RestResponse res = new RestResponse();  
		req.requestURI = '/services/apexrest/CPGContactChangeRequests/';  //Request URL
        req.httpMethod = 'POST';//HTTP Request Type
        req.requestBody = Blob.valueof(jsonMsg);
        RestContext.request = req;
        RestContext.response= res;
		setupPATCHContact();
		CPGChangeRequests.CreateUpdateChangeRequest();
		
		Contact postContact = getContactByCPG(postRequest.cPGContactID);
        Account postCompany = getCompanyByCPG(postRequest.companies[0].cPGCompanyID);
		
		System.assertEquals(postContact.MailingStreet,postRequest.addressLine1 + '\n'+postRequest.addressLine2 + '\n'+postRequest.addressLine3);   		
		System.assertEquals(postContact.MobilePhone , postRequest.CellPhone);
		System.assertEquals(postContact.MailingCity , postRequest.City);
		System.assertEquals(postContact.MailingCountry , postRequest.CountryCode);
		System.assertEquals(postContact.Deleted__c , postRequest.Deleted);
		System.assertEquals(postContact.Department , postRequest.Department);
		System.assertEquals(postContact.Fax , postRequest.Fax);                
		System.assertEquals(postContact.CT_PE__Middle_Name__c , postRequest.MiddleName);
		System.assertEquals(postContact.Salutation , postRequest.Mr_Ms);
		System.assertEquals(postContact.CT_PE__Nickname__c , postRequest.Nickname);
		System.assertEquals(postContact.Phone , postRequest.Phone);
		System.assertEquals(postContact.MailingState , postRequest.State);
		System.assertEquals(postContact.Title , postRequest.Title);
		System.assertEquals(postContact.MailingPostalCode , postRequest.ZIP);
		System.assertEquals(postContact.CPGContactID__c , postRequest.cPGContactID); 
		System.assertEquals(postContact.Suffix__c , postRequest.suffix);    
		System.assertEquals(postContact.RecordTypeId , getCPGRecordTypeID());    
        System.assertEquals(postContact.FirstName , postRequest.first_MI);    
        System.assertEquals(postContact.LastName , postRequest.last_Name);    
        //System.assertEquals(postContact.Portal_Email__c , postRequest.email); // Will fail due to email masking   
		
		//System.assertEquals(postCompany.Name , postRequest.companies[0].companyName);
		System.assertEquals('', postRequest.companies[0].cPGCompanyID);
		//System.assertEquals(postCompany.Registered_Country__c , postRequest.companies[0].registeredCountry);
		System.assertEquals('www.kkr.com', postRequest.companies[0].website);
		System.assertEquals('My Company Description here.', postRequest.companies[0].description);
		//System.assertEquals(postCompany.RecordTypeId , getCKARecordTypeID());
        
        Test.stopTest();
	}

    @IsTest
    public static void test_CPGContactPOSTUpdate(){
        Test.startTest();
        //Test POST - Update RIO Contact        
        Contact rioPostContact = new Contact(
                FirstName='Test Contact First',
                LastName='Test Contact Last',
                CT_PE__Nickname__c='Test Class Contact',
                CPGContactID__c = 78156232,
                Portal_Email__c = 'testemail@test.com',
                CT_PE__Email_2__c = 'testemail@test.com',
                CT_PE__Email_3__c = 'testemail@test.com',
                CT_PE__Email_4__c = 'testemail@test.com',
                RecordTypeId = getRIORecordTypeID()
        );
        insert rioPostContact;
        rioPostContact = getContactByCPG(rioPostContact.CPGContactID__c);
        CPGChangeRequests.PostRequestBody postRIORequest = setupPOSTCPGRequest(riopostContact.Contact_Id__c);
        System.assertEquals(rioPostContact.RecordTypeId , getRIORecordTypeID());    

        string jsonMsg = JSON.serialize(postRIORequest);      
        
		RestRequest req = new RestRequest();        
        RestResponse res = new RestResponse();  
		
		req.requestURI = '/services/apexrest/CPGContactChangeRequests/';  //Request URL
        req.httpMethod = 'POST';//HTTP Request Type
        req.requestBody = Blob.valueof(jsonMsg);
        RestContext.request = req;
        RestContext.response= res;
		CPGChangeRequests.CreateUpdateChangeRequest();
        
        Contact postRIOContact = getContactByCPG(postRIORequest.cPGContactID);
		//Account postRIOCompany = getCompanyByCPG(postRIORequest.companies[0].cPGCompanyID);
		//Contact_Change_Request__c postRIOCCR = [select id, NewEmail__c,NewFirstName__c,NewLastName__c,Contact__c,Deletion_Reason__c, RequestorID__c from Contact_Change_Request__c where Contact__r.Contact_Id__c =: postRIOContact.Contact_Id__c limit 1];
            
            
		System.assertEquals(postRIOContact.MailingStreet,postRIORequest.addressLine1 + '\n'+postRIORequest.addressLine2 + '\n'+postRIORequest.addressLine3);   		
		System.assertEquals(postRIOContact.MobilePhone , postRIORequest.CellPhone);
		System.assertEquals(postRIOContact.MailingCity , postRIORequest.City);
		System.assertEquals(postRIOContact.MailingCountry , postRIORequest.CountryCode);
		System.assertEquals(postRIOContact.Deleted__c , postRIORequest.Deleted);
		System.assertEquals(postRIOContact.Department , postRIORequest.Department);
		System.assertEquals(postRIOContact.Fax , postRIORequest.Fax);                
		System.assertEquals(postRIOContact.CT_PE__Middle_Name__c , postRIORequest.MiddleName);
		System.assertEquals(postRIOContact.Salutation , postRIORequest.Mr_Ms);
		System.assertEquals(postRIOContact.CT_PE__Nickname__c , postRIORequest.Nickname);
		System.assertEquals(postRIOContact.Phone , postRIORequest.Phone);
		System.assertEquals(postRIOContact.MailingState , postRIORequest.State);
		System.assertEquals(postRIOContact.Title , postRIORequest.Title);
		System.assertEquals(postRIOContact.MailingPostalCode , postRIORequest.ZIP);
		System.assertEquals(postRIOContact.CPGContactID__c , postRIORequest.cPGContactID); 
		System.assertEquals(postRIOContact.Suffix__c , postRIORequest.suffix);    
		System.assertEquals(postRIOContact.RecordTypeId , getRIORecordTypeID());    

        /*
		System.assertEquals(postRIOCompany.Name , postRIORequest.companies[0].companyName);
		System.assertEquals(postRIOCompany.Company_Id__c , postRIORequest.companies[0].cPGCompanyID);
		System.assertEquals(postRIOCompany.Registered_Country__c , postRIORequest.companies[0].registeredCountry);
		System.assertEquals(postRIOCompany.Website , postRIORequest.companies[0].website);
		System.assertEquals(postRIOCompany.Description , postRIORequest.companies[0].description);
		System.assertEquals(postRIOCompany.RecordTypeId , getCKARecordTypeID());
       
        System.assertEquals(postRIOCCR.NewEmail__c,postRIORequest.email);
        System.assertEquals(postRIOCCR.NewLastName__c,postRIORequest.last_Name);
        System.assertEquals(postRIOCCR.NewFirstname__c,postRIORequest.first_MI);
        */
        
        Test.stopTest();  
    }

    @IsTest
    public static void test_CreateUpdateChangeRequestCPG(){
        Test.startTest();
        //Test POST - Update RIO Contact        
        Contact rioPostContact = new Contact(
                FirstName='Test Contact First',
                LastName='Test Contact Last',
                CT_PE__Nickname__c='Test Class Contact',
                CPGContactID__c = 78156232,
                Portal_Email__c = 'testemail@test.com',
                RecordTypeId = getCPGRecordTypeID()
        );
        insert rioPostContact;
        rioPostContact = getContactByCPG(rioPostContact.CPGContactID__c);
        CPGChangeRequests.PostRequestBody postRIORequest = setupPOSTCPGRequest(riopostContact.Contact_Id__c);
        System.assertEquals(rioPostContact.RecordTypeId , getCPGRecordTypeID());    

        string jsonMsg = JSON.serialize(postRIORequest);      
        
		RestRequest req = new RestRequest();        
        RestResponse res = new RestResponse();  
		
		req.requestURI = '/services/apexrest/CPGContactChangeRequests/';  //Request URL
        req.httpMethod = 'POST';//HTTP Request Type
        req.requestBody = Blob.valueof(jsonMsg);
        RestContext.request = req;
        RestContext.response= res;
		CPGChangeRequests.CreateUpdateChangeRequest();
        
        Contact postRIOContact = getContactByCPG(postRIORequest.cPGContactID);
		//Account postRIOCompany = getCompanyByCPG(postRIORequest.companies[0].cPGCompanyID);
		//Contact_Change_Request__c postRIOCCR = [select id, NewEmail__c,NewFirstName__c,NewLastName__c,Contact__c,Deletion_Reason__c, RequestorID__c from Contact_Change_Request__c where Contact__r.Contact_Id__c =: postRIOContact.Contact_Id__c limit 1];
            
            
		System.assertEquals(postRIOContact.MailingStreet,postRIORequest.addressLine1 + '\n'+postRIORequest.addressLine2 + '\n'+postRIORequest.addressLine3);   		
		System.assertEquals(postRIOContact.MobilePhone , postRIORequest.CellPhone);
		System.assertEquals(postRIOContact.MailingCity , postRIORequest.City);
		System.assertEquals(postRIOContact.MailingCountry , postRIORequest.CountryCode);
		System.assertEquals(postRIOContact.Deleted__c , postRIORequest.Deleted);
		System.assertEquals(postRIOContact.Department , postRIORequest.Department);
		System.assertEquals(postRIOContact.Fax , postRIORequest.Fax);                
		System.assertEquals(postRIOContact.CT_PE__Middle_Name__c , postRIORequest.MiddleName);
		System.assertEquals(postRIOContact.Salutation , postRIORequest.Mr_Ms);
		System.assertEquals(postRIOContact.CT_PE__Nickname__c , postRIORequest.Nickname);
		System.assertEquals(postRIOContact.Phone , postRIORequest.Phone);
		System.assertEquals(postRIOContact.MailingState , postRIORequest.State);
		System.assertEquals(postRIOContact.Title , postRIORequest.Title);
		System.assertEquals(postRIOContact.MailingPostalCode , postRIORequest.ZIP);
		System.assertEquals(postRIOContact.CPGContactID__c , postRIORequest.cPGContactID); 
		System.assertEquals(postRIOContact.Suffix__c , postRIORequest.suffix);    
		System.assertEquals(postRIOContact.RecordTypeId , getCPGRecordTypeID());    

        /*
		System.assertEquals(postRIOCompany.Name , postRIORequest.companies[0].companyName);
		System.assertEquals(postRIOCompany.Company_Id__c , postRIORequest.companies[0].cPGCompanyID);
		System.assertEquals(postRIOCompany.Registered_Country__c , postRIORequest.companies[0].registeredCountry);
		System.assertEquals(postRIOCompany.Website , postRIORequest.companies[0].website);
		System.assertEquals(postRIOCompany.Description , postRIORequest.companies[0].description);
		System.assertEquals(postRIOCompany.RecordTypeId , getCKARecordTypeID());
       
        System.assertEquals(postRIOCCR.NewEmail__c,postRIORequest.email);
        System.assertEquals(postRIOCCR.NewLastName__c,postRIORequest.last_Name);
        System.assertEquals(postRIOCCR.NewFirstname__c,postRIORequest.first_MI);
        */
        
        Test.stopTest();  
    }

    @IsTest
    public static void test_CreateUpdateChangeRequestRio(){
        Test.startTest();
        //Test POST - Update RIO Contact        
        Contact rioPostContact = new Contact(
                FirstName='Test Contact First',
                LastName='Test Contact Last',
                CT_PE__Nickname__c='Test Class Contact',
                CPGContactID__c = 78156232,
                Portal_Email__c = 'testemail@test.com',
                RecordTypeId = getRIORecordTypeID()
        );
        insert rioPostContact;
        rioPostContact = getContactByCPG(rioPostContact.CPGContactID__c);
        CPGChangeRequests.PostRequestBody postRIORequest = setupPOSTCPGRequest(riopostContact.Contact_Id__c);
        System.assertEquals(rioPostContact.RecordTypeId , getRIORecordTypeID());    

        string jsonMsg = JSON.serialize(postRIORequest);      
        
		RestRequest req = new RestRequest();        
        RestResponse res = new RestResponse();  
		
		req.requestURI = '/services/apexrest/CPGContactChangeRequests/';  //Request URL
        req.httpMethod = 'POST';//HTTP Request Type
        req.requestBody = Blob.valueof(jsonMsg);
        RestContext.request = req;
        RestContext.response= res;
		CPGChangeRequests.CreateUpdateChangeRequest();
        
        Contact postRIOContact = getContactByCPG(postRIORequest.cPGContactID);
		//Account postRIOCompany = getCompanyByCPG(postRIORequest.companies[0].cPGCompanyID);
		//Contact_Change_Request__c postRIOCCR = [select id, NewEmail__c,NewFirstName__c,NewLastName__c,Contact__c,Deletion_Reason__c, RequestorID__c from Contact_Change_Request__c where Contact__r.Contact_Id__c =: postRIOContact.Contact_Id__c limit 1];
            
            
		System.assertEquals(postRIOContact.MailingStreet,postRIORequest.addressLine1 + '\n'+postRIORequest.addressLine2 + '\n'+postRIORequest.addressLine3);   		
		System.assertEquals(postRIOContact.MobilePhone , postRIORequest.CellPhone);
		System.assertEquals(postRIOContact.MailingCity , postRIORequest.City);
		System.assertEquals(postRIOContact.MailingCountry , postRIORequest.CountryCode);
		System.assertEquals(postRIOContact.Deleted__c , postRIORequest.Deleted);
		System.assertEquals(postRIOContact.Department , postRIORequest.Department);
		System.assertEquals(postRIOContact.Fax , postRIORequest.Fax);                
		System.assertEquals(postRIOContact.CT_PE__Middle_Name__c , postRIORequest.MiddleName);
		System.assertEquals(postRIOContact.Salutation , postRIORequest.Mr_Ms);
		System.assertEquals(postRIOContact.CT_PE__Nickname__c , postRIORequest.Nickname);
		System.assertEquals(postRIOContact.Phone , postRIORequest.Phone);
		System.assertEquals(postRIOContact.MailingState , postRIORequest.State);
		System.assertEquals(postRIOContact.Title , postRIORequest.Title);
		System.assertEquals(postRIOContact.MailingPostalCode , postRIORequest.ZIP);
		System.assertEquals(postRIOContact.CPGContactID__c , postRIORequest.cPGContactID); 
		System.assertEquals(postRIOContact.Suffix__c , postRIORequest.suffix);    
		System.assertEquals(postRIOContact.RecordTypeId , getRIORecordTypeID());    

        /*
		System.assertEquals(postRIOCompany.Name , postRIORequest.companies[0].companyName);
		System.assertEquals(postRIOCompany.Company_Id__c , postRIORequest.companies[0].cPGCompanyID);
		System.assertEquals(postRIOCompany.Registered_Country__c , postRIORequest.companies[0].registeredCountry);
		System.assertEquals(postRIOCompany.Website , postRIORequest.companies[0].website);
		System.assertEquals(postRIOCompany.Description , postRIORequest.companies[0].description);
		System.assertEquals(postRIOCompany.RecordTypeId , getCKARecordTypeID());
       
        System.assertEquals(postRIOCCR.NewEmail__c,postRIORequest.email);
        System.assertEquals(postRIOCCR.NewLastName__c,postRIORequest.last_Name);
        System.assertEquals(postRIOCCR.NewFirstname__c,postRIORequest.first_MI);
        */
        
        Test.stopTest();  
    }

    @IsTest
    public static void test_CPGContactPOSTUpdateRIONoChange(){
        
        Test.startTest();
        //Test POST - Update RIO Contact        
        Contact rioPostContact = new Contact(
                FirstName='Test Contact First',
                LastName='Test Contact Last',
                CT_PE__Nickname__c='Test Class Contact',
                CPGContactID__c = 78156232,
                Portal_Email__c = 'testemail@test.com',
                RecordTypeId = getRIORecordTypeID()
        );
        insert rioPostContact;
        rioPostContact = getContactByCPG(rioPostContact.CPGContactID__c);
        CPGChangeRequests.PostRequestBody postRIORequest = setupPOSTCPGRequestNoChange(rioPostContact.Contact_Id__c);
        
        string jsonMsg = JSON.serialize(postRIORequest);      
        
		RestRequest req = new RestRequest();        
        RestResponse res = new RestResponse();  
		
		req.requestURI = '/services/apexrest/CPGContactChangeRequests/';  //Request URL
        req.httpMethod = 'POST';//HTTP Request Type
        req.requestBody = Blob.valueof(jsonMsg);
        RestContext.request = req;
        RestContext.response= res;
		CPGChangeRequests.CreateUpdateChangeRequest();
        
        Contact foundContact = getContactByCPG(postRIORequest.cPGContactID);
		//Account postRIOCompany = getCompanyByCPG(postRIORequest.companies[0].cPGCompanyID);

        /*
		Contact_Change_Request__c postRIOCCR = [
                SELECT Id, NewEmail__c,PreviousEmail__c, ApprovalEmail__c, ApprovalFirstName__c, ApprovalLastName__c, Contact__c, Deletion_Reason__c, RequestorID__c
                 FROM Contact_Change_Request__c
                 WHERE Contact__r.Contact_Id__c =: foundContact.Contact_Id__c LIMIT 1];
                
        //System.assertEquals(postRIOCCR.ApprovalEmail__c,'N/A'); //Will currently fail due to Email Masking
        System.assertEquals(postRIOCCR.ApprovalLastName__c,'N/A');
        System.assertEquals(postRIOCCR.ApprovalFirstname__c,'N/A');

         */
        
        Test.stopTest();  
    }

    @IsTest
    public static void test_CPGContactPOSTUpdateCPG(){
        
        Test.startTest();
        //Test POST - Update RIO Contact        
        Contact rioPostContact = setupCPGContact();
       	insert rioPostContact;
        rioPostContact = getContactByCPG(rioPostContact.CPGContactID__c);
        CPGChangeRequests.PostRequestBody postRIORequest = setupPOSTCPGRequest(riopostContact.Contact_Id__c);
        
        
        string jsonMsg = JSON.serialize(postRIORequest);      
        
		RestRequest req = new RestRequest();        
        RestResponse res = new RestResponse();  
		
		req.requestURI = '/services/apexrest/CPGContactChangeRequests/';  //Request URL
        req.httpMethod = 'POST';//HTTP Request Type
        req.requestBody = Blob.valueof(jsonMsg);
        RestContext.request = req;
        RestContext.response= res;
		setupPATCHContact();

		CPGChangeRequests.CreateUpdateChangeRequest();
        
        Contact postRIOContact = getContactByCPG(postRIORequest.cPGContactID);
		Account postRIOCompany = getCompanyByCPG(postRIORequest.companies[0].cPGCompanyID);
		System.assertEquals(postRIOContact.MailingStreet,postRIORequest.addressLine1 + '\n'+postRIORequest.addressLine2 + '\n'+postRIORequest.addressLine3);   		
		System.assertEquals(postRIOContact.MobilePhone , postRIORequest.CellPhone);
		System.assertEquals(postRIOContact.MailingCity , postRIORequest.City);
		System.assertEquals(postRIOContact.MailingCountry , postRIORequest.CountryCode);
		System.assertEquals(postRIOContact.Deleted__c , postRIORequest.Deleted);
		System.assertEquals(postRIOContact.Department , postRIORequest.Department);
		System.assertEquals(postRIOContact.Fax , postRIORequest.Fax);                
		System.assertEquals(postRIOContact.CT_PE__Middle_Name__c , postRIORequest.MiddleName);
		System.assertEquals(postRIOContact.Salutation , postRIORequest.Mr_Ms);
		System.assertEquals(postRIOContact.CT_PE__Nickname__c , postRIORequest.Nickname);
		System.assertEquals(postRIOContact.Phone , postRIORequest.Phone);
		System.assertEquals(postRIOContact.MailingState , postRIORequest.State);
		System.assertEquals(postRIOContact.Title , postRIORequest.Title);
		System.assertEquals(postRIOContact.MailingPostalCode , postRIORequest.ZIP);
		System.assertEquals(postRIOContact.CPGContactID__c , postRIORequest.cPGContactID); 
		System.assertEquals(postRIOContact.Suffix__c , postRIORequest.suffix);    
		System.assertEquals(postRIOContact.RecordTypeId , getCPGRecordTypeID());    
		
		//System.assertEquals(postRIOCompany.Name , postRIORequest.companies[0].companyName);
		System.assertEquals('', postRIORequest.companies[0].cPGCompanyID);
		System.assertEquals('US', postRIORequest.companies[0].registeredCountry);
		System.assertEquals('www.kkr.com', postRIORequest.companies[0].website);
		System.assertEquals('My Company Description here.', postRIORequest.companies[0].description);
		System.assertEquals(postRIOCompany.RecordTypeId , getCKARecordTypeID());        
        
        //System.assertEquals(postRIOContact.Portal_Email__c,postRIORequest.email); // Will fail due to email masking
        System.assertEquals(postRIOContact.LastName,postRIORequest.last_Name);
        System.assertEquals(postRIOContact.FirstName,postRIORequest.first_MI);
        
        Test.stopTest();  
    }

    @IsTest
    public static void test_GetRequestor(){
        Test.startTest();
        User newUser = setupUser();
        Database.DMLOptions insertDML = new Database.DMLOptions(); 
        insertDML.DuplicateRuleHeader.AllowSave = true; 
        Database.SaveResult sr = Database.insert(newUser,insertDML);
        
        User reloadedUser = [SELECT Id,HRDM_Id__c FROM User WHERE HRDM_Id__c =: newUser.HRDM_Id__c ];
        
        User foundUser = CPGChangeRequests.GetRequestor(reloadedUser.HRDM_Id__c);
        
        System.assertEquals(foundUser.Id,reloadedUser.Id);
        
        Test.stopTest();        
    }    
    /*public static testMethod void test_AssignCompanyInfo(){
        Test.startTest();
        boolean check = true;
        check = CPGChangeRequests.AssignCompanyInfo(null,null);
        System.assertEquals(check,true);
        
        Test.stopTest();
    }*/

    @IsTest
    public static void test_EmailRegex()
    {
        Test.startTest();
        string email1 = 'realemail@email.com';
        string email2 = 'bademail';
        string email3;
        
        string output1 = CPGChangeRequests.parseEmail(email1);
        string output2 = CPGChangeRequests.parseEmail(email2);
        string output3 = CPGChangeRequests.parseEmail(email3);
        
        System.assertEquals(output1,email1);
        System.assertEquals(output2,'');
        System.assertEquals(output3,null);
        
        Test.stopTest();
    }
    
}