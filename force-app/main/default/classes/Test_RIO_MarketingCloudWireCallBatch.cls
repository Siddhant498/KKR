@isTest
private class Test_RIO_MarketingCloudWireCallBatch {

     @isTest static void testRIOMarketingCloudWireCallBatch() {
        MultiStaticResourceCalloutMock multimock = new MultiStaticResourceCalloutMock();
        multimock.setStaticResource('https://mcvwwcy9dchtf70n34fgcxjk5x94.auth.marketingcloudapis.com/v2/token', 'accessTokenSR');
        multimock.setStaticResource('https://mcvwwcy9dchtf70n34fgcxjk5x94.rest.marketingcloudapis.com/interaction/v1/async/events', 'accessTokenSR');
        string jsonString = 'testResponse'; 
        
        Test.startTest();
        
        RIO_MarketingCloudWireCallBatch objNew = new RIO_MarketingCloudWireCallBatch(jsonString);
        Database.executebatch(objNew);
        
        Test.stopTest();
        
     }
}