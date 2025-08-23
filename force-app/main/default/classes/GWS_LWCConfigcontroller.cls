/* Bhargava V Ness Digital created for PLUS- 4300 JULY-02-2025.
 * 
  This is to be called form lwc componet to get the LWC data. 
  */
public with sharing class GWS_LWCConfigcontroller {

    /**
     * Retrieves LWC data based on the configuration name and parameters, supporting keyset pagination.
     *
     * @param lwcconfigname The API name of the LWC config custom metadata record.
     * @param params        A map of placeholder keys and values to replace in the SOQL query.
     * @param lastId        The last Id from previous chunk for keyset pagination.
     * @param limitSize     The chunk size for each query.
     * @return              A list of SObjects returned by the dynamic SOQL query, or an empty list if no config or error.
     */
    @AuraEnabled(cacheable=true)
    public static List<SObject> getLwcdata(
        String lwcconfigname,
        Map<String, String> params,
        String lastId,
        Integer limitSize
    ) {
        String query = '';
        String Adminmode = 'false';
        try {
            Map<String, String> config = KCSLWCogfigctrl.getconfigs(lwcconfigname);
            if (config != null && config.containsKey('query')) {
                query = config.get('query');
            }
            Adminmode = config.get('Adminmode');
            // Replace placeholders in the query with values from params
            if (params != null && !params.isEmpty()) {
                for (String key : params.keySet()) {
                    String value = params.get(key);
                    if (value != null) {
                        query = query.replace(':'+key, '\'' + String.escapeSingleQuotes(value) + '\'');
                    }
                }
            }
            // Keyset pagination: inject AND Id > 'lastId' if lastId is provided
            String keysetFilter = '';
            if (String.isNotBlank(lastId)) {
                keysetFilter = ' AND Id > \'' + String.escapeSingleQuotes(lastId) + '\'';
            }
            // Replace {0} in the query with keysetFilter
            query = query.replace('{0}', keysetFilter);
            // Add LIMIT
            if (limitSize != null && limitSize > 0) {
                query += ' LIMIT ' + limitSize;
            }
            if (String.isNotBlank(query)) {
                if (Adminmode == 'true') {
                    return Database.query(query, AccessLevel.SYSTEM_MODE);
                } else {
                    return Database.query(query, AccessLevel.USER_MODE);
                }
            } else {
                return new List<SObject>();
            }
        } catch (Exception ex) {
            KCSExceptionHandler.logException(ex, 'GWS_LWCConfigcontroller', 'Apex Controller');
            return new List<SObject>();
        }
    }
}