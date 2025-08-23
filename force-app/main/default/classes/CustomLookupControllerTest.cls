@IsTest
public class CustomLookupControllerTest {
    
    @TestSetup
    static void setup() {
        Account acc1 = new Account(Name = 'Test Account 1');
        Account acc2 = new Account(Name = 'Test Account 2');
        insert new List<Account> { acc1, acc2 };
            }
    
    @IsTest
    static void testFetchRecords_withSelectedRecordId() {
        //Prepare the test SearchWrapper with a selectedRecordId
        Account testAcc = [SELECT Id FROM Account where name='Test Account 2' LIMIT 1];
        CustomLookupController.SearchWrapper inputWrapper = new CustomLookupController.SearchWrapper();
        inputWrapper.objectApiName = 'Account';
        inputWrapper.fieldApiName = 'Name';
        inputWrapper.otherFieldApiName = 'Industry';
        inputWrapper.selectedRecordId = testAcc.Id;
        inputWrapper.searchString = 'Test Two';
        
        Test.startTest();
        List<CustomLookupController.ResultWrapper> result = CustomLookupController.fetchRecords(inputWrapper);
        Test.stopTest();
        
        // Assert that the results are as expected
        System.assertNotEquals(null, result);
        System.assertEquals(1, result.size());
        System.assertEquals(testAcc.Id, result[0].id);
    }
    
    @IsTest
    static void testFetchRecords_withParentFieldNameAndRecordId() {
        
        Account parentAcc = [SELECT Id FROM Account where name='Test Account 1' LIMIT 1];
        CustomLookupController.SearchWrapper inputWrapper = new CustomLookupController.SearchWrapper();
        inputWrapper.objectApiName = 'Account';
        inputWrapper.fieldApiName = 'Name';
        inputWrapper.otherFieldApiName = 'Industry';
        inputWrapper.parentFieldApiName = 'ParentId';
        inputWrapper.parentRecordId = parentAcc.Id;
        inputWrapper.searchString = 'Test One';
        
        Test.startTest();
        List<CustomLookupController.ResultWrapper> result = CustomLookupController.fetchRecords(inputWrapper);
        Test.stopTest();
        
        // Assert that the results are as expected
        System.assertNotEquals(null, result);
    }
    
    @IsTest
    static void testFetchRecords_noInputWrapper() {
        
        Test.startTest();
        List<CustomLookupController.ResultWrapper> result = CustomLookupController.fetchRecords(null);
        Test.stopTest();
        // Assert that the result is null as expected
        System.assertEquals(null, result);
    }
}