/**
 * @description Test class for GWS_ExceptionHandler
 * @author      Ravi Teja P (Ness Digital Engineering)
 * @CreatedDate July 08, 2025
 * @UserStory   PLUS-4300
 */
@isTest
public class GWS_ExceptionHandlerTest {
    
    @isTest
    static void testLogException() {
        Opportunity opt = new Opportunity();
        try{
            opt.Name = 'test';
            update opt;
        }catch(Exception ex){
             GWS_ExceptionHandler.logException(ex,'ClassName','Apex Controller');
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
             GWS_ExceptionHandler.logException(ex.getMessage(),'ClassName','Apex Controller', null);
        }
        List<Transaction_Error_Log__c> logList = [Select Id From Transaction_Error_Log__c where Component_Name__c = 'ClassName'];
        Assert.areEqual(1,logList.size(), 'Log not generated');
        
    }
    
    /**
     * @description To create the transaction log
     */
    @isTest
    static void testlogExceptionForBatch() {
        
        Opportunity opt = new Opportunity();
        try{
            opt.Name = 'test';
            update opt;
        }catch(Exception ex){
             GWS_ExceptionHandler.logExceptionForBatch(ex.getMessage(),'ClassName','BatchApex', 'DML Exception' );
        }
        List<Transaction_Error_Log__c> logList = [Select Id From Transaction_Error_Log__c where Component_Name__c = 'ClassName'];
        Assert.areEqual(1,logList.size(), 'Log not generated');
        
    }
    
    
    

}