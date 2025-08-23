@JsonAccess(serializable='always' deserializable='always')
global with sharing class BatchApex_GroupContactClone_Job  extends CT_PE.BatchApex_Base_Job {
    List<CT_PE__Bulk_Action_Item__c> lstBulkActionItems;
    Set<Id> setBulkActionsWithErrors;
    Set<Id> setBulkActions;

    //=========================================================================
    // START
    //=========================================================================

    global override Database.QueryLocator start(Database.BatchableContext BC) {
        initialize();
        if(log == null) {
            log = new CT_PE.EventLogger('BatchApex_GroupContactClone_Job', 'Batch Apex');
            statistics = new BatchApex_Statistics();
            statistics.StartTime = Datetime.now();
            log.addMessage('Starting job at ' + statistics.StartTime);
        }

        setBulkActionsWithErrors = new Set<Id>();
        setBulkActions = new Set<Id>();
        Set<Id> setSourceContactIds = new Set<Id>();
        for (CT_PE__Bulk_Action_Item__c bai : [SELECT Id, CT_PE__Bulk_Action__c, CT_PE__Source_Value__c, CT_PE__Target_Value__c FROM CT_PE__Bulk_Action_Item__c WHERE CT_PE__Bulk_Action__r.CT_PE__Status__c='Submitted' AND CT_PE__Bulk_Action__r.CT_PE__Type__c='Permission' AND CT_PE__Bulk_Action__r.Group_Contact__c = TRUE]) {
            setBulkActions.add(bai.CT_PE__Bulk_Action__c);
            setSourceContactIds.add(bai.CT_PE__Source_Value__c);
        }

        if (!setSourceContactIds.isEmpty()) {
            Set<String> setPermissionFields = new Set<String>();
            setPermissionFields.add('CT_PE__Permission_Type__c');
            setPermissionFields.add('CT_PE__Contact__c');
            setPermissionFields.add('CT_PE__Account__c');
            setPermissionFields.add('CT_PE_Fund_Vehicle__c');
            setPermissionFields.add('CT_PE__Account_Vehicle__c');
            setPermissionFields.add('LPAC_Membership__c');
            setPermissionFields.add('Composite_Id_Formula__c');
            setPermissionFields.add('CT_PE__Status__c');
            setPermissionFields.add('CT_PE__Alert_Status__c');
            String strPermissionQuery = 'SELECT Id, ' + String.join(setPermissionFields, ', ') + ' FROM CT_PE__Permission__c WHERE CT_PE__Contact__c IN :setSourceContactIds';
            return Database.getQueryLocator(strPermissionQuery);
        } else {
            return null;
        }
    }

    //=========================================================================
    // EXECUTE
    //=========================================================================

    global override void execute(Database.BatchableContext BC, List<sObject> scope) {
        log.addMessage('=== execute ===');
        log.addMessage('scope size: ' + scope.size());
        List<CT_PE__Permission__c> lstSourcePermissions = (List<CT_PE__Permission__c>)scope;
        Set<String> setNewCompositeIds = new Set<String>();

        Set<Id> setSourceContactIds = new Set<Id>();
        for (CT_PE__Permission__c sourcePermission : lstSourcePermissions) {
            setSourceContactIds.add(sourcePermission.CT_PE__Contact__c);
        }

        Map<Id, Set<Id>> mapSource_TargetIds = new Map<Id, Set<Id>>();
        Map<String, List<CT_PE__Bulk_Action_Item__c>> mapTarget_BAIs = new Map<String, List<CT_PE__Bulk_Action_Item__c>>();
        for (CT_PE__Bulk_Action_Item__c bai : [SELECT Id, CT_PE__Bulk_Action__c, CT_PE__Source_Value__c, CT_PE__Target_Value__c FROM CT_PE__Bulk_Action_Item__c WHERE CT_PE__Bulk_Action__c IN :setBulkActions AND CT_PE__Source_Value__c IN :setSourceContactIds]) {
            if (mapSource_TargetIds.get(bai.CT_PE__Source_Value__c) == null) {
                mapSource_TargetIds.put(bai.CT_PE__Source_Value__c, new Set<Id>());
            }
            mapSource_TargetIds.get(bai.CT_PE__Source_Value__c).add(bai.CT_PE__Target_Value__c);

            if (mapTarget_BAIs.get(bai.CT_PE__Target_Value__c) == null) {
                mapTarget_BAIs.put(bai.CT_PE__Target_Value__c, new List<CT_PE__Bulk_Action_Item__c>());
            }
        }


        for (CT_PE__Permission__c sourcePermission : lstSourcePermissions) {
            for (Id targetId : mapSource_TargetIds.get(sourcePermission.CT_PE__Contact__c)) {
                setNewCompositeIds.add(replaceContactInCompositeId(sourcePermission.Composite_Id_Formula__c, sourcePermission.CT_PE__Contact__c, targetId));
            }
        }

        // Check if new permissions already exist
        Set<String> setDuplicateCompositeIds = new Set<String>();
        for (CT_PE__Permission__c duplicatePerm : [SELECT Id, Composite_Id_Formula__c FROM CT_PE__Permission__c WHERE Composite_Id_Formula__c IN :setNewCompositeIds])  {
            setDuplicateCompositeIds.add(duplicatePerm.Composite_Id_Formula__c);
        }

        List<CT_PE__Permission__c> lstPermissionsToInsert = new List<CT_PE__Permission__c>();
        List<CT_PE__Bulk_Action_Item__c> lstBulkActionItemsRelatedToInsert = new List<CT_PE__Bulk_Action_Item__c>();
        for (CT_PE__Permission__c sourcePermission : lstSourcePermissions) {
            for (Id targetId : mapSource_TargetIds.get(sourcePermission.CT_PE__Contact__c)) {
                // If the new Permission is not a duplicate
                if (!setDuplicateCompositeIds.contains(replaceContactInCompositeId(sourcePermission.Composite_Id_Formula__c, sourcePermission.CT_PE__Contact__c, targetId))) {
                    CT_PE__Permission__c clonedPermission = sourcePermission.clone();
                    clonedPermission.CT_PE__Contact__c = targetId;
                    lstPermissionsToInsert.add(clonedPermission);
                }
            }
        }

        Map<Id, CT_PE__Bulk_Action_Item__c> mapBulkActionItemToUpdate = new Map<Id, CT_PE__Bulk_Action_Item__c>();
        Integer i=0;
        for (Database.UpsertResult sr : Database.upsert(lstPermissionsToInsert, false)) {
            
            CT_PE__Permission__c pms = lstPermissionsToInsert[i];
            if (!sr.isSuccess()) {
                List<String> messages = new List<String>();
                log.addMessage('*** Exception Occurred While Inserting Permissions***');
                for (Database.Error e : sr.getErrors()) {
                    system.debug('error: ' + e.getMessage());
                    messages.add(e.getMessage());
                    log.addError(e.getMessage());
                }
                for (CT_PE__Bulk_Action_Item__c bai : mapTarget_BAIs.get(pms.CT_PE__Contact__c)) {
                    if (mapBulkActionItemToUpdate.get(bai.Id) != null) {
                        bai = mapBulkActionItemToUpdate.get(bai.Id);
                    }
                    bai.CT_PE__Errors__c = String.join(messages, '.\n');
                    mapBulkActionItemToUpdate.put(bai.Id, bai);
                    setBulkActionsWithErrors.add(bai.CT_PE__Bulk_Action__c);
                }
            } else {
                for (CT_PE__Bulk_Action_Item__c bai : mapTarget_BAIs.get(pms.CT_PE__Contact__c)) {
                    if (mapBulkActionItemToUpdate.get(bai.Id) != null) {
                        bai = mapBulkActionItemToUpdate.get(bai.Id);
                    }
                    bai.Action_Complete__c = true;
                    mapBulkActionItemToUpdate.put(bai.Id, bai);
                }
            }
            i++;
        }

        if (mapBulkActionItemToUpdate.values().size() > 0) {
            CT_UI.Common_Database.secureUpdate2(mapBulkActionItemToUpdate.values());
        }
    }

    //=========================================================================
    // FINISH
    //=========================================================================

    global override void finish(Database.BatchableContext BC) {
        List<CT_PE__Bulk_Action__c> lstBAsToUpdate = new List<CT_PE__Bulk_Action__c>();
        for (Id  baId : setBulkActions) {
            CT_PE__Bulk_Action__c ba = new CT_PE__Bulk_Action__c(Id=baId, Reprocess__c = false);
            if (setBulkActionsWithErrors.contains(baId)) {
                ba.CT_PE__Status__c = 'Pending Support';
            } else {
                ba.CT_PE__Status__c = 'Completed';
            }
            lstBAsToUpdate.add(ba);
        }

        update lstBAsToUpdate;

        log.addMessage('=== finish ===');
        log.addMessage('End Time: ' + Datetime.now());
        log.writeLog();
    }

    private  static String replaceContactInCompositeId(String compositeId, Id contactId, String replacement) {
        String contactStr = String.valueOf(contactId);
        String updated = compositeId.replace(contactStr, replacement);

        // If no 18-char match, try 15-char version
        if (updated == compositeId && contactStr.length() >= 15) {
            String shortId = contactStr.substring(0, 15);
            String shortReplacement = replacement.length() >= 15 ? replacement.substring(0, 15) : replacement;
            updated = updated.replace(shortId, shortReplacement);
        }

        return updated;
    }

}