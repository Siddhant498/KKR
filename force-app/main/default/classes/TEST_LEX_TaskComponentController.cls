@IsTest(SeeAllData=false)
public class TEST_LEX_TaskComponentController {
    private static CT_PE__Project__c objDeal;
    private static Task__c objTask;

    @TestSetup
    static void setupData() {
        Account objAccount = new Account(Name = 'Test Task Company');
        insert objAccount;
        objDeal = new CT_PE__Project__c(
            CT_PE__Account__c = objAccount.Id,
            CT_PE__Status__c = 'Tracked',
            Name = 'ITTest-Testing Task Deal'
        );
        insert objDeal;
        objTask = new Task__c(
            Deal__c = objDeal.id,
            Name = 'Task 1',
            Task_Order__c = 1
        );
        insert objTask;

    }
    
    @IsTest
    static void test_taskPull() {
        id dealID = [SELECT id FROM CT_PE__Project__c LIMIT 1].id;
        List<Task__c> pullTask = new List<Task__c>(LEX_TaskComponentController.getTaskList(dealID, 0));
        System.assertEquals(dealID, pullTask[0].deal__c);        
    }
}