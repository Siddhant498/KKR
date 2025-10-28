@JsonAccess(serializable='always' deserializable='always')
global with sharing class BatchApex_BulkPermissions_Job extends CT_PE.BatchApex_Base_Job implements Database.Stateful {
    private List<Bulk_Action__c> lstBulkActions;
    private Set<Id> setBulkActionIds;
    private Map<Id, Set<String>> mapBulkAction_Errors;
    
    public BatchApex_BulkPermissions_Job(){}
    
    global override Database.QueryLocator start(Database.BatchableContext BC) {
        super.initialize();
        log = new CT_PE.EventLogger('BatchApex_BulkPermissions_Job', 'Batch Apex');
        statistics = new BatchApex_Statistics();
        statistics.StartTime = Datetime.now();
        log.addMessage('Starting job at ' + statistics.StartTime);
        
        mapBulkAction_Errors = new Map<Id, Set<String>>();
        lstBulkActions = [select Id from Bulk_Action__c where Status__c='Submitted' and Needs_Contact_Creation__c=false and Needs_Permission_Creation__c = true];
        System.debug('---lstBulkActions---'+lstBulkActions);
        setBulkActionIds = new Set<Id>();
        
        for (Bulk_Action__c ba : lstBulkActions) {
            setBulkActionIds.add(ba.Id);
        }
        
        List<String> lstBulkFieldNames = new List<String>();
        for (CT_PE__Permission_Type__c permissionType : [select Id, Name, Permission_Upload_Column_Header__c, Permission_Upload_Field__c from CT_PE__Permission_Type__c where Permission_Upload_Column_Header__c != null and Permission_Upload_Field__c != null]) {
            lstBulkFieldNames.add(permissionType.Permission_Upload_Field__c);
        }
        
        // Removed Issues requirement 8/7/2024 to Set Pending RIO Support later if Issues are found
        String queryString = 'select Id,Actioned_Contact__c,Contact__c, Contact__r.Contact_Id__c, Contact_ID__c, Fund__c,Fund__r.PCMS_ID__c, Fund_ID__c, IRIS_ID__c, Investor__c,Investor__r.IRIS_ID__c, Bulk_Action__c, Related_BACUI__c, Related_BACUI__r.Actioned_Contact__c,Related_BACUI__r.Actioned_Contact__r.Contact_Id__c, Permissions_To_Apply__c, Issues__c, Bulk_Action__r.Bypass_Issues__c, ' + String.join(lstBulkFieldNames, ', ') + ' from Bulk_Action_Permission_Upload_Item__c where Bulk_Action__c in :setBulkActionIds';// and Issues__c=null';
        system.debug('queryString: ' + queryString);
        
        log.addMessage('Running with query: '+queryString);
        log.addMessage('Batch started at '+system.now());
        return Database.getQueryLocator(queryString);
    }
    
    global override void execute(Database.BatchableContext info, List<SObject> scope) {
        log.addMessage('=== execute ===');
        log.addMessage('scope size: ' + scope.size());
        
        System.Savepoint objSavePoint = Database.setSavepoint();
        List<Bulk_Action_Permission_Upload_Item__c> lstRecords = (List<Bulk_Action_Permission_Upload_Item__c>) scope;
        Set<String> setContactIds = new Set<String>();
        Set<String> setFundIds = new Set<String>();
        Set<String> setInvestorIds = new Set<String>();
        Map<String, Set<Id>> mapKey_BAId = new Map<String, Set<Id>>();
        List<Bulk_Action_Permission_Upload_Item__c> lstRecordsWithoutIssues = new List<Bulk_Action_Permission_Upload_Item__c>();
        
        // modified by Siddhant Tyagi
        Map<Id, Permission_Approval_Request__c> mapPARsToUpdate = new Map<Id, Permission_Approval_Request__c>(); // modified by Siddhant Tyagi
        
        for (Bulk_Action_Permission_Upload_Item__c uploadItem : lstRecords) {
            // FECS-11242 - Bypass logic
            Boolean hasIssues = false;
            if (uploadItem.Issues__c != null) {
                if (uploadItem.Bulk_Action__r.Bypass_Issues__c) {
                    for (String strIssue : CT_UI.Common_Type.convertDelimitedStringToTrimmedList(uploadItem.Issues__c, ';')) {
                        if (strIssue.contains('*')) {
                            hasIssues = true;
                        }
                    }
                } else {
                    for (String strIssue : CT_UI.Common_Type.convertDelimitedStringToTrimmedList(uploadItem.Issues__c, ';')) {
                        if (strIssue != 'Missing 2+ Wire Instructions') {
                            system.debug('Issue: ' + strIssue);
                            hasIssues = true;
                        }
                    }
                }
                
                if (hasIssues) {
                    if (mapBulkAction_Errors.get(uploadItem.Bulk_Action__c) == null) {
                        mapBulkAction_Errors.put(uploadItem.Bulk_Action__c, new Set<String>());
                    }
                    mapBulkAction_Errors.get(uploadItem.Bulk_Action__c).add('One or more Bulk Action Permission Upload Items have Issues.');
                }
            } else {
                setContactIds.add(uploadItem.Contact__c);
                setContactIds.add(uploadItem.Contact_ID__c);
                if (uploadItem.Related_BACUI__c != null && uploadItem.Related_BACUI__r.Actioned_Contact__c != null) {
                    setContactIds.add(uploadItem.Related_BACUI__r.Actioned_Contact__c);
                }
                setFundIds.add(uploadItem.Fund__c);
                setFundIds.add(uploadItem.Fund_ID__c);
                setInvestorIds.add(uploadItem.Investor__c);
            }
        }
        
        for (Bulk_Action_Permission_Upload_Item__c bapui : lstRecords) {
            if (noIssues(bapui.Bulk_Action__c)) {
                lstRecordsWithoutIssues.add(bapui);
            }
        }
        
        Map<String, CT_PE__Permission_Type__c> mapPermissionTypeName_Id = new Map<String, CT_PE__Permission_Type__c>();
        for (CT_PE__Permission_Type__c permissionType : [select Id,Migration_Id__c, Name, Permission_Upload_Column_Header__c, Permission_Upload_Field__c from CT_PE__Permission_Type__c where Permission_Upload_Column_Header__c != null and Permission_Upload_Field__c != null]) {
            mapPermissionTypeName_Id.put(permissionType.Permission_Upload_Column_Header__c, permissionType);
        }
        system.debug('---permissionType---');
        
        Map<Id, CT_PE__Account_Vehicle__c> mapAccountVehicles = new Map<Id, CT_PE__Account_Vehicle__c>([select Id, CT_PE__Account__c,CT_PE__Account__r.CKA_ID__c, IRIS_ID__c from CT_PE__Account_Vehicle__c where Id in :setInvestorIds]);
        
        // modified by Siddhant Tyagi
        Map<String, List<Permission_Approval_Request__c>> mapPARByKey = new Map<String, List<Permission_Approval_Request__c>>();
        if (!setContactIds.isEmpty() && !setFundIds.isEmpty() && !setInvestorIds.isEmpty()) {
            List<Permission_Approval_Request__c> lstPARs = [
                SELECT Id, Contact__c, Fund__c, Investor__c, Permission_Migration_ID__c, Status__c
                FROM Permission_Approval_Request__c
                WHERE Contact__c IN :setContactIds
                AND Fund__c IN :setFundIds
                AND Investor__c IN :setInvestorIds
            ];
            
           
            for (Permission_Approval_Request__c par : lstPARs) {
                String key = String.valueOf(par.Contact__c) + '|' + String.valueOf(par.Fund__c) + '|' + String.valueOf(par.Investor__c);
                if (!mapPARByKey.containsKey(key)) mapPARByKey.put(key, new List<Permission_Approval_Request__c>());
                mapPARByKey.get(key).add(par);
                system.debug('---mapPARByKey--'+mapPARByKey);
            }
        }
        
        //CT_PE__Permission_Type__c|CT_PE__Contact__c|CT_PE__Account__c|CT_PE_Fund_Vehicle__c|CT_PE__Account_Vehicle__c|LPAC_Membership__c
        Set<String> setDuplicatePermissions = new Set<String>();
        Map<String, Map<String, Id>> mapPermissionType_Permissions = new Map<String, Map<String, Id>>();    
        for (CT_PE__Permission__c permission : [
            select Id, Composite_Id__c,CT_PE__Contact__c,CT_PE__Contact__r.Contact_Id__c,CT_PE__Account__c, CT_PE__Account__r.CKA_ID__c,CT_PE_Fund_Vehicle__c, CT_PE_Fund_Vehicle__r.PCMS_ID__c,CT_PE__Account_Vehicle__c, CT_PE__Account_Vehicle__r.IRIS_ID__c, CT_PE__Permission_Type__r.Permission_Upload_Column_Header__c, CT_PE__Permission_Type__c, LPAC_Membership__c
            from CT_PE__Permission__c
            where (Contact_ID__c in :setContactIds OR CT_PE__Contact__c in :setContactIds) and (Fund_ID__c in :setFundIds OR CT_PE_Fund_Vehicle__c in :setFundIds) and (IRIS_ID__c in :setInvestorIds OR CT_PE__Account_Vehicle__c in :setInvestorIds)
        ]) 
        {
            if (mapPermissionType_Permissions.get(permission.CT_PE__Permission_Type__r.Permission_Upload_Column_Header__c) == null)
                mapPermissionType_Permissions.put(permission.CT_PE__Permission_Type__r.Permission_Upload_Column_Header__c, new Map<String, Id>());
            mapPermissionType_Permissions.get(permission.CT_PE__Permission_Type__r.Permission_Upload_Column_Header__c).put(permission.CT_PE__Contact__c + '|' + permission.CT_PE_Fund_Vehicle__c + '|' + permission.CT_PE__Account_Vehicle__c, permission.Id);
            setDuplicatePermissions.add(permission.Composite_Id__c); //RIO-641
        }
        system.debug('setDuplicatePermissions: ' + setDuplicatePermissions);
        system.debug('lstRecordsWithoutIssues: ' + lstRecordsWithoutIssues);
        
        List<CT_PE__Permission__c> lstPermissionsToInsert = new List<CT_PE__Permission__c>();
        for (Bulk_Action_Permission_Upload_Item__c uploadItem : lstRecordsWithoutIssues) {
            for (String columnName : mapPermissionTypeName_Id.keySet()) {
                String accountId;
                String accountExtId;
                if (mapAccountVehicles.get(uploadItem.Investor__c) != null) {
                    accountId = mapAccountVehicles.get(uploadItem.Investor__c).CT_PE__Account__c;
                    accountExtId =  mapAccountVehicles.get(uploadItem.Investor__c).CT_PE__Account__r.CKA_ID__c;
                }
                //FECS-10492 added for better error handling
                String sKey = '';
                if (uploadItem.Related_BACUI__c != null) {
                    generatePermission(String.valueOf(uploadItem.get(mapPermissionTypeName_Id.get(columnName).Permission_Upload_Field__c)), columnName, mapPermissionType_Permissions, mapPermissionTypeName_Id, lstPermissionsToInsert,
                                       uploadItem.Related_BACUI__r.Actioned_Contact__c, accountId, uploadItem.Fund__c, uploadItem.Investor__c, setDuplicatePermissions,uploadItem.Related_BACUI__r.Actioned_Contact__r.Contact_Id__c, accountExtId, 
                                       uploadItem.Fund__r.PCMS_ID__c, uploadItem.Investor__r.IRIS_ID__c, mapPARByKey, mapPARsToUpdate); // modified by Siddhant Tyagi
                    sKey += uploadItem.Related_BACUI__r.Actioned_Contact__c;
                } else {
                    generatePermission(String.valueOf(uploadItem.get(mapPermissionTypeName_Id.get(columnName).Permission_Upload_Field__c)), columnName, mapPermissionType_Permissions, mapPermissionTypeName_Id, lstPermissionsToInsert, 
                                       uploadItem.Contact__c, accountId, uploadItem.Fund__c, uploadItem.Investor__c, setDuplicatePermissions,uploadItem.Contact__r.Contact_Id__c, accountExtId,
                                       uploadItem.Fund__r.PCMS_ID__c, uploadItem.Investor__r.IRIS_ID__c, mapPARByKey, mapPARsToUpdate); // modified by Siddhant Tyagi
                    sKey += uploadItem.Contact__c;
                }
                
                sKey += '|' + accountId + '|' + uploadItem.Fund__c + '|' + uploadItem.Investor__c;
                if (mapKey_BAId.get(sKey) == null) {
                    mapKey_BAId.put(sKey, new Set<Id>());
                }
                mapKey_BAId.get(sKey).add(uploadItem.Bulk_Action__c);
            }
        }
        
        try {
            List<Database.UpsertResult> results = Database.upsert(lstPermissionsToInsert, false);
            if (results != null) {
                for(Integer i = 0; i < results.size(); i++) {
                    if(!results[i].isSuccess()) {
                        CT_PE__Permission__c failedPermission = lstPermissionsToInsert[i];
                        String sKey = failedPermission.CT_PE__Contact__c + '|' + failedPermission.CT_PE__Account__c + '|' + failedPermission.CT_PE_Fund_Vehicle__c + '|' + failedPermission.CT_PE__Account_Vehicle__c;
                        for (Id bulkActionId : new List<Id>(mapKey_BAId.get(sKey))) {
                            for(Database.Error objError : results[i].getErrors()) {
                                String strError = '*** Upsert Failed ***\n';
                                strError += 'Contact ID: ' + failedPermission.CT_PE__Contact__c + '\n';
                                strError += 'Permission Type: ' + failedPermission.CT_PE__Permission_Type__c + '\n';
                                if(failedPermission.Id!=null) {
                                    strError += 'Permission ID: ' + failedPermission.Id + '\n';
                                }
                                strError += 'Error: ' + objError.getMessage() + '\n';
                                strError += '*********************\n';
                                
                                if (mapBulkAction_Errors.get(bulkActionId) == null) {
                                    mapBulkAction_Errors.put(bulkActionId, new Set<String>());
                                }
                                mapBulkAction_Errors.get(bulkActionId).add(strError);
                                log.addMessage('Permission upsert failure: ' + objError.getMessage());
                            }
                        }
                    }
                }
            }
        } catch (exception e) {
            Database.rollback(objSavePoint);
            log.addMessage('*** Exception Occurred ***');
            log.addMessage(e.getMessage());
            
            Set<Id> setBulkActionIdsWithErrors = new Set<Id>();
            for (Bulk_Action_Permission_Upload_Item__c bapui : lstRecords) {
                if (!setBulkActionIdsWithErrors.contains(bapui.Bulk_Action__c)) {
                    if (mapBulkAction_Errors.get(bapui.Bulk_Action__c) == null)
                        mapBulkAction_Errors.put(bapui.Bulk_Action__c, new Set<String>());
                    
                    mapBulkAction_Errors.get(bapui.Bulk_Action__c).add(e.getMessage());
                    setBulkActionIdsWithErrors.add(bapui.Bulk_Action__c);
                }
            }
        }
        
        // modified by Siddhant Tyagi
        if (!mapPARsToUpdate.isEmpty()) {
            try {
                update mapPARsToUpdate.values();
            } catch (Exception ex) { 
                log.addMessage('Permission Approval Request update failed: ' + ex.getMessage()); 
                Set<Id> setBulkActionIdsWithPARUpdateErrors = new Set<Id>(); 
                for (Bulk_Action_Permission_Upload_Item__c bapui : lstRecords) { 
                    if (!setBulkActionIdsWithPARUpdateErrors.contains(bapui.Bulk_Action__c)) { 
                        if (mapBulkAction_Errors.get(bapui.Bulk_Action__c) == null) 
                            mapBulkAction_Errors.put(bapui.Bulk_Action__c, new Set<String>()); 
                        mapBulkAction_Errors.get(bapui.Bulk_Action__c).add(ex.getMessage());
                        setBulkActionIdsWithPARUpdateErrors.add(bapui.Bulk_Action__c); 
                    } 
                } 
            } 
        } 
        
        // BLind update to recalculate trigger
        update lstRecords;
    }
    
    global override void finish(Database.BatchableContext BC) {
        List<Bulk_Action__c> lstBulkActionsToUpdate = new List<Bulk_Action__c>();
        for (Id bulkActionId : setBulkActionIds) {
            Bulk_Action__c bulkAction = new Bulk_Action__c(Id=bulkActionId);
            if (mapBulkAction_Errors.get(bulkActionId) != null) {
                List<String> lstErrors = new List<String>(mapBulkAction_Errors.get(bulkActionId));
                String errorMessage = String.join(lstErrors, '\n');
                bulkAction.Status__c = 'Pending RIO Support';
                bulkAction.Error_Log__c = errorMessage.length() > 130000 ? errorMessage.substring(0, 130000) : errorMessage;
                System.debug('Error: ' + bulkAction.Error_Log__c);
            } else {
                bulkAction.Status__c = 'Completed';
                bulkAction.Error_Log__c = null;
            }
            lstBulkActionsToUpdate.add(bulkAction);
        }
        
        
        update lstBulkActionsToUpdate;
        
        log.addMessage('End Time: ' + Datetime.now());
        log.writeLog();
    }
    
    private static void generatePermission(String pmValue, String permissionTypeName, Map<String, Map<String, Id>> mapPermissionType_Permissions, Map<String, CT_PE__Permission_Type__c> mapPermissionTypeName_Id, List<CT_PE__Permission__c> lstPermissionsToInsert, Id contactId, Id accountId, Id fundId, Id avId, 
                                           Set<String> setDuplicateValues,string contactExtId,string accountExtId,string fundExtId,string avExtId,
                                           Map<String, List<Permission_Approval_Request__c>> mapPARByKey, Map<Id, Permission_Approval_Request__c> mapPARsToUpdate) { // modified by Siddhant Tyagi
                                               if (String.isNotBlank(pmValue)) {
                                                   
                                                   //CT_PE__Permission_Type__c|CT_PE__Contact__c|CT_PE__Account__c|CT_PE_Fund_Vehicle__c|CT_PE__Account_Vehicle__c|LPAC_Membership__c
                                                   //   String key = mapPermissionTypeName_Id.get(permissionTypeName).Id + '|' + contactId + '|' + accountId + '|' + fundId + '|' + avId + '|';
                                                   //   RIO-641
                                                   String key = mapPermissionTypeName_Id.get(permissionTypeName).Migration_Id__c + '|'
                                                       + ((contactExtId != null && contactExtId != '') ? contactExtId : '') + '|'
                                                       + ((accountExtId != null && accountExtId != '') ? accountExtId : '') + '|'
                                                       + ((fundExtId != null && fundExtId != '') ? fundExtId : '') + '|'
                                                       + ((avExtId != null && avExtId != '') ? avExtId : '') + '|';
                                                   
                                                   system.debug(key + ' ******SetDuplicateIds**** ' + setDuplicateValues.contains(key));
                                                   if (!setDuplicateValues.contains(key)) {
                                                       CT_PE__Permission__c newPermission = new CT_PE__Permission__c(
                                                           CT_PE__Permission_Type__c = mapPermissionTypeName_Id.get(permissionTypeName).Id,
                                                           CT_PE__Contact__c = contactId,
                                                           CT_PE__Account__c = accountId,
                                                           CT_PE_Fund_Vehicle__c = fundId,
                                                           CT_PE__Account_Vehicle__c = avId,
                                                           CT_PE__Active__c = true,
                                                           Created_Source__c = 'TBA'
                                                       );
                                                       
                                                       if (mapPermissionType_Permissions.get(permissionTypeName) != null) {
                                                           newPermission.Id = mapPermissionType_Permissions.get(permissionTypeName).get(contactId + '|' + fundId + '|' + avId);
                                                       }
                                                       
                                                       if (pmValue.equalsIgnoreCase('P+M')) {
                                                           newPermission.CT_PE__Status__c = 'Active';
                                                           newPermission.CT_PE__Alert_Status__c = 'Active';
                                                           lstPermissionsToInsert.add(newPermission);
                                                           
                                                           // modified by Siddhant Tyagi
                                                           handlePARRemoval(mapPARByKey, mapPARsToUpdate, mapPermissionTypeName_Id, permissionTypeName, contactId, accountId, fundId, avId); // modified by Siddhant Tyagi
                                                       } else if (pmValue.equalsIgnoreCase('P')) {
                                                           newPermission.CT_PE__Status__c = 'Active';
                                                           newPermission.CT_PE__Alert_Status__c = 'Inactive';
                                                           lstPermissionsToInsert.add(newPermission);
                                                           
                                                           // modified by Siddhant Tyagi
                                                           handlePARRemoval(mapPARByKey, mapPARsToUpdate, mapPermissionTypeName_Id, permissionTypeName, contactId, accountId, fundId, avId); // modified by Siddhant Tyagi
                                                       } else if (pmValue.equalsIgnoreCase('M')) {
                                                           newPermission.CT_PE__Status__c = 'Active';
                                                           newPermission.CT_PE__Alert_Status__c = 'Active';
                                                           lstPermissionsToInsert.add(newPermission);
                                                           
                                                           // modified by Siddhant Tyagi
                                                           handlePARRemoval(mapPARByKey, mapPARsToUpdate, mapPermissionTypeName_Id, permissionTypeName, contactId, accountId, fundId, avId); // modified by Siddhant Tyagi
                                                       } else if (mapPermissionType_Permissions.get(permissionTypeName) != null && mapPermissionType_Permissions.get(permissionTypeName).get(contactId + '|' + fundId + '|' + avId) != null) {
                                                           newPermission.CT_PE__Active__c = false;
                                                           newPermission.CT_PE__Status__c = 'Inactive';
                                                           newPermission.CT_PE__Alert_Status__c = 'Inactive';
                                                           lstPermissionsToInsert.add(newPermission);
                                                           
                                                           // modified by Siddhant Tyagi
                                                           handlePARRemoval(mapPARByKey, mapPARsToUpdate, mapPermissionTypeName_Id, permissionTypeName, contactId, accountId, fundId, avId); // modified by Siddhant Tyagi
                                                       }
                                                       setDuplicateValues.add(key);
                                                       system.debug('newPermission: ' + newPermission);
                                                   }
                                               }
                                               
                                               
                                               // FECS-10492
                                               // Doesn't seem like this code can be hit.  Removed to Increase Test Coverage
                                               /*else if (mapPermissionType_Permissions.get(permissionTypeName) != null && mapPermissionType_Permissions.get(permissionTypeName).get(contactId + '|' + fundId + '|' + avId) != null) {


CT_PE__Permission__c newPermission = new CT_PE__Permission__c(
Id = mapPermissionType_Permissions.get(permissionTypeName).get(contactId + '|' + fundId + '|' + avId),
CT_PE__Active__c = false
);
lstPermissionsToInsert.add(newPermission);
system.debug('newPermission: ' + newPermission);
}*/
                                           }
    
    // modified by Siddhant Tyagi
    private static void handlePARRemoval(Map<String, List<Permission_Approval_Request__c>> mapPARByKey, Map<Id, Permission_Approval_Request__c> mapPARsToUpdate, Map<String, CT_PE__Permission_Type__c> mapPermissionTypeName_Id, String permissionTypeName, Id contactId, Id accountId, Id fundId, Id avId) { // modified by Siddhant Tyagi
        if (mapPARByKey == null || mapPARsToUpdate == null || mapPermissionTypeName_Id == null || permissionTypeName == null) return;
        String migrationId = mapPermissionTypeName_Id.get(permissionTypeName).Migration_Id__c; 
        system.debug('---HandlePARRemoval---');
        if (String.isBlank(migrationId)) return; 
        String parKey = String.valueOf(contactId) + '|' + String.valueOf(fundId) + '|' + String.valueOf(avId);
        List<Permission_Approval_Request__c> matchingPARs = mapPARByKey.get(parKey); 
        if (matchingPARs == null) return; 
        for (Permission_Approval_Request__c par : matchingPARs) { 
            if (String.isNotBlank(par.Permission_Migration_ID__c)) { 
                List<String> tokens = new List<String>(); 
                for (String t : par.Permission_Migration_ID__c.split(',')) { 
                    if (String.isNotBlank(t)) tokens.add(t.trim()); 
                } 
                Boolean removed = false;
                if (tokens.contains(migrationId)) {
                    tokens.remove(tokens.indexOf(migrationId));
                    removed = true;
                }
                if (removed) { 
                    String newCsv = tokens.isEmpty() ? null : String.join(tokens, ','); 
                    par.Permission_Migration_ID__c = newCsv; 
                    if (newCsv == null) par.Status__c = 'Auto Approved';
                    mapPARsToUpdate.put(par.Id, par); 
                } 
            } 
        } 
    } 
    
    // If ba has no Issues, return True
    private boolean noIssues(Id baId) {
        if (mapBulkAction_Errors.get(baId) == null) {
            return true;
        }
        return false;
    }
    
    
}