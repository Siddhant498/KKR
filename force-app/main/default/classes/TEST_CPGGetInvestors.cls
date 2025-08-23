@isTest(SeeAllData=false)
public with sharing class TEST_CPGGetInvestors {   

    private static string getContactRecordTypeID(){
        return [SELECT Id FROM RecordType WHERE sObjectType = 'Contact' AND Name = 'External Contact' LIMIT 1].Id;        
    }        
    
    private static string getCKARecordTypeID(){
        return [SELECT Id FROM RecordType WHERE sObjectType = 'Account' AND Name = 'CKA' LIMIT 1].Id;        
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
        INSERT newPermType;        
        newPermType = [SELECT Id FROM CT_PE__Permission_Type__c WHERE Name = 'Test Perm Type 123' LIMIT 1];        
        perm.CT_PE__Permission_Type__c = newPermType.Id;       
            
        perm.CT_PE__Contact__c = contact.Id;
          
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
    
    public static testMethod void test_CPGInvestorGet(){ 
        
        System.Test.startTest();
             
        Contact contact = new Contact();              
        contact.Contact_Id__c = '43279043321';
        contact.CPGContactID__c = 99999123;
        contact.Employee_Id__c = '58349034';
        contact.HRDM_Id__c = '9933510A-AB37-4147-9257-3ADE6B101533';
        contact.Salutation = 'Ms.';
        contact.FirstName='Test Contact First';
        contact.LastName='Test Contact Last';
        contact.CT_PE__Nickname__c='Test Class Contact';
        contact.CT_PE__Middle_Name__c = 'Middle Test';
        contact.Suffix__c = 'III';
        contact.Portal_Username__c = 'portalUserTest';
        contact.Email = 'apex.test@test.com';
        contact.Use_Windows_ID__c = false;
        contact.Web_Access__c = true;
        contact.Discretionary_Website_Access__c = true;
        contact.Title = 'Developer';
        contact.Personal_Email__c = 'personal.apex.test@test.com';
        contact.Phone = '123-456-7890';
        contact.MobilePhone = '0987-654-321';
        contact.Fax = '567-789-1234';
        contact.Business_Area__c = 'Business Area Test';
        contact.Citizenship__c = 'USA';
        contact.Committees__c = 'Committee 1';
        contact.Cost_Center__c = '60R01MUR01';
        contact.Country_Team__c = 'Barbados';
        contact.Entity__c = 'Test Entity 1';
        contact.Functional_Area__c = 'Test Area 2';
        contact.Industry__c = 'Energy';
        contact.Job_Group__c = 'Job Group 1';
        contact.Job_Title__c = 'Job Title 3';
        contact.Profit_Center__c = 'Profit Center1';
        contact.Status__c = 'Active';
        contact.Status_Category__c = 'Employee';
        contact.Title_Group__c = 'Title Group 2';
        contact.Archived__c = false;
        contact.Deleted__c = false;
        
        contact.RecordTypeId = getContactRecordTypeID();   
            
        
        contact.MailingCity = 'New York';
        contact.MailingCountry = 'United States';
        contact.MailingPostalCode = '10016';
        contact.MailingState = 'New York';
        contact.MailingStreet = '230 E 34th St\nApt 100\nLine 3';     
        
        contact.OtherCity = 'Union City';
        contact.OtherCountry = 'United States';
        contact.OtherPostalCode = '07087';
        contact.OtherState = 'New Jersey';
        contact.OtherStreet = '2821 Bergenline Ave\nApt 110\nLine 4';     
                
        contact.AccountId = setupCompany().Id;
        INSERT contact;                
        
		Contact foundContact = [SELECT Id,
                                AccountId,
                                Contact_Id__c FROM Contact WHERE Contact_Id__c =: contact.Contact_Id__c];
        
        CT_PE__Permission__c newPerm = new CT_PE__Permission__c();
        newPerm = setupPermissions(foundContact);
        
        RestRequest req = new RestRequest();        
        RestResponse res = new RestResponse();  
        string contactId = String.valueOf(foundContact.Contact_Id__c);
    
       
        
        req.requestURI = '/services/apexrest/CPGInvestors?id=' + contactId + '&perm=';  //Request URL
        req.params.put('id',contactId);
        req.params.put('perm','');
        req.httpMethod = 'GET';//HTTP Request Type
        
        RestContext.request = req;
        RestContext.response = res;
        CPGGetInvestors.getInvestorsByContactId();
        
        CPGGetInvestors.GetResponse responseObj= new CPGGetInvestors.GetResponse();
        
        responseObj = (CPGGetInvestors.GetResponse)JSON.deserializeStrict(RestContext.response.responseBody.toString(),CPGGetInvestors.GetResponse.class);
        
        Set<string> investors = new Set<string>();
        investors.add('42399548');
        
        System.assertEquals(responseObj.lastPermId, null);
        System.assertEquals(responseObj.investorIds, investors);
        System.Test.stopTest();
        
    }
    
}