public without sharing class KKRLogger {

    public Enum Level {ERROR, WARN, DEBUG, INFO, CRITICAL }
    public static List<LogWrapper> logWrapperList = new List<LogWrapper>();
    
    /**
     * Creates a Log  that will then create a Log object outside of the current process
     * @param  className    Class Name (where this action happened)
     * @param  level        Level enum (ERROR, WARN, DEBUG, INFO)
     * @param  objectName   Object Name (if we are doing DML statemets)
     * @param  objectIdList List of Object IDs Affected
     * @param  message      Message
     * @param  stackTrace   Exception Stack Trace
     * @param  inJSON       JSON From API
     */
    public static void log(String className, Level level, String objectName,
    List<Id> objectIdList, 
    String message, String stackTrace, String inJSON,String recordTypeDeveloperName,String app,String comments,
    integer statuscode,String status,String RecordId,String responseJson,String componentType ) {
       // Boolean enableLogging = this.lsSettings.Enable_Logging__c;      
            String objectIds;
            if ((objectIdList != null) && (!objectIdList.isEmpty())) {
                objectIds = String.join(objectIdList, ',');
            }
           // Id recordTypeId = Schema.SObjectType.Transaction_Error_Log__c.getRecordTypeInfosByDeveloperName().get(recordTypeDeveloperName).getRecordTypeId();
           
            system.debug('recordTypeDeveloperName-- '+recordTypeDeveloperName);
            Id recordTypeId = recordTypeDeveloperName != null && recordTypeDeveloperName != '' ? Schema.SObjectType.Transaction_Error_Log__c.getRecordTypeInfosByDeveloperName().get(recordTypeDeveloperName).getRecordTypeId() : null;         
            Transaction_Error_Log__c ter = new Transaction_Error_Log__c(
                Component_Name__c = className,
                Log_Level__c = level.name(),
                Object_Name__c = objectName,
                ObjectIDs__c = objectIds,
                Error_Message__c = message,//e.getmessage
                Stack_Trace__c= stackTrace,//
                Request__c = inJSON, 
                KKR_Application__c    =app,
                Comments__c =comments,
                StatusCode__c=String.valueof(statuscode),
				RecordID__c=RecordId,
				 Response__c=responseJson,
                Status__c = status,
                Component_Type__c= componentType
     
            );
        system.debug('KKRLogger1 ' +ter);
         
           if(recordTypeId != null){
               ter.RecordTypeId = recordTypeId;
           }
           if (ter!=null) {
            // We don't give users access to create log entries manually, so ignore CRUD/FLS here           
            database.insert(ter,false);
            system.debug('KKRLogger2 ' +ter.Id);
            
        }
    }
   
    // Overrides
    //Only adding classname and some message like info
    public void Log(String className, Level level,String recordTypeDeveloperName,String appName,String comments,String componentType ) {
        log(className, level, null, null, null, null, null,recordTypeDeveloperName,appName,comments,null,null,null,null,componentType);
    }
    //For request JSon
    public void Log(String className, Level level, String inJSON,String recordTypeDeveloperName,String appName,String comments,String componentType ) {
        log(className, level, null, null, null, null, inJSON,recordTypeDeveloperName,appName,comments,null,null,null,null,componentType);
    }
     //For response Json
    public void Log(String className, Level level, String message, String inJSON,String recordTypeDeveloperName,String appName,String comments,integer statuscode,String componentType ) {
        String status='';
        if(statuscode == 200 || statuscode == 201 ){
               status='Success'  ;
           }else{
               status='Failed';
           }
        log(className, level, null, null, message, null, inJSON,recordTypeDeveloperName,appName,comments,statuscode ,status, null, null,componentType);
    }
    //For response Json
    public void Log(String className, Level level, String message, String inJSON,String recordTypeDeveloperName,String appName,String comments,integer statuscode,String statusmsg,String componentType ) {
       
        if((statuscode == 200 || statuscode == 201)&& String.isnotblank(statusmsg) ){
               statusmsg='Success'  ;
           }else{
               statusmsg='Failed';
           }
        log(className, level, null, null, message, null, null,recordTypeDeveloperName,appName,comments,statuscode ,statusmsg,null,inJSON,componentType);
    }
    
    //For request/Response JSon
    public void Log(String className, Level level,String message, String inJSON,String recordTypeDeveloperName,String appName,String comments,integer statuscode,String responseJson,String statusmsg,String componentType ) {
        if((statuscode == 200 || statuscode == 201 ) && String.isnotblank(statusmsg)){
               statusmsg='Success'  ;
        }else{
               statusmsg='Failed';
        }
        log(className, level, null, null, message, null, inJSON,recordTypeDeveloperName,appName,comments,statuscode ,statusmsg,null,responseJson,componentType);
    }
    //Any object related info
    public void Log(String className,String objectName, Level level,String recordTypeDeveloperName,String appName,String comments,String componentType ) {
        log(className, level, objectName, null, null, null, null,recordTypeDeveloperName,appName,comments,null,null,null,null,componentType);
    }
    //Any object name with list of object id's related info
    public void Log(String className, Level level, String objectName, List<Id> objectIdList, String recordTypeDeveloperName,String appName,String comments,String componentType ) {
        log(className, level, objectName, objectIdList, null, null, null,recordTypeDeveloperName,appName,comments,null,null,null,null,componentType);
    }
    //Any object name with list of object id's related info
    public void Log(String className, Level level, String objectName, Set<Id> objectIdSet, String recordTypeDeveloperName,String appName,String comments,String componentType ) {
        List<Id> objectIdList;
        if (objectIdSet != null) {
            objectIdList = new List<Id>(objectIdSet);
        }
        log(className, level, objectName, objectIdList, null, null, null,recordTypeDeveloperName,appName,comments,null,null,null,null,componentType);
    }

    // Exception handling
    // Adding Exception Information
    public void Log(String className, Exception e,String recordTypeDeveloperName,String appName,String comments,String componentType ) {
        log(className, Level.ERROR, null, null, e.getMessage()+'Line Number:'+e.getLineNumber(), e.getStackTraceString(), null,recordTypeDeveloperName,appName,comments,null,null,null,null,componentType);
    }
    //Adding API JSON exception info 
    public void Log(String className, Exception e, String inJSON,String recordTypeDeveloperName,String appName,String comments,String componentType ) {
        log(className, Level.ERROR, null, null, e.getMessage()+'Line Number:'+e.getLineNumber(), e.getStackTraceString(), inJSON,recordTypeDeveloperName,appName,comments,null,null,null,null,componentType);
    }
    // Adding Exception Information 
    public void Log(String className, String objectName, Exception e,String recordTypeDeveloperName,String appName,String comments,String componentType ) {
        log(className, Level.ERROR, objectName, null, e.getMessage()+'Line Number:'+e.getLineNumber(), e.getStackTraceString(), null,recordTypeDeveloperName,appName,comments,null,null,null,null,componentType);
    }
        // Adding API Json Information
    public void Log(String className, String objectName, Exception e, String inJSON,String recordTypeDeveloperName,String appName,String comments,String componentType ) {
        log(className, Level.ERROR, objectName, null, e.getMessage()+'Line Number:'+e.getLineNumber(), e.getStackTraceString(), inJSON,recordTypeDeveloperName,appName,comments,null,null,null,null,componentType);
    }

    // DML Error Handling
    public Boolean Log(String className, String objectName, List<Database.SaveResult> results,String recordTypeDeveloperName,String appName,String comments,String componentType ) {
        Boolean result = true;
        String errorMsg = '';
        for (Database.SaveResult sr : results) {
            if (!sr.isSuccess()) {
                for (Database.Error err : sr.getErrors()) {
                    errorMsg += err.getMessage() + '\n';
                }
                result = false;
            }
        }
        if(!String.isBlank(errorMsg)) {
            log(className, Level.ERROR, objectName, null, errorMsg, null, null,recordTypeDeveloperName,appName,comments,null,null,null,null,componentType);
        }
        return result;
    }
    public Boolean Log(String className, String objectName, List<Database.UpsertResult> results,String recordTypeDeveloperName,String appName,String comments,String componentType ) {
        Boolean result = true;
        String errorMsg = '';
        for (Database.UpsertResult sr : results) {
            if (!sr.isSuccess()) {
                for (Database.Error err : sr.getErrors()) {
                    errorMsg += err.getMessage() + '\n';
                }
                result = false;
            }
        }
        if(!String.isBlank(errorMsg)) {
            log(className, Level.ERROR, objectName, null, errorMsg, null, null,recordTypeDeveloperName,appName,comments,null,null,null,null,componentType);
        }
        return result;
    }

   //Method Added for UsedCar Insert/Update DML Exception Handling -starts .This includes an addtional parameter RecordId to save salesforceId of associated parent record
   public Boolean Log(String className, String objectName,String RecordId, List<Database.SaveResult> sresults,List<Database.DeleteResult> dresults,String recordTypeDeveloperName,String appName,String comments,String componentType ) {
       system.debug('Inside logger method');
       system.debug('sresults display'+sresults);
       Boolean result = true;
       if(dresults!=null)
       {
        for (Database.DeleteResult sr : dresults) {
            if (!sr.isSuccess()) {
                String errorMsg = '';
                for (Database.Error err : sr.getErrors()) {
                    errorMsg += err.getMessage() + '\n';
                }
            
                result = false;
            }
        }   
       }
        if(sresults!=null)
        {
         for (Database.SaveResult sr : sresults) {
            if (!sr.isSuccess()) {
                String errorMsg = '';
                for (Database.Error err : sr.getErrors()) {
                    errorMsg += err.getMessage() + '\n';
                }
                 result = false;
            }
        }   
        }
        return result;
    }
//Method Added for UsedCar Insert/Update DML Exception Handling -ends

    //Wrapper class for API responses logging
     public static void processLogWrapperList() {
        system.debug('InsideprocessLogWrapperList');
        List<LogWrapper> wrapperTempList = new List<LogWrapper>();
        wrapperTempList.addAll(logWrapperList);
        system.debug('wrapperTempList '+wrapperTempList);
        Integer itr = 0;
        for(LogWrapper lw : wrapperTempList) {
            String errorMessage = (lw.ex != null) ? lw.ex.getMessage() : null;
			 KKRLogger.log(lw.className, lw.level, lw.objectName, null,errorMessage, lw.ex?.getStackTraceString(), lw.requestJson, lw.recordTypeDeveloperName, lw.appName, lw.comments, lw.statusCode, lw.status, lw.recordId, lw.responseJson, lw.componentType);
             itr = itr + 1;
             //KKRLogger.log(lw.className, lw.level, lw.objectName, lw.ex, null, lw.ex?.getStackTraceString(), lw.requestJson, lw.recordTypeDeveloperName, lw.appName, lw.comments, lw.statusCode, lw.status, lw.recordId, lw.responseJson, lw.componentType);
            //itr = itr + 1;
        }
    }

    public class LogWrapper {
        public LogWrapper() {

        }
        public LogWrapper(String className, KKRLogger.Level level, String objectName, Exception e, String recordTypeDeveloperName, String appName,String comments,String componentType, String recordId, String requestJson, String responseJson,Integer statusCode ) {
            this.className = className;
            this.level = level;
            this.objectName = objectName;
            this.ex = e;
            this.recordTypeDeveloperName = recordTypeDeveloperName;
            this.appName = appName;
            this.comments = comments;
            this.componentType = componentType;
            this.statusCode = statusCode;
            this.responseJson = responseJson;
            this.requestJson = requestJson;
            this.recordId = recordId;
            this.status=null;
            this.errorMessage = (e != null) ? e.getMessage() : null;

            if(statusCode != null) {
                if(statuscode == 200 || statuscode == 201 ){
                      this.status='Success'  ;
                 }else{
                    this.status='Failed';
                }
            }
        }

        public String className;
        public KKRLogger.Level level;
        public String objectName;
        public Exception ex;
        public String recordTypeDeveloperName;
        public String appName;
        public String comments;
        public String componentType;
        public Integer statusCode;
        public String requestJson;
        public String recordId;
        public String responseJson;
        public String status;
        public String errorMessage;
       
    }
}