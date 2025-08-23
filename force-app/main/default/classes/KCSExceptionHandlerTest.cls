@isTest
public class KCSExceptionHandlerTest {
     @isTest
    static void testLogException() {
        Opportunity opt = new Opportunity();
        try{
            opt.Name = 'test';
            update opt;
        }catch(Exception ex){
             KCSExceptionHandler.logException(ex,'ClassName','Apex Controller');
        }
        List<Transaction_Error_Log__c> logList = [Select Id From Transaction_Error_Log__c where Component_Name__c = 'ClassName'];
        Assert.areEqual(1,logList.size(), 'Log not generated');
        
    }

    /**
     * @description To create the transaction log
     */
    @isTest
    static void testLogException_WithRecordId() {
        Opportunity opt = new Opportunity();
        try{
            opt.Name = 'test';
            update opt;
        }catch(Exception ex){
             KCSExceptionHandler.logException(ex.getMessage(),'ClassName','Apex Controller', null);
        }
        List<Transaction_Error_Log__c> logList = [Select Id From Transaction_Error_Log__c where Component_Name__c = 'ClassName'];
        Assert.areEqual(1,logList.size(), 'Log not generated');
        
    }

}