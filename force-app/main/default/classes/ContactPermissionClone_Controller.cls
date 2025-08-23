public with sharing class ContactPermissionClone_Controller {
    private static final String SETTING_NAME = 'Permission_Clone';
    private static final String BULK_ACTION_TYPE = 'Contact Permission Clone';
    private static final String PTA_PORTALONLY = 'Portal Only';
    private static final String PTA_PORTALMAILING = 'Portal + Mailing';

    @AuraEnabled
    public static AuraResponse getSettings(Id idRecord) {
        AuraResponse response = new AuraResponse();
        try {
            Contact objContact = [SELECT Id, Name FROM Contact WHERE Id = :idRecord LIMIT 1];
            CT_UI__SmartTransfer__c customSetting = CT_UI__SmartTransfer__c.getAll().get(SETTING_NAME);
            response.values.put('record', objContact);
            response.values.put('customSetting', customSetting);
            response.values.put('smartWidgetNames', customSetting.CT_UI__Target_Fields__c.split(';'));
            response.isSuccess = true;
        } catch (Exception ex) {
            response.addError(ex);
        }
        return response;
    }

    @AuraEnabled
    public static AuraResponse cloneContactPermission(Id idContact, List<String> lstTargetContactId) {
        AuraResponse response = new AuraResponse();
        try {
            if (lstTargetContactId.isEmpty()) {
                response.addError('Please select at least one contact');
                return response;
            }
            CT_UI__SmartTransfer__c customSetting = CT_UI__SmartTransfer__c.getAll().get(SETTING_NAME);
            Map<String, CT_PE__Permission_Type__c> mapLabelToPermType = new Map<String, CT_PE__Permission_Type__c>();
            Map<String, Bulk_Action_Permission_Upload_Column__mdt> mapBulkActionMDT = new Map<String, Bulk_Action_Permission_Upload_Column__mdt>();
            for (Bulk_Action_Permission_Upload_Column__mdt objBAPUC : [select Id, Label, Field__c, Required__c from Bulk_Action_Permission_Upload_Column__mdt]) {
                mapBulkActionMDT.put(objBAPUC.Label.toLowerCase(), objBAPUC);
            }

            Set<String> setAdditionalFields = new Set<String>{
                    'Fund_External_Id__c',
                    'Investor_External_Id__c',
                    'CT_PE__Permission_Type__r.Type__c',
                    'CT_PE__Permission_Type__r.Permission_Upload_Column_Header__c',
                    'CT_PE__Permission_Type__r.Permission_Upload_Field__c'
            };
            List<CT_PE__Permission__c> lstPermissionToClone = loadDataPayload(idContact, customSetting, setAdditionalFields);

            Bulk_Action__c objBulkAction = new Bulk_Action__c(Type__c = BULK_ACTION_TYPE);
            insert objBulkAction;

            Map<String, Bulk_Action_Permission_Upload_Item__c> mapPermUploadItem = new Map<String, Bulk_Action_Permission_Upload_Item__c>();
            for (Contact objTargetContact : [SELECT Id, Name, Contact_Id__c FROM Contact WHERE Id IN :lstTargetContactId]) {
                for (CT_PE__Permission__c objPermToClone : lstPermissionToClone) {
                    String key = objTargetContact.Contact_ID__c + '|' + objPermToClone.Fund_External_Id__c + '|' + objPermToClone.Investor_External_Id__c;
                    if (!mapPermUploadItem.containsKey(key)) {
                        mapPermUploadItem.put(key, new Bulk_Action_Permission_Upload_Item__c(
                                Bulk_Action__c = objBulkAction.Id,
                                Contact__c = objTargetContact.Id,
                                Contact_ID__c = objTargetContact.Contact_ID__c,
                                Fund_ID__c = objPermToClone.Fund_External_Id__c,
                                IRIS_ID__c = objPermToClone.Investor_External_Id__c,
                                Permissions_to_Apply__c = PTA_PORTALMAILING)
                        );
                    }

                    Bulk_Action_Permission_Upload_Item__c objPermUploadItem = mapPermUploadItem.get(key);
                    CT_PE__Permission_Type__c objPermType = objPermToClone.CT_PE__Permission_Type__r;
                    if (objPermUploadItem.Permissions_to_Apply__c.equalsIgnoreCase(PTA_PORTALONLY)) {
                        objPermUploadItem.put(objPermType.Permission_Upload_Field__c, 'P');
                    } else if (objPermUploadItem.Permissions_to_Apply__c.equalsIgnoreCase(PTA_PORTALMAILING)) {
                        if (objPermType.Type__c.equalsIgnoreCase('Document') || objPermType.Type__c.equalsIgnoreCase('Mailing')) {
                            objPermUploadItem.put(objPermType.Permission_Upload_Field__c, 'P+M');
                        } else if (objPermType.Type__c.equalsIgnoreCase('Role')) {
                            objPermUploadItem.put(objPermType.Permission_Upload_Field__c, 'M');
                        } else {
                            objPermUploadItem.put(objPermType.Permission_Upload_Field__c, 'P');
                        }
                    }
                }
            }
            insert mapPermUploadItem.values();

            objBulkAction.Status__c = 'Submitted';
            update objBulkAction;

            response.isSuccess = true;
        } catch (Exception ex) {
            response.addError(ex);
        }
        return response;
    }

    private static List<SObject> loadDataPayload(Id idRecord, CT_UI__SmartTransfer__c customSetting, Set<String> additionalFields) {
        String query = 'select ';
        Set<String> fieldList = new Set<String>();

        if (!String.isBlank(customSetting.CT_UI__Unique_Key_Values__c)) {
            fieldList.addAll(CT_UI.Common_Type.convertDelimitedStringToTrimmedList(customSetting.CT_UI__Unique_Key_Values__c, ';'));
        }
        fieldList.addAll(additionalFields);

        query += String.join(new List<String>(fieldList), ',');
        query += ' from ' + customSetting.CT_UI__Target_Object__c;
        query += ' where ';
        if (String.isBlank(customSetting.CT_UI__Parent_Field__c)) {
            query += 'ID=\'' + idRecord + '\'';
        } else {
            query += customSetting.CT_UI__Parent_Field__c + '=\'' + idRecord + '\'';
        }

        if (!String.isBlank(customSetting.CT_UI__Query_Where_Clause__c)) {
            query += ' AND ' + customSetting.CT_UI__Query_Where_Clause__c;
        }
        System.debug(query);
        return Database.query(query);
    }

    //=============================================================================
    // WRAPPER CLASSES
    //=============================================================================
    public class AuraResponse {
        @AuraEnabled public Boolean isSuccess;
        @AuraEnabled public Map<String, Object> values;
        @AuraEnabled public List<Map<String, String>> errors;

        public AuraResponse() {
            this.isSuccess = false;
            this.values = new Map<String, Object> ();
            this.errors = new List<Map<String, String>>();
        }

        public void addError(String message) {
            errors.add(new Map<String, String>{
                    'message' => message
            });
        }

        public void addError(Exception ex) {
            errors.add(new Map<String, String>{
                    'message' => ex.getMessage(),
                    'stackTrace' => ex.getStackTraceString()
            });
        }
    }
}