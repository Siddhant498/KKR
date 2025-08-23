/**
 * @description  Apex data source for Smart Lists. Dynamically builds and executes SOQL queries based on Smart List metadata and parent/child account relationships.
 * @author       Ness Digital Engineering
 * @date         2025-07-04
 */
global with sharing class GWS_SF_SmartList_ApexDataSource implements smartLists.SmartListApexSourceInterface2 {
    // Stores the WHERE clause for the query
    private String whereClause = '';
    // Stores the fields to be queried
    private Set<String> fieldsSet = new Set<String>();
    // Stores the account IDs to consider for parent/child logic
    private List<String> accountIdsToConsider = new List<String>();
    // Stores the Smart List definition metadata
    private smartlists__Smart_List_Definition__mdt smartListDefinition;

    /**
     * @description Retrieves a page of records for the Smart List, dynamically building the query based on metadata and parent/child account logic.
     * @param parms Parameters for the Smart List page request
     * @return List of records as maps for the Smart List
     */
    public List<Map<String, Object>> getPage(smartLists.SmartListApexSourceGetPage parms) {
        system.debug('==>params+'+parms);
        // Fetch the smart list definition
        smartListDefinition = [SELECT Id, MasterLabel, DeveloperName, smartlists__SObject__c,  smartlists__Display_Mode__c, smartlists__Data_Provider_Class__c, smartlists__Parent_Id_Field__c, smartlists__Parent_Key_Field__c, smartlists__Parent_Object__c from smartlists__Smart_List_Definition__mdt WHERE DeveloperName = :parms.getListName() LIMIT 1];                
		system.debug('==>smartListDefinition '+smartListDefinition);
        // Fetch the smartlist fields
        List<smartlists__Smart_List_Field__mdt> fieldMdtList = [SELECT Id, smartlists__Field_Name__c, smartlists__List_Field__c, smartlists__Hyperlink_to_Detail_Id_Field__c FROM smartlists__Smart_List_Field__mdt WHERE smartlists__Smart_List_Definition__r.DeveloperName = : parms.getListName()];
		system.debug('==>fieldMdtList '+fieldMdtList);
        accountIdsToConsider = new List<String>();
        // Query on the Account object to get the child account Id if the current record is a parent account with the record type 'Parent Account'
        if (parms.getParentId() != null) {
            String parentAccountId = parms.getParentId();
            system.debug('==>parentAccountId+'+parentAccountId);
            List<Account> accountsWithParent = [SELECT Id FROM Account WHERE ParentId = :parentAccountId AND RecordType.DeveloperName = 'CKA'];
            if (accountsWithParent.isEmpty()) {
                accountIdsToConsider.add(parentAccountId);
            } else {
                for (Account childAccount : accountsWithParent) {
                    accountIdsToConsider.add(childAccount.Id);
                }
            }
        }
		system.debug('==>accountIdsToConsider+'+accountIdsToConsider);
        // Collect all fields to the set<String>
        fieldsSet = new Set<String>();
        fieldsSet.add('Id'); // Always include Id field
        for (smartlists__Smart_List_Field__mdt fieldMdt : fieldMdtList) {
            if (String.isNotBlank(fieldMdt.smartlists__Field_Name__c)) {
                fieldsSet.add(fieldMdt.smartlists__Field_Name__c);
            }
            if (String.isNotBlank(fieldMdt.smartlists__Hyperlink_to_Detail_Id_Field__c)) {
                fieldsSet.add(fieldMdt.smartlists__Hyperlink_to_Detail_Id_Field__c);
            }
        }
		system.debug('==>fieldsSet+'+fieldsSet);
        String baseQuery = getQueryObject(smartListDefinition.smartlists__SObject__c, fieldsSet);
        String query = baseQuery;
        query += ' USING SCOPE ' + parms.getScope();
        whereClause = String.isEmpty(parms.getFilter()) ? '' : parms.getFilter();
        if (parms.getFilterEntries() != null && parms.getFilterEntries().size() > 0) {
            List<smartLists.SmartListController.FilterEntry> whereEntries = new List<smartLists.SmartListController.FilterEntry>();
            for (smartLists.SmartListController.FilterEntry fe : parms.getFilterEntries()) {
                whereEntries.add(fe);
            }
            String filtersWidget = smartLists.SmartListController.buildFilter(whereEntries);
            whereClause += String.isEmpty(filtersWidget) ? '' : (String.isEmpty(whereClause) ? filtersWidget : ' AND (' + filtersWidget + ')');
        }
        query += String.isEmpty(whereClause) ? '' : ' WHERE ' + whereClause;

        // Add accountIdsToConsider to the query if they are available (additional filter for parent-child relationship)
        if (!accountIdsToConsider.isEmpty() ) {
            query +=  (String.isNotBlank(whereClause) ? ' AND ' : ' WHERE ' )+ parms.getParentIdField() + ' IN :accountIdsToConsider ';
        }

        query += String.isEmpty(parms.getSortField()) ? '' : ' ORDER BY ' + parms.getSortField() + ' ' + parms.getSortDirection();
        query += ' LIMIT ' + parms.getPageSize() + ' OFFSET ' + parms.getOffset();
        system.debug('==>query first '+query);
        return getRecords(query);
    }

    /**
     * @description Retrieves a single record for the Smart List based on the provided ID.
     * @param id The record ID
     * @return List of records as maps for the Smart List
     */
    public List<Map<String, Object>> getRecord(String id) {
        system.debug('==>Id '+Id);
        String queryObject = getQueryObject(smartListDefinition.smartlists__SObject__c, fieldsSet);
        system.debug('==>queryObject '+queryObject);
        return getRecords(queryObject);
    }

    /**
     * @description Executes the given SOQL query and formats the results as a list of maps for the Smart List.
     * @param query The SOQL query string
     * @return List of records as maps 
     */
    private List<Map<String, Object>> getRecords(String query) {
        List<Map<String, Object>> results = new List<Map<String, Object>>();
        List<SObject> records = Database.query(query);
        for (SObject record : records) {
            System.debug('==>record '+record);
            Map<String, Object> recordMap = new Map<String, Object>();
            Map<String, Object> populatedFields = record.getPopulatedFieldsAsMap();
            for (String fieldName : populatedFields.keySet()) {
                Object fieldValue = populatedFields.get(fieldName);
                if (fieldValue instanceof SObject) {
                    SObject relatedRecord = (SObject) fieldValue;
                    Map<String, Object> relatedFields = relatedRecord.getPopulatedFieldsAsMap();
                    for (String relField : relatedFields.keySet()) {
                        // Compose the key as ParentField.ChildField (e.g., Account.Name)
                        recordMap.put(fieldName + '.' + relField, relatedFields.get(relField));
                    }
                } else {
                    recordMap.put(fieldName, fieldValue);
                }
            }
            System.debug('==>recordMap '+recordMap);
            results.add(recordMap);
        }
        return results;
    }

    /**
     * @description Builds a SOQL query string for the given object and set of fields.
     * @param objectString The API name of the sObject
     * @param fieldsSet The set of fields to query
     * @return The SOQL query string
     */
    private String getQueryObject(String objectString, Set<String> fieldsSet) {
        system.debug('==>objectString '+objectString);
        system.debug('==>fieldsSet '+fieldsSet);
        if (String.isBlank(objectString) || fieldsSet == null || fieldsSet.isEmpty()) {
            return '';
        }
        String selectFields = String.join(new List<String>(fieldsSet), ', ');
        system.debug('==>selectFields '+selectFields);
        String query = 'SELECT ' + selectFields + ' FROM ' + objectString;
        system.debug('==>query '+query);
        return query;
    }
}