@JsonAccess(serializable='always' deserializable='always')
global with sharing class BatchApex_Replica_Job extends CT_PE.BatchApex_Base_Job {
  private CT_PE__System_Batch_Job__c SystemBatchJobSetting = null;
  private Map<String,Object> jobParameters = null;
  //private EventLogWrapper logWrapper {get; set;}
  private String sourceObject = null;
  private String targetObject = null;
  global override Database.QueryLocator start(Database.BatchableContext BC) {
    batchInitialize();
    sourceObject = String.valueOf(jobParameters.get('Source Object'));
    targetObject = String.valueOf(jobParameters.get('Target Object'));
    String queryString = 'SELECT ';
    List<String> lstSourceFields = new List<String>();
    if (jobParameters.get('Field Map') != null) {
      Map<String, Object> mapSource_TargetFields = (Map<String, Object>)jobParameters.get('Field Map');
      for (String key : mapSource_TargetFields.keySet()) {
        lstSourceFields.add(key);
      }
    }
    queryString += String.join(lstSourceFields, ', ') + ' FROM ' + sourceObject;
    //String queryString =
    log.addMessage ('Scope query: ' + queryString);
    return Database.getQueryLocator(queryString);
  }
  global override void execute(Database.BatchableContext info, List<SObject> scope) {
    system.debug('Scope size: ' + scope.size());
    log.addMessage('=== execute ===');
    log.addMessage('scope size: ' + scope.size());
    try {
      Map<String, Object> mapSource_TargetFields = (Map<String, Object>)jobParameters.get('Field Map');
      List<String> lstTargetFields = new List<String>();
      List<Id> lstIds = new List<Id>();
      for (Object targetField : mapSource_TargetFields.values()) {
        lstTargetFields.add(String.valueOf(targetField));
      }
      for (SObject sourceObject : scope) {
        lstIds.add(sourceObject.Id);
      }
      String targetQuery = 'SELECT ' + String.join(lstTargetFields, ', ') + ' FROM ' + targetObject + ' WHERE ';
      targetQuery += String.valueOf(mapSource_TargetFields.get('Id')) + ' IN :lstIds';
      List<SObject> lstAlreadyCreatedTargetObjects = Database.query(targetQuery);
      String targetIdField = String.valueOf(mapSource_TargetFields.get('Id'));
      Set<Id> setAlreadyCreatedIds = new Set<Id>();
      for (SObject targetRecord : lstAlreadyCreatedTargetObjects) {
        setAlreadyCreatedIds.add(Id.valueOf(String.valueOf(targetRecord.get(targetIdField))));
      }
      system.debug('sourceObject: ' + sourceObject);
      system.debug('targetObject: ' + targetObject);
      List<SObject> lstTargetObjectsToInsert = new List<SObject>();
      for (SObject sourceRecord : scope) {
        if (!setAlreadyCreatedIds.contains(sourceRecord.Id)) {
          sObject sObj = Schema.getGlobalDescribe().get(targetObject).newSObject();
          for (String sourceField : mapSource_TargetFields.keySet()) {
            system.debug(sourceField + ': ' + fieldValueType(targetObject,String.valueOf(mapSource_TargetFields.get(sourceField))));
            if (fieldValueType(targetObject,String.valueOf(mapSource_TargetFields.get(sourceField))).equalsIgnoreCase('Boolean')) {
              if (String.valueOf(sourceRecord.get(sourceField)).equalsIgnoreCase('True')) {
                sObj.put(String.valueOf(mapSource_TargetFields.get(sourceField)), true);
              } else {
                sObj.put(String.valueOf(mapSource_TargetFields.get(sourceField)), false);
              }
            } else {
              if (fieldValueType(targetObject,String.valueOf(mapSource_TargetFields.get(sourceField))).equalsIgnoreCase('String')) {
                sObj.put(String.valueOf(mapSource_TargetFields.get(sourceField)), String.valueOf(sourceRecord.get(sourceField)));
              } else {
                sObj.put(String.valueOf(mapSource_TargetFields.get(sourceField)), sourceRecord.get(sourceField));
              }
            }
          }
          lstTargetObjectsToInsert.add(sObj);
        }
      }
      insert lstTargetObjectsToInsert;
    } catch (exception e) {
      log.addMessage('*** Exception Occurred ***');
      log.addError(e.getMessage());
    }
  }
  global override void finish(Database.BatchableContext ctx) {
    try{
      log.addMessage('=== finish ===');
      log.addMessage('End Time: ' + Datetime.now());
    }catch(Exception e){
    }finally {
      log.writeLog();
      runNextInSequence();
    }
  }
  private static String fieldValueType(String targetObject, string fieldValue) {
    return String.valueOf(Schema.getGlobalDescribe().get(targetObject).getDescribe().fields.getMap().get(fieldValue).getDescribe().getType());
  }
  private void batchInitialize() {
    //logWrapper = new EventLogWrapper();
    log = new CT_PE.EventLogger('Batch Apex', SystemBatchJobName);
    /*logWrapper.addParam('User office region', officeRegion);
    logWrapper.addParam('OrgWideEmailAddress', owea.Id);
    logWrapper.addParam('Test email address', testEmailAddress);
    logWrapper.addParam('Only send ONE email', onlyOneEmail + '');*/
    log.addMessage('=== start ===');
    log.addMessage('Start Time: ' + Datetime.now());
    // GET SETTING
    List<CT_PE__System_Batch_Job__c> systemBatchJob = [
        SELECT Id, Name, CT_PE__Job_Parameters__c, CT_PE__Active__c, CT_PE__Apex_Class__c, CT_PE__Last_Query_Date_Time__c, CT_PE__Frequency_Minutes__c, CT_PE__Next_Run__c,
            CT_PE__Last_Trigger_Id__c, CT_PE__Query_Where_Clause__c, CT_PE__Related_Query_Where_Clause__c, CT_PE__Batch_Iterator_Type__c, CT_PE__Scope_Size__c
        FROM CT_PE__System_Batch_Job__c
        WHERE CT_PE__Active__c = true AND Name =: SystemBatchJobName
        LIMIT 1
    ];
    if (systemBatchJob.size() > 0) {
      SystemBatchJobSetting = systemBatchJob.get(0);
      if(!String.isBlank(SystemBatchJobSetting.CT_PE__Job_Parameters__c)){
        try {
          jobParameters = (Map<String, Object>) JSON.deserializeUntyped(SystemBatchJobSetting.CT_PE__Job_Parameters__c);
        } catch (Exception e) {
          system.debug('Failed to parse job prams: ' + e);
        }
      }
    } else {
      system.debug('No System Batch Job Found');
    }
    if (systemBatchJob.size() > 0) {
      SystemBatchJobSetting = systemBatchJob.get(0);
      log.log.CT_PE__System_Batch_Job__c = SystemBatchJobSetting.Id;
      log.addMessage('Starting run of '+systemBatchJobName+' at '+System.now().format('MM/dd/yyyy HH:mm:ss', UserInfo.getTimeZone().toString()));
      if(!String.isBlank(SystemBatchJobSetting.CT_PE__Job_Parameters__c)){
        log.addMessage('Job Parameters: '+SystemBatchJobSetting.CT_PE__Job_Parameters__c);
      } else {
        log.addMessage('Job ran with no parameters.');
      }
      //log.setSystemBatchJob(jobDefinition.Id);
      //log.setParam(jobDefinition.CT_PE__Job_Parameters__c);
    } else {
      System.debug('No System Batch Job Found');
      log.addError('Failed to locate job with name: ' + SystemBatchJobName);
    }
    log.writeLog();
    // SETUP STATISTICS
    //Statistics = new BatchApex_Statistics();
    // SETUP EVENT LOG
    //EventLog = new BatchApex_EventLog(SystemBatchJobSetting);
  }
  /*private class EventLogWrapper {
    private Map<String,String> params {get; set;}
    private String description {get; set;}
    private String exceptionDescription {get; set;}
    public EventLogWrapper() {
      params = new Map<String,String>();
      description = '';
      exceptionDescription = '';
    }
    public void addParam(String key, String value) {
      params.put(key, value);
    }
    public void addDescription(String value) {
      description += value;
    }
    public void addDescriptionLine(String value) {
      description += value + '\n';
    }
    public void addException(Exception e) {
      exceptionDescription += '[line ' + e.getLineNumber() + '] : ' + e.getMessage() + '\n';
      exceptionDescription += e.getStackTraceString() + '\n';
      exceptionDescription += e.getTypeName() + '\n';
      exceptionDescription += e.getCause() + '\n';
    }
    public void writeLog() {
      if (description.length() >= 32768) description = description.substring(0, 32767);
      CT_PE__System_Event_Log__c eventLog = new CT_PE__System_Event_Log__c(
          CT_PE__Source_Type__c = 'Batch Apex',
          CT_PE__Source_Name__c = 'BatchApex_RIOCampaign_Job',
          CT_PE__Event_Description__c = description,
          CT_PE__Source_Parameters__c = params + ''
      );
      if (String.isNotEmpty(exceptionDescription)) {
        eventLog.CT_PE__Exception_Occured__c = true;
        eventLog.CT_PE__Exception_Description__c = exceptionDescription;
      }
      CT_UI.Common_Database.secureInsert2(eventLog);
    }
  }*/
}