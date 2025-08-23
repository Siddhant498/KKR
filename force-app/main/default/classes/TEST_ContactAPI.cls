@isTest(SeeAllData=false)
public with sharing class TEST_ContactAPI {   

   /** private static string getCPGRecordTypeID(){
        return [SELECT Id FROM RecordType WHERE sObjectType = 'Contact' AND Name = 'CPG Contact' LIMIT 1].Id;        
    }        
    
    private static string getCKARecordTypeID(){
        return [SELECT Id FROM RecordType WHERE sObjectType = 'Account' AND Name = 'CKA' LIMIT 1].Id;        
    }**/
    
    private static User setupUser(){
        User testUser = new User();
        testUser.HRDM_Id__c = '9933510A-AB37-4147-9257-3ADE6B101533';
        
        return testUser;
    }
    private static Contact getContactByCPG(Decimal CPGId){
        return [SELECT MailingStreet,ID,
                                    Archived__c,
                                    Business_Area__c,
                                    Citizenship__c,
                                    Committees__c,
                                    //Contact_ID_Numeric__c,
                                    Contact_Id__c,
                                    Personal_Email__c,
                                    Cost_Center__c,
                                    Country_Team__c,
                                    CPGContactID__c,
                                    Deleted__c,
                                    Email,
                                    Employee_Id__c,
                                    Entity__c,
                                    Functional_Area__c,
                                    HRDM_Id__c,
                                    Industry__c,
                                    Industry_Roll_up__c,
                                    Industry_Team__c,
                                    Industry_2__c,
                                    Industry_3__c,
                                    RecordTypeId,
                                    RecordType.Name,
                                    Discretionary_Website_Access__c,
                                    Job_Group__c,
                                    Job_Title__c,
                                    FirstName,
                                    LastName,
                                    Name,
                                    CT_PE__Middle_Name__c,
                                    CT_PE__Nickname__c,
                                    Portal_Email__c,
                                    Portal_Username__c,
                                    Profit_Center__c,
                                    Status__c,
                                    Status_Category__c,
                                    Suffix__c,
                                    Title_Group__c,
                                    Use_Windows_ID__c,
                                    Web_Access__c,
                                    Salutation,
                                    Title,      
                                    Department,
                                    Phone,
                                    MobilePhone,
                                    Fax,
                                    Account.Company_Id__c,
                                    Account.CKA_ID__c,
                                    MailingAddress,
                                    OtherAddress,
                                    LastModifiedBy.HRDM_Id__c,
                                    CreatedBy.HRDM_Id__c,
                                    PCMS_Contact_Type__c,
                                    Contact_Sub_Type__c,
                                    Exclude_From_CPG__c,
                                    X2FA_Exempt__c
        FROM Contact where CPGContactID__c =:CPGId limit 1];
    }
    private static Account setupCompany()
    {
        Account cpgCompany = new Account();
        cpgCompany.CKA_ID__c = '22246878';
        cpgCompany.Company_Id__c = '11245787';
        cpgCompany.Name = 'KKR';
       // cpgCompany.RecordTypeId = getCKARecordTypeID();
        insert cpgCompany;
        return cpgCompany;
    }
    
    private static CT_PE__Permission__c setupAttributes(Contact contact)
    {
        CT_PE__Permission__c perm = new CT_PE__Permission__c();
        perm.CT_PE_Fund_Vehicle__c = setupFund().Id;
        perm.CT_PE__Account_Vehicle__c = setupInvestor(contact).Id;
         
        
        CT_PE__Permission_Type__c newPermType = new CT_PE__Permission_Type__c();
        newPermType.Name = 'Wire Instructions';
        INSERT newPermType;        
        newPermType = [SELECT Id FROM CT_PE__Permission_Type__c WHERE Name = 'Wire Instructions' LIMIT 1];        
        perm.CT_PE__Permission_Type__c = newPermType.Id;       
            
        perm.CT_PE__Contact__c = contact.Id;
        perm.CT_PE__Status__c = 'Active';
          
        insert perm;
        return perm;
    }
    
    private static CT_PE__Fund_Vehicle__c setupFund()
    {
        CT_PE__Fund_Vehicle__c fund = new CT_PE__Fund_Vehicle__c();
        fund.Name = 'Test Fund 123';            
        fund.PCMS_ID__c = '48393489';
        
        insert fund;
        return fund;
    }
    
    private static CT_PE__Account_Vehicle__c setupInvestor(Contact contact)
    {
        CT_PE__Account_Vehicle__c investor = new CT_PE__Account_Vehicle__c();
        investor.Name = 'Test Investor 123';   
        investor.IRIS_ID__c = '42399548';
        investor.CT_PE__Account__c = contact.AccountId;
        
        insert investor;
        return investor;
    }
    
    public static testMethod void TEST_ContactAPI(){      
        Test.startTest();
             
        Contact conrec = new Contact();              
        conrec.Contact_Id__c = '43279043321';
        conrec.CPGContactID__c= 99999123;
        conrec.Employee_Id__c = '58349034';
        conrec.HRDM_Id__c = '9933510A-AB37-4147-9257-3ADE6B101533';
        conrec.Salutation = 'Ms.';
        conrec.FirstName='Test Contact First';
        conrec.LastName='Test Contact Last';
        conrec.CT_PE__Nickname__c='Test Class Contact';
        conrec.CT_PE__Middle_Name__c = 'Middle Test';
        conrec.Suffix__c = 'III';
        conrec.Portal_Username__c = 'portalUserTest';
        conrec.Email = 'apex.test@test.com';
        conrec.Use_Windows_ID__c = false;
        conrec.Web_Access__c = true;
        conrec.Discretionary_Website_Access__c = true;
        conrec.Title = 'Developer';
        conrec.Personal_Email__c = 'personal.apex.test@test.com';
        conrec.Phone = '123-456-7890';
        conrec.MobilePhone = '0987-654-321';
        conrec.Fax = '567-789-1234';
        conrec.Business_Area__c = 'Business Area Test';
        conrec.Citizenship__c = 'USA';
        conrec.Committees__c = 'Committee 1';
        conrec.Cost_Center__c = '60R01MUR01';
        conrec.Country_Team__c = 'Barbados';
        conrec.Entity__c = 'Test Entity 1';
        conrec.Functional_Area__c = 'Test Area 2';
        conrec.Industry__c = 'Energy';
        conrec.Job_Group__c = 'Job Group 1';
        conrec.Job_Title__c = 'Job Title 3';
        conrec.Profit_Center__c = 'Profit Center1';
        conrec.Status__c = 'Active';
        conrec.Status_Category__c = 'Employee';
        conrec.Title_Group__c = 'Title Group 2';
        conrec.Archived__c = false;
        conrec.Deleted__c = false;
        conrec.PCMS_Contact_Type__c = 'KKR Provider';
        conrec.Contact_Sub_Type__c = 'Lender';
       conrec.X2FA_Exempt__c=true;
        
       // conrec.RecordTypeId = getCPGRecordTypeID();   
            
        
        conrec.MailingCity = 'New York';
        conrec.MailingCountry = 'United States';
        conrec.MailingPostalCode = '10016';
        conrec.MailingState = 'New York';
        conrec.MailingStreet = '230 E 34th St\nApt 100\nLine 3';     
        
        conrec.OtherCity = 'Union City';
        conrec.OtherCountry = 'United States';
        conrec.OtherPostalCode = '07087';
        conrec.OtherState = 'New Jersey';
        conrec.OtherStreet = '2821 Bergenline Ave\nApt 110\nLine 4';     
                
        conrec.AccountId = setupCompany().Id;
        INSERT conrec;
        
        Contact_Change_Request__c changeRequest = new Contact_Change_Request__c();
        changeRequest.RequestType__c = 'Approval';
        //changeRequest.Status__c = 'Pending';
        changeRequest.Contact__c = conrec.Id;
        insert changeRequest;
        setupAttributes(conrec);
        
        
        ContactAPI.GetContactResponse response = new ContactAPI.GetContactResponse();
        ContactAPI.GetContactResponse responseObj= new ContactAPI.GetContactResponse();
        ContactAPI.GetPersContactResponse responseObjOne = new ContactAPI.GetPersContactResponse();
        responseObj = response;
        
        conrec = getContactByCPG(99999123);
        System.debug('Initial Insert Contact Id: ' + conrec.Contact_Id__c);
            
        CT_PE__Permission__c newPerm = new CT_PE__Permission__c();
        //newPerm = setupPermissions(conrec);
    
        RestRequest req = new RestRequest();        
        RestResponse res = new RestResponse();  
        string contactId = String.valueOf(conrec.Contact_Id__c);        
        req.requestURI = '/services/apexrest/getcontact/'+contactId;  //Request URL                
        req.httpMethod = 'GET';//HTTP Request Type
        req.params.put('permissions', 'true');
        
        RestContext.request = req;
        RestContext.response = res;
        ContactAPI.getContactById();
        //responseObj = (ContactAPI.GetContactResponse)JSON.deserializeStrict(RestContext.response.responseBody.toString(),ContactAPI.GetContactResponse.class);
        responseObjOne = (ContactAPI.GetPersContactResponse)JSON.deserializeStrict(RestContext.response.responseBody.toString(),ContactAPI.GetPersContactResponse.class);
        
        /*System.assertEquals(responseObj.sfId, conrec.id);
        System.assertEquals(responseObj.cPGContactId, conrec.CPGContactID__c);
        System.assertEquals(responseObj.employeeId, conrec.Employee_Id__c);
        //System.assertEquals(responseObj.hRDMId, conrec.HRDM_Id__c);
        System.assertEquals(responseObj.salutation, conrec.Salutation);
        System.assertEquals(responseObj.name, conrec.Name);
        System.assertEquals(responseObj.firstName, conrec.FirstName);
       // System.assertEquals(responseObj.nickName, conrec.CT_PE__Nickname__c);
        System.assertEquals(responseObj.middleName, conrec.CT_PE__Middle_Name__c);
        System.assertEquals(responseObj.lastName, conrec.LastName);
        System.assertEquals(responseObj.suffix, conrec.Suffix__c);
        System.assertEquals(responseObj.portalUsername, conrec.Portal_Username__c);
        System.assertEquals(responseObj.email, conrec.Portal_Email__c);
        System.assertEquals(responseObj.useWindowsID, conrec.Use_Windows_ID__c);
        System.assertEquals(responseObj.webAccess, conrec.Web_Access__c);
        System.assertEquals(responseObj.internalAccess, conrec.Discretionary_Website_Access__c);
        System.assertEquals(responseObj.title, conrec.Title);
        System.assertEquals(responseObj.department, conrec.Department);
        System.assertEquals(responseObj.correspondenceEmail, conrec.Email);
        System.assertEquals(responseObj.workPhone, conrec.Phone);
        System.assertEquals(responseObj.mobilePhone, conrec.MobilePhone);
        System.assertEquals(responseObj.fax, conrec.Fax);
        System.assertEquals(responseObj.archived, conrec.Archived__c);
        System.assertEquals(responseObj.deleted, conrec.Deleted__c);
          System.assertEquals(responseObj.recordType, conrec.RecordType.Name); 
          System.assertEquals(responseObj.contactType,conrec.PCMS_Contact_Type__c);
        System.assertEquals(responseObj.contactSubType,conrec.Contact_Sub_Type__c);
        
        System.assertEquals(responseObj.companyID,'22246878');
        System.assertEquals(responseObj.cPGCompanyID,'11245787');
        
        //Mailing Address
        System.assertEquals(responseObj.primaryCity,'New York');
        System.assertEquals(responseObj.primaryCountryID,'United States');
        System.assertEquals(responseObj.primaryZip,'10016');
        System.assertEquals(responseObj.primaryState,'New York');
        System.assertEquals(responseObj.primaryAddress1,'230 E 34th St');
        System.assertEquals(responseObj.primaryAddress2,'Apt 100');
        System.assertEquals(responseObj.primaryAddress3,'Line 3');
        
        //Other Address
        System.assertEquals(responseObj.x2FAExempt,true);
       // System.assertEquals(responseObj.secondaryCountryID,'United States');
      //  System.assertEquals(responseObj.secondaryZip,'07087');
     //   System.assertEquals(responseObj.secondaryState,'New Jersey');
      //  System.assertEquals(responseObj.secondaryAddress1,'2821 Bergenline Ave');
      //  System.assertEquals(responseObj.secondaryAddress2,'Apt 110');
        //System.assertEquals(responseObj.secondaryAddress3,'Line 4');*/
        
        
        Test.stopTest();
        
    }
    
    
}