public class KCS_OAuthHelper {
    
    public static String getAccessToken() {
        try {
            // Query custom metadata records to retrieve values
            KCS_Access_Token_Details__mdt mc = KCS_Access_Token_Details__mdt.getInstance('MarkethubsAccesstoken');
            String clientId = mc.clientId__c;
            String clientSecret = mc.clientSecret__c;
            String tokenEndpoint = mc.tokenEndpoint__c;
            
            HttpRequest req = new HttpRequest();
            req.setEndpoint(tokenEndpoint);
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/x-www-form-urlencoded'); 
            
            String body = 'grant_type=client_credentials' + 
                '&client_id=' + EncodingUtil.urlEncode(clientId, 'UTF-8') +
                '&client_secret=' + EncodingUtil.urlEncode(clientSecret, 'UTF-8');
            
            req.setBody(body);
            Http http = new Http();
            HttpResponse res = http.send(req);
            
            // Log the response details
            System.debug('Response Status: ' + res.getStatus());
            System.debug('Response Body: ' + res.getBody());
            
            if (res.getStatusCode() == 200) {
                // Expecting a JSON response
                try {
                    Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                    if (result.containsKey('access_token')) {
                        String accessToken = (String) result.get('access_token');
                        System.debug('accessToken***'+accessToken);
                        return accessToken;
                    } else {
                        System.debug('Error: access_token not found in response.');
                        return null;
                    }
                    
                } catch (Exception ex) {
                    KCSExceptionHandler.logException(ex, 'KCS_OAuthHelper', 'Apex Controller');
                    return null;
                }
            } else {
                // Handle the error
                System.debug('Error: ' + res.getBody());
                return null;
            }
        } catch (Exception ex) {
            // Catch any unexpected exceptions
             KCSExceptionHandler.logException(ex, 'KCS_OAuthHelper', 'Apex Controller');
            return null;
        }
    }
}