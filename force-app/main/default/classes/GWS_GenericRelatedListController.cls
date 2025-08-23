/**
 * @description To provide generic functionality for related lists in Lightning components.
 * This controller allows executing SOQL queries and fetching field labels dynamically.
 * @author Ness Digital Engineering
 * @since 2025-05-27
 */
public with sharing class GWS_GenericRelatedListController {
    /**
     * @description  Executes a SOQL query and returns the results as a list of SObjects.
     * @param queryString The SOQL query string to execute.
     * @return  `List<SObject>`
     * @exception 
     */
    @AuraEnabled
    public static List<SObject> executeSOQL(String queryString) {
        try {
            return Database.query(queryString);
        } catch (Exception e) {
            KCSExceptionHandler.logException(e, 'GWS_GenericRelatedListController', 'Apex Controller');
            throw new AuraHandledException('Error executing SOQL: ' + e.getMessage());
        }
    }

    /**
     * @description Fetches field labels for the given object and field API names.
     * @param objectApiName The API name of the object.
     * @param fieldApiNames Comma-separated string of field API names.
     * @return Map of field API names to their labels.
     */
    @AuraEnabled(cacheable=true)
    public static Map<String, String> getFieldLabels(String objectApiName, String fieldApiNames) {
        Map<String, String> fieldLabels = new Map<String, String>();
        try {
            if (String.isNotBlank(objectApiName) && String.isNotBlank(fieldApiNames)) {
                List<String> fieldApiNameList = fieldApiNames.split(',');
                DescribeSObjectResult describeResult = Schema.getGlobalDescribe().get(objectApiName).getDescribe();
                Map<String, Schema.SObjectField> fieldsMap = describeResult.fields.getMap();

                for (String fieldApiName : fieldApiNameList) {
                    fieldApiName = fieldApiName.trim();
                    if (fieldsMap.containsKey(fieldApiName)) {
                        fieldLabels.put(fieldApiName, fieldsMap.get(fieldApiName).getDescribe().getLabel());
                    }
                }
            }
        } catch (Exception e) {
            KCSExceptionHandler.logException(e, 'GWS_GenericRelatedListController', 'Apex Controller');
            throw new AuraHandledException('Error fetching field labels: ' + e.getMessage());
        }
        return fieldLabels;
    }
}