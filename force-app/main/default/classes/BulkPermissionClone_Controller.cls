public with sharing class BulkPermissionClone_Controller {

    private static final String PTA_PORTALONLY = 'Portal Only';
    private static final String PTA_PORTALMAILING = 'Portal + Mailing';
    private static final Map<String, String> MAP_SOBJECT_BULK_ACTION_TYPE = new Map<String, String>{
            'Contact' => 'Contact Permission Clone',
            'CT_PE__Account_Vehicle__c' => 'Investor Permission Clone'
    };

    @AuraEnabled
    public static AuraResponse getSettings(Id idRecord) {
        AuraResponse response = new AuraResponse();
        try {
            String strSObjectType = idRecord.getSobjectType().getDescribe().getName();
            CT_UI__SmartTransfer__c objCustomSetting = CT_UI__SmartTransfer__c.getAll().get(MAP_SOBJECT_BULK_ACTION_TYPE.get(strSObjectType));
            SObject objRecord = Database.query('SELECT Id, Name FROM ' + strSObjectType + ' WHERE Id = :idRecord LIMIT 1');
            response.values.put('record', objRecord);
            response.values.put('customSetting', objCustomSetting);
            response.values.put('smartWidgetNames', objCustomSetting.CT_UI__Target_Fields__c.split(';'));
            response.isSuccess = true;
        } catch (Exception ex) {
            response.addError(ex);
        }
        return response;
    }

    @AuraEnabled
    public static AuraResponse clonePermissions(Id idRecord, List<String> lstTargetId) {
        AuraResponse response = new AuraResponse();
        try {
            String strSObjectType = idRecord.getSobjectType().getDescribe().getName();
            if (lstTargetId.isEmpty()) {
                response.addError('Please select at least one record to clone to.');
                return response;
            }
            CT_UI__SmartTransfer__c customSetting = CT_UI__SmartTransfer__c.getAll().get(MAP_SOBJECT_BULK_ACTION_TYPE.get(strSObjectType));
            Map<String, CT_PE__Permission_Type__c> mapLabelToPermType = new Map<String, CT_PE__Permission_Type__c>();
            Map<String, Bulk_Action_Permission_Upload_Column__mdt> mapBulkActionMDT = new Map<String, Bulk_Action_Permission_Upload_Column__mdt>();
            for (Bulk_Action_Permission_Upload_Column__mdt objBAPUC : [select Id, Label, Field__c, Required__c from Bulk_Action_Permission_Upload_Column__mdt]) {
                mapBulkActionMDT.put(objBAPUC.Label.toLowerCase(), objBAPUC);
            }

            Set<String> setAdditionalFields = new Set<String>{
                    'CT_PE__Contact__c',
                    'Contact_ID__c',
                    'Fund_External_Id__c',
                    'Investor_External_Id__c',
                    'CT_PE__Permission_Type__r.Type__c',
                    'CT_PE__Permission_Type__r.Permission_Upload_Column_Header__c',
                    'CT_PE__Permission_Type__r.Permission_Upload_Field__c',
                    'CT_PE__Status__c',
                    'CT_PE__Alert_Status__c'
            };
            List<CT_PE__Permission__c> lstPermissionToClone = loadDataPayload(idRecord, customSetting, setAdditionalFields);
            if(lstPermissionToClone.isEmpty()) {
                response.addError('No permissions to clone');
                return response;
            }

            Bulk_Action__c objBulkAction = new Bulk_Action__c(Type__c = MAP_SOBJECT_BULK_ACTION_TYPE.get(strSObjectType));
            insert objBulkAction;

            Map<String, Bulk_Action_Permission_Upload_Item__c> mapPermUploadItem = new Map<String, Bulk_Action_Permission_Upload_Item__c>();

            String strExternalIdField = '';
            if (strSObjectType == 'CT_PE__Account_Vehicle__c') {
                strExternalIdField = 'IRIS_ID__c';
            } else if(strSObjectType == 'Contact') {
                strExternalIdField = 'Contact_Id__c';
            }
            String strQuery = 'SELECT Id';
            strQuery += (!String.isEmpty(strExternalIdField)) ? ', ' + strExternalIdField : '';
            strQuery += ' FROM ' + strSObjectType + ' WHERE Id IN :lstTargetId ';
            for (SObject objTarget : Database.query(strQuery)) {
                for (CT_PE__Permission__c objPermToClone : lstPermissionToClone) {
                    String key = '';
                    if (strSObjectType == 'Contact') {
                        key = (String) objTarget.get(strExternalIdField) + '|' + objPermToClone.Fund_External_Id__c + '|' + objPermToClone.Investor_External_Id__c;
                    } else if(strSObjectType == 'CT_PE__Account_Vehicle__c') {
                        key = objPermToClone.Contact_ID__c + '|' + objPermToClone.Fund_External_Id__c + '|' + (String) objTarget.get(strExternalIdField);
                    }
                    if (!mapPermUploadItem.containsKey(key)) {
                        mapPermUploadItem.put(key, new Bulk_Action_Permission_Upload_Item__c(
                                Bulk_Action__c = objBulkAction.Id,
                                Contact__c = (strSObjectType == 'Contact') ? objTarget.Id : objPermToClone.CT_PE__Contact__c,
                                Contact_ID__c = (strSObjectType == 'Contact') ? (String) objTarget.get(strExternalIdField) : objPermToClone.Contact_ID__c,
                                Fund_ID__c = objPermToClone.Fund_External_Id__c,
                                IRIS_ID__c = (strSObjectType == 'CT_PE__Account_Vehicle__c') ? (String) objTarget.get(strExternalIdField) : objPermToClone.Investor_External_Id__c,
                                Permissions_to_Apply__c = PTA_PORTALMAILING)
                        );
                    }

                    CT_PE__Permission_Type__c objPermType = objPermToClone.CT_PE__Permission_Type__r;
                    if(String.isBlank(objPermType.Permission_Upload_Field__c)) continue;

                    Bulk_Action_Permission_Upload_Item__c objPermUploadItem = mapPermUploadItem.get(key);
                    if (objPermToClone.CT_PE__Status__c == 'Active' && objPermToClone.CT_PE__Alert_Status__c == 'Active') {
                        objPermUploadItem.put(objPermType.Permission_Upload_Field__c, 'P+M');
                    } else if (objPermToClone.CT_PE__Status__c == 'Active') {
                        objPermUploadItem.put(objPermType.Permission_Upload_Field__c, 'P');
                    }
                }
            }
            insert mapPermUploadItem.values();

            if(strSObjectType=='Contact') {
                objBulkAction.Status__c = 'Submitted';
                update objBulkAction;
            }

            response.isSuccess = true;
            response.values.put('bulkActionId', objBulkAction.Id);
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