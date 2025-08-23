@isTest(seeAllData = true)
public class TEST_WebServiceComponent_Controller {

    @IsTest
    public static void Test_WebService() {
        WebServiceComponent_Controller.fetchUser();
        WebServiceComponent_Controller.getAccessToken();
		WebServiceComponent_Controller.fetchUserPortalNew();
        WebServiceComponent_Controller.getAccessTokenPortalNew(true);
		WebServiceComponent_Controller.getAccessTokenPortalNew(false);
        Map<String, String> mapParams = new Map<String, String>();
        mapParams.put('RequestedTime' , System.now().format('yyyy-MM-dd\'T\'HH:mm:ss.SSS\'Z\'','America/New_York'));

        WebServiceComponent_Controller.getCalloutResponseContents('test', mapParams, 'test', 'test');
		 Map<String, String> mapParams1 = new Map<String, String>();
    	WebServiceComponent_Controller.getCalloutResponseContentsPortalnew(mapParams1, 'test',true);
		WebServiceComponent_Controller.getCalloutResponseContentsPortalnew(mapParams1, 'test',false);
	}

    @IsTest
	public static void Test_WebServiceMDT() {
        WebServiceComponent_Controller.fetchUser();
        WebServiceComponent_Controller.getAccessTokenMDT('Launch_Portal_Staging');

        Map<String, String> mapParams = new Map<String, String>();
        mapParams.put('RequestedTime' , System.now().format('yyyy-MM-dd\'T\'HH:mm:ss.SSS\'Z\'','America/New_York'));

        WebServiceComponent_Controller.getCalloutResponseContentsMDT('Launch_Portal_Staging', mapParams, 'test');
    }

    @IsTest
    public static void Test_GetCurrentAppName() {
        String getCurrentAppName = WebServiceComponent_Controller.getCurrentAppName();
        Assert.isNotNull(getCurrentAppName, 'An app label was returned.');
    }
    
    @IsTest		
    public static void Test_fetchUserMDT() {
        Test.startTest();
        User getUser = WebServiceComponent_Controller.fetchUserMDT();
        Test.stopTest();
        
        Assert.isNotNull(getUser.id, 'Current User Found!');
    }


}