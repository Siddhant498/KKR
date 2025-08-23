/**
 * @description Exception handler class for GWS to log the exceptions to Transaction_Error_Log__c
 * @author      Ravi Teja(Ness Digital Engineering)
 * @CreatedDate July 08, 2025
 * @UserStory   PLUS-4300
 */
public class GWS_ExceptionHandler {
    /**
     * @description     To create the transaction error log 
     * @param ex 
     * @param cmpName 
     * @param cmpType 
     */
    public static void logException(Exception ex, String cmpName, String cmpType){
        Transaction_Error_Log__c expRec = new Transaction_Error_Log__c();
        expRec.Component_Name__c = cmpName;
        expRec.Name = ex.getTypeName();
        expRec.Error_Message__c = ex.getMessage();
        expRec.Stack_Trace__c = ex.getStackTraceString();
        expRec.KKR_Application__c = 'CPG';
        expRec.Log_Level__c = 'error';        
        expRec.status__c = 'Failed';
        expRec.Component_Type__c = cmpType;	
        insert expRec;
    }

    /**
     * @description     To create the transaction error log
     * @param ex 
     * @param cmpName 
     * @param cmpType 
     * @param recordId 
     */
    public static void logException(String ex, String cmpName, String cmpType, String recordId){
        Transaction_Error_Log__c expRec = new Transaction_Error_Log__c();
        expRec.Component_Name__c = cmpName;
        // expRec.Name = ex.getTypeName();
        // expRec.Error_Message__c = ex.getMessage();
        // expRec.Stack_Trace__c = ex.getStackTraceString();
        expRec.Error_Message__c = ex;
        expRec.KKR_Application__c = 'CPG';
        expRec.Log_Level__c = 'error';        
        expRec.status__c = 'Failed';
        expRec.Component_Type__c = cmpType;	
        expRec.RecordID__c = recordId;
        insert expRec;
    }
    
	/**
     * @description     To create the transaction error log 
     * @param ex 
     * @param cmpName 
     * @param cmpType 
     */
    public static void logExceptionForBatch(String sExceptionMessage, String cmpName, String cmpType, String exceptionType){
        Transaction_Error_Log__c expRec = new Transaction_Error_Log__c();
        expRec.Component_Name__c = cmpName;
        expRec.Name = exceptionType;
        expRec.Error_Message__c = sExceptionMessage;
        //expRec.Stack_Trace__c = ex.getStackTraceString();
        expRec.KKR_Application__c = 'CPG';
        expRec.Log_Level__c = 'error';        
        expRec.status__c = 'Failed';
        expRec.Component_Type__c = cmpType;	
        insert expRec;
    }    
    
    
}