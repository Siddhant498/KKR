/* Bhargava V Ness Digital created for PLUS- 4300 JULY-02-2025.
 * 
  This is to be called form lwc componet to get the LWC config. 
  */
/**
 * Controller to retrieve LWC configuration from custom metadata for LWC components.
 */
public without sharing class KCSLWCogfigctrl {
    /**
     * Retrieves LWC configuration as a map of string values from custom metadata based on the given config name.
     *
     * @param lwcconfigname The API name of the LWC config custom metadata record.
     * @return              A map containing config values such as columns, query, filters, mobile columns, etc.
     *                      Returns an empty map if no config is found or on exception.
     */
     @AuraEnabled(cacheable=true)
      public static Map<String, String> getconfigs(String lwcconfigname) {
          Map<String, String> configMap = new Map<String, String>();
          try {
            List<KCS_LWC_Comp_Config__mdt> LWCCompConfig = [
                SELECT LWC_Config_Name__c,MasterLabel,LWC_Filter_Config__c, LWC_columns_config__c,LWC_mobile_columns_config__c,LWC_Mobile_Record_Limit__c, LWC_Apex_SOQL__c,LWC_Query_Placeholders__c, LWC_Apex_share_Admin__c,LWC_pageSize__c, LWC_pageSizeOptions__c,LWC_Chunk_Size__c
                FROM KCS_LWC_Comp_Config__mdt
                WHERE LWC_Config_Name__c = :lwcconfigname
            ];
            if (!LWCCompConfig.isEmpty()) {
                configMap.put('columns', LWCCompConfig[0].LWC_columns_config__c);
                configMap.put('query', LWCCompConfig[0].LWC_Apex_SOQL__c);
                configMap.put('queryPlaceholders', LWCCompConfig[0].LWC_Query_Placeholders__c);
                configMap.put('title', LWCCompConfig[0].MasterLabel);
                // Expose filter config as JSON string
                configMap.put('filters', LWCCompConfig[0].LWC_Filter_Config__c);
                configMap.put('mobilecolumns', LWCCompConfig[0].LWC_mobile_columns_config__c);
                configMap.put('mobileRecordLimit', String.valueOf(LWCCompConfig[0].LWC_Mobile_Record_Limit__c));
                configMap.put('Adminmode', String.valueOf(LWCCompConfig[0].LWC_Apex_share_Admin__c));
                configMap.put('chunkSize', String.valueOf(LWCCompConfig[0].LWC_Chunk_Size__c));
                configMap.put('pageSize', String.valueOf(LWCCompConfig[0].LWC_pageSize__c));
                configMap.put('pageSizeOptions', LWCCompConfig[0].LWC_pageSizeOptions__c);



            }
            return configMap;
        } catch (Exception ex) {
             KCSExceptionHandler.logException(ex,'KCSLWCogfigctrl','Apex Controller');
             // Optionally log exception
            return configMap;
        }
      }

}