public class Trigger_History_Handler {
    public void createHistoryRecords(Map<Id, SOBject> mapOld, List<SObject> lstRecords) {
        createHistoryRecords(mapOld, lstRecords, false);
    }

    public static Set<String> setAlreadyTrackedFields = new Set<String>();
    public void createHistoryRecords(Map<Id, SOBject> mapOld, List<SObject> lstRecords, Boolean isDelete) {
        String objectName;
        if (isDelete) {
            List<Id> lstKeySet = new List<Id>();
            lstKeySet.addAll(mapOld.keySet());
            objectName = CT_UI.Common_Schema.getObjectNameFromId(lstKeySet[0]);
        } else {
            objectName = CT_UI.Common_Schema.getObjectNameFromId(lstRecords[0].Id);
        }
        Map<String, Schema.SObjectField> fieldMap = Schema.getGlobalDescribe().get(objectName).getDescribe().fields.getMap();
        Set<String> lstFields = fieldMap.keySet();

        for (Object_History_Type__mdt historyType : [select Id, Source_Object__c, History_Object__c, History_Lookup_Field__c, History_Edit_Date_Field__c,
                History_Edited_By_Field__c, History_Field_Event_Field__c, History_Old_Value_Field__c, History_New_Value_Field__c, Field_Exclusion_List__c,
                (select Id, Object_History_Type__c, History_Field__c, Source_Field__c from Object_History_Field_Maps__r) from Object_History_Type__mdt where Source_Object__c = :objectName]) {
            system.debug('historyType: ' + historyType);
            List<Id> lstIds = new List<Id>();
            List<String> lstOldValues = new List<String>();
            List<String> lstNewValues = new List<String>();
            List<String> lstFieldEvents = new List<String>();
            List<DateTime> lstEditDate = new List<DateTime>();
            List<String> lstCustomFields = new List<String>();
            List<String> lstCustomValues = new List<String>();
            List<Id> lstEditedBy = new List<Id>();
            List<SObject> lstHistoryRecordsToInsert = new List<SObject>();
            Set<String> setAuditFieldExclusion = CT_UI.Common_Type.convertDelimitedStringToTrimmedSet(historyType.Field_Exclusion_List__c, ';');

            List<SObject> lstSourceRecords = isDelete ? mapOld.values() : lstRecords;
            for (SObject record : lstSourceRecords) {
                system.debug('record: ' + record);
                SObject newHistory = Schema.getGlobalDescribe().get(historyType.History_Object__c).newSObject();

                if (historyType.Object_History_Field_Maps__r != null && historyType.Object_History_Field_Maps__r.size() > 0) {
                    List<String> lstFieldNames = new List<String>();
                    List<String> lstFieldValues = new List<String>();
                    for (Object_History_Field_Map__mdt historyFieldMap : historyType.Object_History_Field_Maps__r) {
                        lstFieldNames.add(historyFieldMap.History_Field__c);
                        lstFieldValues.add(String.valueOf(record.get(historyFieldMap.Source_Field__c)));

                        newHistory.put(historyFieldMap.History_Field__c, String.valueOf(record.get(historyFieldMap.Source_Field__c)));
                    }
                    lstCustomFields.add(String.join(lstFieldNames, ';'));
                    lstCustomValues.add(String.join(lstFieldValues, ';'));
                }

                if (isDelete) {
                    lstIds.add(null);
                    lstOldValues.add(null);
                    lstNewValues.add(null);
                    lstFieldEvents.add('Deleted');
                    lstEditDate.add(System.now());
                    lstEditedBy.add(UserInfo.getUserId());
                    newHistory.put(historyType.History_Field_Event_Field__c, 'Deleted');
                    newHistory.put(historyType.History_Edit_Date_Field__c, System.now());
                    newHistory.put(historyType.History_Edited_By_Field__c, UserInfo.getUserId());
                    if (!setAlreadyTrackedFields.contains(record.Id + '|Deleted')) {
                    lstHistoryRecordsToInsert.add(newHistory);
                        setAlreadyTrackedFields.add(record.Id + '|Deleted');
                    }
                } else if (mapOld == null || mapOld.get(record.Id) == null) {
                    lstIds.add(record.Id);
                    lstOldValues.add(null);
                    lstNewValues.add(null);
                    lstFieldEvents.add('Created');
                    lstEditDate.add(System.now());
                    lstEditedBy.add(UserInfo.getUserId());
                    newHistory.put(historyType.History_Lookup_Field__c, record.Id);
                    newHistory.put(historyType.History_Field_Event_Field__c, 'Created');
                    newHistory.put(historyType.History_Edit_Date_Field__c, System.now());
                    newHistory.put(historyType.History_Edited_By_Field__c, UserInfo.getUserId());
                    if (!setAlreadyTrackedFields.contains(record.Id + '|Created')) {
                    lstHistoryRecordsToInsert.add(newHistory);
                        setAlreadyTrackedFields.add(record.Id + '|Created');
                    }
                } else {
                    system.debug('setAuditFieldExclusion: ' + setAuditFieldExclusion);
                    for (String sField : lstFields) {
                        if (!setAuditFieldExclusion.contains(sField.toLowerCase()) && mapOld.get(record.Id).get(sField) != record.get(sField)) {
                            newHistory = newHistory.clone();
                            system.debug('sField: ' + sField);
                            lstIds.add(record.Id);
                            lstOldValues.add(String.valueOf(mapOld.get(record.Id).get(sField)));
                            lstNewValues.add(String.valueOf(record.get(sField)));
                            lstFieldEvents.add(fieldMap.get(sField).getDescribe().getLabel());
                            lstEditDate.add(System.now());
                            lstEditedBy.add(UserInfo.getUserId());
                            newHistory.put(historyType.History_Lookup_Field__c, record.Id);
                            newHistory.put(historyType.History_Old_Value_Field__c, truncateString(String.valueOf(mapOld.get(record.Id).get(sField))));
                            newHistory.put(historyType.History_New_Value_Field__c, truncateString(String.valueOf(record.get(sField))));
                            newHistory.put(historyType.History_Field_Event_Field__c, fieldMap.get(sField).getDescribe().getLabel());
                            newHistory.put(historyType.History_Edit_Date_Field__c, System.now());
                            newHistory.put(historyType.History_Edited_By_Field__c, UserInfo.getUserId());
                            if (!setAlreadyTrackedFields.contains(record.Id + '|' + fieldMap.get(sField).getDescribe().getLabel())) {
                            lstHistoryRecordsToInsert.add(newHistory);
                                setAlreadyTrackedFields.add(record.Id + '|' + fieldMap.get(sField).getDescribe().getLabel());
                            }
                        }
                    }
                }
            }

            // Needs to do it like this so it will work with User records
            if (!historyType.Source_Object__c.equalsIgnoreCase('User')) {
                system.debug('lstHistoryRecordsToInsert: ' + lstHistoryRecordsToInsert);
                insert lstHistoryRecordsToInsert;
            } else if(!System.isBatch()){
                createHistoryRecords(lstIds, lstOldValues, lstNewValues, lstFieldEvents, lstEditDate, lstEditedBy, lstCustomFields, lstCustomValues, historyType.Id);
            }
        }
    }

    private String truncateString(String s) {
        if (s != null && s.length() > 255) {
            return s.substring(0, 255);
        }
        return s;
    }

    @future
    public static void createHistoryRecords(List<Id> lstIds, List<String> lstOldValues, List<String> lstNewValues, List<String> lstFieldEvents, List<DateTime> lstEditDate, List<Id> lstEditedBy, List<String> lstCustomFields, List<String> lstCustomValues, Id objectHistoryTypeId) {
        Object_History_Type__mdt objectHistoryType = [select Id, Source_Object__c, History_Object__c, History_Lookup_Field__c, History_Edit_Date_Field__c, History_Edited_By_Field__c, History_Field_Event_Field__c, History_Old_Value_Field__c, History_New_Value_Field__c, Field_Exclusion_List__c from Object_History_Type__mdt where Id = :objectHistoryTypeId limit 1];
        List<SObject> lstHistoriesToInsert = new List<SObject>();
        for (Integer i=0; i<lstIds.size(); i++) {
            SObject newHistory = Schema.getGlobalDescribe().get(objectHistoryType.History_Object__c).newSObject();
            newHistory.put(objectHistoryType.History_Lookup_Field__c, lstIds.get(i));
            newHistory.put(objectHistoryType.History_Old_Value_Field__c, lstOldValues.get(i));
            newHistory.put(objectHistoryType.History_New_Value_Field__c, lstNewValues.get(i));
            newHistory.put(objectHistoryType.History_Field_Event_Field__c, lstFieldEvents.get(i));
            newHistory.put(objectHistoryType.History_Edit_Date_Field__c, lstEditDate.get(i));
            newHistory.put(objectHistoryType.History_Edited_By_Field__c, lstEditedBy.get(i));

            if (!lstCustomFields.isEmpty() && !lstCustomValues.isEmpty()) {
                List<String> lstcf = lstCustomFields.get(i).split(';');
                List<String> lstcv = lstCustomValues.get(i).split(';');
                for (Integer e=0; e<lstcf.size(); e++) {
                    newHistory.put(lstcf.get(e), lstcv.get(e));
                }
            }

            lstHistoriesToInsert.add(newHistory);
        }

        insert lstHistoriesToInsert;
    }
}