/**
 * @description  Apex data source for Smart Lists with Parent-Child Account Interactions. 
 *               Dynamically builds and executes SOQL queries for CT_PE__Activity_Link__c based on parent/child account relationships.
 * @author       Ness Digital Engineering
 * @date         2025-07-07
 */
global with sharing class GWS_ParentChildInteractions_CTPE implements smartLists.SmartListApexSourceInterface2 {
    /**
     * @description Retrieves a page of CT_PE__Activity_Link__c records for the Smart List, dynamically building the query based on parent/child account logic.
     * @param parms Parameters for the Smart List page request
     * @return List of records as maps for the Smart List
     */
    public List<Map<String, Object>> getPage(smartlists.SmartListApexSourceGetPage parms) {
        List<String> accountIdsToConsider = new List<String>();
        if (parms.getParentId() != null) {
            String parentAccountId = parms.getParentId();
            List<Account> accountsWithParent = [SELECT Id FROM Account WHERE ParentId = :parentAccountId AND RecordType.DeveloperName = 'CKA'];
            if (accountsWithParent.isEmpty()) {
                accountIdsToConsider.add(parentAccountId);
            } else {
                for (Account childAccount : accountsWithParent) {
                    accountIdsToConsider.add(childAccount.Id);
                }
            }
        }

        String query = 'SELECT Id, Name, CT_PE__Activity_Date__c, CT_PE__Activity__c, CT_PE__Activity__r.Name, CT_PE__Activity_Type__c, CT_PE__Activity_Related_Contact_List__c,CT_PE__Activity_Related_Employee_List__c, CT_PE__Activity_Related_Opportunity_List__c, CT_PE__Activity_Related_Fund_List__c, CT_PE__Activity_Description__c, CT_PE__Account__c, CT_PE__Account__r.Name FROM CT_PE__Activity_Link__c';
        query += ' USING SCOPE ' + parms.getScope();
        if (!accountIdsToConsider.isEmpty()) {
            query += ' WHERE CT_PE__Account__c IN :accountIdsToConsider ';
        }
        query += String.isEmpty(parms.getSortField()) ? '' : ' ORDER BY ' + parms.getSortField() + ' ' + parms.getSortDirection();
        query += ' LIMIT ' + parms.getPageSize() + ' OFFSET ' + parms.getOffset();
        List<CT_PE__Activity_Link__c> result = Database.query(query);
        return buildRecords(result);
    }

    /**
     * @description Retrieves a single CT_PE__Activity_Link__c record for the Smart List based on the provided ID.
     * @param id The record ID
     * @return List of records as maps for the Smart List
     */
    public List<Map<String, Object>> getRecord(String id) {
        String query = 'SELECT Id, Name, CT_PE__Activity_Date__c, CT_PE__Activity__c, CT_PE__Activity__r.Name, CT_PE__Activity_Type__c, CT_PE__Activity_Related_Contact_List__c,CT_PE__Activity_Related_Employee_List__c, CT_PE__Activity_Related_Opportunity_List__c, CT_PE__Activity_Related_Fund_List__c, CT_PE__Activity_Description__c, CT_PE__Account__c, CT_PE__Account__r.Name FROM CT_PE__Activity_Link__c';
        query += ' WHERE CT_PE__Account__c = ' + id;
        List<CT_PE__Activity_Link__c> result = Database.query(query);
        return buildRecords(result);
    }

    /**
     * @description Formats a list of CT_PE__Activity_Link__c records as a list of maps for the Smart List.
     * @param records List of CT_PE__Activity_Link__c records
     * @return List of records as maps
     */
    private List<Map<String, Object>> buildRecords(List<CT_PE__Activity_Link__c> records) {
        List<Map<String, Object>> result = new List<Map<String, Object>>();
        for (CT_PE__Activity_Link__c record : records) {
            Map<String, Object> recordMap = new Map<String, Object>();
            recordMap.put('Id', record.Id);
            recordMap.put('CT_PE__Activity_Date__c', record.CT_PE__Activity_Date__c);
            recordMap.put('CT_PE__Activity__c', record.CT_PE__Activity__c);
            recordMap.put('CT_PE__Activity__r.Name', record.CT_PE__Activity__r.Name);
            recordMap.put('CT_PE__Activity_Type__c', record.CT_PE__Activity_Type__c);
            recordMap.put('CT_PE__Account__c', record.CT_PE__Account__c);
            recordMap.put('CT_PE__Activity_Description__c', record.CT_PE__Activity_Description__c);
            recordMap.put('CT_PE__Activity_Related_Contact_List__c', record.CT_PE__Activity_Related_Contact_List__c);
            recordMap.put('CT_PE__Activity_Related_Employee_List__c', record.CT_PE__Activity_Related_Employee_List__c);
            recordMap.put('CT_PE__Activity_Related_Opportunity_List__c', record.CT_PE__Activity_Related_Opportunity_List__c);
            recordMap.put('CT_PE__Activity_Related_Fund_List__c', record.CT_PE__Activity_Related_Fund_List__c);
            recordMap.put('CT_PE__Account__r.Name', record.CT_PE__Account__r.Name);
            recordMap.put('Name', record.Name);
            result.add(recordMap);
        }
        return result;
    }
}