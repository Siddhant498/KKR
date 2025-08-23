public class PermissionLoadingAction_Controller {
    private static final String PTA_PORTALONLY = 'Portal Only';
    private static final String PTA_PORTALMAILING = 'Portal + Mailing';

    public PermissionLoadingAction_Controller() {
    }

    @AuraEnabled
    public static Map<String,String> saveBulkActionPermission(List<Id> fileIds) {
        map<String, Bulk_Action_Permission_Upload_Column__mdt> mapBulkActionMaps = new Map<String, Bulk_Action_Permission_Upload_Column__mdt>();
        Map<String, CT_PE__Permission_Type__c> mapLabel_PermissionType = new Map<String, CT_PE__Permission_Type__c>();
        List<String> lstBulkActionFields = new List<String>();
        for (Bulk_Action_Permission_Upload_Column__mdt bulkActionMap : [select Id, Label, Field__c, Required__c, Required_If_Blank__c from Bulk_Action_Permission_Upload_Column__mdt]) {
            mapBulkActionMaps.put(bulkActionMap.Label.toLowerCase(), bulkActionMap);
        }
        system.debug(fileIds);

        for (CT_PE__Permission_Type__c permissionType : [select Id, Permission_Upload_Column_Header__c, Permission_Upload_Field__c, Type__c from CT_PE__Permission_Type__c where Permission_Upload_Column_Header__c != null and Permission_Upload_Field__c != null]) {
            lstBulkActionFields.add(permissionType.Permission_Upload_Field__c);
            mapLabel_PermissionType.put(permissionType.Permission_Upload_Column_Header__c.toLowerCase(), permissionType);
        }
        system.debug('mapLabel_PermissionType.keyset: ' + mapLabel_PermissionType.keySet());
        system.debug('mapLabel_PermissionType.values: ' + mapLabel_PermissionType.values());

        Map<Id, ContentVersion> mapDocument_Version = new Map<Id, ContentVersion>();
        for (ContentVersion cv : [select Id, ContentDocumentId, VersionData from ContentVersion where ContentDocumentId in :fileIds]) {
            mapDocument_Version.put(cv.ContentDocumentId, cv);
        }

        Map<Id, Bulk_Action__c> mapFile_BulkActionsToInsert = new Map<Id, Bulk_Action__c>();
        List<Map<String, String>> lstMapLabel_Value = new List<Map<String, String>>();
        for (Id fileId : fileIds) {
            ContentVersion cv = mapDocument_Version.get(fileId);
            String s = cv.VersionData.toString();
            List<String> lstFileRows = s.split('\n');
            List<String> lstLabels = lstFileRows[3].split(',');

            Map<Integer, String> mapOrder_Label = new Map<Integer, String>();
            for (Integer i=0; i<lstLabels.size(); i++) {
                mapOrder_Label.put(i, lstLabels.get(i));
            }

            List<String> lstRows = new List<String>();
            Integer fileRowNumber = 0;
            for (String fileRow : lstFileRows) {
                if (fileRowNumber > 3) {
                    lstRows.add(fileRow);
                    List<String> lstValues = fileRow.split(',');
                    Map<String, String> mapLabel_Value = new Map<String, String>();
                    for (Integer i=0; i < lstValues.size(); i++) {
                        mapLabel_Value.put(mapOrder_Label.get(i), lstValues.get(i).trim());
                    }
                    lstMapLabel_Value.add(mapLabel_Value);
                }
                fileRowNumber++;
            }

            mapFile_BulkActionsToInsert.put(fileId, new Bulk_Action__c(Type__c='Permission Upload'));
        }

        insert mapFile_BulkActionsToInsert.values();

        List<ContentDocumentLink> lstContentDocumentLinksToInsert = new List<ContentDocumentLink>();
        for (Id fileId : fileIds) {
            lstContentDocumentLinksToInsert.add(new ContentDocumentLink(ContentDocumentId=fileId, LinkedEntityId=mapFile_BulkActionsToInsert.get(fileId).Id));
        }

        insert lstContentDocumentLinksToInsert;

        Integer missingRowCount = 0;
        List<Bulk_Action_Permission_Upload_Item__c> lstBapuiToInsert = new List<Bulk_Action_Permission_Upload_Item__c>();
        for (Id fileId : fileIds) {
            Bulk_Action__c bulkAction = mapFile_BulkActionsToInsert.get(fileId);
            for (Map<String, String> rowMap : lstMapLabel_Value) {
                if (rowMap != null) {
                    Bulk_Action_Permission_Upload_Item__c bapui = new Bulk_Action_Permission_Upload_Item__c(Bulk_Action__c = bulkAction.Id);
                    Boolean missingFields = false;
                    String permissionsToApply = '';
                    for (String strLabel : rowMap.keySet()) {
                        if (mapBulkActionMaps.get(strLabel.toLowerCase()) != null) {
                            if (mapBulkActionMaps.get(strLabel.toLowerCase()).Required__c && String.isBlank(rowMap.get(strLabel))) {
                                missingFields = true;
                            } else {
                                bapui.put(mapBulkActionMaps.get(strLabel.toLowerCase()).Field__c, rowMap.get(strLabel));
                                if (strLabel.equalsIgnoreCase('Permissions To Apply')) {
                                    permissionsToApply = rowMap.get(strLabel);
                                }
                            }
                        }
                    }
                    for(String strLabel : rowMap.keySet()) {
                        if(mapBulkActionMaps.get(strLabel.toLowerCase()) != null &&
                                String.isNotBlank(mapBulkActionMaps.get(strLabel.toLowerCase()).Required_If_Blank__c) &&
                                String.isBlank(rowMap.get(strLabel)) &&
                                String.isBlank((String)bapui.get(mapBulkActionMaps.get(strLabel.toLowerCase()).Required_If_Blank__c))) {
                            missingFields = true;
                        }
                    }
                    if(String.isBlank(bapui.Contact_ID__c) && String.isBlank(bapui.Portal_Email__c)) {
                        missingFields = true;
                    }
                    for (String strLabel : rowMap.keySet()) {
                        if (mapBulkActionMaps.get(strLabel.toLowerCase()) == null) {
                            system.debug('strLabel.toLowerCase(): ' + strLabel.toLowerCase());
                            CT_PE__Permission_Type__c permissionType = mapLabel_PermissionType.get(strLabel.toLowerCase().trim());
                            system.debug('permissionType: ' + permissionType);
                            if (permissionType != null) {
                                if (permissionsToApply.equalsIgnoreCase(PTA_PORTALONLY)) {
                                    if (rowMap.get(strLabel).equalsIgnoreCase('x')) {
                                        bapui.put(permissionType.Permission_Upload_Field__c, 'P');
                                    }
                                } else if (permissionsToApply.equalsIgnoreCase(PTA_PORTALMAILING)) {
                                    if (rowMap.get(strLabel).equalsIgnoreCase('x') && (permissionType.Type__c.equalsIgnoreCase('Document') || permissionType.Type__c.equalsIgnoreCase('Mailing'))) {
                                        bapui.put(permissionType.Permission_Upload_Field__c, 'P+M');
                                    } else if (rowMap.get(strLabel).equalsIgnoreCase('x') && permissionType.Type__c.equalsIgnoreCase('Role')) {
                                        bapui.put(permissionType.Permission_Upload_Field__c, 'M');
                                    } else if (!rowMap.get(strLabel).equalsIgnoreCase('x') && (permissionType.Type__c.equalsIgnoreCase('Document') || permissionType.Type__c.equalsIgnoreCase('Mailing')) &&
                                            (!strLabel.equalsIgnoreCase('KKR Internal') && !strLabel.equalsIgnoreCase('Read Only Document Types'))) {
                                        bapui.put(permissionType.Permission_Upload_Field__c, 'P');
                                    }
                                }
                            }
                        }
                    }
                    lstBapuiToInsert.add(bapui);
                    if (missingFields) {
                        missingRowCount++;
                    }
                }
            }
        }
        insert lstBapuiToInsert;

        List<Id> lstBulkActionIds = new List<Id>();
        for (Id fileId : fileIds) {
            lstBulkActionIds.add(mapFile_BulkActionsToInsert.get(fileId).Id);
        }

        Map<String,String> response = new Map<String,String>();
        response.put('rowCount', JSON.serialize(lstBapuiToInsert.size()));
        response.put('missingRowCount', JSON.serialize(missingRowCount));
        response.put('bulkActionIds', JSON.serialize(lstBulkActionIds));


        /*List<String> lstReturnStrings = new List<String>();
        for (Id fileId : fileIds) {
            String returnString = rowCount + ' rows were loaded';
            if (missingRowCount > 0) {
                returnString += ' and ' + missingRowCount + ' rows were omitted because they were missing mandatory fields';
            }
            returnString += ': <a href="' + mapFile_BulkActionsToInsert.get(fileId).Id + '" >Link</a>';
            lstReturnStrings.add(returnString);
        }*/
        return response;
    }
}