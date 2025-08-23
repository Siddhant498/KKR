public class RIO_AWSFileUploadAPI {
    Public static AWSFileUploadAPI__mdt customSettingMDT;
    
    public static String  getaccesstoken() {
        String accessToken = null;
        try{
            Http h = new Http();
            // Instantiate a new HTTP request, specify the method (GET) as well as the endpoint
            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:S3BucketNamedCredentials');
            String strBody = 'grant_type={!$Credential.S3BucketEC.grant_type}&scope={!$Credential.S3BucketEC.scope}';
            strBody += '&client_id={!$Credential.S3BucketEC.client_id}&client_secret={!$Credential.S3BucketEC.client_secret}';
            System.debug(strBody);
            req.setMethod('POST');
            req.setBody(strBody);
            req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
            HttpResponse res;
            res = h.send(req);
            if(res.getStatusCode() == 200){
                Map<String, Object> m = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                system.debug(res.getBody());
                accessToken = String.valueOf(m.get('access_token'));
                System.debug('@@@AccessToken' +accessToken);
               // KKRLogger.LogWrapper logWrpr = new KKRLogger.LogWrapper('RIO_AWSFileUploadAPI', KKRLogger.Level.INFO, 'Intake form file', null, 'API', 'RIO', 'Method Name-getaccesstoken','Apex Controller', null, 'Request body: '+req.getBody().tostring()+' Request header: '+req, 'Response Body : '+accessToken, res.getStatusCode());
                //KKRLogger.logWrapperList.add(logWrpr);
                return accessToken;
            }else{
                KKRLogger.LogWrapper logWrpr = new KKRLogger.LogWrapper('RIO_AWSFileUploadAPI', KKRLogger.Level.INFO, 'Intake form file', null, 'API', 'RIO', 'Method Name-getaccesstoken','Apex Controller', null, 'Request body: '+req.getBody().tostring()+' Request header: '+req, 'Response Body : '+accessToken, res.getStatusCode());
                KKRLogger.logWrapperList.add(logWrpr);
            }            
            
        } catch (Exception ex) {
            System.debug('ex===================>'+ex.getMessage());
            KKRLogger.LogWrapper logWrpr = new KKRLogger.LogWrapper('RIO_AWSFileUploadAPI', KKRLogger.Level.ERROR, null, ex, 'Error_Log', 'RIO', 'Method Name-getaccesstoken','Apex Controller', null, null, null,null);
            KKRLogger.logWrapperList.add(logWrpr);
            
        }
        
        return accessToken;
        
    }
    
    public static Map<String,Object> toGetFileURL(List<String> filenames) {
        try {
            Map<String, List<String>> params = new Map<String, List<String>>();
            //To load customMeta Records
            loadCustomsettingMDT('GetUploadFileURL');
            params.put('files', filenames);
            system.debug(JSON.serialize(params));
            String endPoint = customSettingMDT.Service_URL__c;
            Http h = new Http();
            HttpRequest req = new HttpRequest();
            HttpResponse res;
            Map<String, Object> resm = new Map<String,Object>();     
            
            req.setEndpoint(endPoint); //'https://o0mmq0ft61.execute-api.us-east-1.amazonaws.com/prod/poc/signed-url'
            //req.setEndpoint('https://o0mmq0ft61.execute-api.us-east-1.amazonaws.com/prod/poc/signed-url/test');
            req.setMethod('POST');
            
            String accessToken = getaccesstoken();
            if(accessToken != null && accessToken.length() > 0){
                req.setHeader('Authorization', 'Bearer ' + accessToken);
                req.setBody(JSON.serialize(params));
                system.debug('req: ' + req);
                system.debug('req.getBody(): ' + req.getBody());
                res = h.send(req);
                system.debug('res'+res.toString());
                system.debug(res.getBody().tostring());
                resm = ( Map<String, object>)Json.deserializeUntyped(res.getBody().tostring());
                system.debug(resm);
                if(res.getStatusCode() == 200){
                    KKRLogger.LogWrapper logWrpr = new KKRLogger.LogWrapper('RIO_AWSFileUploadAPI', KKRLogger.Level.INFO, 'Intake form file', null, 'API', 'RIO', 'Method Name-toGetFileURL','Apex Controller',null, 'Request body: '+req.getBody().tostring()+' Request header: '+req.toString(), 'Response : '+resm.toString(), res.getStatusCode());
                    KKRLogger.logWrapperList.add(logWrpr);
                    return resm;
                    
                } else{
                    KKRLogger.LogWrapper logWrpr = new KKRLogger.LogWrapper('RIO_AWSFileUploadAPI', KKRLogger.Level.INFO, 'Intake form file', null, 'API', 'RIO', 'Method Name-toGetFileURL','Apex Controller', null, 'Request body: '+req.getBody().tostring()+' Request header: '+req.toString(), 'Response : '+resm.toString(), res.getStatusCode());
                    KKRLogger.logWrapperList.add(logWrpr);
                }
            }   
        } catch (Exception ex) {
            KKRLogger.LogWrapper logWrpr = new KKRLogger.LogWrapper('RIO_AWSFileUploadAPI', KKRLogger.Level.ERROR, 'Intake form file', ex, 'Error_Log', 'RIO', 'Method Name-toGetFileURL','Apex Controller', null, null, null,null);
            KKRLogger.logWrapperList.add(logWrpr);  
        }
        return new Map<String,Object>();
        
    }
    
    
    //To get the CustomMetaDataRecords
    public static void loadCustomsettingMDT(String metadataName) {
        if (customSettingMDT == null) {
            customSettingMDT = AWSFileUploadAPI__mdt.getInstance(metadataName);
        }
        system.debug('customSettingMDT: ' + customSettingMDT);
    }
}