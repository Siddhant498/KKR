/**
 * @description  Apex data source for Smart Lists with Parent-Child Account Interactions for Event records.
 *               Dynamically builds and executes SOQL queries for Event based on parent/child account relationships.
 * @author       Ness Digital Engineering
 * @date         2025-07-07
 */
global with sharing class GWS_ParentChildInteractions_KCS implements smartLists.SmartListApexSourceInterface2 {
    /**
     * @description Retrieves a page of Event records for the Smart List, dynamically building the query based on parent/child account logic.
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

        String query = 'SELECT ID, Subject, WhatId, What.Name, ActivityDate, Activity_Extension__r.KCS_Notes__c FROM Event';
        query += ' USING SCOPE ' + parms.getScope();
        if (!accountIdsToConsider.isEmpty()) {
            query += ' WHERE WHATID IN :accountIdsToConsider ';
        }
        query += String.isEmpty(parms.getSortField()) ? '' : ' ORDER BY ' + parms.getSortField() + ' ' + parms.getSortDirection();
        query += ' LIMIT ' + parms.getPageSize() + ' OFFSET ' + parms.getOffset();
        List<Event> result = Database.query(query);
        return buildRecords(result);
    }

    /**
     * @description Retrieves a single Event record for the Smart List based on the provided ID.
     * @param id The record ID
     * @return List of records as maps for the Smart List
     */
    public List<Map<String, Object>> getRecord(String id) {
        String query = 'SELECT ID, Subject, WhatId, What.Name, ActivityDate, Activity_Extension__r.KCS_Notes__c FROM Event';
        query += ' WHERE WhatId = ' + id;
        List<Event> result = Database.query(query);
        return buildRecords(result);
    }

    /**
     * @description Formats a list of Event records as a list of maps for the Smart List.
     * @param records List of Event records
     * @return List of records as maps
     */
    private List<Map<String, Object>> buildRecords(List<Event> records) {
        List<Map<String, Object>> result = new List<Map<String, Object>>();
        for (Event record : records) {
            Map<String, Object> recordMap = new Map<String, Object>();
            recordMap.put('Id', record.Id);
            recordMap.put('Subject', record.Subject);
            recordMap.put('WhatId', record.WhatId);
            recordMap.put('What.Name', record.What.Name);
            recordMap.put('ActivityDate', record.ActivityDate);
            recordMap.put('Activity_Extension__r.KCS_Notes__c', record.Activity_Extension__r.KCS_Notes__c);
            result.add(recordMap);
        }
        return result;
    }
}