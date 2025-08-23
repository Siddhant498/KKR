@isTest
public class DynamicListViewWidgetsControllerTest {
    
    @TestSetup
    private static void DataSetUp(){
        
        Profile pf= [Select Id from profile where Name='System Administrator']; 
        User us=new User(firstname = 'Test', 
                         lastName = 'LLP', 
                         email = 'TestTeam@kkr.com',
                         Username ='KKRLLP@kkr.com', 
                         EmailEncodingKey = 'ISO-8859-1',
                         Alias ='kkrAcc', 
                         TimeZoneSidKey = 'America/Los_Angeles', 
                         LocaleSidKey = 'en_US', 
                         LanguageLocaleKey = 'en_US', 
                         ProfileId = pf.Id
                        ); 
        insert us;
        
        Account acc = new Account(Name = 'Test Account');
        insert acc;
        
        Case cse = new Case(
            Subject = 'Case related to project A',
            Status = 'New',
            Priority = 'Medium',
            OwnerId = us.Id,
            AccountId=acc.id
        );
        insert cse;
        
    }
    
    @IsTest
    private static void getFilteredObjectFieldsTest(){
        List<Map<String, String>> WidgetFilterInfo = new List<Map<String, String>>();
        Map<String, String> filterWidgets = new Map<String, String>();
        filterWidgets.put('apiName', 'OwnerId');
        filterWidgets.put('label', 'Owner');
        WidgetFilterInfo.add(filterWidgets);
        
        dynamicListViewWidgetsController.getFilteredObjectFields('Draft_Requests',true,WidgetFilterInfo,'Case');
        dynamicListViewWidgetsController.getFilteredObjectFields('Draft_Requests',false,WidgetFilterInfo,'Case');
    }
    
    @IsTest
    private static void findObjectNameFromRecordIdPrefixTest(){
        id userId=[select id from user where firstname='KKR'  limit 1].id;
        string result=dynamicListViewWidgetsController.findObjectNameFromRecordIdPrefix(userId);
        
        // Assert that the results are as expected
        System.assertNotEquals(null, result);
        System.assertEquals('User', result);
    }
    
    @IsTest
    private static void searchReferencesTest(){
        Account testAcc = [SELECT Id,Name FROM Account where name='Test Account' LIMIT 1];
        system.debug('Line number 60TestDebug '+testAcc);
        DynamicListViewWidgetsController.SearchWrapper wrapper = new DynamicListViewWidgetsController.SearchWrapper();
        wrapper.objectApiName = 'Case';
        wrapper.fieldApiName = 'AccountId';
        wrapper.searchString = 'Test';
        
        Test.startTest();
        List<dynamicListViewWidgetsController.ResultWrapper> result = dynamicListViewWidgetsController.searchReferences(wrapper);
        Test.stopTest();
        
        // Assert that the results are as expected
        System.assertNotEquals(null, result);
        System.assertEquals(1, result.size());
        System.assertEquals(testAcc.Id, result[0].id);    
    }
    
    @IsTest
    private static void searchReferencesTestOne(){
        User userRec = [SELECT Id, Name FROM User WHERE firstName = 'Test' AND lastName = 'LLP' LIMIT 1];
        system.debug('Line number 76TestDebug '+userRec);
        
        DynamicListViewWidgetsController.SearchWrapper wrapper = new DynamicListViewWidgetsController.SearchWrapper();
        wrapper.objectApiName = 'Case';
        wrapper.fieldApiName = 'OwnerId';
        wrapper.searchString = 'Test LLP';
        
        Test.startTest();
        List<dynamicListViewWidgetsController.ResultWrapper> result = dynamicListViewWidgetsController.searchReferences(wrapper);
        Test.stopTest();
        
        // Assert that the results are as expected
        System.assertNotEquals(null, result);
        System.assertEquals(1, result.size());
        System.assertEquals(userRec.Id, result[0].id);
        
    }
    
}