public class EventLogger {
    private Map<String, String> params { get; set; }
    private String description { get; set; }
    private String exceptionDescription { get; set; }
    private String sourceType { get; set; }
    private String sourceName { get; set; }
    private Id systemBatchJobId { get; set; }
    private String sourceParam { get; set; }

    public EventLogger(String sourceType, String sourceName) {
        this.sourceType = sourceType;
        this.sourceName = sourceName;
        this.params = new Map<String, String>();
        this.description = '';
        this.exceptionDescription = '';
    }

    public EventLogger setSystemBatchJob(Id systemBatchJobId) {
        this.systemBatchJobId = systemBatchJobId;
        return this;
    }

    public EventLogger addParam(String key, String value) {
        this.params.put(key, value);
        return this;
    }

    public EventLogger setParam(String value) {
        this.sourceParam = value;
        return this;
    }

    public EventLogger addDescription(String value) {
        this.description += value;
        return this;
    }

    public EventLogger addDescriptionLine(String value) {
        this.description += value + '\n';
        return this;
    }

    public EventLogger addExceptionLine(String value) {
        this.exceptionDescription += value + '\n';
        return this;
    }

    public EventLogger addException(Exception e) {
        this.exceptionDescription += '[line ' + e.getLineNumber() + '] : ' + e.getMessage() + '\n';
        this.exceptionDescription += e.getStackTraceString() + '\n';
        this.exceptionDescription += e.getTypeName() + '\n';
        this.exceptionDescription += e.getCause() + '\n';
        return this;
    }

    public void writeLog() {
        if (description.length() >= 32768)
            description = description.substring(0, 32767);

        CT_PE__System_Event_Log__c eventLog = new CT_PE__System_Event_Log__c(
            CT_PE__Source_Type__c = sourceType,
            CT_PE__Source_Name__c = sourceName,
            CT_PE__Event_Description__c = description,
            CT_PE__Source_Parameters__c = params + ''
        );
        if (systemBatchJobId != null) {
            eventLog.CT_PE__System_Batch_Job__c = systemBatchJobId;
        }
        if (String.isNotBlank(sourceParam)) {
            eventLog.CT_PE__Source_Parameters__c = sourceParam;
        }
        if (String.isNotEmpty(exceptionDescription)) {
            eventLog.CT_PE__Exception_Occured__c = true;
            eventLog.CT_PE__Exception_Description__c = exceptionDescription;
        }
        CT_UI.Common_Database.secureInsert2(eventLog);
    }
}