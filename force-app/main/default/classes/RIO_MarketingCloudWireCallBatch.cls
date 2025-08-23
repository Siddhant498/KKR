global class RIO_MarketingCloudWireCallBatch implements Database.Batchable<String>,Database.AllowsCallouts {
    String jsonRequest;
    public static List<LogWrapper> logWrapperList = new List<LogWrapper>();
     global RIO_MarketingCloudWireCallBatch(String jsonReq) {
        this.jsonRequest = jsonReq;
    }
    
    global Iterable<String> start(Database.BatchableContext bc) {
        // Return a single-item iterable containing the JSON request
        return new List<String> { jsonRequest };
    }
    
    global void execute(Database.BatchableContext bc, List<String> scope) {
        try {
            String accessToken = 'Bearer ' + getAccessTokenByNamedCredential();
            MC_Event_Key__mdt mcmdt = MC_Event_Key__mdt.getInstance('MC_Inquiry_Wire_Role');
            System.debug('****' + mcmdt.MC_Event_Definition_Key__c);

            if (!String.isBlank(accessToken)) {
                HttpRequest req = new HttpRequest();
                req.setMethod('POST');  // Assuming the method should be POST as you are sending a body
                req.setHeader('Authorization', accessToken);
                req.setHeader('Content-Type', 'application/json');
                req.setEndpoint(mcmdt.End_Pint_URL__c);

                // Each item in the scope list is a JSON request
                for (String json : scope) {
                    req.setBody(json);
                    System.debug('****' + json);
                    HttpResponse res = new Http().send(req);
                    System.debug('Response body: ' + res.getBody());
                    System.debug('Response status code: ' + res.getStatusCode());
                    System.debug('Response status: ' + res.getStatus());

                   // KKRLogger log = new KKRLogger();
                    // log.Log('PlatformEventAPI.getAccessTokenByNamedCredential', KKRLogger.Level.INFO, 'Callout Done', 'Bearer token response', 'API', 'Thrive Integration', 'Authorization Token Callout done', 200);
                    // log.Log('PlatformEventAPI.eventAPI', KKRLogger.Level.INFO, 'Callout Done', json, 'API', 'Thrive Integration', 'Platform event callout done', Integer.valueOf(res.getStatusCode()));
                 //   fileUploadAPI.LogWrapper logWrpr = new fileUploadAPI.LogWrapper('RIO_MarketingCloudWireCallBatch', KKRLogger.Level.INFO, null, null, 'API', 'RIO', 'Method Name-execute','BatchApex', null, req.toString(), res.toString(), res.getStatusCode());
        		//	fileUploadAPI.logWrapperList.add(logWrpr);
                    
                    LogWrapper logWrpr = new LogWrapper('RIO_MarketingCloudWireCallBatch', KKRLogger.Level.INFO, null, null, 'API', 'RIO', 'Method Name-execute','BatchApex', null, req.toString(), res.toString(), res.getStatusCode());
        			logWrapperList.add(logWrpr);
                }
            }
        } catch (Exception ex) {
            System.debug(ex);
            //KKRLogger log = new KKRLogger();
            // log.Log('PlatformEventAPI.eventAPI', e, 'API', 'Thrive Integration', 'Exception From RIO_MarketingCloudWireCallBatch.execute Method');
        //    fileUploadAPI.LogWrapper logWrpr = new fileUploadAPI.LogWrapper('RIO_MarketingCloudWireCallBatch', KKRLogger.Level.ERROR, null, ex, 'Error_Log', 'RIO', 'Method Name-execute','BatchApex', null, null, null,null);
        //    fileUploadAPI.logWrapperList.add(logWrpr);
            
             LogWrapper logWrpr = new LogWrapper('RIO_MarketingCloudWireCallBatch', KKRLogger.Level.ERROR, null, ex, 'Error_Log', 'RIO', 'Method Name-execute','BatchApex', null, null, null,null);
            logWrapperList.add(logWrpr);
        }
    }
    
    global void finish(Database.BatchableContext bc) {
        // Implement any finalization logic if necessary
    }
    
    private static String getAccessTokenByNamedCredential() {
        try{					
			 HttpRequest req = new HttpRequest();
			req.setEndpoint('callout:MarketingCloudConnection');
			String strBody = 'grant_type={!$Credential.MCCredentials.grant_type}&et_mid={!$Credential.MCCredentials.et_mid}';
			strBody += '&client_id={!$Credential.MCCredentials.client_id}&client_secret={!$Credential.MCCredentials.client_secret}';
			strBody += '&et_subdomain={!$Credential.MCCredentials.et_subdomain}';
			System.debug(strBody);
			req.setMethod('POST');
			req.setBody(strBody);
			req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
			Http http = new Http();
			String accessToken;
            HttpResponse res;
			if (!Test.isRunningTest()) {
				res = http.send(req);
				Map<String, Object> m = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
				system.debug(res.getBody());
				accessToken = String.valueOf(m.get('access_token'));
			}
          //  fileUploadAPI.LogWrapper logWrpr = new fileUploadAPI.LogWrapper('RIO_MarketingCloudWireCallBatch', KKRLogger.Level.INFO, 'Intake form file', null, 'API', 'RIO', 'Method Name-getAccessTokenByNamedCredential','BatchApex', null, req.toString(), res.toString(), res.getStatusCode());
        //	fileUploadAPI.logWrapperList.add(logWrpr);

            LogWrapper logWrpr = new LogWrapper('RIO_MarketingCloudWireCallBatch', KKRLogger.Level.INFO, 'Intake form file', null, 'API', 'RIO', 'Method Name-getAccessTokenByNamedCredential','BatchApex', null, req.toString(), res.toString(), res.getStatusCode());
        	logWrapperList.add(logWrpr);
			System.debug('@@@AccessToken' +accessToken);
			return accessToken;
        }
        catch(Exception ex){
               // KKRLogger log = new KKRLogger();
              //  log.Log('PlatformEventAPI.getAccessTokenByNamedCredential',e,'Exception_Log','','Exception From LXP_ThriveRestApiCalloutQueueable.getAccessTokenByNamedCredential Method');
           // fileUploadAPI.LogWrapper logWrpr = new fileUploadAPI.LogWrapper('RIO_MarketingCloudWireCallBatch', KKRLogger.Level.ERROR, null, ex, 'Error_Log', 'RIO', 'Method Name-getAccessTokenByNamedCredential','BatchApex', null, null, null,null);
           // fileUploadAPI.logWrapperList.add(logWrpr);
            
            LogWrapper logWrpr = new LogWrapper('RIO_MarketingCloudWireCallBatch', KKRLogger.Level.ERROR, null, ex, 'Error_Log', 'RIO', 'Method Name-getAccessTokenByNamedCredential','BatchApex', null, null, null,null);
            logWrapperList.add(logWrpr);
        }
     
        return null;
    }
 public class LogWrapper {
        public LogWrapper() {

        }
        public LogWrapper(String className, KKRLogger.Level level, String objectName, Exception e, String recordTypeDeveloperName, String appName,String comments,String componentType, String recordId, String requestJson, String responseJson,Integer statusCode ) {
            this.className = className;
            this.level = level;
            this.objectName = objectName;
            this.ex = e;
            this.recordTypeDeveloperName = recordTypeDeveloperName;
            this.appName = appName;
            this.comments = comments;
            this.componentType = componentType;
            this.statusCode = statusCode;
            this.responseJson = responseJson;
            this.requestJson = requestJson;
            this.recordId = recordId;
            this.status=null;

            if(statusCode != null) {
                if(statuscode == 200 || statuscode == 201 ){
                      this.status='Success'  ;
                 }else{
                    this.status='Failed';
                }
            }
        }

        public String className;
        public KKRLogger.Level level;
        public String objectName;
        public Exception ex;
        public String recordTypeDeveloperName;
        public String appName;
        public String comments;
        public String componentType;
        public Integer statusCode;
        public String requestJson;
        public String recordId;
        public String responseJson;
        public String status;
       
    }

}