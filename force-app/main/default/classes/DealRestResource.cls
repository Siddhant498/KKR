@RestResource(urlMapping='/Deal/*')
global with sharing class DealRestResource {

    
    @HttpGet
    global static void doGet() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        String dealId = req.requestURI.substring(req.requestURI.lastIndexOf('/')+1);
        CT_PE__Project__c result = [SELECT  Id, CT_PE__Account__r.Name, Name, Project_Name__c, toLabel(Industry_Team__c), toLabel(CT_PE__Status__c), GICS_Id__c,
                                    Deal_Budget_Expenditure__c,Geography__c, Exp_Closing_Date_REE__c, BU__c, Currency_Equity_Need_Common__c,
                                    Equity_Need_Common__c, Equity_Need_Common_USD__c, Platform_Details__c, Platform_Deal__c, Deal_Aux__r.Deal_Counsel_Emails__c,
                                    Currency_KKR_Investment_Common__c,RE__c, Deal_Aux__r.KKR_AM_POC_Emails__c, Debt_Quantum_REE__c, Lender_REEV2__c, Lender_Other_REE__c,
                                    Deal_Aux__r.Deal_Counsel_Formatted__c, KKR_Investment_Common_USD__c, CurrencyISOCode,
                                    Deal_Aux__r.Equity_Need_Common_USD__c, Deal_Aux__r.KKR_Investment_Common__c, Operating_Partner__r.Name  FROM CT_PE__Project__c WHERE Id = :dealId ];
        res.statusCode = 200;
        res.responseBody = Blob.valueOf(JSON.serialize(result ));
        
    }
  
}