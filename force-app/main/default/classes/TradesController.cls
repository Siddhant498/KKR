/*********************************************************************************************
 * @description       : Trade data retrive by Global Atlantic(GA)
 * @test class: TEST_TradeController
 * Modifications Log
 * Date         Modified by                               Modification
 * 
 * 01-01-2024   mahesh.dobariya@consultant.kkr.com   -    Plus-2122   -   Updated filter date with lastmodifieddate and added createddate and lastmodifieddate in the response;
 * 05-15-2024   mahesh.dobariya@consultant.kkr.com   -    Plus-2122   -   Added Trade_Type__c in ('Sale','Sale Cancellation','Pending Sale') and public string tradeType, returning Trade_Type__c, LastModifiedDate, CreatedDate;
 * 09-10-2014   mahesh.dobariya@consultant.kkr.com   -    Plus-2482   -   Added Posting_Date__c, Trade_Class__c,Total_Shares__c, IsDeleted. And query modified with 'ALL ROWS'
 * 25-06-2025   Ness Digital Engineering             -    Plus-4323   -   replace Data_Link2__DDL_RepID__c with CRD__c
 */

@RestResource(urlMapping='/getTrades/*')
global with sharing class TradesController {
    public class GetResponseObj 
    {        
        public List<GetTradeResponse> trades;
    }
    
    public class GetTradeResponse
    {
        public string tradeId;
        public decimal amount;
        public date tradeDate;
        public string productName;
        public string productId;
        public string firmCRDId;
        public string repCRDId;
        public string email;
        public string firstName;
        public String mailingCity;
        public string lastName;
        public string middleName;       
        public string mailingStreet;       
        public string mailingState;
        public string mailingPostalCode;
        public string mailingCountry;
        public date birthdate;
        public string shareClass;
        public string tradeType;
        public datetime lastModifiedDate;
        public datetime createdDate;
        public date postingDate;
        public string tradeClass;
        public decimal totalShares;
        public boolean isDeleted;
    }
    
    private class ErrorObj
    {
        public string msg;
        public string description;
        public string salesforceId;
    }
    
    @HttpGet
    global static void getTrades()
    {     
        RestRequest request = RestContext.request;
        integer daysLimit = Integer.valueOf(request.params.get('daysRange'));
        Date todayDate = Date.today();
        Date tradeModifiedDateSince = todayDate.addDays(-daysLimit);
        //PLUS-4323 replace Data_Link2__DDL_RepID__c with CRD__c
        List<Trade__c> foundTrades = [select Name,  Amount__c, Trade_Date__c, Fund_Product__r.Name, Fund_Product__r.Appian_ID__c, Company_Platform__r.Firm_CRD__c, 
                                      Advisor__r.CRD__c, Advisor__r.Email, Advisor__r.FirstName, Advisor__r.LastName, Advisor__r.CT_PE__Middle_Name__c, 
                                      Advisor__r.Discovery_Date_of_Birth_Full__c, Advisor__r.MailingStreet, Advisor__r.MailingCity, Advisor__r.MailingState, 
                                      Advisor__r.MailingCountry, Advisor__r.MailingPostalCode, Trade_Type__c, LastModifiedDate, CreatedDate, Trade_Class__c, Total_Shares__c, Posting_Date__c, IsDeleted
                                      from Trade__c where 
                                      Fund_Product__r.GA_Partnership__c = 'Yes' AND Company_Platform__r.GA_Partnership__c = 'Yes' and
                                      LastModifiedDate >= :tradeModifiedDateSince and Trade_Type__c in ('Sale','Sale Cancellation','Pending Sale')
                                      order by LastModifiedDate desc limit 2 ALL ROWS];
        List<GetTradeResponse> tradeResponseList = new List<GetTradeResponse>();
        if(foundTrades.isEmpty()){
            
        }
        if(!foundTrades.isEmpty())
        {   
            for(Trade__c foundTrade: foundTrades)
            {
                
                // Trade__c foundTrade = foundTrades[0];
                //Load Response Object
                GetTradeResponse tradeResponse = new GetTradeResponse();            
                tradeResponse.tradeId = foundTrade.Name;
                tradeResponse.amount = foundTrade.Amount__c;
                tradeResponse.tradeDate = foundTrade.Trade_Date__c;
                tradeResponse.productName = foundTrade.Fund_Product__r.Name;
                tradeResponse.productId = foundTrade.Fund_Product__r.Appian_ID__c;
                tradeResponse.firmCRDId = foundTrade.Company_Platform__r.Firm_CRD__c;
                //tradeResponse.repCRDId = foundTrade.Advisor__r.Data_Link2__DDL_RepID__c;
                tradeResponse.repCRDId = foundTrade.Advisor__r.CRD__c;//PLUS-4323
                tradeResponse.firstName = foundTrade.Advisor__r.FirstName;
                tradeResponse.lastName = foundTrade.Advisor__r.LastName;
                tradeResponse.email = foundTrade.Advisor__r.Email;
                tradeResponse.middleName = foundTrade.Advisor__r.CT_PE__Middle_Name__c;                
                tradeResponse.mailingStreet = foundTrade.Advisor__r.MailingStreet;       
                tradeResponse.mailingCity = foundTrade.Advisor__r.MailingCity;
                tradeResponse.mailingState = foundTrade.Advisor__r.MailingState;
                tradeResponse.mailingPostalCode = foundTrade.Advisor__r.MailingPostalCode;
                tradeResponse.mailingCountry = foundTrade.Advisor__r.MailingCountry;
                tradeResponse.birthdate = foundTrade.Advisor__r.Discovery_Date_of_Birth_Full__c;
                tradeResponse.shareClass = '';
                tradeResponse.tradeType = foundTrade.Trade_Type__c;
                tradeResponse.lastModifiedDate = foundTrade.LastModifiedDate;
                tradeResponse.createdDate = foundTrade.CreatedDate;
                tradeResponse.postingDate = foundTrade.Posting_Date__c;
                tradeResponse.tradeClass = foundTrade.Trade_Class__c;
                tradeResponse.totalShares = foundTrade.Total_Shares__c;
                tradeResponse.isDeleted = foundTrade.IsDeleted;
                
                tradeResponseList.add(tradeResponse);
            }
        }
        
        RestResponse res = RestContext.response;
        //Populate response body with Trades object
        res.addHeader('Content-Type', 'application/json');
        res.responseBody = Blob.valueOf(JSON.serialize(tradeResponseList));
    }
    
}