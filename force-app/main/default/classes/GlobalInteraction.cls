/**
 * @description       : Controller class for lwcGlobalNewMeeting
 * @group             : GlobalInteraction
 * @test class        : TEST_GlobalInteraction
 * @last modified on  : 01/06/2023
 **/
public with sharing class GlobalInteraction {
    private final static Integer MAX_RESULTS = 10;
    private final static Map<String, String> SEARCH_ICON_MAP = new Map<String, String>{
            'Account' => 'standard:account',
            'Contact' => 'standard:contact',
            'Opportunity' => 'standard:opportunity',
            'default' => 'standard:default'
    };

    /**
     * @description Method to perform search for lookup fields
     * @param widgetName Name of smart widget used for lookup field
     * @param searchTerm Keyword to search
     * @param selectedIds List of pre-selected record ids
     * @return `List<LookupSearchResult>`
     **/
    @AuraEnabled(Cacheable=true)
    public static List<LookupSearchResult> lookupSearch(String widgetName, String searchTerm, List<String> selectedIds) {
        CT_UI__SmartWidget__c widget = CT_UI__SmartWidget__c.getInstance(widgetName);
        String objectName = widget.CT_UI__AutoComplete_Search_Object__c;
        Set<String> fields = new Set<String>{ 'Name' }; // Add Name field to be used as search label
        if (String.isNotBlank(widget.CT_UI__AutoComplete_Search_Fields__c)) {
            fields.addAll(widget.CT_UI__AutoComplete_Search_Fields__c.split(','));
        }

        searchTerm = '%' + searchTerm + '%';
        List<String> searchTermFilters = new List<String>();
        for (String fieldName : fields) {
            searchTermFilters.add(fieldName + ' LIKE :searchTerm');
        }

        String query = 'SELECT Id, ' + String.join(new List<String>(fields), ',') + ' FROM ' + objectName;
        query += ' WHERE Id NOT IN :selectedIds AND (' + String.join(searchTermFilters, ' OR ') + ')';
        if (String.isNotBlank(widget.CT_UI__AutoComplete_Search_Filter__c)) {
            query += ' AND ' + widget.CT_UI__AutoComplete_Search_Filter__c;
        }
        query += ' LIMIT :MAX_RESULTS';

        // Prepare results
        List<LookupSearchResult> results = new List<LookupSearchResult>();

        // Extract Accounts & convert them into LookupSearchResult
        String iconName = (SEARCH_ICON_MAP.get(objectName) == null) ? SEARCH_ICON_MAP.get('default') : SEARCH_ICON_MAP.get(objectName);

        fields.remove('Name'); // Remove Name field to use rest of the fields as subtitle
        for (SObject obj : Database.query(query)) {
            String title = (String) obj.get('Name');
            String subtitle = '';
            List<String> subtitleValues = new List<String>();
            for (String fieldName : fields) {
                SObject sObj = obj;
                while (fieldName.contains('.')) {
                    sObj = obj.getSObject(fieldName.substringBefore('.'));
                    fieldName = fieldName.substringAfter('.');
                }
                if (sObj!=null && sObj.get(fieldName) != null) {
                    subtitleValues.add((String) sObj.get(fieldName));
                }
            }
            if (!subtitleValues.isEmpty()) {
                subtitle = String.join(subtitleValues, ', ');
            }
            results.add(new LookupSearchResult(obj.Id, objectName, iconName, title, subtitle, obj));
        }

        // Optionally sort all results on title
        results.sort();

        return results;
    }

    /**
     * @description Method to initialize data
     * @return `Map<String, Object>`
     **/
    @AuraEnabled
    public static Map<String, Object> initialize() {
        Id userId = UserInfo.getUserId();
        String sQuery = 'SELECT Id, Name FROM Contact WHERE CT_PE__Employee_User__c = :userId';
        List<SObject> contactList = Database.query(sQuery);
        Map<String, String> recordTypeMap = new Map<String, String>();
        Map<String, RecordTypeInfo> mapRecTypeInfo = Schema.SObjectType.CT_PE__Activity__c.getRecordTypeInfosByName();
        for (String key : mapRecTypeInfo.keySet()) {
            recordTypeMap.put(key, mapRecTypeInfo.get(key).getRecordTypeId());
        }
        return new Map<String, Object>{
                'contactList' => contactList,
                'recordTypeMap' => recordTypeMap,
                'iconMap' => SEARCH_ICON_MAP,
                'swEmployees' => CT_UI__SmartWidget__c.getInstance('Interaction_AC_Employees'),
                'swContacts' => CT_UI__SmartWidget__c.getInstance('Interaction_AC_Contacts'),
                'swCompanies' => CT_UI__SmartWidget__c.getInstance('Interaction_AC_Companies'),
                'swFunds' => CT_UI__SmartWidget__c.getInstance('Interaction_AC_Funds'),
                'swBranches' => CT_UI__SmartWidget__c.getInstance('Interaction_AC_Branches'),
                'swOpps' => CT_UI__SmartWidget__c.getInstance('Interaction_AC_Opportunities')
        };
    }

    /**
     * @description Method to insert new Interaction record along with interaction links
     * @param interaction Interaction record
     * @param interactionLinkList Interaction Link records
     * @return `sObject`
     **/
    @AuraEnabled
    public static ResultRecord insertInteraction(CT_PE__Activity__c interaction, List<CT_PE__Activity_Link__c> interactionLinkList) {
        insert interaction;
        ResultRecord result = new ResultRecord();
        if (interaction.Id != null) {
            for (CT_PE__Activity_Link__c interactionLink : interactionLinkList) {
                interactionLink.CT_PE__Activity__c = interaction.Id;
            }
            System.debug(LoggingLevel.FINEST, interactionLinkList);
            try {
                insert interactionLinkList;
                result.interactionId = interaction.Id;
                result.recordName = interaction.Name;
                result.linkListInserted = true;
            }
            catch (DmlException e) {
                result.dmlException = e;
                System.debug(e.getMessage());
                throw new DmlException(e);
            }
        }
        return result;
    }

    /**
     * @description: determines whether to run interaction autorecovery
     * @return `Boolean`
     **/
    @AuraEnabled(Cacheable=true)
    public static Boolean useEnhancedCatching() {
        Boolean catching = false;
        List<Activity_Edit_Setting__mdt> activityEditSettings = Activity_Edit_Setting__mdt.getAll().values();
        if (activityEditSettings[0].Use_Fallback_Save_For_Interactions__c == true) {
            catching = true;
        }
        return catching;
    }

    @AuraEnabled
    public static Boolean storeErrorData(String dataJSON) {
        List<ErrorWrapper> errorData = (List<ErrorWrapper>) JSON.deserialize(dataJSON, List<ErrorWrapper>.class);
        CT_PE__System_Event_Log__c log;
        log = new CT_PE__System_Event_Log__c(
                CT_PE__Source_Name__c = 'ActivityEdit',
                CT_PE__Source_Type__c = 'Global Interaction Fallback Save',
                CT_PE__Exception_Class_Name__c = 'GlobalInteractionFallbackSave',
                CT_PE__Exception_Method_Name__c = 'autoCompleteSave',
                CT_PE__Exception_Occured__c = true,
                CT_PE__Exception_Severity__c = 'Error'
        );
        insert log;
        CT_PE__System_Event_Log_Data__c eventLogData = new CT_PE__System_Event_Log_Data__c();
        eventLogData.CT_PE__Status__c = 'Pending';
        eventLogData.CT_PE__Error_Message__c = errorData[0].errorCode + ' - ' + errorData[0].errorMessage;
        eventLogData.CT_PE__Target_Object__c = 'Activity_Link__c';
        eventLogData.CT_PE__System_Event_Log__c = log.Id;
        List<SObject> dataRecords = new List<SObject>();
        for(ErrorWrapper ew : errorData) {
            if(ew.actionType != 'delete') {
                if(ew.contextRecord != null) {
                    dataRecords.add(ew.contextRecord);
                    eventLogData.CT_PE__Parent_Id__c = (String) ew.contextRecord.get('Activity__c');
                } else if(ew.allContextRecordsJSON != null) {
                    List<Object> contextRecords = (List<Object>) JSON.deserializeUntyped(ew.allContextRecordsJSON);
                    List<SObject> newLinks = new List<SObject>();
                    if(contextRecords != null && !contextRecords.isEmpty()) {
                        for (Object currentObject : contextRecords) {
                            System.debug(currentObject);
                            CT_PE__Activity_Link__c newLink = new CT_PE__Activity_Link__c(CT_PE__Activity__c = ew.activityId);
                            Map<String, Object> currentObject1 = (Map<String, Object>) currentObject;
                            if (currentObject1.get('record') == null || String.isBlank(String.valueOf(currentObject1.get('record')))) {
                                continue;
                            }
                            newLinks.add(newLink);
                        }
                    }
                    dataRecords.addAll(newLinks);
                    eventLogData.CT_PE__Parent_Id__c = ew.activityId;
                }
            }
        }
        eventLogData.CT_PE__Data__c = JSON.serialize(dataRecords);
        insert eventLogData;
        return true;
    }

    public class ResultRecord {
        @AuraEnabled public String recordName { get; set; }
        @AuraEnabled public String interactionId { get; set; }
        @AuraEnabled public String objectType { get; set; }
        @AuraEnabled public Boolean linkListInserted { get; set; }
        @AuraEnabled public DmlException dmlException { get; set; }
    }

    public class ErrorWrapper {
        @AuraEnabled public String errorMessage { get; set; }
        @AuraEnabled public String errorCode { get; set; }
        @AuraEnabled public SObject contextRecord { get; set; }
        @AuraEnabled public String actionType { get; set; }
        @AuraEnabled public String allContextRecordsJSON { get; set; }
        @AuraEnabled public String activityId { get; set; }

        public ErrorWrapper() {}
    }
}