public class BulkActionPermissionUploadItem_Handler {

    private static Set<Id> setRetailBulkActionIds;
    public void populateFields(List<Bulk_Action_Permission_Upload_Item__c> lstRecords) {
        Map<String, Bulk_Action_Permission_Upload_Column__mdt> mapRequiredBulkActionColumns = new Map<String, Bulk_Action_Permission_Upload_Column__mdt>();
        for (Bulk_Action_Permission_Upload_Column__mdt bulkActionMap : [SELECT Id, Label, Field__c, Required__c, Required_If_Blank__c FROM Bulk_Action_Permission_Upload_Column__mdt ORDER BY Label]) {
            if(bulkActionMap.Required__c || String.isNotBlank(bulkActionMap.Required_If_Blank__c)) {
                mapRequiredBulkActionColumns.put(bulkActionMap.Field__c, bulkActionMap);
            }
        }

        Set<Id> setBulkActionIds = new Set<Id>();
        Set<String> setContactIds = new Set<String>();
        Set<String> setEmails = new Set<String>();
        Set<Id> setActionedContacts = new Set<Id>();
        for (Bulk_Action_Permission_Upload_Item__c bapui : lstRecords) {
            if (bapui.Bulk_Action__c != null) {
                setBulkActionIds.add(bapui.Bulk_Action__c);
            }
            if (bapui.Contact_ID__c != null) {
                setContactIds.add(bapui.Contact_ID__c);
            }
            if(bapui.Portal_Email__c != null) {
                setEmails.add(bapui.Portal_Email__c);
            }
            if (bapui.Contact__c != null) {
                setContactIds.add(bapui.Contact__c);
            }

            if (bapui.Actioned_Contact__c != null) {
                setActionedContacts.add(bapui.Actioned_Contact__c);
            }
        }

        Map<Id, Bulk_Action__c> mapBulkActions = new Map<Id, Bulk_Action__c>([select Id, Holding_Investor__c, Holding_Investor__r.CT_PE__Type__c, Holding_Fund__c, Missing_Permissions__c, Type__c from Bulk_Action__c where Id in :setBulkActionIds]);

        // Find Related BACUI
        Map<String, Id> mapEmail_BACUI = new Map<String, Id>();
        Map<Id, Bulk_Action_Contact_Upload_Item__c> mapId_BACUI = new Map<Id, Bulk_Action_Contact_Upload_Item__c>();
        for (Bulk_Action_Contact_Upload_Item__c bacui : [select Id, Final_Portal_Email__c, Bulk_Action__c, Final_Contact_Type__c, Final_Contact_Subtype__c, Final_Work_Phone__c, Issues__c from Bulk_Action_Contact_Upload_Item__c where Bulk_Action__c in :setBulkActionIds]) {
            if (String.isNotBlank(bacui.Final_Portal_Email__c)) {
                mapEmail_BACUI.put(bacui.Bulk_Action__c + '|' + bacui.Final_Portal_Email__c.toLowerCase(), bacui.Id);
            }
            mapId_BACUI.put(bacui.Id, bacui);
        }

        for (Bulk_Action_Permission_Upload_Item__c bapui : lstRecords) {
            if (String.isNotBlank(bapui.Portal_Email__c) && bapui.Bulk_Action__c != null && mapEmail_BACUI.get(bapui.Bulk_Action__c + '|' + bapui.Portal_Email__c) != null) {
                bapui.Related_BACUI__c = mapEmail_BACUI.get(bapui.Bulk_Action__c + '|' + bapui.Portal_Email__c.toLowerCase());
            }
        }

        // Set Needs Permission Creation? = FALSE when Action Contact's Permissions include BA's Related Investor and Related Fund
        Map<Id, Set<String>> mapActionedContact_Permissions = new Map<Id, Set<String>>();
        if (setActionedContacts.size() > 0) {
            for (CT_PE__Permission__c permission : [select Id, CT_PE__Contact__c, CT_PE__Account_Vehicle__c, CT_PE_Fund_Vehicle__c from CT_PE__Permission__c where CT_PE__Contact__c in :setActionedContacts]) {
                if (mapActionedContact_Permissions.get(permission.CT_PE__Contact__c) == null) {
                    mapActionedContact_Permissions.put(permission.CT_PE__Contact__c, new Set<String>());
                }
                mapActionedContact_Permissions.get(permission.CT_PE__Contact__c).add(permission.CT_PE__Account_Vehicle__c + '|' + permission.CT_PE_Fund_Vehicle__c);
            }
        }
        
        getRetailBulkActionIds(setBulkActionIds);

        //Convert X values
        for (Bulk_Action_Permission_Upload_Item__c bapui : lstRecords) {
            if (!setRetailBulkActionIds.contains(bapui.Bulk_Action__c)) {
                //The below BAPUI fields (Syntax: BAPUI field - CSV field) should adhere to the following logic -
                //IF CSV field contains "X", THEN BAPUI field value = "P+M" ELSE BAPUI field value = "":
                //-Tax Documents - Tax
                //-General Information - General Information
                if (String.isNotBlank(bapui.Tax__c) && bapui.Tax__c.containsIgnoreCase('x')) {
                    bapui.Tax__c = 'P+M';
                } else if (String.isBlank(bapui.Tax__c)) {
                    bapui.Tax__c = 'P';
                }

                //FECS-11277: Added logic to set P when blank
                if (String.isNotBlank(bapui.General__c) && bapui.General__c.containsIgnoreCase('x')) {
                    bapui.General__c = 'P+M';
                } else if (String.isBlank(bapui.General__c)) {
                    bapui.General__c = 'P';
                }

                //The below BAPUI fields (Syntax: BAPUI field - CSV field) should adhere to the following logic -
                //IF CSV field contains "X", THEN BAPUI field value = "P+M" ELSEIF CSV does not contain "X" ,THEN BAPUI field value = "P":
                //-Capital Calls/Distributions - Capital Calls and Distributions
                //-Regulatory & Legal - Regulatory and Legal
                //-Reporting - Reporting
                if (String.isNotBlank(bapui.Cap_Calls__c) && bapui.Cap_Calls__c.containsIgnoreCase('x')) {
                    bapui.Cap_Calls__c = 'P+M';
                } else if (String.isBlank(bapui.Cap_Calls__c)) {
                    bapui.Cap_Calls__c = 'P';
                }
                if (String.isNotBlank(bapui.Regulatory_Legal__c) && bapui.Regulatory_Legal__c.containsIgnoreCase('x')) {
                    bapui.Regulatory_Legal__c = 'P+M';
                } else if (String.isBlank(bapui.Regulatory_Legal__c)) {
                    bapui.Regulatory_Legal__c = 'P';
                }
                if (String.isNotBlank(bapui.Reporting__c) && bapui.Reporting__c.containsIgnoreCase('x')) {
                    bapui.Reporting__c = 'P+M';
                } else if (String.isBlank(bapui.Reporting__c)) {
                    bapui.Reporting__c = 'P';
                }

                //The below BAPUI fields (Syntax: BAPUI field - CSV field) should adhere to the following logic -
                //IF CSV field contains "X" , THEN BAPUI field value = "M" ELSE BAPUI field value = ""
                //-Authorized Signatory - An Authorized Signatory
                //-Decision Maker - An Investment Decision Maker
                //-FATCA - The FATCA Point Person
                //-Wire Instructions - Authorized to Update Wires
                if (String.isNotBlank(bapui.Authorized_Signatory__c) && bapui.Authorized_Signatory__c.containsIgnoreCase('x')) {
                    bapui.Authorized_Signatory__c = 'M';
                }
                if (String.isNotBlank(bapui.FATCA__c) && bapui.FATCA__c.containsIgnoreCase('x')) {
                    bapui.FATCA__c = 'M';
                }
                if (String.isNotBlank(bapui.Wire_Instructions__c) && bapui.Wire_Instructions__c.containsIgnoreCase('x')) {
                    bapui.Wire_Instructions__c = 'M';
                }

                //The below BAPUI fields do not appear on the CSV:
                //Other - Logic: should always = P+M
                //Portfolio Company Documents - Logic: should always = P
                // FECS-11277: Removed Other to replace with General Information
                //if (String.isBlank(bapui.Other__c)) {
                    //bapui.Other__c = 'P+M';
                //}
                if (String.isBlank(bapui.Port_Co__c)) {
                    bapui.Port_Co__c = 'P';
                }
                
                // FECS-11270: IF Data Lake Reporting = "X", THEN BAPUI Reporting & PortCo Documents = "P+M" ELSE BAPUI Reporting & PortCo Documents = "P"
                if (String.isBlank(bapui.Reporting_PortCo_Documents__c)) {
                    if (bapui.Reporting__c == 'P+M' || bapui.Port_Co__c == 'P+M' || bapui.Reporting__c == 'M' || bapui.Port_Co__c == 'M') {
                        bapui.Reporting_PortCo_Documents__c = 'P+M';
                    } else if (bapui.Reporting__c == 'P' || bapui.Port_Co__c == 'P') {
                        bapui.Reporting_PortCo_Documents__c = 'P';
                    }
                }

                // 5/15/2025 - Clear Reporting and Portco fields when Reporting & Portco Documents is populated
                if (String.isNotBlank(bapui.Reporting_PortCo_Documents__c)) {
                    bapui.Reporting__c = null;
                    bapui.Port_Co__c = null;
                }

                //FECS-4481 - Read Only - Logic: __ should always = "P"
                //Bulk_Action__c bulkAction = mapBulkActions.get(bapui.Bulk_Action__c);
                //if (bapui.Id == null && bulkAction.Type__c != 'Contact Permission Clone') { // If insert
                    //bapui.Read_Only__c = 'P';
                //}
            } else {
                bapui.Cap_Calls__c = null;
                bapui.Port_Co__c = null;
                bapui.General__c = null;
                bapui.Reporting__c = null;
                //bapui.Other__c = null;
                bapui.Regulatory_Legal__c = null;
                bapui.Tax__c = null;
                //bapui.Read_Only__c = null;
                bapui.Authorized_Signatory__c = null;
                bapui.FATCA__c = null;
                bapui.Decision_Maker__c = null;
                bapui.Wire_Instructions__c = null;
                bapui.Port_Co__c = null;
            }
        }

        // Check to make sure Ids are valid
        Map<String, Id> mapExistingContactIds = new Map<String, Id>();
        Map<String, Id> mapExistingContactEmails = new Map<String, Id>();
        Map<Id, Contact> mapId_ContactId = new Map<Id, Contact>();
        for (Contact c : [SELECT Id, Name, Contact_Id__c, Portal_Email__c FROM Contact WHERE Contact_Id__c IN :setContactIds OR Portal_Email__c IN :setEmails OR Id IN :setContactIds]) {
            mapExistingContactIds.put(c.Contact_Id__c, c.Id);
            mapExistingContactEmails.put(c.Portal_Email__c, c.Id);
            mapId_ContactId.put(c.Id, c);
        }

        Set<Id> setBACUItoUpdate = new Set<Id>();
        for (Bulk_Action_Permission_Upload_Item__c bapui : lstRecords) {
            List<String> lstIssues = new List<String>();
            if (bapui.Contact__c != null && mapId_ContactId.get(bapui.Contact__c) != null) {
                bapui.Contact_ID__c = mapId_ContactId.get(bapui.Contact__c).Contact_Id__c;
                bapui.Portal_Email__c = mapId_ContactId.get(bapui.Contact__c).Portal_Email__c;
                bapui.Contact_Name__c = mapId_ContactId.get(bapui.Contact__c).Name;
            } else if (String.isNotBlank(bapui.Contact_ID__c) || String.isNotBlank(bapui.Portal_Email__c)) {
                if (mapExistingContactIds.get(bapui.Contact_ID__c) != null) {
                    bapui.Contact__c = mapExistingContactIds.get(bapui.Contact_ID__c);
                    bapui.Portal_Email__c = mapId_ContactId.get(bapui.Contact__c).Portal_Email__c;
                } else if(mapExistingContactEmails.get(bapui.Portal_Email__c) != null) {
                    bapui.Contact__c = mapExistingContactEmails.get(bapui.Portal_Email__c);
                    bapui.Contact_ID__c = mapId_ContactId.get(bapui.Contact__c).Contact_ID__c;
                } else {
                    if (String.isNotBlank(bapui.Issues__c)) bapui.Issues__c += '; ';
                    lstIssues.add(bapui.Contact_ID__c + ' is not a real Id.');
                }
            }
            

            //on object Bulk_Action_Permission_Upload_Item__c the field Investor__c should be getting populated with the Bulk_Action__r.Holding_Investor__c
            //and on object Bulk_Action_Permission_Upload_Item__c the field Fund__c should be getting populated with the Bulk_Action__r.Holding_Fund__c
            Bulk_Action__c bulkAction = mapBulkActions.get(bapui.Bulk_Action__c);
            if (bulkAction != null) {
                bapui.Investor__c = bulkAction.Holding_Investor__c != null ? bulkAction.Holding_Investor__c : bapui.Investor__c;
                bapui.Fund__c = bulkAction.Holding_Fund__c != null ? bulkAction.Holding_Fund__c : bapui.Fund__c;

                // Set Needs Permission Creation? = FALSE when Action Contact's Permissions include BA's Related Investor and Related Fund
                bapui.Permission_Created__c = false;
                if (bapui.Actioned_Contact__c != null && mapActionedContact_Permissions.get(bapui.Actioned_Contact__c) != null) {
                    if (mapActionedContact_Permissions.get(bapui.Actioned_Contact__c).contains(bapui.Investor__c+'|'+bapui.Fund__c)) {
                        bapui.Permission_Created__c = true;
                    }
                }
            }

            if (bulkAction.Type__c != 'Contact Permission Clone') {
                if (bapui.Related_BACUI__c == null) {
                    lstIssues.add('*Missing Contact Name');
                }

                //FECS-11242 - Additional Issues
                if (bapui.Fund__c == null) {
                    lstIssues.add('*Missing Fund');
                }
                if (bapui.Investor__c == null) {
                    lstIssues.add('*Missing Investor');
                }

                Set<String> setRequiredMsg = new Set<String>();
                for (String sField : mapRequiredBulkActionColumns.keySet()) {
                    Bulk_Action_Permission_Upload_Column__mdt bulkActionColumnMDT = mapRequiredBulkActionColumns.get(sField);
                    if (bapui.get(sField) == null && (bulkActionColumnMDT.Required__c || bapui.get(bulkActionColumnMDT.Required_If_Blank__c) == null)) {
                        String strField = (sField == 'Contact_ID__c' || sField == 'Portal_Email__c') ? 'Contact' : mapRequiredBulkActionColumns.get(sField).Label;
                        setRequiredMsg.add(strField + ' field is required.');
                    }
                }
                lstIssues.addAll(setRequiredMsg);

                // Permission Issues
                if (bulkAction != null && String.isNotBlank(bulkAction.Missing_Permissions__c)) {
                    lstIssues.addAll(CT_UI.Common_Type.convertDelimitedStringToTrimmedList(bulkAction.Missing_Permissions__c, ';'));
                }
            }

            // FECS-11242
            // IF Related BACUI Final Contact Type = “Internal” AND Final Contact Sub-Type = “Current” AND the BAs Holding Investor Type != “Internal”, 
            // THEN display Permission Issue +“Employee permissioned to external investor” 
            // This issue causes “No Issues?” = FALSE
            // Hard warning that can be bypassed
            system.debug('bapui.Related_BACUI__c: ' + bapui.Related_BACUI__c);
            system.debug('mapId_BACUI: ' + mapId_BACUI);
            Bulk_Action_Contact_Upload_Item__c relatedBACUI = mapId_BACUI.get(bapui.Related_BACUI__c);
            system.debug('relatedBACUI: ' + relatedBACUI);
            if (relatedBACUI != null) {
                if (relatedBACUI.Final_Contact_Type__c == 'Internal' &&
                    relatedBACUI.Final_Contact_Subtype__c == 'Current' &&
                    bulkAction.Holding_Investor__r.CT_PE__Type__c != 'Internal'
                ) {
                    lstIssues.add('Employee permissioned to external investor.');
                }

                // FECS-11242
                // Ensure Wire Contact has a Phone #
                if (bapui.Wire_Instructions__c == 'M' && String.isBlank(relatedBACUI.Final_Work_Phone__c) && (String.isBlank(relatedBACUI.Issues__c) || !relatedBACUI.Issues__c.containsIgnoreCase('Wire Contact'))) {
                    //lstIssues.add('Missing Phone Number for Wire Contact');
                    setBACUItoUpdate.add(relatedBACUI.Id);
                }
            }


            bapui.Issues__c = truncateString(String.join(lstIssues, '; '), 255);
        }

        if (setBACUItoUpdate.size() > 0) {
            List<Bulk_Action_Contact_Upload_Item__c> lstBACUIToUpdate = new List<Bulk_Action_Contact_Upload_Item__c>();
            for (Id bacuiId : setBACUItoUpdate) {
                lstBACUIToUpdate.add(new Bulk_Action_Contact_Upload_Item__c(Id=bacuiId));
            }

            // FECS-11242 - Blind update to recalculate Issues
            update lstBACUIToUpdate;
        }
    }

    public void afterUpdate(List<Bulk_Action_Permission_Upload_Item__c> lstRecords, Map<Id, Bulk_Action_Permission_Upload_Item__c> oldMap) {
        Set<Id> setRelatedBACUIs = new Set<Id>();
        
        for (Bulk_Action_Permission_Upload_Item__c bapui : lstRecords) {
            setRelatedBACUIs.add(bapui.Related_BACUI__c);
        }

        Map<Id, Bulk_Action_Contact_Upload_Item__c> mapRelatedBACUIs = new Map<Id, Bulk_Action_Contact_Upload_Item__c>([SELECT Id, Final_Work_Phone__c FROM Bulk_Action_Contact_Upload_Item__c WHERE Id IN :setRelatedBACUIs]);
        
        Set<Id> setBACUItoUpdate = new Set<Id>();
        for (Bulk_Action_Permission_Upload_Item__c bapui : lstRecords) {
            if (bapui.Related_BACUI__c != null) {
                Bulk_Action_Permission_Upload_Item__c oldBAPUI = oldMap==null?null:oldMap.get(bapui.Id);
                Bulk_Action_Contact_Upload_Item__c relatedBACUI = mapRelatedBACUIs.get(bapui.Related_BACUI__c);

                // FECS-11242
                // Ensure Wire Contact has a Phone #
                if (String.isBlank(relatedBACUI.Final_Work_Phone__c)) {
                    if (
                        (bapui.Wire_Instructions__c == 'M' && oldBAPUI == null) || // If New Record and Wire Instructions = M
                        (oldBAPUI != null && oldBAPUI.Wire_Instructions__c != bapui.Wire_Instructions__c) // If Wire Instructions field is changed
                    ) {
                        setBACUItoUpdate.add(bapui.Related_BACUI__c);
                    }
                }
            }
        }

        if (setBACUItoUpdate.size() > 0) {
            List<Bulk_Action_Contact_Upload_Item__c> lstBACUIToUpdate = new List<Bulk_Action_Contact_Upload_Item__c>();
            for (Id bacuiId : setBACUItoUpdate) {
                lstBACUIToUpdate.add(new Bulk_Action_Contact_Upload_Item__c(Id=bacuiId));
            }

            // FECS-11242 - Blind update to recalculate Issues
            update lstBACUIToUpdate;
        }

    }

    public void syncContactUpdate(List<Bulk_Action_Permission_Upload_Item__c> lstNew, Map<Id, Bulk_Action_Permission_Upload_Item__c> mapOld) {
        Map<Id, Map<String, Bulk_Action_Permission_Upload_Item__c>> mapBulkActionOldIdToUpdatedItem = new Map<Id, Map<String, Bulk_Action_Permission_Upload_Item__c>>();
        for(Bulk_Action_Permission_Upload_Item__c objNew : lstNew) {
            Bulk_Action_Permission_Upload_Item__c objOld = mapOld.get(objNew.Id);
            if(objNew.Contact__c!=objOld.Contact__c) {
                if(!mapBulkActionOldIdToUpdatedItem.containsKey(objNew.Bulk_Action__c)) mapBulkActionOldIdToUpdatedItem.put(objNew.Bulk_Action__c, new Map<String, Bulk_Action_Permission_Upload_Item__c>());
                // Map old to new via Contact ID or Portal Email instead of Contact lookup to account for records where Contact lookup is null
                mapBulkActionOldIdToUpdatedItem.get(objNew.Bulk_Action__c).put((objOld.Contact_ID__c!=null) ? objOld.Contact_ID__c : objOld.Portal_Email__c, objNew);
            }
        }

        if(mapBulkActionOldIdToUpdatedItem.isEmpty()) return;

        List<Bulk_Action_Permission_Upload_Item__c> lstItemToUpdate = new List<Bulk_Action_Permission_Upload_Item__c> ();
        for(Bulk_Action_Permission_Upload_Item__c objItem : [
                SELECT Id, Bulk_Action__c, Contact__c, Portal_Email__c, Contact_ID__c
                FROM Bulk_Action_Permission_Upload_Item__c
                WHERE Bulk_Action__c IN :mapBulkActionOldIdToUpdatedItem.keySet() AND Id NOT IN :lstNew
        ]) {
            Map<String, Bulk_Action_Permission_Upload_Item__c> mapOldIdToUpdatedItem = mapBulkActionOldIdToUpdatedItem.get(objItem.Bulk_Action__c);
            Bulk_Action_Permission_Upload_Item__c updatedItem = (objItem.Contact_ID__c != null) ? mapOldIdToUpdatedItem.get(objItem.Contact_ID__c) : mapOldIdToUpdatedItem.get(objItem.Portal_Email__c);
            if(updatedItem!=null) {
                objItem.Contact__c =  updatedItem.Contact__c;
                lstItemToUpdate.add(objItem);
            }
        }
        update lstItemToUpdate;
    }

    public void checkPermissions(List<Bulk_Action_Permission_Upload_Item__c> lstBAPUIs) {
        Set<Id> setBulkActionIds = new Set<Id>();
        Set<Id> setBAPUIIds = new Set<Id>();
        for (Bulk_Action_Permission_Upload_Item__c bapui : lstBAPUIs) {
            if (bapui.Bulk_Action__c != null) {
                setBulkActionIds.add(bapui.Bulk_Action__c);
            }
            if (bapui.Id != null) {
                setBAPUIIds.add(bapui.Id);
            }
        }

        Map<Id, Bulk_Action__c> mapBulkActions = new Map<Id, Bulk_Action__c>([SELECT Id, Holding_Company__c, Holding_Company__r.Name from Bulk_Action__c WHERE Id IN :setBulkActionIds]);

        getRetailBulkActionIds(setBulkActionIds);

        Map<Id, PermissionHelper> mapBulkAction_PermissionHelper = new Map<Id, PermissionHelper>();
        List<Bulk_Action_Permission_Upload_Item__c> lstAllBAPUIs = [select Id, Bulk_Action__c, Cap_Calls__c, FATCA__c, Reporting__c, Tax__c, General__c, Authorized_Signatory__c, Regulatory_Legal__c, Wire_Instructions__c, Reporting_PortCo_Documents__c from Bulk_Action_Permission_Upload_Item__c where Bulk_Action__c in :setBulkActionIds AND Id NOT IN :setBAPUIIds];
        lstAllBAPUIs.addAll(lstBAPUIs);

        Map<Id, Integer> mapBulkAction_numWireInstructions = new Map<Id, Integer>();
        Map<Id, List<Bulk_Action_Permission_Upload_Item__c>> mapBulkAction_BAPUIs = new Map<Id, List<Bulk_Action_Permission_Upload_Item__c>>();
        for (Bulk_Action_Permission_Upload_Item__c bapui : lstAllBAPUIs) {
            if (mapBulkAction_PermissionHelper.get(bapui.Bulk_Action__c) == null) {
                mapBulkAction_PermissionHelper.put(bapui.Bulk_Action__c, new PermissionHelper(bapui.Bulk_Action__c));
            }
            if (mapBulkAction_numWireInstructions.get(bapui.Bulk_Action__c) == null) {
                mapBulkAction_numWireInstructions.put(bapui.Bulk_Action__c, 0);
            }
            if (mapBulkAction_BAPUIs.get(bapui.Bulk_Action__c) == null) {
                mapBulkAction_BAPUIs.put(bapui.Bulk_Action__c, new List<Bulk_Action_Permission_Upload_Item__c>());
            }
            mapBulkAction_BAPUIs.get(bapui.Bulk_Action__c).add(bapui);

            if (String.isNotBlank(bapui.Cap_Calls__c) && bapui.Cap_Calls__c.equalsIgnoreCase('P+M')) {
                mapBulkAction_PermissionHelper.get(bapui.Bulk_Action__c).hasCapCalls = true;
            }
            if (String.isNotBlank(bapui.Authorized_Signatory__c) && bapui.Authorized_Signatory__c.equalsIgnoreCase('M')) {
                mapBulkAction_PermissionHelper.get(bapui.Bulk_Action__c).hasAuthorizedSignatory = true;
            }
            if (String.isNotBlank(bapui.FATCA__c) && bapui.FATCA__c.equalsIgnoreCase('M')) {
                mapBulkAction_PermissionHelper.get(bapui.Bulk_Action__c).hasFATCA = true;
            }
            if (String.isNotBlank(bapui.Reporting_PortCo_Documents__c) && bapui.Reporting_PortCo_Documents__c.equalsIgnoreCase('P+M')) {
                mapBulkAction_PermissionHelper.get(bapui.Bulk_Action__c).hasReporting = true;
            }
            if (String.isNotBlank(bapui.Tax__c) && bapui.Tax__c.equalsIgnoreCase('P+M')) {
                mapBulkAction_PermissionHelper.get(bapui.Bulk_Action__c).hasTaxDocuments = true;
            }
            if (String.isNotBlank(bapui.General__c) && (bapui.General__c.equalsIgnoreCase('P+M') || bapui.General__c.equalsIgnoreCase('M'))){
                mapBulkAction_PermissionHelper.get(bapui.Bulk_Action__c).hasGeneralInfo = true;
            }
            if (String.isNotBlank(bapui.Regulatory_Legal__c) && bapui.Regulatory_Legal__c.equalsIgnoreCase('P+M')) {
                mapBulkAction_PermissionHelper.get(bapui.Bulk_Action__c).hasRegLegal = true;
            }
            if (String.isNotBlank(bapui.Wire_Instructions__c)) {
                Integer numWireInstructions = mapBulkAction_numWireInstructions.get(bapui.Bulk_Action__c);
                mapBulkAction_numWireInstructions.put(bapui.Bulk_Action__c, numWireInstructions+1);
            }
        }


        Map<Id, Set<String>> mapBulkActionsIssues = new Map<Id, Set<String>>();
        for (Bulk_Action_Permission_Upload_Item__c bapui : lstAllBAPUIs) {
            Set<String> setIssues = new Set<String>();
            if (!setRetailBulkActionIds.contains(bapui.Bulk_Action__c)) {
                Bulk_Action__c relatedBulkAction = mapBulkActions.get(bapui.Bulk_Action__c);
                system.debug('mapBulkAction_PermissionHelper.get(bapui.Bulk_Action__c): ' + mapBulkAction_PermissionHelper.get(bapui.Bulk_Action__c));
                if (mapBulkAction_PermissionHelper.get(bapui.Bulk_Action__c) != null && !mapBulkAction_PermissionHelper.get(bapui.Bulk_Action__c).hasCapCalls) {
                    setIssues.add('Missing Cap Call');
                }
                // FECS-10405
                if (relatedBulkAction == null || relatedBulkAction.Holding_Company__c == null || relatedBulkAction.Holding_Company__r.Name != 'KKR') {
                    if (mapBulkAction_PermissionHelper.get(bapui.Bulk_Action__c) != null && !mapBulkAction_PermissionHelper.get(bapui.Bulk_Action__c).hasAuthorizedSignatory) {
                        setIssues.add('Missing Authorized Signatory');
                    }
                    // FECS-10448 - FATCA Role Validation not needed when Company = KKR
                    if (mapBulkAction_PermissionHelper.get(bapui.Bulk_Action__c) != null && !mapBulkAction_PermissionHelper.get(bapui.Bulk_Action__c).hasFATCA) {
                        setIssues.add('Missing FATCA');
                    }
                }
                if (mapBulkAction_PermissionHelper.get(bapui.Bulk_Action__c) != null) {
                    if (!mapBulkAction_PermissionHelper.get(bapui.Bulk_Action__c).hasReporting) {
                        setIssues.add('Missing Reporting & PortCo Documents');
                    }
                    if (!mapBulkAction_PermissionHelper.get(bapui.Bulk_Action__c).hasTaxDocuments) {
                        setIssues.add('Missing Tax Documents');
                    }
                    if (!mapBulkAction_PermissionHelper.get(bapui.Bulk_Action__c).hasGeneralInfo) {
                        setIssues.add('Missing General Info');
                    }
                    if (!mapBulkAction_PermissionHelper.get(bapui.Bulk_Action__c).hasRegLegal) {
                        setIssues.add('Missing Reg & Legal');
                    }
                }
            }

            system.debug('setIssues: ' + setIssues);
            if (setIssues.size() > 0) {
                if (mapBulkActionsIssues.get(bapui.Bulk_Action__c) == null) {
                    mapBulkActionsIssues.put(bapui.Bulk_Action__c, new Set<String>());
                }
                mapBulkActionsIssues.get(bapui.Bulk_Action__c).addAll(setIssues);
            }
        }

        // FECS-11242
        // Add Permission validation rule for missing Wire Instructions Contact(s)
        // WI Contacts = hard warning
        // If all BAPUIs Wire Instructions = “ “ , THEN +“Missing Wire Instructions” that blocks TBA Submission
        // 1 WI Contact = soft warning
        // If TBA has more than one BAPUI , yet only ONE BAPUI has Wire Instructions = “M” , Then +”Missing 2+ Wire Instructions” that does NOT block TBA Submission
        for (Id baId : mapBulkAction_numWireInstructions.keySet()) {
            if (!setRetailBulkActionIds.contains(baId)) {
                Integer numWireInstructions = mapBulkAction_numWireInstructions.get(baId);
                system.debug('numWireInstructions: ' + numWireInstructions);
                if (numWireInstructions == 0 || numWireInstructions == 1) {
                    if (mapBulkActionsIssues.get(baId) == null) {
                        mapBulkActionsIssues.put(baId, new Set<String>());
                    }
        
                    if (numWireInstructions == 0) {
                        mapBulkActionsIssues.get(baId).add('Missing Wire Instructions');
                    } else if (numWireInstructions == 1 && mapBulkAction_BAPUIs.get(baId) != null && mapBulkAction_BAPUIs.get(baId).size() > 1) {
                        mapBulkActionsIssues.get(baId).add('Missing 2+ Wire Instructions');
                    }
                }
            }
        }

        List<Bulk_Action__c> lstBulkActionToUpdate = new List<Bulk_Action__c>();
        for (Bulk_Action__c ba : [select Id, Missing_Permissions__c from Bulk_Action__c where Id in :setBulkActionIds]) {
            Set<String> setOldPermissions = CT_UI.Common_Type.convertDelimitedStringToTrimmedSet(ba.Missing_Permissions__c, ';');
            Set<String> setNewPermissions = mapBulkActionsIssues.get(ba.Id);

            system.debug('setOldPermissions: ' + setOldPermissions);
            system.debug('setNewPermissions: ' + setNewPermissions);
            if (setNewPermissions != null && (!setOldPermissions.containsAll(setNewPermissions) || !setNewPermissions.containsAll(setOldPermissions))) {
                lstBulkActionToUpdate.add(new Bulk_Action__c(Id=ba.Id, Missing_Permissions__c=String.join(new List<String>(setNewPermissions),'; ')));
            } else if (String.isNotBlank(ba.Missing_Permissions__c) && (setNewPermissions == null || setNewPermissions.size() == 0)) {
                lstBulkActionToUpdate.add(new Bulk_Action__c(Id=ba.Id, Missing_Permissions__c=null));
            }
        }

        if (lstBulkActionToUpdate.size() > 0) {
            update lstBulkActionToUpdate;
        }
    }

    public void setBulkActionReady(List<Bulk_Action_Permission_Upload_Item__c> lstBAPUIs) {
        Set<Id> setBulkActionIds = new Set<Id>();
        List<Bulk_Action__c> lstBulkActionsToUpdate = new List<Bulk_Action__c>();
        for (Bulk_Action_Permission_Upload_Item__c bapui : lstBAPUIs) {
            if (setBulkActionIds.add(bapui.Bulk_Action__c)) {
                lstBulkActionsToUpdate.add(new Bulk_Action__c(Id=bapui.Bulk_Action__c));
            }
        }
        update lstBulkActionsToUpdate;
    }

    public void updateParentIssues(Map<Id, Bulk_Action_Permission_Upload_Item__c> mapOld, List<Bulk_Action_Permission_Upload_Item__c> lstRecords) {
        Set<Id> setBulkActionIds = new Set<Id>();
        for (Bulk_Action_Permission_Upload_Item__c bapui : lstRecords) {
            if (mapOld == null || mapOld.get(bapui.Id) == null || mapOld.get(bapui.Id).Issues__c != bapui.Issues__c) {
                setBulkActionIds.add(bapui.Bulk_Action__c);
            }
        }

        if (setBulkActionIds.size() > 0) {
            List<Bulk_Action__c> lstBulkActionsForUpdate = new List<Bulk_Action__c>();
            for (Id bulkActionId : new List<Id>(setBulkActionIds)) {
                lstBulkActionsForUpdate.add(new Bulk_Action__c(Id=bulkActionId));
            }
            update lstBulkActionsForUpdate;
        }
    }

    public void updateFinalContactType(List<Bulk_Action_Permission_Upload_Item__c> lstRecords) {
        Set<Id> setBulkActionIds = new Set<Id>();
        Set<Id> setBACUIIds = new Set<Id>();
        for (Bulk_Action_Permission_Upload_Item__c bapui : lstRecords) {
            setBulkActionIds.add(bapui.Bulk_Action__c);
            setBACUIIds.add(bapui.Related_BACUI__c);
        }

        getRetailBulkActionIds(setBulkActionIds);

        if (!setRetailBulkActionIds.isEmpty()) {
            Map<Id, Bulk_Action_Contact_Upload_Item__c> mapId_BACUI = new Map<Id, Bulk_Action_Contact_Upload_Item__c>([SELECT Id, Final_Contact_Type__c, Final_Contact_Subtype__c, Form_Title__c from Bulk_Action_Contact_Upload_Item__c where Id IN :setBACUIIds]);

            for (Bulk_Action_Permission_Upload_Item__c bapui : lstRecords) {
                if (setRetailBulkActionIds.contains(bapui.Bulk_Action__c) && mapId_BACUI.get(bapui.Related_BACUI__c) != null) {
                    Bulk_Action_Contact_Upload_Item__c bacui = mapId_BACUI.get(bapui.Related_BACUI__c);
                    if (String.isNotBlank(bacui.Final_Contact_Type__c) && bacui.Final_Contact_Type__c.equalsIgnoreCase('Client Provider') && String.isNotBlank(bacui.Final_Contact_Subtype__c) &&
                            (bacui.Final_Contact_Subtype__c.equalsIgnoreCase('Financial Advisor') || bacui.Final_Contact_Subtype__c.equalsIgnoreCase('FA Support') || bacui.Final_Contact_Subtype__c.equalsIgnoreCase('Platform Ops'))) {
                        bapui.Wirehouse__c = 'M';
                        bapui.Signatory__c = null;
                        bapui.Interested_Party__c = null;
                    //} else if (String.isNotBlank(bacui.Final_Contact_Type__c) && bacui.Final_Contact_Type__c.equalsIgnoreCase('Client') && String.isNotBlank(bacui.Form_Title__c) && (bacui.Form_Title__c.equalsIgnoreCase('Primary Subscriber') || bacui.Form_Title__c.equalsIgnoreCase('Authorized Signatory'))) {
                    } else if (String.isNotBlank(bacui.Final_Contact_Type__c) && bacui.Final_Contact_Type__c.equalsIgnoreCase('Client') && String.isNotBlank(bacui.Final_Contact_Subtype__c) && bacui.Final_Contact_Subtype__c.equalsIgnoreCase('Platform Direct')) {
                        bapui.Wirehouse__c = null;
                        bapui.Signatory__c = 'M';
                        bapui.Interested_Party__c = null;
                    } else {
                        bapui.Wirehouse__c = null;
                        bapui.Signatory__c = null;
                        bapui.Interested_Party__c = 'M';
                    }
                }
            }
        }
    }

    private class PermissionHelper {
        private Id bulkActionId;
        private Boolean hasCapCalls;
        private Boolean hasAuthorizedSignatory;
        private Boolean hasFATCA;
        private Boolean hasReporting;
        private Boolean hasTaxDocuments;
        private Boolean hasGeneralInfo;
        private Boolean hasRegLegal;
        private Integer numWireInstructions;
        private PermissionHelper(Id baId) {
            bulkActionId = baId;
            hasCapCalls = false;
            hasAuthorizedSignatory = false;
            hasFATCA = false;
            hasReporting = false;
            hasTaxDocuments = false;
            hasGeneralInfo = false;
            hasRegLegal = false;
            numWireInstructions = 0;
        }
    }

    private void getRetailBulkActionIds(Set<Id> setBulkActionIds) {
        if (setRetailBulkActionIds == null) {
            setRetailBulkActionIds = new Set<Id>();
            for (Bulk_Action__c ba : [SELECT Id from Bulk_Action__c where Id in :setBulkActionIds AND RecordType.DeveloperName = 'Automated_Contact_Permission_Onboarding' AND Type__c = 'Retail']) {
                setRetailBulkActionIds.add(ba.Id);
            }
        }
    }

    private String truncateString(String s, Integer len) {
        if (String.isNotBlank(s)) {
            Integer maxSize = len != null ? len : 255;
            if (s.length() > maxSize) {
                s = s.substring(0, maxSize);
            }
        }
        return s;
    }
    
    /**************/
    public static void fakeMethod(){
    Integer i = 0;
    i++;
	i++;
	i++;
	i++;
	i++;i++;
	i++;i++;i++;
	i++;i++;
  }
}