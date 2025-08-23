public class BulkAction_Handler {

    private static Set<String> SET_PERMISSION_JOB_TYPES = new Set<String>{
            'Permission Upload', 'Contact Permission Clone', 'Investor Permission Clone'
    };

    /*public void generatePermissions(Map<Id, Bulk_Action__c> mapOld, List<Bulk_Action__c> lstBulkActions) {
        Boolean fireBatch = false;
        for (Bulk_Action__c bulkAction : lstBulkActions) {
            if (bulkAction.Status__c == 'Submitted' && SET_PERMISSION_JOB_TYPES.contains(bulkAction.Type__c) && mapOld != null && bulkAction.Status__c != mapOld.get(bulkAction.Id).Status__c) {
                fireBatch = true;
            }
        }

        if (fireBatch) {
            database.executeBatch(new BatchApex_BulkPermissions_Job(), 50);
        }
    }*/

    //FECS-4483
    public void populateIssues(List<Bulk_Action__c> lstBulkActions) {
        Set<Id> setBulkActionIds = new Set<Id>();
        for (Bulk_Action__c ba : lstBulkActions) {
            setBulkActionIds.add(ba.Id);
        }

        Map<Id, List<String>> mapBulkActionId_ListContactIssues = new Map<Id, List<String>>();
        Map<Id, Set<String>> mapBulkActionId_SetContactIssues = new Map<Id, Set<String>>();
        Map<Id, List<String>> mapBulkActionId_ListPermissionIssues = new Map<Id, List<String>>();
        Map<Id, Set<String>> mapBulkActionId_SetPermissionIssues = new Map<Id, Set<String>>();
        Set<Id> setBulkActionsWithDuplicateContacts = new Set<Id>();
        for (Bulk_Action__c ba : [SELECT Id, (SELECT Id, Bulk_Action__c, Issues__c, Final_Portal_Email__c FROM Bulk_Action_Contact_Upload_Items__r ),
            (SELECT Id, Bulk_Action__c, Issues__c FROM Bulk_Action_Permission_Upload_Items__r) FROM Bulk_Action__c WHERE Id IN :setBulkActionIds]) {
            if (ba.Bulk_Action_Contact_Upload_Items__r != null && ba.Bulk_Action_Contact_Upload_Items__r.size() > 0) {
                if (mapBulkActionId_ListContactIssues.get(ba.Id) == null) {
                    mapBulkActionId_ListContactIssues.put(ba.Id, new List<String>());
                }
                if (mapBulkActionId_SetContactIssues.get(ba.Id) == null) {
                    mapBulkActionId_SetContactIssues.put(ba.Id, new Set<String>());
                }

                // PO 2/11/2025 - FECS-11313: Added code to check checkbox if duplicate BACUI by Portal Email
                Set<String> setBACUIPortalEmails = new Set<String>();
                for (Bulk_Action_Contact_Upload_Item__c bacui : ba.Bulk_Action_Contact_Upload_Items__r) {
                    if (String.isNotBlank(bacui.Issues__c)) {
                        for (String issue : CT_UI.Common_Type.convertDelimitedStringToTrimmedList(bacui.Issues__c, ';')) {
                            if (mapBulkActionId_SetContactIssues.get(bacui.Bulk_Action__c).add(issue)) {
                                mapBulkActionId_ListContactIssues.get(bacui.Bulk_Action__c).add(issue);
                            }
                        }
                    }

                    if (setBACUIPortalEmails.contains(bacui.Final_Portal_Email__c)) {
                        setBulkActionsWithDuplicateContacts.add(ba.Id);
                        
                        if (mapBulkActionId_SetContactIssues.get(bacui.Bulk_Action__c).add('Duplicate Contacts')) {
                            mapBulkActionId_ListContactIssues.get(bacui.Bulk_Action__c).add('*Duplicate Contacts');
                        }
                    } else {
                        setBACUIPortalEmails.add(bacui.Final_Portal_Email__c);
                    }
                }
            }
            if (ba.Bulk_Action_Permission_Upload_Items__r != null && ba.Bulk_Action_Permission_Upload_Items__r.size() > 0) {
                if (mapBulkActionId_ListPermissionIssues.get(ba.Id) == null) {
                    mapBulkActionId_ListPermissionIssues.put(ba.Id, new List<String>());
                }
                if (mapBulkActionId_SetPermissionIssues.get(ba.Id) == null) {
                    mapBulkActionId_SetPermissionIssues.put(ba.Id, new Set<String>());
                }
                for (Bulk_Action_Permission_Upload_Item__c bapui : ba.Bulk_Action_Permission_Upload_Items__r) {
                    if (String.isNotBlank(bapui.Issues__c)) {
                        for (String issue : CT_UI.Common_Type.convertDelimitedStringToTrimmedList(bapui.Issues__c, ';')) {
                            if (mapBulkActionId_SetPermissionIssues.get(bapui.Bulk_Action__c).add(issue)) {
                                mapBulkActionId_ListPermissionIssues.get(bapui.Bulk_Action__c).add(issue);
                            }
                        }
                    }
                }
            }
        }


        for (Bulk_Action__c ba : lstBulkActions) {
            ba.Contact_Issues__c = null;
            ba.Permission_Issues__c = null;
            ba.No_Issues__c = true;
            if (mapBulkActionId_ListContactIssues.get(ba.Id) != null) {
                ba.Contact_Issues__c = String.join(mapBulkActionId_ListContactIssues.get(ba.Id), '; ');

                if (ba.Contact_Issues__c != null && ba.Contact_Issues__c.contains('*')) {
                    ba.No_Issues__c = false;
                }
            }
            List<String> lstPermissionIssues = mapBulkActionId_ListPermissionIssues.get(ba.Id);
            if (lstPermissionIssues != null) {
                ba.Permission_Issues__c = String.join(lstPermissionIssues, '; ');
                for (String issue : lstPermissionIssues) {
                    if (String.isNotBlank(issue) && issue != 'Missing 2+ Wire Instructions') {
                        ba.No_Issues__c = false;
                    }
                }
            }

            // FECS-11313
            ba.Duplicate_Contacts_Flag__c = FALSE;
            if (ba.Id != null && setBulkActionsWithDuplicateContacts.contains(ba.Id)) {
                ba.Duplicate_Contacts_Flag__c = TRUE;
            }
        }
    }

    public void populateRelatedHoldingFields(Map<Id, Bulk_Action__c> mapOld, List<Bulk_Action__c> lstBulkActions) {
        Map<String, List<Bulk_Action__c>> mapAppianId_BulkActions = new Map<String, List<Bulk_Action__c>>();
        Set<Id> setBulkActionIds = new Set<Id>();
        for (Bulk_Action__c bulkAction : lstBulkActions) {
            if (bulkAction.Appian_Fundtracker_ID__c != null && (mapOld == null || mapOld.get(bulkAction.Id) == null || bulkAction.Appian_Fundtracker_ID__c != mapOld.get(bulkAction.Id).Appian_Fundtracker_ID__c)) {
                if (mapAppianId_BulkActions.get(bulkAction.Appian_Fundtracker_ID__c) == null) {
                    mapAppianId_BulkActions.put(bulkAction.Appian_Fundtracker_ID__c, new List<Bulk_Action__c>());
                }
                mapAppianId_BulkActions.get(bulkAction.Appian_Fundtracker_ID__c).add(bulkAction);
            }
            if (bulkAction.Id != null) {
                setBulkActionIds.add(bulkAction.Id);
            }
        }

        Map<String, CT_PE__Finaccount_Transaction__c> mapAppianId_RelatedHolding = new Map<String, CT_PE__Finaccount_Transaction__c>();
        for (CT_PE__Finaccount_Transaction__c relatedHolding : [select Id, Appian_ID__c, Investor_Shadow_Lookup__c, Fund_Shadow_Lookup__c,
                Company_Shadow_Lookup__c, Product_Shadow_Lookup__c from CT_PE__Finaccount_Transaction__c where Appian_ID__c in :mapAppianId_BulkActions.keySet()]) {
            mapAppianId_RelatedHolding.put(relatedHolding.Appian_ID__c, relatedHolding);
        }

        Map<Id, Boolean> mapBulkAction_NeedsPermissionCreation = new Map<Id, Boolean>();
        if (setBulkActionIds.size() > 0) {
            for (Bulk_Action_Permission_Upload_Item__c bapui : [select Id, Bulk_Action__c, Permission_Created__c from Bulk_Action_Permission_Upload_Item__c where Bulk_Action__c in :setBulkActionIds]) {
                if (mapBulkAction_NeedsPermissionCreation.get(bapui.Bulk_Action__c) != false) {
                    mapBulkAction_NeedsPermissionCreation.put(bapui.Bulk_Action__c, bapui.Permission_Created__c);
                }
            }
        }

        for (Bulk_Action__c bulkAction : lstBulkActions) {
            if (bulkAction.Appian_Fundtracker_ID__c != null) {
                CT_PE__Finaccount_Transaction__c relatedHolding = mapAppianId_RelatedHolding.get(bulkAction.Appian_Fundtracker_ID__c);
                if (relatedHolding != null) {
                    bulkAction.Related_Holding__c = relatedHolding.Id;
                    bulkAction.Holding_Investor__c = relatedHolding.Investor_Shadow_Lookup__c;
                    bulkAction.Holding_Fund__c = relatedHolding.Fund_Shadow_Lookup__c;
                    bulkAction.Holding_Company__c = relatedHolding.Company_Shadow_Lookup__c;
                    bulkAction.Holding_Product__c = relatedHolding.Product_Shadow_Lookup__c;
                }
            }

            if (bulkAction.Id != null && mapBulkAction_NeedsPermissionCreation.get(bulkAction.Id) != null) {
                bulkAction.Needs_Permission_Creation__c = !mapBulkAction_NeedsPermissionCreation.get(bulkAction.Id);
            } else {
                bulkAction.Needs_Permission_Creation__c = false;
            }

            // RIO-20: If Status is Completed and one of the checkboxes is still checked, mark Status as Error
            if (String.isNotBlank(bulkAction.Status__c) && bulkAction.Status__c.equalsIgnoreCase('Completed') && (bulkAction.Needs_Contact_Creation__c || bulkAction.Needs_Permission_Creation__c)) {
                bulkAction.Status__c = 'Pending RIO Support';
            }
        }
    }

    public void syncPermissionIssues(Map<Id, Bulk_Action__c> mapOld, List<Bulk_Action__c> lstBulkActions) {
        Set<Id> setUpdatedBulkActionIds = new Set<Id>();
        for (Bulk_Action__c ba : lstBulkActions) {
            if (mapOld != null && mapOld.get(ba.Id) != null) {
                Set<String> setOldPermissions = CT_UI.Common_Type.convertDelimitedStringToTrimmedSet(mapOld.get(ba.Id).Missing_Permissions__c, ';');
                Set<String> setNewPermissions = CT_UI.Common_Type.convertDelimitedStringToTrimmedSet(ba.Missing_Permissions__c, ';');

                system.debug('setOldPermissions: ' + setOldPermissions);
                system.debug('setNewPermissions: ' + setNewPermissions);
                if (!setOldPermissions.containsAll(setNewPermissions) || !setNewPermissions.containsAll(setOldPermissions)) {
                    setUpdatedBulkActionIds.add(ba.Id);
                }
            }
        }

        if (setUpdatedBulkActionIds.size() > 0) {
            List<Bulk_Action_Permission_Upload_Item__c> lstBAPUIs = [SELECT Id from Bulk_Action_Permission_Upload_Item__c where Bulk_Action__c in :setUpdatedBulkActionIds];
            if (lstBAPUIs.size() > 0) {
                update lstBAPUIs;
            }
        }
    }
}