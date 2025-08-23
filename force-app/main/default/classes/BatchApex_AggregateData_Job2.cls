global class BatchApex_AggregateData_Job2 extends CT_PE.BatchApex_Base_Job_Iterable{
    private static final Integer NUMERIC_DIVISION_SIZE = 1000;
    private Map<String, String> resultToOutputFieldMappings;
    private String writeOutObjectName;
    private Schema.SObjectType writeOutObject;
    private CT_PE__Batch_Aggregate__c fieldSettings;
    private CT_PE__System_Batch_Job__c jobConfig;
    private Map<String, List<String>> customFieldDivisionMap;
    private String customDateField;

    public CT_PE__System_Batch_Job__c  SystemBatchJobSetting = null;
    public BatchApex_Statistics Statistics = null;
    public BatchApex_EventLog EventLog = null;
    public Map<String,Object> jobParameters = null;

    public Map<String, Object> groupDataMap;


    public BatchApex_AggregateData_Job2() {
    }

    public override Iterable<Object> start(Database.BatchableContext BC) {
        List<CT_PE__System_Batch_Job__c> systemBatchJob =
        [ Select Id, Name, CT_PE__Job_Parameters__c, CT_PE__Active__c, CT_PE__Apex_Class__c,
                CT_PE__Frequency_Minutes__c, CT_PE__Next_Run__c, CT_PE__Last_Trigger_Id__c, CT_PE__Last_Query_Date_Time__c,
                CT_PE__Query_Where_Clause__c, CT_PE__Related_Query_Where_Clause__c, CT_PE__Batch_Iterator_Type__c
        From CT_PE__System_Batch_Job__c
        Where CT_PE__Active__c = true
        AND Name =: SystemBatchJobName
        limit 1];
        if (systemBatchJob.size() > 0) {
            SystemBatchJobSetting = systemBatchJob.get(0);
            try{
                jobParameters=
                        (Map<String, Object>) JSON.deserializeUntyped(SystemBatchJobSetting.CT_PE__Job_Parameters__c);
            } catch(Exception e){
                system.debug('Failed to parse job prams: '+e);
            }

        } else {
            system.debug('No System Batch Job Found');
        }

        Statistics = new BatchApex_Statistics();
        EventLog = new BatchApex_EventLog(SystemBatchJobSetting);

        Statistics.StartTime = Datetime.now();
        EventLog.addLine('Started job at ' + Statistics.StartTime);

        List<String> processingStrings = generateProcessingStrings();
        buildOutputFieldMapping();

        if(!processingStrings.isEmpty()){
            EventLog.addLine('Identified '+processingStrings.size()+' unique groups. Starting iterable aggregation.');
        } else {
            EventLog.addLine('Failed to identify any groups. Please check that the aggreation settings have been defined correctly.');
        }

        return (Iterable<Object>) processingStrings;
    }

    public override void execute(Database.BatchableContext BC, List<Object> scope) {
        List<String> queries = (List<String>) scope;
        List<sObject> outputData = new List<Sobject>();

        //expecting a scope of 1, but support more if nescessary
        for(String query:queries) {
            List<AggregateResult> data;
            try{
                system.debug(query);
                data = (List<AggregateResult>) Database.query(query);
            } catch(Exception e) {
                system.debug(query);
                EventLog.addLine('Query failed: '+e);
                continue;
            }

            try{
                String debugQuery = query.substring(query.indexOf(' WHERE ')+1,query.indexOf(' GROUP BY ')+1);

                if (data.size()>0) {
                    Statistics.SourceSize += data.size();
                    for(AggregateResult ar:data){
                        outputData.add(processDataForStorage(ar));
                    }
                    EventLog.addLine('Searching for records '+debugQuery +' returned '+data.size()+ ' aggrations');
                } else {
                    EventLog.addLine('Searching for records '+debugQuery +' returned 0 results.');
                }
            } catch(Exception e) {
                system.debug(query);
                EventLog.addLine('Data processing failed: '+e.getMessage()+e.getStackTraceString());
                EventLog.addLine(String.valueOf(data[0]));
            }
        }

        if(!outputData.isEmpty()){
            CT_UI.Common_Database.secureInsert2(outputData,true);
        }
    }

    public override void finish(Database.BatchableContext BC) {
        try {
            Statistics.EndTime = Datetime.now();
            ID jobID = bc.getJobId();
            AsyncApexJob job = [select ID, NumberOfErrors, ExtendedStatus from AsyncApexJob where ID =: jobID];
            if(job.NumberOfErrors != 0){
                EventLog.ExceptionMessage +=
                        'The batch completed with '+job.NumberOfErrors+' errors. '+
                                'Exception: '+job.ExtendedStatus;
                EventLog.ExceptionSeverity = 'Critical';
            }
        } catch (Exception e) {
            EventLog.ExceptionSeverity = 'Alert';
            EventLog.ExceptionMethodName = 'finish';
            EventLog.ExceptionMessage += 'Exception: ' + e.getMessage() + ' [ line ' + e.getLineNumber()  + ' ]\r\n';
        } finally {
            EventLog.addLine('Total aggration records queried : [ ' + Statistics.SourceSize + ' ]');
            EventLog.addLine('Records updated : [ ' + Statistics.UpdatedRecords + ' ]');
            EventLog.addLine('Finished job at ' + Statistics.EndTime);
            EventLog.writeLog();
        }
    }

    private List<String> generateProcessingStrings() {
        List<String> processingStrings = new List<String>();

        ID jobId = systemBatchJobSetting.ID;
        jobConfig =
        [select ID, CT_PE__Job_Parameters__c
        from CT_PE__System_Batch_Job__c
        where ID=: jobID limit 1];

        groupDataMap = new Map<String, Object>();

        if (jobParameters != null) {
            loadAggregateFieldSettings((String)jobParameters.get('Name'));
            buildCustomFieldDivisionMap(jobParameters.get('Custom Divisions'));
            if(jobParameters.containskey('Custom Date Field')){
                customDateField = String.valueOf(jobParameters.get('Custom Date Field'));
            }
            if(jobParameters.containskey('GroupedFieldAssignment')){
                system.debug(String.valueOf(jobParameters.get('GroupedFieldAssignment')));
                groupDataMap = (Map<String, Object>) jobParameters.get('GroupedFieldAssignment');
            }
        } else {
            customFieldDivisionMap = new Map<String, List<String>>();
            loadAggregateFieldSettings(jobConfig.CT_PE__Job_Parameters__c.split(';')[0].trim());

        }

        String fieldClause = fieldSettings.CT_PE__Filter_Field__c.replace(';',',');
        String objectType = fieldSettings.CT_PE__Source_Object__c;
        String whereClause = fieldSettings.CT_PE__Filter_Criteria__c;
        String groupClause = fieldSettings.CT_PE__Source_Group_Fields__c.replace(';',',');

        //build out the where part of each query we're going to process
        Map<String, List<String>> dataDivisions = buildDataDivisions(objectType, groupClause);
        //put all the pieces together to get the actual queries
        processingStrings = formQueries(dataDivisions, fieldClause, objectType, whereClause, groupClause);

        return processingStrings;
    }

    public void buildCustomFieldDivisionMap(Object divisionString){
        customFieldDivisionMap = new Map<String, List<String>>();
        if(divisionString != null){
            List<Object> fieldList = (List<Object>) divisionString;
            for(Object fieldData:fieldList){
                Map<String, Object> fieldDivision = (Map<String, Object>) fieldData;

                for(String fieldName:fieldDivision.keySet()){
                    List<Object> divisionValues = (List<Object>) fieldDivision.get(fieldName);
                    List<String> divisionStrings = new List<String>();
                    for(Object singleDivision:divisionValues){
                        divisionStrings.add((String) singleDivision);
                    }
                    customFieldDivisionMap.put(fieldName, divisionStrings);
                }
            }
        }
    }

    public Map<String, List<String>> buildDataDivisions(String objectDeveloperName, String groupFields) {
        List<String> divisionFields = groupFields.replace(' ','').split(',');

        Map<String, Schema.SObjectType> globalObjects = Schema.getGlobalDescribe();
        //May need to worry about namespaces here, figure out what getDescribe shows
        Schema.DescribeSObjectResult objectDescribeInfo = globalObjects.get(objectDeveloperName).getDescribe();
        Map<String, Schema.SObjectField> objectFieldMap = objectDescribeInfo.fields.getMap();

        Map<String,List<String>> divisionMap = new Map<String, List<String>>();
        for(String field:divisionFields) {
            Schema.SobjectField fieldSchemaEntry;
            if(objectFieldMap.containsKey(field)){
                fieldSchemaEntry = objectFieldMap.get(field);
            } else if(field.countMatches('__')>1) {
                System.debug('Scrubbing '+field);
                String scrubbedField = field.subString(field.indexOf('__')+2);
                fieldSchemaEntry = objectFieldMap.get(scrubbedField);
            }
            if(fieldSchemaEntry == null){
                EventLog.addLine('Unable to locate '+field+' in Schema. Please check the batch configuration.');
                system.debug(objectFieldMap);
                continue;
            }
            List<String> divisions = getFieldDivisions(fieldSchemaEntry);
            if(divisions.isEmpty()){
                EventLog.addLine(field+' failed to generate data divisions. Field will be processed as one group.');
            }
            divisionMap.put(field, divisions);
        }

        return divisionMap;
    }

    public List<String> getFieldDivisions(Schema.SObjectField field) {
        List<String> divisions = new List<String>();
        try{
            Schema.DescribeFieldResult fieldDetails = field.getDescribe();

            if(customFieldDivisionMap.containsKey(fieldDetails.getName())){
                String fieldName = fieldDetails.getLocalName();
                for(String customDivision:customFieldDivisionMap.get(fieldDetails.getName())){
                    divisions.add(fieldName+'=\''+customDivision+'\'');
                }
            } else if (fieldDetails.getType() == Schema.DisplayType.REFERENCE ||
                    fieldDetails.getType() == Schema.DisplayType.ID) {
                divisions.add('');
            } else if (fieldDetails.getType() == Schema.DisplayType.BOOLEAN) {
                divisions.add(fieldDetails.getLocalName()+'=true');
                divisions.add(fieldDetails.getLocalName()+'=false');
            } else if (fieldDetails.getType() == Schema.DisplayType.PICKLIST) {
                String fieldName = fieldDetails.getLocalName();
                for(Schema.PicklistEntry ple:fieldDetails.getPicklistValues()) {
                    divisions.add(fieldName+'=\''+ple.getValue()+'\'');
                }
                divisions.add(fieldName+'=null');
            } else if (fieldDetails.getType() == Schema.DisplayType.INTEGER) {
                String fieldName = fieldDetails.getLocalName();
                Integer fieldDigits = fieldDetails.getDigits();
                Integer minimumValue = Integer.valueOf(-(Math.pow(10,fieldDigits))+1);
                Integer maximumValue = Integer.valueOf(Math.pow(10,fieldDigits)-1);
                for(Integer i=minimumValue;i< maximumValue;i=i+NUMERIC_DIVISION_SIZE) {
                    divisions.add('('+fieldName+'>='+i+' and '+fieldName+'<'+i+')');
                }
            } else if (fieldDetails.getType() == Schema.DisplayType.DOUBLE ||
                    fieldDetails.getType() == Schema.DisplayType.PERCENT) {
                String fieldName = fieldDetails.getLocalName();
                Integer fieldDigits = fieldDetails.getPrecision();
                Integer minimumValue = Integer.valueOf(-(Math.pow(10,fieldDigits))+1);
                Integer maximumValue = Integer.valueOf(Math.pow(10,fieldDigits)-1);

                for(Integer i=minimumValue;i< maximumValue;i=i+NUMERIC_DIVISION_SIZE) {
                    divisions.add('('+fieldName+'>='+i+' and '+fieldName+'<'+i+')');
                }
            } else {
                EventLog.addLine('Cannot make divisions for '+fieldDetails.getLocalName()+
                        ' as no custom divisions have been defined, and the field type is not supported.');
            }
        } catch(Exception e) {
            EventLog.addLine('Cannot make divisions for '+field+'. Encountered exception: '+e);
        }

        return divisions;
    }

    public List<String> formQueries(Map<String, List<String>> dataDivisions, String fieldClause, String objectType, String userWhereClause, String groupClause) {
        //start with a set, so we remove and dupes generated by the process
        List<String> queries = new List<String>();
        system.debug('Starting query generation');
        List<String> whereClauses = buildWhereClauses(dataDivisions);
        system.debug('where clauses built: '+whereClauses);

        for(String whereClause:whereClauses) {

            String query = 'SELECT ';

            if(!String.isBlank(groupClause)){
                query += fieldsettings.CT_PE__Rollup_Type__c+'('+fieldClause+') '+fieldClause;

            } else {
                query += fieldClause;
            }

            if(!groupDataMap.isEmpty()){
                query += ','+String.join(new List<String>(groupDataMap.keyset()), ',');
            }

            query += ' FROM '+ objectType;
            if(!String.isBlank(whereClause)) {
                if (!String.isBlank(userWhereClause)) {
                    query += ' WHERE ' + userWhereClause + ' AND (' + whereClause + ')';
                } else {
                    query += ' WHERE ' + whereClause;
                }
            } else if(!String.isBlank(userWhereClause)){
                query += ' WHERE ' + userWhereClause;
            }
            query +=' GROUP BY '+ groupClause;
            queries.add(query);
            system.debug(query);
        }

        return queries;
    }

    //this gets called recursively, up to 5 times (group by size limit)
    public List<String> buildWhereClauses(Map<String, List<String>> dataDivisions) {
        Set<String> clauses = new Set<String>();

        if (dataDivisions.size() == 1) {
            clauses.addAll(dataDivisions.values()[0]);
        } else {
            List<String> fieldNames = new List<String>(dataDivisions.keySet());
            system.debug('Processing divisions for: '+fieldNames[0]);
            List<String> currentDivisions = dataDivisions.remove(fieldNames[0]);
            List<String> lowerClauses = buildWhereClauses(dataDivisions);

            if (currentDivisions.isEmpty()) {
                clauses.addAll(lowerClauses);
            } else if(lowerClauses.isEmpty()){
                clauses.addAll(currentDivisions);
            } else {
                for(String division:currentDivisions) {
                    for(String lowerClause:lowerClauses) {
                        clauses.add(division+' and '+lowerClause);
                    }
                }
            }
        }

        return new List<String>(clauses);
    }

    public void loadAggregateFieldSettings(String jobName){
        fieldSettings=
        [select id, Name, CT_PE__Filter_Field__c, CT_PE__Target_Field__c, CT_PE__Source_Object__c, CT_PE__Rollup_Type__c,
                CT_PE__Target_Object__c, CT_PE__Aggregate_Class_Type__c, CT_PE__Source_Group_Fields__c, CT_PE__Filter_Criteria__c
        from CT_PE__Batch_Aggregate__c where Name =: jobName limit 1][0];
    }

    public void buildOutputFieldMapping(){
        resultToOutputFieldMappings = new Map<String, String>();
        List<String> inputFields = fieldSettings.CT_PE__Filter_Field__c.split(';');
        List<String> outputFields = fieldSettings.CT_PE__Target_Field__c.split(';');
        writeOutObjectName = fieldSettings.CT_PE__Target_Object__c;
        writeOutObject = Schema.getGlobalDescribe().get(writeOutObjectName);

        if(inputFields.size() < outputFields.size()){
            EventLog.ExceptionMessage += 'Cannot process Batch Aggregate settings. Process will fail to output data.';
            return;
        }

        for(Integer i=0;i<inputFields.size();i++){
            String inputField = inputFields[i].trim();
            if(inputField.contains(' ')){
                inputField = inputField.split(' ')[1];
            }
            resultToOutputFieldMappings.put(inputField,outputFields[i].trim());
        }
    }

    public sObject processDataForStorage(AggregateResult ar){
        sObject outputObject = writeOutObject.newSObject();
        Map<String, Schema.SObjectField> objectFieldMap = writeOutObject.getDescribe().fields.getMap();
        for(String aggField: resultToOutputFieldMappings.keySet()){

            String outputField = resultToOutputFieldMappings.get(aggField);
            Object outputData = ar.get(aggField);

            outputObject.put(outputField,outputData);
        }

        if(customDateField != null){
            outputObject.put(customDateField, Date.today());
        }
        if(!groupDataMap.isEmpty()){
            for(String field:groupDataMap.keySet()){
                outputObject.put(String.valueOf(groupDataMap.get(field)), ar.get(field));
            }
        }

        if(Test.isRunningTest()){
            outputObject.put('Name','TestData');
        }

        return outputObject;
    }

    public class BatchApex_Statistics {
        public Integer SourceSize = 0;
        public Integer UpdatedRecords = 0;
        public dateTime StartTime;
        public dateTime EndTime;
    }

    public class BatchApex_EventLog {
        public string Description = '';
        public string ExceptionMessage = '';
        public string ExceptionSeverity = '';
        public string ExceptionMethodName = '';

        private CT_PE__System_Batch_Job__c  m_SystemBatchJobSetting;

        public BatchApex_EventLog(CT_PE__System_Batch_Job__c  SystemBatchJobSetting) {
            m_SystemBatchJobSetting = SystemBatchJobSetting;
            system.debug('m_SystemBatchJobSetting ' + m_SystemBatchJobSetting);
        }

        public void addLine(string line) {
            Description += line +  '\r\n';
        }

        public void writeLog(){
            EventLogger objEventLogg = new EventLogger();

            if (String.isNotBlank(ExceptionMessage)){
                objEventLogg.log(
                        Description,
                        'Batch Apex',
                        m_SystemBatchJobSetting.Name,
                        m_SystemBatchJobSetting.CT_PE__Job_Parameters__c,
                        ExceptionMessage,
                        ExceptionSeverity,
                        m_SystemBatchJobSetting.CT_PE__Apex_Class__c,
                        ExceptionMethodName,
                        m_SystemBatchJobSetting.Id
                );
            } else {
                objEventLogg.log(
                        Description,
                        'Batch Apex',
                        m_SystemBatchJobSetting.Name,
                        m_SystemBatchJobSetting.CT_PE__Job_Parameters__c,
                        null, null, null, null,
                        m_SystemBatchJobSetting.Id
                );
            }
        }
    }

    public class EventLogger{
        public void log(String eventDescription, String sourceType, String sourceName, String sourceParameters,
                String exceptionDescription, String exceptionSeverity, String exceptionClassName,
                String exceptionMethodName, Id jobId) {

            CT_PE__System_Event_Log__c objEventLog = new CT_PE__System_Event_Log__c();
            if (String.isNotEmpty(jobId))
                objEventLog.CT_PE__System_Batch_Job__c = jobId;

            // Truncating Source Parameters and add full detail to the end of Event Description
            if (sourceParameters.length() > 255) {
                objEventLog.CT_PE__Source_Parameters__c = sourceParameters.substring(0, 255);
                eventDescription += 'Source Parameters: ' + sourceParameters +  '\r\n';
            } else {
                objEventLog.CT_PE__Source_Parameters__c = sourceParameters;
            }

            // Event Description length check
            if(eventDescription.length() >= 32768)
                eventDescription = eventDescription.substring(0, 32767);
            objEventLog.CT_PE__Event_Description__c = eventDescription;

            // Source
            objEventLog.CT_PE__Source_Type__c = sourceType;
            objEventLog.CT_PE__Source_Name__c = sourceName;

            // Exception
            objEventLog.CT_PE__Exception_Severity__c = exceptionSeverity;
            objEventLog.CT_PE__Exception_Class_Name__c = exceptionClassName;
            objEventLog.CT_PE__Exception_Method_Name__c = exceptionMethodName;

            if (String.isNotBlank(exceptionDescription)) {
                objEventLog.CT_PE__Exception_Occured__c = true;


                if(exceptionDescription.length() >= 32768)
                    exceptionDescription = exceptionDescription.substring(0, 32767);

                objEventLog.CT_PE__Exception_Description__c = exceptionDescription;

            }

            system.debug('**************objEventLog: [' + objEventLog + ']');

            //Insert records
            CT_UI.Common_Database.secureInsert2(objEventLog);

            system.debug('**************objEventLog: [' + objEventLog + ']');

        }
    }
}