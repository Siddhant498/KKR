/********************************************************************
 * Story: KS1-1075 - Built as part of KCS MVP
 * Date: 5/6/2024
 *
 * Description: This test class validates the functionality of the InvestorOrderReportService class.
 ********************************************************************/

@isTest
private class InvestorOrderReportServiceTest {

    @isTest
    static void testEmailReport() {
        // Mocking data
        Account mockCompany = new Account(Name = 'Test Company', Company_Id__c = 'mockCompanyId');
        insert mockCompany;

        // Mocking HTTP callout
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        // Test method invocation
        Test.startTest();
        boolean result = InvestorOrderReportService.emailReport('test@example.com', mockCompany.Id);
        Test.stopTest();

        // Assertions
        System.assertEquals(true, result, 'Email report should return true');
    }

    // Mock HTTP response generator
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create mock response
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{}');
            return res;
        }
    }
        @isTest
    static void testEmailReportCatchBlock() {
        // Mocking data
        Account mockCompany = new Account(Name = 'Test Company', Company_Id__c = 'mockCompanyId');
        insert mockCompany;

        // Mocking HTTP callout
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        // Test method invocation
        Test.startTest();
        boolean result = InvestorOrderReportService.emailReport('test@example.com', null);
        Test.stopTest();

    }
      // Mock HTTP response generator
    private class MockHttpResponseGenerator1 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create mock response with status other than 200 to simulate an error
            HttpResponse res = new HttpResponse();
            res.setStatusCode(300);
            res.setBody('Error: Invalid request');
            return res;
        }
    }
    // Mock HTTP response generator for exception scenario in token retrieval
private class MockHttpExceptionResponseGenerator implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
        // Simulate an exception during token retrieval
        throw new CalloutException('Simulated exception during token retrieval');
    }
}

@isTest
static void testEmailReportExceptionHandling() {
    // Mocking data
    Account mockCompany = new Account(Name = 'Test Company', Company_Id__c = 'mockCompanyId');
    insert mockCompany;

    // Mocking HTTP callout for exception scenario in token retrieval
    Test.setMock(HttpCalloutMock.class, new MockHttpExceptionResponseGenerator());

    // Test method invocation
    Test.startTest();
    boolean resultException = InvestorOrderReportService.emailReport('test@example.com', mockCompany.Id);
    Test.stopTest();

    // Assert that the method returns false when an exception occurs during token retrieval
    System.assertEquals(false, resultException, 'Email report should return false for exception during token retrieval');
}

}