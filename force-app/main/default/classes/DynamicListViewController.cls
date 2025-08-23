public with sharing class DynamicListViewController {
    
    public class PicklistWrapper{
        @AuraEnabled public string label{get;set;}
        @AuraEnabled public string value{get;set;}
    }
    public class WrapperClass{
        @AuraEnabled public string field{get;set;}
        @AuraEnabled public string fieldType{get;set;}
        @AuraEnabled public List<PicklistWrapper> picklist{get;set;}
    } 
    
    @AuraEnabled
    public static WrapperClass getFieldType(String objectName, String fieldName){
        Map<String,String> res = new Map<String,String>();
        WrapperClass wc = new WrapperClass();
        wc.field = fieldName;
        system.debug('fieldName: '+fieldName+ 'objName: '+objectName);
        Schema.DisplayType f = Schema.getGlobalDescribe() // or Schema.SOAPType
            .get(objectName)
            .getDescribe()
            .fields
            .getMap()
            .get(fieldName)
            .getDescribe()
            .getType();
        wc.fieldType =String.valueOf(f);
        if(String.valueOf(f) =='PICKLIST')
        {
            List<PicklistWrapper> lst = new List<PicklistWrapper>{};
                List<Schema.DescribeSobjectResult> results = Schema.describeSObjects(new List<String>{objectName});
            for(Schema.DescribeSobjectResult res1 : results) 
            {
                for (Schema.PicklistEntry entry : res1.fields.getMap().get(fieldName).getDescribe().getPicklistValues()) 
                {
                    PicklistWrapper w = new PicklistWrapper();
                    if (entry.isActive()) 
                    {
                        w.label = entry.getLabel();
                        w.value= entry.getValue();
                    }
                    lst.add(w); 
                }      
            }
            wc.picklist = lst;
        }
        return wc;
    }
    
    public static List<Dynamic_List_View__mdt> getColumnMetadata(String objectName) {
        return [SELECT DeveloperName, Block_Edit__c, Column_Headers__c, Columns__c,Object__c,Query_Where_Clause_Large__c, Icon__c,Query_Limit__c,MasterLabel,List_Search_fields__c,Custom_Buttons__c,
                Standard_Buttons__c,Column_Widths__c,View_Link__c,Query_Order_By__c, /*FECS-11027:Field Added:Owner Disabled*/Owner_Disabled__c,Initial_Infinite_Scrolling_Limit__c,Infinite_Scrolling_Query_Limit__c,ListView_DataExport__c,ListView_DataExport_Limit__c,Manage_Settings_Visible__c FROM Dynamic_List_View__mdt WHERE DeveloperName = :objectName LIMIT 1];
    }
    
    @AuraEnabled
    public static DatableConfigWrapper getRecordsWithColumns(String objectName,String userId,boolean ownerCheck,Map<string,string> filters, boolean manageColumnSettings, List<Map<String, String>> colFilterInfo, boolean isExcelExport) {
        system.debug('Line number 57 '+filters);
        system.debug('Line number 58 '+manageColumnSettings);
        system.debug('Line number 59 '+colFilterInfo);
        
        List<Dynamic_List_View__mdt> columns = getColumnMetadata(objectName);
        String objName = columns[0].Object__c;
        String limitValue;
        if(isExcelExport){
         limitValue = string.valueOf(columns[0].ListView_DataExport_Limit__c);
        }else{
         limitValue = columns[0].Query_Limit__c;
        }
        
        List<String> fields = new List<String>();
        
        // If manageSettings is true, get all field names from colFilterInfo and build the fields list
        if (manageColumnSettings) {
            List<String> newColumnHeaders = new List<String>();
            List<String> newColumns = new List<String>();
            
            for (Map<String, String> filterInfo : colFilterInfo) {
                String fieldName = filterInfo.get('fieldName');
                String fieldLabel = filterInfo.get('label');
                newColumns.add(fieldName);
                newColumnHeaders.add(fieldLabel);
            }
            // Join the new labels, field names into a comma-separated string for Column_Headers__c
            columns[0].Column_Headers__c = String.join(newColumnHeaders, ',');
            columns[0].Columns__c = String.join(newColumns, ',');
            fields.addAll(newColumns);
            
        } else {
            fields = columns[0].Columns__c.split(',');
        }
        system.debug('Fields to be used in the query: ' + fields);
        system.debug('Updated Column Headers: ' + columns[0].Column_Headers__c);
        system.debug('Updated Api Columns__c: ' + columns[0].Columns__c);
        system.debug('Line Number 69 '+fields);
        system.debug('Line Number 70 '+objName);

        List<String> fieldsModify = new List<String>();
        for(string fieldValue:fields){
            WrapperClass wrap =DynamicListViewController.getFieldType(objName,fieldValue);
            system.debug('Line Number 72 '+wrap);
            if(wrap.fieldType=='REFERENCE'){
                system.debug('Line Number 75 '+wrap.field);
                if(wrap.field.contains('__c')){
                    string newFieldApiName =wrap.field.replace('__c','__r.Name');
                    fieldsModify.add(newFieldApiName);
                }else{
                    system.debug('Line number 102 '+wrap.field);
                    string newFieldApiName =wrap.field.replaceAll('(?i)id$','.Name');
                    fieldsModify.add(newFieldApiName);
                }
            }
        }
        fields.addAll(fieldsModify);
        system.debug('Line Number 88 '+ fields);
        
        Boolean isFirstFilter = true; // Initialize the flag to true
        String query = 'SELECT Id,' + String.join(fields, ', ') + ' FROM ' + objName;

          // Check if the initial WHERE clause exists (Query_Where_Clause_Large__c)
        if (String.isNotBlank(columns[0].Query_Where_Clause_Large__c)) {
            String whereClause = columns[0].Query_Where_Clause_Large__c;
             query = query + ' WHERE ' + whereClause;
             isFirstFilter = false;
        }
        
        /*Append filter criteria from the map: Dynamic widgets:start*/
      if (filters != null && filters.size() > 0) {
              for (String key : filters.keySet()) {
                   String value = filters.get(key);
                   WrapperClass wrp = DynamicListViewController.getFieldType(objName, key);
                   System.debug('Line Number 97 ' + wrp);

        if (String.isNotBlank(value)) {
            if (isFirstFilter) {
                query += ' WHERE ';
                isFirstFilter = false;
            } else {
                query += ' AND ';
            }

            // Add the condition based on field type
            if (wrp.fieldType == 'STRING') {
                query += key + ' LIKE \'%' + String.escapeSingleQuotes(value) + '%\'';
            } else if (wrp.fieldType == 'BOOLEAN') {
                if (value.toLowerCase() == 'true' || value.toLowerCase() == 'false') {
                    query += key + ' = ' + (value.toLowerCase() == 'true' ? 'TRUE' : 'FALSE');
                }
            } else if (wrp.fieldType == 'PICKLIST') {
                query += key + ' = \'' + String.escapeSingleQuotes(value) + '\'';
            } else if (wrp.fieldType == 'REFERENCE') {
                query += key + ' = \'' + value + '\'';
            }
        }
    }
}
        /*Append filter criteria from the map: Dynamic widgets:End*/
        
        /*Code missing:Code added under FECS-11027: Start*/
        if(String.isNotBlank(userId) && ownerCheck==true && isFirstFilter==false){
           query = query + ' and Ownerid =\'' + userId + '\''; 
        } else if(String.isNotBlank(userId) && ownerCheck==true && isFirstFilter){
            query = query + ' where Ownerid =\'' + userId + '\''; 
        }
        /*Code missing:Code added under FECS-11027: End*/
        
        /*Code missing:Code added under FECS-11027: End*/
        if(String.isNotBlank(columns[0].Query_Order_By__c)){
            String orderByValue = columns[0].Query_Order_By__c;
            query = query + ' ORDER BY ' + orderByValue;
        }
        
        if (String.isNotBlank(limitValue)) {
            query = query + ' LIMIT ' + limitValue;
        }
        
        system.debug('Query onLoad ::'+query);
        List<sObject> sObjectData = Database.query(query);
        DatableConfigWrapper wrapper = new DatableConfigWrapper();
        wrapper.data = sObjectData;
        wrapper.columnsInfo = columns;
        return wrapper;
    }
    
    @AuraEnabled
    public static DatableConfigWrapper getNextBatchRecords(String objectName, String userId, boolean ownerCheck, Map<String, String> filters, boolean manageColumnSettings, List<Map<String, String>> colFilterInfo, String lastRecordId) {
        system.debug('Line number 174' + lastRecordId);

        List<Dynamic_List_View__mdt> columns = getColumnMetadata(objectName);
        String objName = columns[0].Object__c;
        decimal limitValue = (columns[0].Infinite_Scrolling_Query_Limit__c == null) ? 100 : columns[0].Infinite_Scrolling_Query_Limit__c;
        
        List<String> fields = new List<String>();
        system.debug('Line number 193 '+manageColumnSettings);
        // If manageSettings is true, get all field names from colFilterInfo and build the fields list
        if (manageColumnSettings) {
            List<String> newColumnHeaders = new List<String>();
            List<String> newColumns = new List<String>();
            
            for (Map<String, String> filterInfo : colFilterInfo) {
                String fieldName = filterInfo.get('fieldName');
                String fieldLabel = filterInfo.get('label');
                newColumns.add(fieldName);
                newColumnHeaders.add(fieldLabel);
            } 
            // Join the new labels into a comma-separated string for Column_Headers__c
            columns[0].Column_Headers__c = String.join(newColumnHeaders, ',');
            columns[0].Columns__c = String.join(newColumns, ',');
            fields.addAll(newColumns);
        } else {
            fields = columns[0].Columns__c.split(',');
        }
        
        // Modify fields as needed (for reference fields, handle the .Name suffix logic)
        List<String> fieldsModify = new List<String>();
        for (String fieldValue : fields) {
            WrapperClass wrap = DynamicListViewController.getFieldType(objName, fieldValue);
            if (wrap.fieldType == 'REFERENCE') {
                if (wrap.field.contains('__c')) {
                    fieldsModify.add(wrap.field.replace('__c', '__r.Name'));
                } else {
                    fieldsModify.add(wrap.field.replaceAll('(?i)id$', '.Name'));
                }
            }
        }
        fields.addAll(fieldsModify);
        
        // Build the base query with selected fields
        Boolean isFirstFilter = true; // Initialize the flag to true
        String query;
         if(fields != null && !fields.isEmpty()){
            query = 'SELECT Id,' + String.join(fields, ', ') + ' FROM ' + objName;
         } else {
        query = 'SELECT Id FROM ' + objName;
           }

        // Check if the initial WHERE clause exists (Query_Where_Clause_Large__c)
        if (String.isNotBlank(columns[0].Query_Where_Clause_Large__c)) {
            String whereClause = columns[0].Query_Where_Clause_Large__c;
             query = query + ' WHERE ' + whereClause;
             isFirstFilter = false;
        }
        
        /*Append filter criteria from the map: Dynamic widgets:start*/
      if (filters != null && filters.size() > 0) {
              for (String key : filters.keySet()) {
                   String value = filters.get(key);
                   WrapperClass wrp = DynamicListViewController.getFieldType(objName, key);
                   System.debug('Line Number 97 ' + wrp);

        if (String.isNotBlank(value)) {
            if (isFirstFilter) {
                query += ' WHERE ';
                isFirstFilter = false;
            } else {
                query += ' AND ';
            }

            // Add the condition based on field type
            if (wrp.fieldType == 'STRING') {
                query += key + ' LIKE \'%' + String.escapeSingleQuotes(value) + '%\'';
            } else if (wrp.fieldType == 'BOOLEAN') {
                if (value.toLowerCase() == 'true' || value.toLowerCase() == 'false') {
                    query += key + ' = ' + (value.toLowerCase() == 'true' ? 'TRUE' : 'FALSE');
                }
            } else if (wrp.fieldType == 'PICKLIST') {
                query += key + ' = \'' + String.escapeSingleQuotes(value) + '\'';
            } else if (wrp.fieldType == 'REFERENCE') {
                query += key + ' = \'' + value + '\'';
            }
        }
    }
}
        /*Append filter criteria from the map: Dynamic widgets:End*/
        
        /*Code missing:Code added under FECS-11027: Start*/
        if(String.isNotBlank(userId) && ownerCheck==true && isFirstFilter==false){
           query = query + ' and Ownerid =\'' + userId + '\''; 
        } else if(String.isNotBlank(userId) && ownerCheck==true && isFirstFilter){
            query = query + ' where Ownerid =\'' + userId + '\''; 
        }
        /*Code missing:Code added under FECS-11027: End*/

        // If lastRecordId is provided, add a filter to start after this record (for pagination)
        if (String.isNotBlank(lastRecordId) && isFirstFilter==false) {
            query += ' AND Id > \'' + lastRecordId + '\'';
        } else if (String.isNotBlank(lastRecordId) && isFirstFilter==true){
            query += ' where Id > \'' + lastRecordId + '\'';
        }

        if(String.isNotBlank(columns[0].Query_Order_By__c)){
            String orderByValue = columns[0].Query_Order_By__c;
            query = query + ' ORDER BY ' + orderByValue;
        }
                
        if (limitValue!=Null) {
            query = query + ' LIMIT ' + limitValue;
        }else{
            limitValue=100;
            query = query + ' LIMIT ' + limitValue;
        }
        system.debug('Generated query: ' + query);  
        List<sObject> sObjectData = Database.query(query);
        
        if (sObjectData.isEmpty()) {
            return null;
        }
        
        // Create a wrapper to hold the result and new data
        DatableConfigWrapper wrapper = new DatableConfigWrapper();
        wrapper.data = sObjectData;
        wrapper.columnsInfo = columns;
        return wrapper;
    }
    
    public class DatableConfigWrapper {
        @AuraEnabled
        public List<SObject> data; 
        @AuraEnabled
        public List<Dynamic_List_View__mdt> columnsInfo;
    }
    
    @AuraEnabled 
    Public static sObject getRecordData(String recId, String field, String objName){
        try{
            String str ='SELECT ID,'+field+' FROM '+objName+ ' WHERE ID =\''+recId+'\'';
            system.debug('str::'+str);
            return Database.query(str);
        }catch(Exception ex){
            system.debug('Error Occured while updating the records'+ex.getMessage());
            return null;
        }
    }
    
    @AuraEnabled 
    Public static String updateDraftValues(List<sObject> sObjectRecords){
        try{
            system.debug('check records::>'+sObjectRecords);
            update sObjectRecords;
            return 'success';
        }catch(Exception ex){
            system.debug('Error Occured while updating the records'+ex.getMessage());
            return (String)ex.getMessage();
        }
    }
    
    public static List<WebLink> getURLlinks(String buttonNames) {
        return [SELECT LinkType,MasterLabel,Name,Url FROM WebLink where name = :buttonNames];
    }
    
    @AuraEnabled
    public static String getRecordURL(String buttonNames) {
        List<WebLink> records = getURLlinks(buttonNames);
        if (!records.isEmpty()) {
            return records[0].Url;
        } else {
            return null;
        }
    }
    
    /*Code Missing Added:Start*/
    @AuraEnabled
    public static String getButtonUrl(String buttonName) {
        List<WebLink> buttonLinks = [SELECT Name, Url/*,PageOrSobjectType*/
                                     FROM WebLink 
                                     WHERE Name = :buttonName 
                                     LIMIT 1];
        if (buttonLinks.isEmpty()) {
            return null;  
        }
        return buttonLinks[0].Url;
    }
    /*Code Missing Added:End*/
    
    /*Code missing: getOwnerEnabledValue Method Again Added under FECS-11027: Start*/
    @AuraEnabled
    public static Dynamic_List_View__mdt getOwnerEnabledValue(String objName) {
        
        if (String.isEmpty(objName)) {
            return null;
        }
        Dynamic_List_View__mdt dynamic = Dynamic_List_View__mdt.getInstance(objName);
        if (dynamic == null) {
            return null;
        }
        System.debug('Line Number 234 ' + dynamic);
        return dynamic;
    }
    /*Code missing: getOwnerEnabledValue Method Again Added under FECS-11027: End*/
    
    /* FECS-11027:getCustomButtonLabels Method :Start*/
    @AuraEnabled(cacheable=true)
    public static Map<String, String> getCustomButtonLabels(List<String> labelApi, String ObjName) {
        Map<String, String> customLabel = new Map<String, String>();
        
        if (labelApi == null || labelApi.isEmpty()) {
            return customLabel;
        }
        
        List<WebLink> webLinks = [SELECT Id, Name, MasterLabel 
                                  FROM WebLink 
                                  WHERE /*PageOrSObjectType = :ObjName 
                                  AND */Name IN :labelApi];
        
        for (WebLink webRec : webLinks) {
            customLabel.put(webRec.Name, webRec.MasterLabel);
        }
        System.debug('Line Number 249 ' + customLabel);
        return customLabel;
    }
    /* FECS-11027:getCustomButtonLabels Method :End*/
    
    /* Dynamic filter widgets:start*/
    @AuraEnabled(cacheable=true)
    public static Dynamic_Filters__mdt getWidgetInformation(String recordName) {
        List<Dynamic_Filters__mdt> mdtList = [SELECT DeveloperName, Widget_Filter__c, Object__c, Active__c 
                                              FROM Dynamic_Filters__mdt 
                                              WHERE DeveloperName = :recordName and Active__c=TRUE
                                              LIMIT 1];
        if (!mdtList.isEmpty()) {
            return mdtList[0];
        }
        return null; 
    }
    /* Dynamic filter widgets:End*/
    
}