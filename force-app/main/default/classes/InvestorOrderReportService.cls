public class InvestorOrderReportService {
    @AuraEnabled(cacheable=false)
    public static boolean emailReport(String userEmail, String cpgId) {
        System.debug('***userEmail***'+userEmail);
        System.debug('***cpgId***'+cpgId);
        
        try {
            // Query the Company object to get the Company_Id__c value based on cpgId
            List<Account> companies = [SELECT Company_Id__c FROM Account WHERE Id = :cpgId LIMIT 1];
            
            // Check if any records were returned from the query
            if (!companies.isEmpty()) {
                // Assign the Company_Id__c value to cpgId
                cpgId = companies[0].Company_Id__c;
            } else {
                // Handle the scenario where no records were found for the given cpgId
                System.debug('No Company record found for the provided cpgId: ' + cpgId);
                // Optionally, throw an exception or handle the error as needed
                return false;
            }

            // Construct request body
            Map<String, String> requestBodyMap = new Map<String, String>{
                'userEmail' => userEmail,
                'cpgId' => cpgId
            };
            String accessToken = KCS_OAuthHelper.getAccessToken();
            String requestBody = JSON.serialize(requestBodyMap);
            System.debug('***accessToken***'+accessToken);

            // Make HTTP request to external REST endpoint provided by KKR
            HttpRequest req = new HttpRequest();
            req.setMethod('POST');
            req.setEndpoint('callout:KCS_MarketsHub/services/apexrest/InvestorOrderReportService/'); // Replace with the actual REST endpoint URL provided by KKR
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('Accept', 'application/json');
            req.setHeader('Authorization', 'Bearer ' +accessToken);
            req.setBody(requestBody);

            Http http = new Http();
            HttpResponse res = http.send(req);
            system.debug('res'+res.getbody());
            system.debug('***res-location***'+res.getHeader('location'));
            system.debug('res status'+res.getStatusCode());
            
            // Handle redirection (status code 302)
            while (res.getStatusCode() == 302) {
                req.setEndpoint(res.getHeader('Location'));
                res = new Http().send(req);
            }
            
            if (res.getStatusCode() == 200) {
                // Handle success response
                System.debug('Report emailed successfully');
                return true;
            } else {
                // Handle error response
                System.debug('Error emailing report: ' + res.getBody());
                return false;
            }
        } catch (Exception e) {
            // Catch any unexpected exceptions
            KCSExceptionHandler.logException(e, 'KCS_OpportunityTeamController', 'Apex Controller');
            return false;
        }
    }
}