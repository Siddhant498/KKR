public class WebServiceComponent_Controller {
    private static final string HTTP_POST = 'POST';
    private static final string HTTP_GET = 'GET';

    private static WebService_Config__c customSetting;
    private static WebService_Configuration__mdt customSettingMDT;
    private static Portal_Webservice_Config__c portalcustomSetting;
    

    @AuraEnabled
    public static String getAccessTokenMDT(String metadataName) {
        loadCustomsettingMDT(metadataName);
        // Instantiate a new http object
        Http h = new Http();

        // Instantiate a new HTTP request, specify the method (GET) as well as the endpoint
        HttpRequest req = new HttpRequest();
        req.setEndpoint(customSettingMDT.Auth_URL__c);
        req.setMethod(HTTP_POST);

        String reqBody = 'grant_type=client_credentials&client_id='+customSettingMDT.Client_Id__c+'&client_secret='+customSettingMDT.Client_Secret__c;
        req.setBody(reqBody);

        // Send the request, and return a response
        String accessToken;
        if (!Test.isRunningTest()) {
            HttpResponse res = h.send(req);
            Map<String, Object> m = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());

            accessToken = String.valueOf(m.get('access_token'));
        }

        return accessToken;
    }

    @AuraEnabled
    public static Map<String, String> getCalloutResponseContentsMDT(String metadataName, Map<String, String> params, String accessToken) {
        loadCustomsettingMDT(metadataName);
        Map<String,String> response = new Map<String,String>();

        String execURL = customSettingMDT.Exec_URL__c;

        if (params.get('RequestedTime') != null) {
            DateTime convertedRequestedTime = (DateTime)JSON.deserialize('"'+params.get('RequestedTime')+'"', DateTime.class);
            String formattedRequestedTime = convertedRequestedTime.format('yyyy-MM-dd\'T\'HH:mm:ss.SSS\'Z\'','America/New_York');

            params.put('RequestedTime', formattedRequestedTime);
        }

        Http h = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(execURL);
        req.setMethod(HTTP_POST);
        req.setHeader('Authorization', 'Bearer ' + accessToken);
        req.setHeader('Content-Type', 'application/json');
        req.setBody(JSON.serialize(params));

        if (!Test.isRunningTest()) {
            HttpResponse res = h.send(req);

            response.put('execURL', execURL);
            response.put('status', res.getStatus());
            response.put('statusCode', String.valueOf(res.getStatusCode()));
            response.put('body', res.getBody());
            response.put('string', res.toString());
            

            if (String.isNotBlank(customSettingMDT.Root_URL_Override__c)) {
                response.put('override', customSettingMDT.Root_URL_Override__c);
            }
        }

        return response;
    }

    @AuraEnabled
    public static User fetchUserMDT() {
        return [select Id, UserName, Alias from User where Id = :UserInfo.getUserId() limit 1];
    }

    @AuraEnabled
    public static void loadCustomsettingMDT(String metadataName) {
        if (customSettingMDT == null) {
            customSettingMDT = WebService_Configuration__mdt.getInstance(metadataName);
        }
    }

    @AuraEnabled
    public static String getAccessToken() {
        loadCustomsetting();
        // Instantiate a new http object
        Http h = new Http();

        // Instantiate a new HTTP request, specify the method (GET) as well as the endpoint
        HttpRequest req = new HttpRequest();
        req.setEndpoint(customSetting.Auth_URL__c + '/oauth2/token');
        req.setMethod(HTTP_POST);

        String reqBody = 'grant_type=client_credentials&client_id='+customSetting.Client_Id__c+'&client_secret='+customSetting.Client_Secret__c;
        req.setBody(reqBody);

        // Send the request, and return a response
        String accessToken;
        if (!Test.isRunningTest()) {
            HttpResponse res = h.send(req);
            Map<String, Object> m = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());

            accessToken = String.valueOf(m.get('access_token'));
        }

        return accessToken;
    }

    @AuraEnabled
    public static Map<String, String> getCalloutResponseContents(String url, Map<String, String> params, String accessToken, String urlReplace) {
        loadCustomsetting();
        Map<String,String> response = new Map<String,String>();

        String execURL = customSetting.Exec_URL__c+url;
        if (String.isNotBlank(urlReplace)) {
            execURL = execURL.replace('/Dev', urlReplace);
            execURL = execURL.replace('/prod', urlReplace);
        }

        if (params.get('RequestedTime') != null) {
            DateTime convertedRequestedTime = (DateTime)JSON.deserialize('"'+params.get('RequestedTime')+'"', DateTime.class);
            String formattedRequestedTime = convertedRequestedTime.format('yyyy-MM-dd\'T\'HH:mm:ss.SSS\'Z\'','America/New_York');

            params.put('RequestedTime', formattedRequestedTime);
        }

        Http h = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(execURL);
        req.setMethod(HTTP_POST);
        req.setHeader('Authorization', 'Bearer ' + accessToken);
        req.setHeader('Content-Type', 'application/json');
        system.debug('*****JSON.serialize(params)::'+JSON.serialize(params));
            system.debug('****params::'+params);
        req.setBody(JSON.serialize(params));

        if (!Test.isRunningTest()) {
            HttpResponse res = h.send(req);

            response.put('execURL', execURL);
            response.put('status', res.getStatus());
            response.put('statusCode', String.valueOf(res.getStatusCode()));
            response.put('body', res.getBody());
            response.put('string', res.toString());
        }
        
        return response;
    }
    
  @AuraEnabled
  public static String getAccessTokenPortalNew(Boolean staging) {
        loadCustomsettingPortalNew();
        // Instantiate a new http object
        Http h = new Http();
        // Instantiate a new HTTP request, specify the method (GET) as well as the endpoint
        HttpRequest req = new HttpRequest();
        if(staging){
            req.setEndpoint(portalcustomSetting.Stagging_Auth_Url__c);
            req.setHeader('Authorization', 'Basic ' + portalcustomSetting.Stageing_Auth_Code__c);
        }else{
            req.setEndpoint(portalcustomSetting.Auth_URL__c);
            req.setHeader('Authorization', 'Basic ' + portalcustomSetting.Auth_Code__c);
        }
        req.setMethod(HTTP_POST);
        
        req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
     
        // Send the request, and return a response
        String accessToken;
        if (!Test.isRunningTest()) {
            HttpResponse res = h.send(req);
            Map<String, Object> m = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());

            accessToken = String.valueOf(m.get('access_token'));
        }

        return accessToken;
    }
    
    @AuraEnabled
    public static String getCurrentAppName() {
        UserAppInfo userAppInfo = [SELECT Id, AppDefinitionId FROM UserAppInfo WHERE UserId = :UserInfo.getUserId() LIMIT 1];
        AppDefinition appDefinition = [SELECT DurableId, Label FROM AppDefinition Where DurableId = :userAppInfo.AppDefinitionId LIMIT 1];
        if(appDefinition.Label == 'RIO'){
            return appDefinition.Label;
        } else if(appDefinition.Label == System.label.Intake_Form_App_Label){
             return 'RIO';
        }else if(appDefinition.Label == 'CPGC+' || appDefinition.Label == 'KCS'){
            return 'CPGC';
        }
        return appDefinition.Label;
    }

    @AuraEnabled
    public static Map<String, String> getCalloutResponseContentsPortalNew(Map<String, String> params, String accessToken,Boolean staging ) {
        loadCustomsettingPortalNew();
        Map<String,String> response = new Map<String,String>();
        String execURL = '';
       if(staging){
           execURL =portalcustomSetting.Staging_Portal_URL__c;
        }else{
            execURL =portalcustomSetting.Portal_URL__c;         
        }

        Http h = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(execURL);
        req.setMethod(HTTP_POST);
        req.setHeader('Authorization', 'Bearer ' + accessToken);
        req.setHeader('Content-Type', 'application/json');
        req.setBody(JSON.serialize(params));

        if (!Test.isRunningTest()) {
           HttpResponse res = h.send(req);

            response.put('execURL', execURL);
            response.put('status', res.getStatus());
            response.put('statusCode', String.valueOf(res.getStatusCode()));
            response.put('body', res.getBody());
            response.put('string', res.toString());
        }

        return response;
    }

    @AuraEnabled
    public static User fetchUser() {
        loadCustomsetting();
        return [select Id, UserName,name, Alias from User where Id = :UserInfo.getUserId() limit 1];
    }

    private static void loadCustomsetting() {
        if (customSetting == null) {
            customSetting = WebService_Config__c.getInstance();
        }
    }
    @AuraEnabled
    public static User fetchUserPortalNew() {
        loadCustomsettingPortalNew();
        return [select Id, UserName,name, Alias from User where Id = :UserInfo.getUserId() limit 1];
    }

    private static void loadCustomsettingPortalNew() {
        if (portalcustomSetting == null) {
            portalcustomSetting = Portal_Webservice_Config__c.getInstance();
        }
    }
}