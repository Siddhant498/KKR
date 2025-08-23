/*********************************************************************************************
 * @description       : Trade data retrive by Global Atlantic(GA)
 * @test class: TradeController
 * Modifications Log
 * Date         Modified by                               Modification
 * 05-15-2024   mahesh.dobariya@consultant.kkr.com   -    Plus-2122
 * 25-06-2025   Ness Digital Engineering             -    Plus-4323
 */

@isTest(SeeAllData=false)
public with sharing class TEST_TradeController {   
   
    public static void setupData(){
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
        
            
        conrec.MailingCity = 'New York';
        conrec.MailingCountry = 'United States';
        conrec.MailingPostalCode = '10016';
        conrec.MailingState = 'New York';
        conrec.MailingStreet = '230 E 34th St\nApt 100\nLine 3';     
                
        conrec.Discovery_Date_of_Birth_Full__c = Date.newInstance(1980, 01, 01);
        conrec.CRD__c = '123'; // PLUS-2523
        
        Account company = new Account();
        company.CKA_ID__c = '22246878';
        company.Company_Id__c = '11245787';
        company.Firm_CRD__c = '123';
        company.GA_Partnership__c = 'Yes';
        company.Name = 'KKR';
        
        insert company;
        
        conrec.AccountId = company.Id;
        INSERT conrec;
        
        CT_PE__Fund__c fund = new CT_PE__Fund__c();
        fund.Name = 'Test Fund 123';            
        fund.Appian_ID__c= '48393489';
        fund.GA_Partnership__c = 'Yes';
        insert fund;
        
		Trade__c trade = new Trade__c();
        trade.Amount__c = 100000;            
        trade.Trade_Date__c = Date.today()+1;
        trade.Fund_Product__c = fund.id;
        trade.Advisor__c = conrec.id;
        trade.Company_Platform__c = company.Id;
        trade.Trade_Type__c = 'Sale';
        insert trade;
    }
    
    public static testMethod void TEST_getTrades()
    {           
        Test.startTest();
             
    	setupData();

        RestRequest req = new RestRequest();        
        RestResponse res = new RestResponse();  
       
        req.requestURI = '/services/apexrest/getTrades';  //Request URL          
        req.params.put('daysRange','365');
        req.httpMethod = 'GET';//HTTP Request Type
        
        RestContext.request = req;
        RestContext.response = res;
        TradesController.getTrades();
        
        Test.stopTest();
        }    
}