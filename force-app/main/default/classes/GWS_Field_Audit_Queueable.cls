/**
 * @description Queueable class to process audit records asynchronously.
 * @author  Ness Digital Engineering
 * @version 1.0
 * @date     2025-05-27
 * @since    2025-05-27
 * @remarks This class is responsible for auditing field changes in Salesforce records.
 *          It retrieves custom metadata for the specified object and processes old and new values
 *          to create audit records for Create and Edit actions.
 * @see      GWS_Audit__c
 * @see      GWS_Audit_Field__mdt
 */
public class GWS_Field_Audit_Queueable implements Queueable {
    private String objectApiName;
    private Map<Id, SObject> oldValues;
    private Map<Id, SObject> newValues;

    /**
     * @description  Constructor for GWS_Field_Audit_Queueable.
     * @param objectApiName 
     * @param oldValues 
     * @param newValues 
     */
    public GWS_Field_Audit_Queueable(String objectApiName, Map<Id, SObject> oldValues, Map<Id, SObject> newValues) {
        this.objectApiName = objectApiName;
        this.oldValues = oldValues;
        this.newValues = newValues;
    }

    /**
     * @description  Executes the queueable job to process audit records.
     * @param context The QueueableContext provided by the system.
     */
    public void execute(QueueableContext context) {
        // Fetch custom metadata records for the specified object
        List<GWS_Audit_Field__mdt> auditFields = [
            SELECT Id, GWS_Object_API_Name__c, GWS_Field_API_Names__c, GWS_Action__c
            FROM GWS_Audit_Field__mdt
            WHERE GWS_Object_API_Name__c = :objectApiName
        ];

        if (auditFields.isEmpty()) {
            return;
        }

        // Map to store actions as keys and lists of field API names as values
        Map<String, List<String>> actionToFieldApiNamesMap = new Map<String, List<String>>();
        for (GWS_Audit_Field__mdt field : auditFields) {
            if (field.GWS_Field_API_Names__c != null) {
                String action = field.GWS_Action__c;
                // Split the field API names by semicolon and trim whitespace 
                for (String fieldName : field.GWS_Field_API_Names__c.split(';')) {
                    if (!actionToFieldApiNamesMap.containsKey(action)) {
                        actionToFieldApiNamesMap.put(action, new List<String>());
                    }
                    actionToFieldApiNamesMap.get(action).add(fieldName.trim());
                }
            }
        }

        // List to store audit records to be inserted
        List<GWS_Audit__c> auditRecords = new List<GWS_Audit__c>();

        // Determine if it's an Insert or Update scenario
        Boolean isUpdate = oldValues != null && !oldValues.isEmpty();
        Boolean isInsert = !isUpdate;

        // Compare old and new values for each record
        for (Id recordId : newValues.keySet()) {
            SObject oldRecord = isUpdate ? oldValues.get(recordId) : null;
            SObject newRecord = newValues.get(recordId);
            String recordName = '';
            if(objectApiName == 'Contact' && newRecord.get('LastName') != null) {
                recordName = (String.valueOf(newRecord.get('FirstName')) != null ? String.valueOf(newRecord.get('FirstName')) : '' ) + ' ' + String.valueOf(newRecord.get('LastName'));
            } else if (newRecord.get('Name') != null) {
                recordName = String.valueOf(newRecord.get('Name'));
            } else {
                recordName = String.valueOf(newRecord.get('Id'));
            }
            System.debug(' !!!!! newRecord.get Name :::: '+newRecord.get('Name'));
            // Handle "Create" action
            if (isInsert && actionToFieldApiNamesMap.containsKey('Create')) {
                for (String fieldApiName : actionToFieldApiNamesMap.get('Create')) {
                    if (newRecord.get(fieldApiName) != null) {
                        GWS_Audit__c auditRecord = new GWS_Audit__c();
                        auditRecord.GWS_Record_Id__c = recordId;
                        auditRecord.GWS_Object__c = objectApiName;
                        auditRecord.GWS_Record_Name__c = recordName;
                        auditRecord.GWS_Field__c = fieldApiName;
                        auditRecord.GWS_New_Value__c = String.valueOf(newRecord.get(fieldApiName));
                        auditRecord.GWS_Edited_By__c = UserInfo.getUserId();
                        auditRecords.add(auditRecord);
                    }
                }
            }

            // Handle "Edit" action
            if (isUpdate && actionToFieldApiNamesMap.containsKey('Edit')) {
                for (String fieldApiName : actionToFieldApiNamesMap.get('Edit')) {
                    if (oldRecord.get(fieldApiName) != newRecord.get(fieldApiName)) {
                        GWS_Audit__c auditRecord = new GWS_Audit__c();
                        auditRecord.GWS_Record_Id__c = recordId;
                        auditRecord.GWS_Record_Name__c = recordName;
                        auditRecord.GWS_Object__c = objectApiName;
                        auditRecord.GWS_Field__c = fieldApiName;
                        auditRecord.GWS_Old_Value__c = String.valueOf(oldRecord.get(fieldApiName));
                        auditRecord.GWS_New_Value__c = String.valueOf(newRecord.get(fieldApiName));
                        auditRecord.GWS_Edited_By__c = UserInfo.getUserId();
                        auditRecords.add(auditRecord);
                    }
                }
            }
        }

        // Insert audit records
        if (!auditRecords.isEmpty() && Schema.sObjectType.GWS_Audit__c.isCreateable()) {
            try {
                insert auditRecords;
            } catch (DmlException e) {
                // Handle DML exceptions (e.g., log the error)
                System.debug('Error inserting audit records: ' + e.getMessage());
                KCSExceptionHandler.logException(e, 'GWS_Field_Audit_Queueable', 'Apex Controller');
            }
        }
    }
}