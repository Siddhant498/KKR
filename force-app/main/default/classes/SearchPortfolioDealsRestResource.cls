@RestResource(urlMapping='/SearchPortfolioDeals')
global with sharing class SearchPortfolioDealsRestResource {
    
    @HttpGet
    global static void doGet() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        String query = RestContext.request.params.get('query');
        integer offset = integer.valueof(RestContext.request.params.get('offset'));
        integer lim = integer.valueof(RestContext.request.params.get('limit'));
        
        System.debug('>>> query is: '+query);
        System.debug('>>> offset is: '+offset);
        System.debug('>>> lim is: '+lim);
        
        List<CT_PE__Project__c> results = [SELECT id, Name FROM CT_PE__Project__c WHERE Name like :query AND CT_PE__STATUS__c = 'Portfolio' LIMIT :lim OFFSET :offset];
        
        System.debug('>>> result size is: '+results.size());
        res.statusCode = 200;
        res.responseBody = Blob.valueOf(JSON.serialize(results));
        
    }
}