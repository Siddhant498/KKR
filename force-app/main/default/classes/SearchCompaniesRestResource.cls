@RestResource(urlMapping='/SearchCompanies')
global with sharing class SearchCompaniesRestResource {
    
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
        
        List<Account> results = [SELECT id, Name FROM ACCOUNT WHERE Name like :query AND RecordTypeId = '0121H000001NDOrQAO' LIMIT :lim OFFSET :offset];
        
        System.debug('>>> result size is: '+results.size());
        res.statusCode = 200;
        res.responseBody = Blob.valueOf(JSON.serialize(results));
        
    }
}