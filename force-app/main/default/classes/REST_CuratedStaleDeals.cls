@RestResource(urlMapping='/SendCuratedStaleDeals')
global with sharing class REST_CuratedStaleDeals implements Schedulable,Database.AllowsCallouts{
    
    global void execute(SchedulableContext sc){
        doGet();
    }

    @HTTPGet
    global static void doGet() {
        sendEmailifNecessary();
    }

    @future(callout=true)
    global static void sendEmailifNecessary() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        ReportResponse resp = new ReportResponse();
        
        //aggregate result unique values
        List<AggregateResult> emailList = [SELECT DC__r.Email FROM CT_PE__Project__c WHERE Weekly_Update_Date__c < LAST_N_DAYS:29 AND CS__c = 'Include' AND DC__r.Email != '' AND DC__r.Email != 'invalid@invalid.invalid' AND DC__r.Status_Workday__c != 'Terminated' GROUP BY DC__r.Email];
        List<AggregateResult> exEmployeeEmailList = [SELECT DC__r.Email FROM CT_PE__Project__c WHERE Weekly_Update_Date__c < LAST_N_DAYS:29 AND CS__c = 'Include' AND DC__r.Email != '' AND DC__r.Email != 'invalid@invalid.invalid' AND DC__r.Status_Workday__c = 'Terminated' GROUP BY DC__r.Email];   
        System.debug('Total Stale deals -> ' + emailList.size());
        System.debug('Total Stale deals ex -> ' + exEmployeeEmailList.size());
        if( emailList.size()>0 ){
            try{
                System.debug(UserInfo.getOrganizationId()+''+UserInfo.getSessionId().substring(15));
                resp = sendReport();
            } catch (Exception ex) {
                resp.message = ex.getMessage();
                System.debug(resp.message);
            }
        }
        else {
            resp.success = false;
        }

        if( exEmployeeEmailList.size()>0 ){
            try{
                System.debug('Ex-Employees Found - SENDING DEAL TEAM EMAILS REQUIRED');
                System.debug(UserInfo.getOrganizationId()+''+ UserInfo.getSessionId().substring(15));
                resp = sendExEmployee();
            } catch (Exception ex) {
                resp.message = ex.getMessage();
                System.debug(resp.message);
            }
        }
        else {
            resp.success = false;
        }
        
    }

    public static ReportResponse sendReport(){
        ReportResponse resp = new ReportResponse();
        //manual unique email values
        List<CT_PE__Project__c> recs = [SELECT DC__c, DC__r.Email FROM CT_PE__Project__c WHERE Weekly_Update_Date__c < LAST_N_DAYS:29 AND CS__c = 'Include' AND DC__r.Email != '' AND DC__r.Email != 'invalid@invalid.invalid' AND DC__r.Status_Workday__c != 'Terminated'];
        //place into map
        Map<String,Id> mapRecords = new Map<String,Id>();
        for(CT_PE__Project__c mco : recs){
            mapRecords.put(mco.DC__r.Email, mco.DC__c);
        }
        System.debug('Map Size should match Group Size == ' + mapRecords.size());
        List<AggregateResult> testNumberofDeals = [SELECT DC__c, DC__r.Email FROM CT_PE__Project__c WHERE Weekly_Update_Date__c < LAST_N_DAYS:29 AND CS__c = 'Include' AND DC__r.Email != '' AND DC__r.Email != 'invalid@invalid.invalid' AND DC__r.Status_Workday__c != 'Terminated' GROUP BY DC__c, DC__r.Email];
        System.debug('Group Size == ' + testNumberofDeals.size());
        //create distinct set of IDs
        Set<Id> distinctIDList = new Set<Id>(mapRecords.values());
        //create distinct set of emails
        Set<String> distinctEmailList = new Set<String>(mapRecords.keySet());
        //create list of emails from distinct set
        List<String> distinctEmailString = new List<String>(distinctEmailList);
        System.debug('Distinct List Emails == ' + distinctEmailString);
        List<Id> distinctIDString = new List<Id>(distinctIDList);
        System.debug('Distinct IDs == ' + distinctIDString);

        //Get link for email template
        List<Link__c> link = [SELECT Id, Name, URL__c, Partner_Server_URL_For_Conga__c FROM Link__c WHERE Name ='Curated_Stale_Deals_Report' limit 1];
        
        //grab session id
        String sessionid = UserInfo.getSessionId();
        System.debug('Session ID == ' + sessionid);
        String urlStr='';
        urlStr=String.valueOf(link[0].URL__c);
        
        //Set the email address to mail to, and run as background email task
        String urlEmail = 'EMAIL_PLACEHOLDER';
        String endPointUrl = link[0].Partner_Server_URL_For_Conga__c + urlStr +'&EmailFromID=0D21H000000bmfh&EmailAdditionalTo=' + urlEmail + '&EmailCC=mir.niaz@kkr.com,mike.giordano@kkr.com&SolMgr=1&APIMode=12';
        System.debug('link[0].Partner_Server_URL_For_Conga__c='+link[0].Partner_Server_URL_For_Conga__c);

        //replace incorrect session id
        String target = 'NULL_SESSION_ID';
        String endPointUrl2 = endPointUrl.replace(target,sessionid);
        System.debug('>>> endPointUrl : '+endPointUrl);
        System.debug('>>> endPointUrl2 : '+endPointUrl2);
        System.debug('>>> trying to send the conga email report');

        for(Integer i = 0; i < distinctEmailString.size(); i++ ){
            //Set Email Address
            String emailtarget = 'EMAIL_PLACEHOLDER';
            String distinctStringEmail = distinctEmailString[i];
            String endpointUrl3 = endpointUrl2.replace(emailtarget,distinctStringEmail);
            System.debug('Email Should be replaced in URL, endpointUrl3 == ' + endpointUrl3);
            //Set ID to run query as, pv0 value
            String idtarget = 'PLACEHOLDER';
            String distinctStringID = distinctIDString[i];
            String endpointUrl4 = endpointUrl3.replace(idtarget, distinctStringID);
            System.debug('ID Should be replaced in URL, endpoint Url4 == ' + endpointUrl4);
            //callout and email
            Http http = new Http();
            HttpRequest req = new HttpRequest();
            req.setEndpoint(endPointUrl4);
            req.setMethod('GET');
            req.setTimeout(60000);
            HttpResponse res = http.send(req);
            System.debug('>>> DONE sending the conga email -->'+res);
            //return complete
            resp.success = true;
            resp.message = 'Done Done';   
        }
        return resp;
    }

    public static ReportResponse sendExEmployee(){
        ReportResponse resp = new ReportResponse();
        //get list of deal ids and the deal team members 
        List<CT_PE__Project__c> exEmployees = [SELECT id, Deal_Team_Emails__c FROM CT_PE__Project__c WHERE Weekly_Update_Date__c < LAST_N_DAYS:29 AND CS__c = 'Include' AND DC__r.Email != '' AND DC__r.Status_Workday__c = 'Terminated'];
        //get link
        List<Link__c> link = [SELECT Id, Name, URL__c, Partner_Server_URL_For_Conga__c FROM Link__c WHERE Name ='Curated_Stale_Deals_Report_Ex' limit 1];
        //cleanup exemployee list
        for(Integer i=0; i < exEmployees.size(); i++){
            if( String.isBlank(exEmployees[i].Deal_Team_Emails__c) ) {
                exEmployees.remove(i);
            }
            else{
                System.debug('Nothing to cleanup');
            }
        }
        //grab session id
        String sessionid = UserInfo.getSessionId();
        System.debug('Session ID == ' + sessionid);
        String urlStr='';
        urlStr=String.valueOf(link[0].URL__c);
        //Set the email address to mail to, and run as background email task
        String urlEmail = 'EMAIL_PLACEHOLDER';
        String endPointUrl = link[0].Partner_Server_URL_For_Conga__c + urlStr +'&EmailFromID=0D21H000000bmfh&EmailAdditionalTo=' + urlEmail + '&EmailCC=mir.niaz@kkr.com,mike.giordano@kkr.com&SolMgr=1&APIMode=12';
        System.debug('link[0].Partner_Server_URL_For_Conga__c='+link[0].Partner_Server_URL_For_Conga__c);
        //replace incorrect session id
        String target = 'NULL_SESSION_ID';
        String endPointUrl2 = endPointUrl.replace(target,sessionid);
        System.debug('>>> endPointUrl : '+endPointUrl);
        System.debug('>>> endPointUrl2 : '+endPointUrl2);
        System.debug('>>> trying to send the conga email report');

        for(Integer i = 0; i < exEmployees.size(); i++ ){
            try{
                //Set Email Address
                String emailtarget = 'EMAIL_PLACEHOLDER';
                String distinctStringEmail = exEmployees[i].Deal_Team_Emails__c;
                String endpointUrl3 = endpointUrl2.replace(emailtarget,distinctStringEmail);
                System.debug('Email Should be replaced in URL, endpointUrl3 == ' + endpointUrl3);
                //Set ID to run query as, pv0 value
                String idtarget = 'PLACEHOLDER';
                String distinctStringID = exEmployees[i].id;
                String endpointUrl4 = endpointUrl3.replace(idtarget, distinctStringID);
                System.debug('ID Should be replaced in URL, endpoint Url4 == ' + endpointUrl4);
                //callout and email
                Http http = new Http();
                HttpRequest req = new HttpRequest();
                req.setEndpoint(endPointUrl4);
                req.setMethod('GET');
                req.setTimeout(60000);
                HttpResponse res = http.send(req);
                System.debug('>>> DONE sending the conga email -->'+res);
                //return complete
                resp.success = true;
                resp.message = 'Done Done';
            }catch (Exception ex){
                resp.message = ex.getMessage();
                System.debug(resp.message);
                continue;
            }
        }
        return resp;
    }

    global class ReportResponse{
        public Boolean success;
        public String message;
    }
}