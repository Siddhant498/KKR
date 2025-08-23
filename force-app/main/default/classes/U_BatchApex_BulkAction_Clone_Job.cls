@JsonAccess(serializable='always' deserializable='always')
global with sharing class U_BatchApex_BulkAction_Clone_Job extends CT_PE.BatchApex_Base_Job {
    private static String NAMESPACE = '';
    Set<Id> setBulkActionsWithErrors;
    List<CT_PE__Bulk_Action__c> lstBulkActions;

    //=========================================================================
    // START
    //=========================================================================

    global override Database.QueryLocator start(Database.BatchableContext BC){
        lstBulkActions = [select Id from CT_PE__Bulk_Action__c where CT_PE__Status__c='Submitted' and CT_PE__Type__c='Permission' and Group_Contact__c=false LIMIT 100];
        Set<Id> setBulkActionIds = new Set<Id>();
        setBulkActionsWithErrors = new Set<Id>();
        for (CT_PE__Bulk_Action__c ba : lstBulkActions) {
            setBulkActionIds.add(ba.Id);
        }

        String strQuery = 'select Id, CT_PE__Bulk_Action__c, CT_PE__Bulk_Action__r.CT_PE__Filter__c, CT_PE__Bulk_Action__r.Create_Permissions_As_Draft__c, CT_PE__Bulk_Action__r.CreatedById, CT_PE__Source_Field__c, CT_PE__Source_Value__c, CT_PE__Target_Value__c, CT_PE__Type__c, CT_PE__Unique_Key_Fields__c, CT_PE__Unique_Key_Values__c from CT_PE__Bulk_Action_Item__c where CT_PE__Bulk_Action__c in :setBulkActionIds and Action_Complete__c=false ORDER BY CT_PE__Order__c';
        return Database.getQueryLocator(strQuery);
    }

    //=========================================================================
    // EXECUTE
    //=========================================================================

    global override void execute(Database.BatchableContext BC, List<sObject> scope) {
        Map<String, Set<String>> mapSourceField_SourceValues = new Map<String, Set<String>>();
        Map<Id, Map<String, Id>> mapBulkActionId_MapUniqueKeyFieldsValues = new Map<Id, Map<String, Id>>();
        Map<Id, List<CT_PE__Bulk_Action_Item__c>> mapBulkActionId_BulkActionItemsCLONE = new Map<Id, List<CT_PE__Bulk_Action_Item__c>>();
        Map<Id, List<CT_PE__Bulk_Action_Item__c>> mapBulkActionId_BulkActionItemsMOVE = new Map<Id, List<CT_PE__Bulk_Action_Item__c>>();
        Map<Id, List<CT_PE__Bulk_Action_Item__c>> mapBulkActionId_BulkActionItemsDELETE = new Map<Id, List<CT_PE__Bulk_Action_Item__c>>();
        Set<String> setFilters = new Set<String>();
        Set<String> setTargetIds = new Set<String>();
        for (CT_PE__Bulk_Action_Item__c bai : (List<CT_PE__Bulk_Action_Item__c>)scope) {
            if (bai.CT_PE__Source_Field__c != null) {
                if (mapSourceField_SourceValues.get(bai.CT_PE__Source_Field__c) == null) {
                    mapSourceField_SourceValues.put(bai.CT_PE__Source_Field__c, new Set<String>());
                }
                mapSourceField_SourceValues.get(bai.CT_PE__Source_Field__c).add(bai.CT_PE__Source_Value__c);
            }

            if (mapBulkActionId_MapUniqueKeyFieldsValues.get(bai.Id) == null) {
                mapBulkActionId_MapUniqueKeyFieldsValues.put(bai.Id, new Map<String, Id>());
            }
            if (String.isNotBlank(bai.CT_PE__Unique_Key_Fields__c) && String.isNotBlank(bai.CT_PE__Unique_Key_Values__c)) {
                List<String> lstUniqueFields = bai.CT_PE__Unique_Key_Fields__c.split(';', -1);
                List<String> lstUniqueValues = bai.CT_PE__Unique_Key_Values__c.split(';', -1);
                for (Integer i=0; i < lstUniqueFields.size(); i++) {
                    Id uniqueValue = lstUniqueValues.get(i) == '' || lstUniqueValues.get(i) == 'null' ? null : Id.valueOf(lstUniqueValues.get(i));
                    mapBulkActionId_MapUniqueKeyFieldsValues.get(bai.Id).put(lstUniqueFields.get(i), uniqueValue);
                }
            }

            if (bai.CT_PE__Type__c.equalsIgnoreCase('clone')) {
                if (mapBulkActionId_BulkActionItemsCLONE.get(bai.CT_PE__Bulk_Action__c) == null) {
                    mapBulkActionId_BulkActionItemsCLONE.put(bai.CT_PE__Bulk_Action__c, new List<CT_PE__Bulk_Action_Item__c>());
                }
                mapBulkActionId_BulkActionItemsCLONE.get(bai.CT_PE__Bulk_Action__c).add(bai);
            } else if (bai.CT_PE__Type__c.equalsIgnoreCase('move')) {
                if (mapBulkActionId_BulkActionItemsMOVE.get(bai.CT_PE__Bulk_Action__c) == null) {
                    mapBulkActionId_BulkActionItemsMOVE.put(bai.CT_PE__Bulk_Action__c, new List<CT_PE__Bulk_Action_Item__c>());
                }
                mapBulkActionId_BulkActionItemsMOVE.get(bai.CT_PE__Bulk_Action__c).add(bai);
            } else if (bai.CT_PE__Type__c.equalsIgnoreCase('delete')) {
                if (mapBulkActionId_BulkActionItemsDELETE.get(bai.CT_PE__Bulk_Action__c) == null) {
                    mapBulkActionId_BulkActionItemsDELETE.put(bai.CT_PE__Bulk_Action__c, new List<CT_PE__Bulk_Action_Item__c>());
                }
                mapBulkActionId_BulkActionItemsDELETE.get(bai.CT_PE__Bulk_Action__c).add(bai);
            }

            if (bai.CT_PE__Bulk_Action__r.CT_PE__Filter__c != null) {
                setFilters.add('(' + bai.CT_PE__Bulk_Action__r.CT_PE__Filter__c + ')');
            }
            setTargetIds.add(bai.CT_PE__Target_Value__c);
        }

        List<String> lstBulkActionFilters = new List<String>(setFilters);
        String strFilter = '(' + String.join(lstBulkActionFilters, ' or ') + ')';



        List<String> lstSourceFieldsFilter = new List<String>();
        for (String sourceField : mapSourceField_SourceValues.keySet()) {
            if (mapSourceField_SourceValues.get(sourceField).size() > 0) {
                List<String> lstConvertedSourceValues = new List<String>();

                for (String sourceValue : mapSourceField_SourceValues.get(sourceField)) {
                    lstConvertedSourceValues.add('\'' + sourceValue + '\'');
                }

                //lstConvertedSourceValues.addAll(mapSourceField_SourceValues.get(sourceField));
                lstSourceFieldsFilter.add(sourceField + ' in (' + String.join(lstConvertedSourceValues, ',') + ')');
            }
        }

        if (lstSourceFieldsFilter.size() > 0) {
            strFilter += ' and (' + String.join(lstSourceFieldsFilter, ' or ') + ')';
        }

        if (mapBulkActionId_MapUniqueKeyFieldsValues.keySet().size() > 0) {
            Set<String> setUniqueFilter = new Set<String>();
            List<String> lstTempString;
            for (Id bulkActionId : mapBulkActionId_MapUniqueKeyFieldsValues.keySet()) {
                lstTempString = new List<String>();
                for (String uniqueField : mapBulkActionId_MapUniqueKeyFieldsValues.get(bulkActionId).keySet()) {
                    String uniqueValue = mapBulkActionId_MapUniqueKeyFieldsValues.get(bulkActionId).get(uniqueField);
                    if (uniqueValue == null || uniqueValue == 'null') {
                        lstTempString.add(uniqueField + '=null');
                    } else {
                        lstTempString.add(uniqueField + '=\'' + mapBulkActionId_MapUniqueKeyFieldsValues.get(bulkActionId).get(uniqueField) + '\'');
                    }
                }
                if (lstTempString.size() > 0) {
                    setUniqueFilter.add('(' + String.join(lstTempString, ' and ') + ')');
                }
            }

            // 5/1/2025 - Remove Draft Permissions from Filter
            setUniqueFilter.add('CT_PE__Status__c != \'Draft\'');

            List<String> lstUniqueFilter = new List<String>(setUniqueFilter);
            if (lstUniqueFilter.size() > 0) {
                strFilter += ' and (' + String.join(lstUniqueFilter, ' or ') + ')';
            }
        }

        system.debug('strFilter: ' + strFilter);

        Set<String> setPermissionFields = new Set<String>();
        for (Schema.SObjectField field : Schema.getGlobalDescribe().get('CT_PE__Permission__c').getDescribe().fields.getMap().values()) {
            DescribeFieldResult fieldResult = field.getDescribe();
            if (!fieldResult.isCalculated() && fieldResult.isCreateable()) {
                setPermissionFields.add(field.getDescribe().getName()); // Remove read only
            }
        }

        // Duplicate check
        //CT_PE__Permission_Type__c|CT_PE__Contact__c|CT_PE__Account__c|CT_PE_Fund_Vehicle__c|CT_PE__Account_Vehicle__c|LPAC_Membership__c
        setPermissionFields.add('CT_PE__Permission_Type__c');
        setPermissionFields.add('Permission_Type_External_Id__c ');
        setPermissionFields.add('CT_PE__Contact__c');
        setPermissionFields.add('CT_PE__Account__c');
        setPermissionFields.add('CT_PE_Fund_Vehicle__c');
        setPermissionFields.add('CT_PE__Account_Vehicle__c');
        setPermissionFields.add('LPAC_Membership__c');
        //strFilter = '(' + strFilter + ') OR (CT_PE__Contact__c in :setTargetIds)';

        List<String> lstPermissionFields = new List<String>(setPermissionFields);

        String strPermissionQuery = 'select ' + String.join(lstPermissionFields, ', ') + ', CT_PE__Permission_Type__r.Name from CT_PE__Permission__c where ' + strFilter;

        Map<Id, List<CT_PE__Permission__c>> mapContact_Permissions = new Map<Id, List<CT_PE__Permission__c>>();
        Set<String> setAccountVehicles = new Set<String>();
        system.debug('strPermissionQuery: ' + strPermissionQuery);
        for (CT_PE__Permission__c p : Database.query(strPermissionQuery)) {
            if (mapContact_Permissions.get(p.CT_PE__Contact__c) == null) {
                mapContact_Permissions.put(p.CT_PE__Contact__c, new List<CT_PE__Permission__c>());
            }
            mapContact_Permissions.get(p.CT_PE__Contact__c).add(p);

            if (mapContact_Permissions.get(p.CT_PE__Account_Vehicle__c) == null) {
                mapContact_Permissions.put(p.CT_PE__Account_Vehicle__c, new List<CT_PE__Permission__c>());
            }
            mapContact_Permissions.get(p.CT_PE__Account_Vehicle__c).add(p);
            setAccountVehicles.add(p.CT_PE__Account_Vehicle__c);
        }

        Map<Id, Set<String>> mapContact_CompositeIds = new Map<Id, Set<String>>();
        for (CT_PE__Permission__c p : [SELECT Id, Composite_Id__c, CT_PE__Permission_Type__c, CT_PE__Contact__c, CT_PE__Account__c,
                CT_PE_Fund_Vehicle__c, CT_PE__Account_Vehicle__c, LPAC_Membership__c from CT_PE__Permission__c where CT_PE__Contact__c in :setTargetIds and CT_PE__Account_Vehicle__c in :setAccountVehicles]) {
            // Duplicate Check
            if (mapContact_CompositeIds.get(p.CT_PE__Contact__c) == null) {
                mapContact_CompositeIds.put(p.CT_PE__Contact__c, new Set<String>());
            }
            //system.debug('Adding ' + p.CT_PE__Permission_Type__c + '|' + p.CT_PE__Contact__c + '|' + p.CT_PE__Account__c + '|' + p.CT_PE_Fund_Vehicle__c + '|' + p.CT_PE__Account_Vehicle__c + '|' + p.LPAC_Membership__c);
            mapContact_CompositeIds.get(p.CT_PE__Contact__c).add(p.CT_PE__Permission_Type__c + '|' + p.CT_PE__Contact__c + '|' + p.CT_PE__Account__c + '|' + p.CT_PE_Fund_Vehicle__c + '|' + p.CT_PE__Account_Vehicle__c + '|' + p.LPAC_Membership__c);

        }

        List<CT_PE__Bulk_Action_Item__c> lstBulkActionItemsRelatedToUpdate = new List<CT_PE__Bulk_Action_Item__c>();
        List<CT_PE__Bulk_Action_Item__c> lstBulkActionItemsRelatedToDelete = new List<CT_PE__Bulk_Action_Item__c>();
        List<CT_PE__Permission__c> lstPermissionsToUpsert = new List<CT_PE__Permission__c>();
        List<CT_PE__Permission__c> lstPermissionsToDelete = new List<CT_PE__Permission__c>();

        system.debug('mapContact_Permissions: ' + mapContact_Permissions);
        system.debug('mapBulkActionId_BulkActionItemsCLONE: ' + mapBulkActionId_BulkActionItemsCLONE);
        system.debug('mapBulkActionId_BulkActionItemsMOVE: ' + mapBulkActionId_BulkActionItemsMOVE);
        system.debug('mapBulkActionId_BulkActionItemsDELETE: ' + mapBulkActionId_BulkActionItemsDELETE);

        // Clone
        for (Id bulkActionId : mapBulkActionId_BulkActionItemsCLONE.keySet()) {
            for (CT_PE__Bulk_Action_Item__c bai : mapBulkActionId_BulkActionItemsCLONE.get(bulkActionId)) {
                Boolean createDraftPermission = bai.CT_PE__Bulk_Action__r.Create_Permissions_As_Draft__c;
                if (mapContact_Permissions.get(bai.CT_PE__Source_Value__c) != null) {
                    for (CT_PE__Permission__c p : mapContact_Permissions.get(bai.CT_PE__Source_Value__c)) {
                        if (p.Permission_Type_External_Id__c  != '20051'  && matchValues(p, mapBulkActionId_MapUniqueKeyFieldsValues.get(bai.Id), mapContact_CompositeIds.get(bai.CT_PE__Target_Value__c), bai.CT_PE__Source_Value__c, bai.CT_PE__Target_Value__c)) {
                            system.debug('cloning ' + p.Id + ' to ' + bai.CT_PE__Target_Value__c);
                            CT_PE__Permission__c clonedPermission = p.clone();
                            clonedPermission.Composite_Id__c = null;
                            clonedPermission.Migration_Id__c = null;
                            clonedPermission.put(bai.CT_PE__Source_Field__c, bai.CT_PE__Target_Value__c);
                         /**   if (createDraftPermission) {
                                clonedPermission.CT_PE__Status__c = 'Draft';
                                clonedPermission.Requestor__c = bai.CT_PE__Bulk_Action__r.CreatedById;
                                // clonedPermission.Requested_Date__c = System.now();
                            }**/
                            lstPermissionsToUpsert.add(clonedPermission);
                            lstBulkActionItemsRelatedToUpdate.add(bai);
                        }
                    }
                }
            }
        }

        // Move
        for (Id bulkActionId : mapBulkActionId_BulkActionItemsMOVE.keySet()) {
            for (CT_PE__Bulk_Action_Item__c bai : mapBulkActionId_BulkActionItemsMOVE.get(bulkActionId)) {
                if (mapContact_Permissions.get(Id.valueOf(bai.CT_PE__Source_Value__c)) != null) {
                    for (CT_PE__Permission__c p : mapContact_Permissions.get(Id.valueOf(bai.CT_PE__Source_Value__c))) {
                        if (p.Permission_Type_External_Id__c  != '20051' && matchValues(p, mapBulkActionId_MapUniqueKeyFieldsValues.get(bai.Id), mapContact_CompositeIds.get(bai.CT_PE__Target_Value__c), bai.CT_PE__Source_Value__c, bai.CT_PE__Target_Value__c)) {
                            system.debug('moving ' + p.Id + ' to ' + bai.CT_PE__Target_Value__c);
                            if(bai.CT_PE__Target_Value__c != null && (Id.valueOf(bai.CT_PE__Target_Value__c).getSobjectType().getDescribe().getName()) == 'Contact')
                            {
                                lstPermissionsToUpsert.add(new CT_PE__Permission__c(Id = p.Id, CT_PE__Contact__c = bai.CT_PE__Target_Value__c));
                                lstBulkActionItemsRelatedToUpdate.add(bai);
                            }
                            if(bai.CT_PE__Target_Value__c != null && (Id.valueOf(bai.CT_PE__Target_Value__c).getSobjectType().getDescribe().getName()) == 'CT_PE__Account_Vehicle__c')
                            {
                                lstPermissionsToUpsert.add(new CT_PE__Permission__c(Id = p.Id, CT_PE__Account_Vehicle__c = bai.CT_PE__Target_Value__c));
                                lstBulkActionItemsRelatedToUpdate.add(bai);
                            }
                        }
                    }
                }
            }
        }

        // Delete - Changed to Soft Delete 5/5/2022
        for (Id bulkActionId : mapBulkActionId_BulkActionItemsDELETE.keySet()) {
            for (CT_PE__Bulk_Action_Item__c bai : mapBulkActionId_BulkActionItemsDELETE.get(bulkActionId)) {
                if (mapContact_Permissions.get(Id.valueOf(bai.CT_PE__Source_Value__c)) != null) {
                    for (CT_PE__Permission__c p : mapContact_Permissions.get(Id.valueOf(bai.CT_PE__Source_Value__c))) {
                        if (matchValues(p, mapBulkActionId_MapUniqueKeyFieldsValues.get(bai.Id), null, bai.CT_PE__Source_Value__c, bai.CT_PE__Target_Value__c)) {
                            p.CT_PE__Alert_Status__c = 'Inactive';
                            p.CT_PE__Status__c = 'Inactive';
                            lstPermissionsToDelete.add(p);
                            lstBulkActionItemsRelatedToDelete.add(bai);
                        }
                    }
                }
            }
        }

        system.debug('lstPermissionsToUpsert: ' + lstPermissionsToUpsert);
        system.debug('lstPermissionsToDelete: ' + lstPermissionsToDelete);

        system.debug('upsert size: ' + lstPermissionsToUpsert.size());
        system.debug('delete size: ' + lstPermissionsToDelete.size());

        Map<Id, CT_PE__Bulk_Action_Item__c> mapBulkActionItemToUpdate = new Map<Id, CT_PE__Bulk_Action_Item__c>();
        Integer i=0;
        for (Database.UpsertResult sr : Database.upsert(lstPermissionsToUpsert, false)) {
            system.debug('sr.isSuccess(): ' + sr.isSuccess());

            CT_PE__Bulk_Action_Item__c bai = lstBulkActionItemsRelatedToUpdate[i];
            if (mapBulkActionItemToUpdate.get(bai.Id) != null) {
                bai = mapBulkActionItemToUpdate.get(bai.Id);
            }

            if (!sr.isSuccess()) {
                CT_PE__Permission__c pms = lstPermissionsToUpsert[i];
                List<String> messages = new List<String>();
                for (Database.Error e : sr.getErrors()) {
                    system.debug('error: ' + e.getMessage());
                    messages.add('[' + pms.get(NAMESPACE+'CT_PE__Permission_Type__c') + ' - '
                            + String.valueOf(CT_UI.Common_SObject.getSObjectFieldValue(pms, NAMESPACE+'CT_PE__Permission_Type__r.Name'))
                            + '] ' + e.getFields() + ' ' + e.getMessage());
                }
                bai.CT_PE__Errors__c = String.join(messages, '.\n');
                setBulkActionsWithErrors.add(bai.CT_PE__Bulk_Action__c);
            } else {
                bai.Action_Complete__c = true;
            }
            mapBulkActionItemToUpdate.put(bai.Id, bai);
            i++;
        }

        i=0;
        for (Database.SaveResult sr : Database.update(lstPermissionsToDelete, false)) {
            CT_PE__Bulk_Action_Item__c bai = lstBulkActionItemsRelatedToDelete[i];
            if (mapBulkActionItemToUpdate.get(bai.Id) != null) {
                bai = mapBulkActionItemToUpdate.get(bai.Id);
            }

            if (!sr.isSuccess()) {
                CT_PE__Permission__c pms = lstPermissionsToDelete[i];
                List<String> messages = new List<String>();
                Boolean onlyDuplicates = true;
                for (Database.Error e : sr.getErrors()) {
                    if (e.getMessage() != null && !e.getMessage().containsIgnoreCase('duplicate')) {
                        messages.add('[' + pms.get(NAMESPACE+'CT_PE__Permission_Type__c') + ' - '
                                + String.valueOf(CT_UI.Common_SObject.getSObjectFieldValue(pms, NAMESPACE+'CT_PE__Permission_Type__r.Name'))
                                + '] ' + e.getFields() + ' ' + e.getMessage());
                        onlyDuplicates = false;
                    }
                }
                if (!onlyDuplicates) {
                    bai.CT_PE__Errors__c = String.join(messages, '.\n');
                    setBulkActionsWithErrors.add(bai.CT_PE__Bulk_Action__c);
                }
            } else {
                bai.Action_Complete__c = true;
            }
            mapBulkActionItemToUpdate.put(bai.Id, bai);
            i++;
        }


        //upsert lstPermissionsToUpsert;
        //delete lstPermissionsToDelete;

        if (mapBulkActionItemToUpdate.values().size() > 0) {
            CT_UI.Common_Database.secureUpdate2(mapBulkActionItemToUpdate.values());
        }


    }

    //=========================================================================
    // FINISH
    //=========================================================================

    global override void finish(Database.BatchableContext BC) {
        for (CT_PE__Bulk_Action__c ba : lstBulkActions) {
            ba.Reprocess__c = false;
            if (setBulkActionsWithErrors.contains(ba.Id)) {
                ba.CT_PE__Status__c = 'Pending Support';
            } else {
                ba.CT_PE__Status__c = 'Completed';
            }
        }

        update lstBulkActions;
    }


    private Boolean matchValues(CT_PE__Permission__c p, Map<String, Id> mapKeyField_Value, Set<String> setDuplicateCompositeIds, String sourceValue, String targetValue) {
        //CT_PE__Permission_Type__c|CT_PE__Contact__c|CT_PE__Account__c|CT_PE_Fund_Vehicle__c|CT_PE__Account_Vehicle__c|LPAC_Membership__c

        Boolean returnBool = true;
        String compositeId = p.CT_PE__Permission_Type__c + '|' + p.CT_PE__Contact__c + '|' + p.CT_PE__Account__c + '|' + p.CT_PE_Fund_Vehicle__c + '|' + p.CT_PE__Account_Vehicle__c + '|' + p.LPAC_Membership__c;
        if (sourceValue != null && targetValue != null) {
            compositeId = compositeId.replace(sourceValue, targetValue);
        }

        if (setDuplicateCompositeIds != null && setDuplicateCompositeIds.contains(compositeId)) {
            return false;
        }
        if (mapKeyField_Value != null) {
            for (String uniqueField : mapKeyField_Value.keySet()) {
                if ((mapKeyField_Value.get(uniqueField) != null && p.get(uniqueField) == null) ||
                        (mapKeyField_Value.get(uniqueField) == null && p.get(uniqueField) != null) ||
                        (p.get(uniqueField) != null && mapKeyField_Value.get(uniqueField) != null && Id.valueOf(String.valueOf(p.get(uniqueField))) != mapKeyField_Value.get(uniqueField))) {
                    returnBool = false;
                    break;
                }
            }
        }

        if (setDuplicateCompositeIds != null && returnBool) {
            setDuplicateCompositeIds.add(compositeId);
        }

        return returnBool;
    }
}