public class DynamicListViewWidgetsController {
    
    @AuraEnabled(cacheable=true)
    public static List<FieldMetadata> getFilteredObjectFields(String recordName, boolean manageFilterSettings, List<Map<String, String>> widgetFilterInfo, String filterObjectName) {
        
        system.debug('Line Number 6 '+recordName);
        system.debug('Line Number 7 '+manageFilterSettings);
        system.debug('Line Number 8 '+widgetFilterInfo);
        system.debug('Line Number 9 '+filterObjectName);
        
        List<Dynamic_Filters__mdt> mdt = [SELECT DeveloperName, Widget_Filter__c, Widget_Headers__c, Object__c, Active__c 
                                          FROM Dynamic_Filters__mdt 
                                          WHERE DeveloperName = :recordName AND Active__c = TRUE
                                          LIMIT 1];
        
        List<String> fieldsToDisplay = new List<String>();
        List<String> fieldLabelToDisplay = new List<String>();
        
        if (manageFilterSettings && widgetFilterInfo.isEmpty()) {
            return null;  // Return null if widgetFilterInfo is empty while manageFilterSettings is true
        }

        if (manageFilterSettings && !widgetFilterInfo.IsEmpty()) {
            for (Map<String, String> filter : widgetFilterInfo) {
                String fieldApiName = filter.get('apiName');
                String fieldLabel = filter.get('label');
                
                if (fieldApiName != null) {
                    fieldsToDisplay.add(fieldApiName);
                }
                if (fieldLabel != null) {
                    fieldLabelToDisplay.add(fieldLabel);
                }
            }
        } else {
            // Null check and split fields, default to empty list if null
            fieldsToDisplay = (mdt != null && mdt.size() > 0 && mdt[0].Widget_Filter__c != null) ? mdt[0].Widget_Filter__c.split(',') : new List<String>();
            fieldLabelToDisplay = (mdt != null && mdt.size() > 0 && mdt[0].Widget_Headers__c != null) ? mdt[0].Widget_Headers__c.split(',') : new List<String>();
        }
        
        // If fieldsToDisplay is empty, return null immediately
        if (fieldsToDisplay == null || fieldsToDisplay.isEmpty()) {
            return null;
        }
        
        List<FieldMetadata> fields = new List<FieldMetadata>();
        
        String objectName = (mdt != null && mdt.size() > 0) ? mdt[0].Object__c : filterObjectName;
        // Retrieve the object describe result
        Schema.DescribeSObjectResult describeResult = Schema.getGlobalDescribe().get(objectName).getDescribe();
        
        // Loop through the fields to display and fetch their metadata
        for (Integer i = 0; i < fieldsToDisplay.size(); i++) {
            String fieldApiName = fieldsToDisplay[i];
            String fieldLabel;
            
            // Check if the fieldLabelToDisplay has a label for this field; otherwise, use the describe result
            if (fieldLabelToDisplay.size() > i) {
                fieldLabel = fieldLabelToDisplay[i];
            } else {
                Schema.SObjectField field = describeResult.fields.getMap().get(fieldApiName);
                if (field != null) {
                    Schema.DescribeFieldResult fieldDescribe = field.getDescribe();
                    fieldLabel = fieldDescribe.getLabel(); 
                } 
            }
            
            // Get the field describe and check if it's valid
            Schema.SObjectField field = describeResult.fields.getMap().get(fieldApiName);
            if (field != null) {
                Schema.DescribeFieldResult fieldDescribe = field.getDescribe();
                // Retrieve picklist values if available
                List<Map<String, String>> picklistValues = new List<Map<String, String>>();
                if (fieldDescribe.getType() == Schema.DisplayType.Picklist) {
                    picklistValues = getPicklistValuesAsStrings(fieldDescribe.getPicklistValues());
                }
                // Add the field metadata to the result list
                fields.add(new FieldMetadata(
                    fieldDescribe.getName(),
                    fieldLabel,
                    String.valueOf(fieldDescribe.getType()),
                    picklistValues,
                    objectName
                ));
            }
        }
        
        System.debug('Line Number 73 ' + fields);
        return fields;
    }
    
    public class FieldMetadata {
        @AuraEnabled public String apiName;
        @AuraEnabled public String label;
        @AuraEnabled public String type;
        @AuraEnabled public List<Map<String, String>> picklistValues;
        @AuraEnabled public String objectApiName;
        
        public FieldMetadata(String apiName, String label, String type, List<Map<String, String>> picklistValues, String objectApiName) {
            this.apiName = apiName;
            this.label = label;
            this.type = type;
            this.picklistValues = picklistValues; 
            this.objectApiName = objectApiName;
        }
    }
    
    private static List<Map<String, String>> getPicklistValuesAsStrings(List<Schema.PicklistEntry> picklistEntries) {
        List<Map<String, String>> picklistValues = new List<Map<String, String>>();
        for (Schema.PicklistEntry entry : picklistEntries) {
            Map<String, String> valueMap = new Map<String, String>();
            valueMap.put('label', entry.getLabel());
            valueMap.put('value', entry.getValue());
            picklistValues.add(valueMap);
        }
        System.debug('Picklist Values: ' + picklistValues);
        return picklistValues;
    }
    
    @AuraEnabled
    public static List<ResultWrapper> searchReferences(SearchWrapper inputWrapper) {
        system.debug('Line Number 76 '+inputWrapper);
        
        try {
            String singleLabel = null;
            List<String> multipleLabels = new List<String>();
            List<String> listOfquery = new List<String>();
            String query;
            String filterCriteria;
            
            FieldDefinition fieldDef = [SELECT QualifiedApiName, DataType FROM FieldDefinition 
                                        WHERE EntityDefinition.QualifiedApiName = :inputWrapper.objectApiName 
                                        AND QualifiedApiName = :inputWrapper.fieldApiName LIMIT 1];
            system.debug('Line number 88' + fieldDef);
            
            String dataType = fieldDef.DataType;
            system.debug('Line Number 91 '+ dataType);
            if(fieldDef!=Null){
                // Check if the DataType is a Lookup with multiple types
                if (dataType.startsWith('Lookup(') && dataType.endsWith(')')) {
                    String innerContent = dataType.substring(dataType.indexOf('(') + 1, dataType.indexOf(')'));
                    system.debug('Line Number 96 '+ innerContent);
                    if (innerContent.contains(',')) {
                        for (String value : innerContent.split(',')) {
                            multipleLabels.add(value.trim());
                        }
                    } else {
                        singleLabel = innerContent.trim();
                    }
                    system.debug('Line Number 104 '+singleLabel +' and ' +multipleLabels.size());
                }
                if(singleLabel!=null && string.isNotBlank(singleLabel)){
                    system.debug('Line Number 107 '+ singleLabel);
                    EntityDefinition entityDef =[SELECT QualifiedApiName, Label FROM EntityDefinition WHERE Label=:singleLabel Limit 1];
                    
                    query = 'SELECT Id,Name FROM '+entityDef.QualifiedApiName;
                    filterCriteria = 'Name LIKE ' + '\'' + String.escapeSingleQuotes(inputWrapper.searchString.trim()) + '%\' LIMIT 5';
                    query += ' WHERE '+ filterCriteria;
                    listOfquery.add(query);
                    system.debug('Line Number 116 ' +listOfquery);
                }
                else if(multipleLabels!=Null && !multipleLabels.isEmpty()){
                    system.debug('Line Number 119 '+ multipleLabels);
                    Map<String, String> labelToApiNameMap = new Map<String,String>();
                    
                    for(String mulLabels:multipleLabels){
                        EntityDefinition entityDef =[SELECT QualifiedApiName, Label FROM EntityDefinition WHERE Label=:mulLabels Limit 1];
                        
                        query = 'SELECT Id,Name FROM '+entityDef.QualifiedApiName;
                        filterCriteria = 'Name LIKE ' + '\'' + String.escapeSingleQuotes(inputWrapper.searchString.trim()) + '%\' LIMIT 5';
                        query += ' WHERE '+ filterCriteria;
                        listOfquery.add(query);
                        system.debug('Line Number 129 ' +listOfquery);
                    }
                }
                List<ResultWrapper> returnWrapperList = new List<ResultWrapper>();
                for(String query1:listOfquery){
                    for(SObject sObj :Database.query(query1)) {
                        system.debug('Line Number 136 '+sObj);
                        
                        ResultWrapper wrap = new ResultWrapper();
                        wrap.id = (String)sObj.get('id');
                        wrap.mainField= (String)sObj.get('Name');
                        returnWrapperList.add(wrap);
                    }
                }   
                system.debug('Line number 144 '+returnWrapperList);
                return returnWrapperList;
            }return Null;
        }catch (Exception err) {
            throw new AuraHandledException(err.getMessage());
        }
    }
    
    public class SearchWrapper {
        @AuraEnabled public String objectApiName{get;set;}
        @AuraEnabled public String fieldApiName{get;set;}
        @AuraEnabled public String searchString{get;set;}
    }
    
    public class ResultWrapper{
        @AuraEnabled public String mainField{get;set;}
        @AuraEnabled public String id{get;set;}
        //@AuraEnabled public String objLabel{get;set;}
    }
    
    @AuraEnabled
    public static String findObjectNameFromRecordIdPrefix(String recordIdOrPrefix){
        String objectName = '';
        try{
            //Get prefix from record ID::This assumes that you have passed at least 3 characters
            String myIdPrefix = String.valueOf(recordIdOrPrefix).substring(0,3);
            
            Map<String, Schema.SObjectType> gd =  Schema.getGlobalDescribe(); 
            for(Schema.SObjectType stype : gd.values()){
                Schema.DescribeSObjectResult r = stype.getDescribe();
                String prefix = r.getKeyPrefix();
                System.debug('Prefix is ' + prefix);
                if(prefix!=null && prefix.equals(myIdPrefix)){
                    objectName = r.getName();
                    System.debug('Object Name! ' + objectName);
                    break;
                }
            }
        }catch(Exception e){
            System.debug('error encountered '+e);
        }
        return objectName;
    }
    
}