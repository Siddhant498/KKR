@isTest
public class MockTransactionLoadingAction implements HttpCalloutMock {
    private HttpResponse response;
    
    public MockTransactionLoadingAction(HttpResponse response) {
        this.response = response;
    }
    
    public HttpResponse respond(HttpRequest request) {
        return response;
    }
}