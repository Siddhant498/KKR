@RestResource(urlMapping='/SendEmeaStaleDealsReport')
//global with sharing class EmeaStaleDealsReport implements Schedulable,Database.AllowsCallouts{
global with sharing class EmeaStaleDealsReport implements Schedulable,Database.AllowsCallouts{
    
global void execute(SchedulableContext sc) {
        doGet();
    }
    
    @HTTPGet
    global static void doGet() {
        SendEmailIfNecessary();
    }
    
    @future(callout=true)
    global static void SendEmailIfNecessary() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        ReportResponse resp = new ReportResponse();
        
        //current results?
        List<CT_PE__Project__c> results = [SELECT id FROM CT_PE__Project__c WHERE RecordType.Name = 'Europe' AND LastModifiedDate < LAST_N_DAYS:44 AND (Deal_Stage__c = 'Binding Bids' OR Deal_Stage__c = 'Early Diligence' OR Deal_Stage__c = 'First Round Bids')];
        List<Account> cresults = [SELECT id FROM Account WHERE (Interest_Level__c = 'Interesting - Near Term' OR Interest_Level__c = 'High Priority - Near Term' OR Interest_Level__c = 'High Priority - Monitor') AND EU_Company_Downgrade_Date__c < LAST_N_DAYS:44];
       
        //check if there are stale deals/companies and whether to send email
        if( results.size()>0 || cresults.size()>0) {
                System.debug('>>> There are stale deals/companies... send the email');
            try {
                System.debug(UserInfo.getOrganizationId()+''+UserInfo.getSessionId().SubString(15));
                System.debug('>>> sessionID = UserInfo.getSessionId()==>'+UserInfo.getSessionId().SubString(15));
                resp = sendReport();
            } catch (Exception ex) {
                resp.success = false;
                System.debug('>>>No Stale Deals/Companies found, dont send email'+results.size()+' '+cresults.size());
                resp.message = ex.getMessage();
            }
        } else {
            resp.success = false;
            resp.message = 'No Stale deals/companies this week';
        }
        
        System.debug('>>> Total Stale deals this week are : '+results.size());
        System.debug('>>> Total Stale companies this week are : '+cresults.size());
    }
    
    public static ReportResponse sendReport() {
        ReportResponse resp = new ReportResponse();
        //Get link for email template
        List<Link__c> link = [SELECT Id, Name, URL__c, Partner_Server_URL_For_Conga__c FROM Link__c WHERE Name ='EMEA_Stale_Deals_Report' limit 1];
        
        //grab session id
        String sessionid = UserInfo.getSessionId();
        String urlStr='';
        urlStr=String.valueOf(link[0].URL__c);
        
        //Set the email address to mail to, and run as background email task
        String endPointUrl = link[0].Partner_Server_URL_For_Conga__c + urlStr+'&EmailFromID=0D21H000000bmfh&EmailAdditionalTo=NYIT@KKR.com&EmailCC=NYIT@KKR.com&SolMgr=1&APIMode=12';
        System.debug('link[0].Partner_Server_URL_For_Conga__c='+link[0].Partner_Server_URL_For_Conga__c);
        
        //replace incorrect session id
        String target = 'NULL_SESSION_ID';
        String endPointUrl2 = endPointUrl.replace(target,sessionid);
        System.debug('>>> endPointUrl : '+endPointUrl);
        System.debug('>>> endPointUrl2 : '+endPointUrl2);
        System.debug('>>> trying to send the conga email report');
        
        //callout and email
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endPointUrl2);
        req.setMethod('GET');
        req.setTimeout(60000);
        HttpResponse res = http.send(req);
        System.debug('>>> DONE sending the conga email -->'+res);
        
        //return complete
        resp.success = true;
        resp.message = 'Done Done';        
        return resp;
    }
    

    global class ReportResponse{
        public Boolean success;
        public String message;
    }

}