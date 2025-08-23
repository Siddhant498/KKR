@isTest(SeeAllData=false)
public with sharing class TEST_CPGGetContact {   

    private static string getCPGRecordTypeID(){
        return [SELECT Id FROM RecordType WHERE sObjectType = 'Contact' AND Name = 'CPG Contact' LIMIT 1].Id;        
    }        
    
    private static string getCKARecordTypeID(){
        return [SELECT Id FROM RecordType WHERE sObjectType = 'Account' AND Name = 'CKA' LIMIT 1].Id;        
    }
    
    private static User setupUser(){
        User testUser = new User();
        testUser.HRDM_Id__c = '9933510A-AB37-4147-9257-3ADE6B101533';
        
        return testUser;
    }
    private static Contact getContactByCPG(Decimal CPGId){
        return [SELECT MailingStreet,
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
        cpgCompany.Name = 'Test Company 1';
        cpgCompany.RecordTypeId = getCKARecordTypeID();
        insert cpgCompany;
        return cpgCompany;
    }
    
    private static CT_PE__Permission__c setupPermissions(Contact contact)
    {
        CT_PE__Permission__c perm = new CT_PE__Permission__c();
        perm.CT_PE_Fund_Vehicle__c = setupFund().Id;
        perm.CT_PE__Account_Vehicle__c = setupInvestor(contact).Id;
        perm.CT_PE__Status__c = 'Active';
        
        CT_PE__Permission_Type__c newPermType = new CT_PE__Permission_Type__c();
        newPermType.Name = 'Test Perm Type 123';
        newPermType.Type__c = 'set';
        INSERT newPermType;  
        
        newPermType = [SELECT Id, Type__c FROM CT_PE__Permission_Type__c WHERE Name = 'Test Perm Type 123' LIMIT 1]; 
        
        perm.CT_PE__Permission_Type__c = newPermType.Id;       
            
        perm.CT_PE__Contact__c = contact.Id;
        
        Implicit_Permission__c impperm1 = new Implicit_Permission__c();
        impperm1.Inherited_Permission_Type__c = newPermType.Id;
        impperm1.Parent_Permission_Type__c = newPermType.Id;
        insert impperm1;
        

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
    
    public static testMethod void test_CPGContactGet(){      
        Test.startTest();
             
        Contact cpgContact = new Contact();              
        cpgContact.Contact_Id__c = '43279043321';
        cpgContact.CPGContactID__c = 99999123;
        cpgContact.Employee_Id__c = '58349034';
        cpgContact.HRDM_Id__c = '9933510A-AB37-4147-9257-3ADE6B101533';
        cpgContact.Salutation = 'Ms.';
        cpgContact.FirstName='Test Contact First';
        cpgContact.LastName='Test Contact Last';
        cpgContact.CT_PE__Nickname__c='Test Class Contact';
        cpgContact.CT_PE__Middle_Name__c = 'Middle Test';
        cpgContact.Suffix__c = 'III';
        cpgContact.Portal_Username__c = 'portalUserTest';
        cpgContact.Email = 'apex.test@test.com';
        cpgContact.Use_Windows_ID__c = false;
        cpgContact.Web_Access__c = true;
        cpgContact.Discretionary_Website_Access__c = true;
        cpgContact.Title = 'Developer';
        cpgContact.Personal_Email__c = 'personal.apex.test@test.com';
        cpgContact.Phone = '123-456-7890';
        cpgContact.MobilePhone = '0987-654-321';
        cpgContact.Fax = '567-789-1234';
        cpgContact.Business_Area__c = 'Business Area Test';
        cpgContact.Citizenship__c = 'USA';
        cpgContact.Committees__c = 'Committee 1';
        cpgContact.Cost_Center__c = '60R01MUR01';
        cpgContact.Country_Team__c = 'Barbados';
        cpgContact.Entity__c = 'Test Entity 1';
        cpgContact.Functional_Area__c = 'Test Area 2';
        cpgContact.Industry__c = 'Energy';
        cpgContact.Job_Group__c = 'Job Group 1';
        cpgContact.Job_Title__c = 'Job Title 3';
        cpgContact.Profit_Center__c = 'Profit Center1';
        cpgContact.Status__c = 'Active';
        cpgContact.Status_Category__c = 'Employee';
        cpgContact.Title_Group__c = 'Title Group 2';
        cpgContact.Archived__c = false;
        cpgContact.Deleted__c = false;
        cpgContact.PCMS_Contact_Type__c = 'KKR Provider';
        cpgContact.Contact_Sub_Type__c = 'Lender';
        
        cpgContact.RecordTypeId = getCPGRecordTypeID();   
            
        
        cpgContact.MailingCity = 'New York';
        cpgContact.MailingCountry = 'United States';
        cpgContact.MailingPostalCode = '10016';
        cpgContact.MailingState = 'New York';
        cpgContact.MailingStreet = '230 E 34th St\nApt 100\nLine 3';     
        
        cpgContact.OtherCity = 'Union City';
        cpgContact.OtherCountry = 'United States';
        cpgContact.OtherPostalCode = '07087';
        cpgContact.OtherState = 'New Jersey';
        cpgContact.OtherStreet = '2821 Bergenline Ave\nApt 110\nLine 4';     
                
        cpgContact.AccountId = setupCompany().Id;
        INSERT cpgContact;
        
        
        CPGGetContact.GetContactResponse response = new CPGGetContact.GetContactResponse();
        CPGGetContact.GetResponseObj responseObj= new CPGGetContact.GetResponseObj();
        responseObj.contact = response;
        
        cpgContact = getContactByCPG(99999123);
        System.debug('Initial Insert Contact Id: ' + cpgContact.Contact_Id__c);
            
        CT_PE__Permission__c newPerm = new CT_PE__Permission__c();
        newPerm = setupPermissions(cpgContact);
        
        CT_PE__Fund_Vehicle__c fund = new CT_PE__Fund_Vehicle__c();
        fund.Name = 'Test 123';            
        fund.PCMS_ID__c = '483489';        
        insert fund;
        
        CT_PE__Account_Vehicle__c investor = new CT_PE__Account_Vehicle__c();
        investor.Name = 'Test 123';   
        investor.IRIS_ID__c = '4239957848';
        investor.CT_PE__Account__c = cpgContact.AccountId;        
        insert investor;
        
        CT_PE__Permission__c perm = new CT_PE__Permission__c();
        perm.CT_PE_Fund_Vehicle__c = fund.Id;
        perm.CT_PE__Account_Vehicle__c = investor.Id;
        perm.CT_PE__Status__c = 'Active';
        
        CT_PE__Permission_Type__c newPermType = new CT_PE__Permission_Type__c();
        newPermType.Name = 'Reporting & PortCo Documents';
        newPermType.Type__c = 'set';
        INSERT newPermType;  
        
        newPermType = [SELECT Id, Type__c FROM CT_PE__Permission_Type__c WHERE Name = 'Reporting & PortCo Documents' LIMIT 1]; 
        
        perm.CT_PE__Permission_Type__c = newPermType.Id;       
            
        perm.CT_PE__Contact__c = cpgContact.Id;
        
        Implicit_Permission__c impperm1 = new Implicit_Permission__c();
        impperm1.Inherited_Permission_Type__c = newPermType.Id;
        impperm1.Parent_Permission_Type__c = newPermType.Id;
        insert impperm1;
        

        insert perm;
    
        RestRequest req = new RestRequest();        
        RestResponse res = new RestResponse();  
        string contactId = String.valueOf(cpgContact.Contact_Id__c);        
        req.requestURI = '/services/apexrest/CPGContacts/'+contactId;  //Request URL                
        req.httpMethod = 'GET';//HTTP Request Type
        
        RestContext.request = req;
        RestContext.response = res;
        CPGGetContact.getContactById();
        
        responseObj = (CPGGetContact.GetResponseObj)JSON.deserializeStrict(RestContext.response.responseBody.toString(),CPGGetContact.GetResponseObj.class);
        
        System.assertEquals(responseObj.contact.cPGContactId, cpgContact.CPGContactId__c);
        System.assertEquals(responseObj.contact.employeeId, cpgContact.Employee_Id__c);
        System.assertEquals(responseObj.contact.hRDMId, cpgContact.HRDM_Id__c);
        System.assertEquals(responseObj.contact.salutation, cpgContact.Salutation);
        System.assertEquals(responseObj.contact.name, cpgContact.Name);
        System.assertEquals(responseObj.contact.firstName, cpgContact.FirstName);
        System.assertEquals(responseObj.contact.nickName, cpgContact.CT_PE__Nickname__c);
        System.assertEquals(responseObj.contact.middleName, cpgContact.CT_PE__Middle_Name__c);
        System.assertEquals(responseObj.contact.lastName, cpgContact.LastName);
        System.assertEquals(responseObj.contact.suffix, cpgContact.Suffix__c);
        System.assertEquals(responseObj.contact.portalUsername, cpgContact.Portal_Username__c);
        System.assertEquals(responseObj.contact.email, cpgContact.Portal_Email__c);
        System.assertEquals(responseObj.contact.useWindowsID, cpgContact.Use_Windows_ID__c);
        System.assertEquals(responseObj.contact.webAccess, cpgContact.Web_Access__c);
        System.assertEquals(responseObj.contact.internalAccess, cpgContact.Discretionary_Website_Access__c);
        System.assertEquals(responseObj.contact.title, cpgContact.Title);
        System.assertEquals(responseObj.contact.department, cpgContact.Department);
        System.assertEquals(responseObj.contact.correspondenceEmail, cpgContact.Email);
        System.assertEquals(responseObj.contact.workPhone, cpgContact.Phone);
        System.assertEquals(responseObj.contact.mobilePhone, cpgContact.MobilePhone);
        System.assertEquals(responseObj.contact.fax, cpgContact.Fax);
        System.assertEquals(responseObj.contact.businessArea, cpgContact.Business_Area__c);
        System.assertEquals(responseObj.contact.citizenship, cpgContact.Citizenship__c);
        System.assertEquals(responseObj.contact.committees, cpgContact.Committees__c);
        System.assertEquals(responseObj.contact.costCenter, cpgContact.Cost_Center__c);
        System.assertEquals(responseObj.contact.countryTeams, cpgContact.Country_Team__c);
        System.assertEquals(responseObj.contact.entity, cpgContact.Entity__c);
        System.assertEquals(responseObj.contact.functionalArea, cpgContact.Functional_Area__c);
        System.assertEquals(responseObj.contact.industry, cpgContact.Industry__c);
        System.assertEquals(responseObj.contact.industryRollUp, cpgContact.Industry_Roll_up__c);
        System.assertEquals(responseObj.contact.industry1, cpgContact.Industry_Team__c);
        System.assertEquals(responseObj.contact.industry2, cpgContact.Industry_2__c);
        System.assertEquals(responseObj.contact.industry3, cpgContact.Industry_3__c);
        System.assertEquals(responseObj.contact.jobGroup, cpgContact.Job_Group__c);
        System.assertEquals(responseObj.contact.jobTitle, cpgContact.Job_Title__c);
        System.assertEquals(responseObj.contact.profitCenter, cpgContact.Profit_Center__c);
        System.assertEquals(responseObj.contact.status, cpgContact.Status__c);
        System.assertEquals(responseObj.contact.statusCategory, cpgContact.Status_Category__c);
        System.assertEquals(responseObj.contact.titleGroup, cpgContact.Title_Group__c);
        System.assertEquals(responseObj.contact.archived, cpgContact.Archived__c);
        System.assertEquals(responseObj.contact.deleted, cpgContact.Deleted__c);
        System.assertEquals(responseObj.contact.lastModifiedUser, cpgContact.LastModifiedBy.HRDM_Id__c); 
        System.assertEquals(responseObj.contact.createdByUser, cpgContact.CreatedBy.HRDM_Id__c); 
        System.assertEquals(responseObj.contact.recordType, cpgContact.RecordType.Name); 
        System.assertEquals(responseObj.contact.excludeFromCPG,cpgContact.Exclude_From_CPG__c);
        System.assertEquals(responseObj.contact.contactType,cpgContact.PCMS_Contact_Type__c);
        System.assertEquals(responseObj.contact.contactSubType,cpgContact.Contact_Sub_Type__c);
        
        System.assertEquals(responseObj.contact.companyID,'22246878');
        System.assertEquals(responseObj.contact.cPGCompanyID,'11245787');
        
        //Mailing Address
        System.assertEquals(responseObj.contact.primaryCity,'New York');
        System.assertEquals(responseObj.contact.primaryCountryID,'United States');
        System.assertEquals(responseObj.contact.primaryZip,'10016');
        System.assertEquals(responseObj.contact.primaryState,'New York');
        System.assertEquals(responseObj.contact.primaryAddress1,'230 E 34th St');
        System.assertEquals(responseObj.contact.primaryAddress2,'Apt 100');
        System.assertEquals(responseObj.contact.primaryAddress3,'Line 3');
        
        //Other Address
        System.assertEquals(responseObj.contact.secondaryCity,'Union City');
        System.assertEquals(responseObj.contact.secondaryCountryID,'United States');
        System.assertEquals(responseObj.contact.secondaryZip,'07087');
        System.assertEquals(responseObj.contact.secondaryState,'New Jersey');
        System.assertEquals(responseObj.contact.secondaryAddress1,'2821 Bergenline Ave');
        System.assertEquals(responseObj.contact.secondaryAddress2,'Apt 110');
        System.assertEquals(responseObj.contact.secondaryAddress3,'Line 4');
        
        
        Test.stopTest();
        
    }
    
  

    
    
}