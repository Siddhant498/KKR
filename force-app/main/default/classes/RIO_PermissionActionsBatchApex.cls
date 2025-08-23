@JsonAccess(serializable='always' deserializable='always')
global class RIO_PermissionActionsBatchApex extends CT_PE.BatchApex_Base_Job {
    private static String NAMESPACE = '';
    Set<Id> setBulkActionsWithErrors = new Set<Id>();
    List<RIO_Permission_Action__c> lstBulkActions;
    
    global override Database.QueryLocator start(Database.BatchableContext BC){
        Set<Id> permActionIds = new Set<Id>();
        // #1 Getting RIO Action By Status
        lstBulkActions =  RIO_InternalPermissionsService.GetAllRIOPermissionActionsByStatus('Submitted','Permission');
        System.debug('Priya :: lstBulkActions :' + lstBulkActions);
        for (RIO_Permission_Action__c permAc : lstBulkActions) {
            permActionIds.add(permAc.Id);
        }
        
        // permActionIds.add('a5y7j00000063x0AAA');
        
        String strQuery = 'SELECT Id, RIO_Permission_Action__c, RIO_Permission_Action__r.Filter_Criteria__c, Source_Field__c, Source_Value__c, Type__c , ';
        strQuery = strQuery +  ' Permission_Key_Fields__c, Permission_Key_Values__c, Completed__c  ';
        strQuery = strQuery +  ' FROM RIO_Permission_Action_Item__c ';
        strQuery = strQuery +  ' WHERE RIO_Permission_Action__c in :permActionIds AND Completed__c = FALSE AND Type__c = \'Delete\''; // ORDER BY CT_PE__Order__c';
        system.debug('Priya :: strQuery' +strQuery);
        return Database.getQueryLocator(strQuery);
    }
    
    global override void execute(Database.BatchableContext BC, List<sObject> scope) {
        List<RIO_Permission_Action_Item__c> records = (List<RIO_Permission_Action_Item__c>)scope;
        if(records.isEmpty()) {
            return;
        }
        else {
            System.debug('Priya records count check :: ' + records.size());
            Map<String, Set<String>> mapSourceField_SourceValues = new Map<String, Set<String>>();
            Map<Id, Map<String, Id>> mapBulkActionId_MapUniqueKeyFieldsValues = new Map<Id, Map<String, Id>>();
            Map<Id, List<RIO_Permission_Action_Item__c>> mapBulkActionId_BulkActionItemsDELETE = new Map<Id, List<RIO_Permission_Action_Item__c>>();
            Set<String> setFilters = new Set<String>();
            Set<String> setTargetIds = new Set<String>();
            
            for (RIO_Permission_Action_Item__c bai :  records) {
                if (bai.Source_Field__c  != null) {
                    if (mapSourceField_SourceValues.get(bai.Source_Field__c ) == null) {
                        mapSourceField_SourceValues.put(bai.Source_Field__c , new Set<String>());
                    }
                    mapSourceField_SourceValues.get(bai.Source_Field__c ).add(bai.Source_Value__c);
                }
                
                if (mapBulkActionId_MapUniqueKeyFieldsValues.get(bai.Id) == null) {
                    mapBulkActionId_MapUniqueKeyFieldsValues.put(bai.Id, new Map<String, Id>());
                }
                
                // System.debug('Priya mapBulkActionId_MapUniqueKeyFieldsValues :: ' + mapBulkActionId_MapUniqueKeyFieldsValues);
                
                if (String.isNotBlank(bai.Permission_Key_Fields__c) && String.isNotBlank(bai.Permission_Key_Values__c)) {
                    List<String> lstUniqueFields = bai.Permission_Key_Fields__c.split(';', -1);
                    List<String> lstUniqueValues = bai.Permission_Key_Values__c.split(';', -1);
                    
                    for (Integer i=0; i < lstUniqueFields.size(); i++) {
                        Id uniqueValue = lstUniqueValues.get(i) == '' ? null : Id.valueOf(lstUniqueValues.get(i));
						
                        // check If the map contains same key or not
                        // if(!mapBulkActionId_MapUniqueKeyFieldsValues.containsKey(lstUniqueFields.get(i))) {
                            mapBulkActionId_MapUniqueKeyFieldsValues.get(bai.Id).put(lstUniqueFields.get(i), uniqueValue); 
                        // }
                    }
                }                
                System.debug('Priya :: Checking Here...');

                // #1 Getting RIO Permissions with ActionsItems
                mapBulkActionId_BulkActionItemsDELETE = RIO_InternalPermissionsService.GetMapRioPermissionActionWithItems(records);
                
                System.debug('Priya :: mapBulkActionId_BulkActionItemsDELETE ' + mapBulkActionId_BulkActionItemsDELETE.size());
                
                if (bai.RIO_Permission_Action__r.Filter_Criteria__c != null) {
                    setFilters.add('(' + bai.RIO_Permission_Action__r.Filter_Criteria__c + ')');
                }
                setTargetIds.add(bai.Source_Value__c);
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
                        if (mapBulkActionId_MapUniqueKeyFieldsValues.get(bulkActionId).get(uniqueField) == null) {
                            lstTempString.add(uniqueField + '=null');
                        } else {
                            lstTempString.add(uniqueField + '=\'' + mapBulkActionId_MapUniqueKeyFieldsValues.get(bulkActionId).get(uniqueField) + '\'');
                        }
                    }
                    if (lstTempString.size() > 0) {
                        setUniqueFilter.add('(' + String.join(lstTempString, ' and ') + ')');
                    }
                }
                List<String> lstUniqueFilter = new List<String>(setUniqueFilter);
                if (lstUniqueFilter.size() > 0) {
                    strFilter += ' and (' + String.join(lstUniqueFilter, ' or ') + ')';
                }
            }
            
            // #1 Getting Permissions based on filter query.
            System.debug('Priya :: Checking Error');
            Map<Id, List<CT_PE__Permission__c>> mapContact_Permissions = RIO_InternalPermissionsService.GetPEPermissions(strFilter);
            
            // #1 Updating CT_PE Permission Records along with Delete Bulk Action Items.
            setBulkActionsWithErrors =  RIO_InternalPermissionsService.UpdateContactPermissions( mapBulkActionId_BulkActionItemsDELETE
                                                                                                , mapContact_Permissions
                                                                                                ,setBulkActionsWithErrors
                                                                                                , mapBulkActionId_MapUniqueKeyFieldsValues);
        }
    }      
    global override void finish(Database.BatchableContext bc) {
        // Updating Bulk Items
        System.debug('Priya :: Finish :: lstBulkActions :' + lstBulkActions);

        RIO_InternalPermissionsService.UpdateRIOBulkActions(lstBulkActions, setBulkActionsWithErrors); 
    }
}