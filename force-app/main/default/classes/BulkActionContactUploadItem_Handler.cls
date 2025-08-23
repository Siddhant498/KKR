public with sharing class BulkActionContactUploadItem_Handler {

    public void mergeExistingContactsAndSetFinalFields(List<Bulk_Action_Contact_Upload_Item__c> lstUploadItems) {
        Set<String> setPortalEmails = new Set<String>();
        Set<Id> setBulkActionIds = new Set<Id>();

        //RIO-20: Fix for issue where Existing Contact is already populated and BACUI Portal Email is changed
        Set<Id> setExistingContacts = new Set<Id>();
        for (Bulk_Action_Contact_Upload_Item__c bacui : lstUploadItems) {
            if (String.isNotBlank(bacui.Form_Portal_Email__c) && bacui.Form_Portal_Email__c.contains('@')) {
                setPortalEmails.add(bacui.Form_Portal_Email__c);
            }
            if (String.isNotBlank(bacui.Final_Portal_Email__c) && bacui.Final_Portal_Email__c.contains('@')) {
                setPortalEmails.add(bacui.Final_Portal_Email__c);
            }

            setBulkActionIds.add(bacui.Bulk_Action__c);
            if (bacui.Existing_Contact__c != null) {
                setExistingContacts.add(bacui.Existing_Contact__c);
            }
        }

        Map<Id, Bulk_Action__c> mapId_BulkActions = new Map<Id, Bulk_Action__c>();
        for (Bulk_Action__c ba : [select Id, Status__c from Bulk_Action__c where Id in :setBulkActionIds]) {
            mapId_BulkActions.put(ba.Id, ba);
        }

        Map<String, Set<Id>> mapEmail_Contact = new Map<String, Set<Id>>();
        Map<Id, Contact> mapId_Contact = new Map<Id, Contact>();
        for (Contact c : [select Id, Portal_Email__c, ct_pe__email_3__c, ct_pe__email_4__c, LPAC_Member_Flag__c from Contact where (Portal_Email__c in :setPortalEmails OR ct_pe__email_4__c in :setPortalEmails) OR Id IN :setExistingContacts]) {
            mapId_Contact.put (c.Id, c);
            if (String.isNotBlank(c.Portal_Email__c)) {
                if (mapEmail_Contact.get(c.Portal_Email__c.toLowerCase()) == null) {
                    mapEmail_Contact.put(c.Portal_Email__c.toLowerCase(), new Set<Id>());
                }
                mapEmail_Contact.get(c.Portal_Email__c).add(c.Id);
            }
            if (c.ct_pe__email_3__c != null) {
                if (mapEmail_Contact.get(c.ct_pe__email_3__c) == null) {
                    mapEmail_Contact.put(c.ct_pe__email_3__c, new Set<Id>());
                }
                mapEmail_Contact.get(c.ct_pe__email_3__c).add(c.Id);
            }
            if (c.ct_pe__email_4__c != null) {
                if (mapEmail_Contact.get(c.ct_pe__email_4__c) == null) {
                    mapEmail_Contact.put(c.ct_pe__email_4__c, new Set<Id>());
                }
                mapEmail_Contact.get(c.ct_pe__email_4__c).add(c.Id);
            }
        }

        // FECS-9133 changes
        Set<String> setDuplicateEmails = new Set<String>();
        Set<Id> setExistingContactIds = new Set<Id>();
        for (Bulk_Action_Contact_Upload_Item__c bacui : lstUploadItems) {
            if (String.isNotBlank(bacui.Form_Portal_Email__c) || String.isNotBlank(bacui.Final_Portal_Email__c)) {
                String formPortalEmail = bacui.Form_Portal_Email__c != null ? bacui.Form_Portal_Email__c.toLowerCase() : bacui.Final_Portal_Email__c.toLowerCase();
                if (mapEmail_Contact.get(formPortalEmail) != null) {
                    if (mapEmail_Contact.get(formPortalEmail).size() > 1) {
                        setDuplicateEmails.add(formPortalEmail);
                    }
                    for (Id contactId : mapEmail_Contact.get(formPortalEmail)) {
                        if (bacui.Existing_Contact__c == null) {
                            bacui.Existing_Contact__c = contactId;
                            break;
                        }
                    }
                    // FECS-11242 - If Existing Contact linked to BACUI is an LPAC Member, THEN “LPAC Member”=TRUE
                    if (bacui.Existing_Contact__c != null) {
                        bacui.LPAC_Member__c = mapId_Contact.get(bacui.Existing_Contact__c).LPAC_Member_Flag__c;
                    }
                }
            }
            if (String.isNotBlank(bacui.Existing_Contact__c)) {
                setExistingContactIds.add(bacui.Existing_Contact__c);
            }
        }

        // Set Final Fields
        setFinalFields(lstUploadItems);

        // Populate Issues
        setIssues(lstUploadItems, setDuplicateEmails, setExistingContactIds);
    }

    public void setFinalFields(List<Bulk_Action_Contact_Upload_Item__c> lstUploadItems) {
        Set<Id> setBulkActionIds = new Set<Id>();
        Set<Id> setContactIds = new Set<Id>();
        Set<String> setAccountNames = new Set<String>();
        Map<String, Id> mapAccountName_Id = new Map<String, Id>();
        for (Bulk_Action_Contact_Upload_Item__c bacui : lstUploadItems) {
            setContactIds.add(bacui.Existing_Contact__c);
            setBulkActionIds.add(bacui.Bulk_Action__c);
            if (String.isNotBlank(bacui.Form_Company__c)) {
                setAccountNames.add('%'+bacui.Form_Company__c+'%');
            }
        }
        Map<Id, Bulk_Action__c> mapId_BulkActions = new Map<Id, Bulk_Action__c>();
        for (Bulk_Action__c ba : [select Id, Type__c, Status__c from Bulk_Action__c where Id in :setBulkActionIds]) {
            mapId_BulkActions.put(ba.Id, ba);
        }

        Map<Id, Contact> mapId_Contacts = new Map<Id, Contact>();
        for (Contact c : [select Id, AccountId, Email, Portal_Email__c, FirstName,
                LastName, CT_PE__Middle_Name__c, CT_PE__Nickname__c, PCMS_Contact_Type__c, Contact_Sub_Type__c,
                Department, Title, Portal_Username__c, Phone from Contact where Id in :setContactIds]) {
            mapId_Contacts.put(c.Id, c);
        }


        if (setAccountNames.size() > 0) {
            for (Account acc : [SELECT Id, Name FROM Account WHERE Name LIKE :setAccountNames AND (RecordType.DeveloperName='CKA' OR RecordType.DeveloperName='Provider')]) {
                mapAccountName_Id.put(acc.Name.toLowerCase(), acc.Id);
            }
        }

        // Check if Bulk Actions are Retail type
        Set<Id> setRetailBulkActionIds = new Set<Id>();
        for (Bulk_Action__c ba : [SELECT Id from Bulk_Action__c where Id in :setBulkActionIds AND RecordType.DeveloperName = 'Automated_Contact_Permission_Onboarding' AND Type__c = 'Retail']) {
            setRetailBulkActionIds.add(ba.Id);
        }

        Set<Id> setExistingContactIds = new Set<Id>();
        for (Bulk_Action_Contact_Upload_Item__c bacui : lstUploadItems) {
            if (bacui.Existing_Contact__c != null) {
                setExistingContactIds.add(bacui.Existing_Contact__c);
            }
        }

        Map<Id, Contact> mapExistingContactsById = new Map<Id, Contact>();
        for (Contact existingContact : [SELECT Id, AccountId, LastName, PCMS_Contact_Type__c, Portal_Username__c from Contact where Id IN :setExistingContactIds]) {
            mapExistingContactsById.put(existingContact.Id, existingContact);
        }

        // FECS-9134
        Map<String, Map<String, Bulk_Action_Contact_Type_Translation__mdt>> mapTBAType_Translations = new Map<String, Map<String, Bulk_Action_Contact_Type_Translation__mdt>>();
        for (Bulk_Action_Contact_Type_Translation__mdt translation : Bulk_Action_Contact_Type_Translation__mdt.getAll().values()) {
            if (String.isNotBlank(translation.TBA_Type__c)) {
                for (String tbaType : CT_UI.Common_Type.convertDelimitedStringToTrimmedList(translation.TBA_Type__c, ';')) {
                    if (mapTBAType_Translations.get(tbaType) == null) {
                        mapTBAType_Translations.put(tbaType, new Map<String, Bulk_Action_Contact_Type_Translation__mdt>());
                    }
                    mapTBAType_Translations.get(tbaType).put(translation.Form_Contact_Type_Value__c, translation);
                }
            }
        }

        for (Bulk_Action_Contact_Upload_Item__c bacui : lstUploadItems) {
            Bulk_Action__c bulkAction = mapId_BulkActions.get(bacui.Bulk_Action__c);
            // Populate Final Fields
            if (bulkAction != null && String.isBlank(bulkAction.Status__c)) {
                Contact existingContact = mapId_Contacts.get(bacui.Existing_Contact__c);

                Bulk_Action_Contact_Type_Translation__mdt contactTypeTranslation;
                if (mapTBAType_Translations.get(bulkAction.Type__c) != null) {
                    contactTypeTranslation = mapTBAType_Translations.get(bulkAction.Type__c).get(bacui.KKR_Form_Contact_Type__c);
                }

                //Final_Contact_Type__c
                //IF( Form_Contact_Type__c != '', Form_Contact_Type__c,
                //IF( Existing_Contact_Type__c != '', Existing_Contact_Type__c, ''))
                if (String.isBlank(bacui.Final_Contact_Type__c)) {
                    if (contactTypeTranslation != null) {
                        bacui.Final_Contact_Type__c = contactTypeTranslation.Translated_Contact_Type__c;
                    } else if (existingContact != null && String.isNotBlank(existingContact.PCMS_Contact_Type__c)) {
                        bacui.Final_Contact_Type__c = existingContact.PCMS_Contact_Type__c;
                    } else {
                        bacui.Final_Contact_Type__c = null;//'Client Provider';
                    }
                }

                //Final_Company__c
                //For Institutional TBA:
                //IF Existing Company <> ''", THEN Final Company = Existing Company
                //*ELSEIF Final Contact Type = "Client", THEN Final Company = BA Holding Company*
                //+*ELSE Final Company = (text lookup against Form Company; where Company Record Type = CKA , or Provider ; if no match, leave NULL)*+
                //
                //For RETAIL TBA:
                //Final Company = “BA Holding Company”
                system.debug('existingContact: ' + existingContact);
                system.debug('bacui.Final_Contact_Type__c: ' + bacui.Final_Contact_Type__c);
                system.debug('bacui.Holding_Company__c: ' + bacui.Holding_Company__c);
                // FECS-4727
                // If Retail
                if(String.isBlank(bacui.Final_Company__c)){
                    if (setRetailBulkActionIds.contains(bacui.Bulk_Action__c)) {
                        bacui.Final_Company__c = bacui.Holding_Company__c;
                    } else {
                        if (bacui.Existing_Contact__c != null && mapExistingContactsById.get(bacui.Existing_Contact__c) != null) {
                            bacui.Final_Company__c = mapExistingContactsById.get(bacui.Existing_Contact__c).AccountId;
                        } else if (bacui.Final_Contact_Type__c == 'Client' && bacui.Holding_Company__c != null) {
                            bacui.Final_Company__c = bacui.Holding_Company__c;
                        } else if (bacui.Form_Company__c != null && mapAccountName_Id.get(bacui.Form_Company__c.toLowerCase()) != null) {
                            bacui.Final_Company__c = mapAccountName_Id.get(bacui.Form_Company__c.toLowerCase());
                        }
                    }
                    if (String.isBlank(bacui.Final_Company__c)) {
                        // FECS-11242 - If Final Company = " " , populate with Unknown Company
                        bacui.Final_Company__c = System.Label.Company_Unknown_Company;
                    }
                }

                //Final_Contact_Subtype__c
                //IF( Form_Contact_Subtype__c != '', Form_Contact_Subtype__c,
                //IF( Existing_Contact_Subtype__c != '', Existing_Contact_Subtype__c, ''))
                if (String.isBlank(bacui.Final_Contact_Subtype__c)) {
                    if (contactTypeTranslation != null) {
                        bacui.Final_Contact_Subtype__c = contactTypeTranslation.Translated_Contact_Subtype__c;
                    } else if (existingContact != null && String.isNotBlank(existingContact.Contact_Sub_Type__c)) {
                        bacui.Final_Contact_Subtype__c = existingContact.Contact_Sub_Type__c;
                    }
                }

                //Final_Department__c
                //IF( Form_Department__c != '', Form_Department__c,
                //IF( Existing_Department__c != '', Existing_Department__c, ''))
                if (String.isBlank(bacui.Final_Department__c)) {
                    if (String.isNotBlank(bacui.Form_Department__c)) {
                        bacui.Final_Department__c = bacui.Form_Department__c;
                    } else if (existingContact != null && String.isNotBlank(existingContact.Department)) {
                        bacui.Final_Department__c = existingContact.Department;
                    }
                }

                //Final_Email__c
                //IF( Form_Email__c != '', Form_Email__c,
                //IF( Existing_Email__c != '', Existing_Email__c, ''))
                if (String.isBlank(bacui.Form_Portal_Email__c) || bacui.Form_Portal_Email__c.contains('@')) {
                    if (String.isBlank(bacui.Form_Email__c)) {
                        bacui.Form_Email__c = bacui.Form_Portal_Email__c;
                    }
                }

                if (String.isBlank(bacui.Final_Email__c)) {
                    if (String.isNotBlank(bacui.Form_Email__c)) {
                        bacui.Final_Email__c = bacui.Form_Email__c;
                    } else if (existingContact != null && String.isNotBlank(existingContact.Email)) {
                        bacui.Final_Email__c = existingContact.Email;
                    }
                }

                //Final_First_Name__c
                //IF( Form_First_Name__c != '', Form_First_Name__c,
                //IF( Existing_First_Name__c != '', Existing_First_Name__c, ''))
                if (String.isBlank(bacui.Final_First_Name__c)) {
                    if (String.isNotBlank(bacui.Form_First_Name__c)) {
                        bacui.Final_First_Name__c = bacui.Form_First_Name__c;
                    } else if (existingContact != null && String.isNotBlank(existingContact.FirstName)) {
                        bacui.Final_First_Name__c = existingContact.FirstName;
                    }
                }

                //Final_Last_Name__c
                //IF( Form_Last_Name__c != '', Form_Last_Name__c,
                //IF( Existing_Last_Name__c != '', Existing_Last_Name__c, ''))
                if (String.isBlank(bacui.Final_Last_Name__c)) {
                    if (String.isNotBlank(bacui.Form_Last_Name__c)) {
                        bacui.Final_Last_Name__c = bacui.Form_Last_Name__c;
                    } else if (existingContact != null && String.isNotBlank(existingContact.LastName)) {
                        bacui.Final_Last_Name__c = existingContact.LastName;
                    }
                }

                //Final_Mailing_Address_Temp__c
                //Form_Mailing_Address_Temp__c
                if (String.isBlank(bacui.Final_Mailing_Address_Temp__c)) {
                    bacui.Final_Mailing_Address_Temp__c = bacui.Form_Mailing_Address_Temp__c;
                }

                //Final_Middle_Name__c
                //IF( Form_Middle_Name__c != '', Form_Middle_Name__c,
                //IF( Existing_Middle_Name__c != '', Existing_Middle_Name__c, ''))
                if (String.isBlank(bacui.Final_Middle_Name__c)) {
                    if (String.isNotBlank(bacui.Form_Middle_Name__c)) {
                        bacui.Final_Middle_Name__c = bacui.Form_Middle_Name__c;
                    } else if (existingContact != null && String.isNotBlank(existingContact.CT_PE__Middle_Name__c)) {
                        bacui.Final_Middle_Name__c = existingContact.CT_PE__Middle_Name__c;
                    }
                }

                //Final_Nickname__c
                //IF( Form_Nickname__c != '', Form_Nickname__c,
                //IF( Existing_Nickname__c != '', Existing_Nickname__c, ''))
                if (String.isBlank(bacui.Final_Nickname__c)) {
                    if (String.isNotBlank(bacui.Form_Nickname__c)) {
                        bacui.Final_Nickname__c = bacui.Form_Nickname__c;
                    } else if (existingContact != null && String.isNotBlank(existingContact.CT_PE__Nickname__c)) {
                        bacui.Final_Nickname__c = existingContact.CT_PE__Nickname__c;
                    }
                }

                //Final_Title__c
                //IF( Form_Title__c != '', Form_Title__c,
                //IF( Existing_Title__c != '', Existing_Title__c, ''))
                if (String.isBlank(bacui.Final_Title__c)) {
                    if (String.isNotBlank(bacui.Form_Title__c)) {
                        bacui.Final_Title__c = bacui.Form_Title__c;
                    } else if (existingContact != null && String.isNotBlank(existingContact.Title)) {
                        bacui.Final_Title__c = existingContact.Title;
                    }
                }

                //Final_Portal_Email__c
                //IF( Form_Portal_Email__c != '', Form_Portal_Email__c,
                //IF( Existing_Portal_Email__c != '', Existing_Portal_Email__c, ''))
                if (String.isBlank(bacui.Final_Portal_Email__c)) {
                    if (String.isNotBlank(bacui.Form_Portal_Email__c)) {
                        bacui.Final_Portal_Email__c = bacui.Form_Portal_Email__c;
                    } else if (existingContact != null && String.isNotBlank(existingContact.Portal_Email__c)) {
                        bacui.Final_Portal_Email__c = existingContact.Portal_Email__c;
                    }
                }

                //Final_Username__c
                //IF( Existing_Username__c != '', Existing_Username__c, Final_Portal_Email_fmla__c )
                if (String.isBlank(bacui.Final_Username__c)) {
                    if (existingContact != null && String.isNotBlank(existingContact.Portal_Username__c)) {
                        bacui.Final_Username__c = existingContact.Portal_Username__c;
                    } else {
                        bacui.Final_Username__c = bacui.Final_Portal_Email__c;
                    }
                }

                //Final_Work_Phone__c
                //IF( Form_Work_Phone__c != '', Form_Work_Phone__c,
                //IF( Existing_Work_Phone__c != '', Existing_Work_Phone__c, ''))
                if (String.isBlank(bacui.Final_Work_Phone__c)) {
                    if (String.isNotBlank(bacui.Form_Work_Phone__c)) {
                        bacui.Final_Work_Phone__c = bacui.Form_Work_Phone__c;
                    } else if (existingContact != null && String.isNotBlank(existingContact.Phone)) {
                        bacui.Final_Work_Phone__c = existingContact.Phone;
                    }
                }
            }

        }
    }

    private void setIssues(List<Bulk_Action_Contact_Upload_Item__c> lstUploadItems, Set<String> setDuplicateEmails, Set<Id> setExistingContactIds) {
        Map<Id, Contact> mapExistingContactsById = new Map<Id, Contact>();
        for (Contact existingContact : [SELECT Id, AccountId, LastName, PCMS_Contact_Type__c, Portal_Username__c from Contact where Id IN :setExistingContactIds]) {
            mapExistingContactsById.put(existingContact.Id, existingContact);
        }
        
        Map<Id, List<Bulk_Action_Permission_Upload_Item__c>> mapBACUI_BAPUI = new Map<Id, List<Bulk_Action_Permission_Upload_Item__c>>();
        Set<Id> setRelatedBACUI = new Set<Id>();
        for (Bulk_Action_Contact_Upload_Item__c bacui : lstUploadItems) {
            if (bacui.Id != null) {
                setRelatedBACUI.add(bacui.Id);
            }
        }

        for (Bulk_Action_Permission_Upload_Item__c bapui : [SELECT Id, Related_BACUI__c, Wire_Instructions__c FROM Bulk_Action_Permission_Upload_Item__c WHERE Related_BACUI__c IN :setRelatedBACUI]) {
            if (mapBACUI_BAPUI.get(bapui.Related_BACUI__c) == null) {
                mapBACUI_BAPUI.put(bapui.Related_BACUI__c, new List<Bulk_Action_Permission_Upload_Item__c>());
            } 
            mapBACUI_BAPUI.get(bapui.Related_BACUI__c).add(bapui);
        }
        
        
        for (Bulk_Action_Contact_Upload_Item__c bacui : lstUploadItems) {
            List<String> lstIssues = new List<String>();
            if (String.isNotBlank(bacui.Form_Portal_Email__c)) {
                String formPortalEmail = bacui.Form_Portal_Email__c.toLowerCase();
                if (setDuplicateEmails.contains(formPortalEmail)) {
                    lstIssues.add('Multiple Existing Contact matches');
                }
            }

            System.debug('bacui.Actioned_Contact__c: ' + bacui.Actioned_Contact__c);
            if (String.isBlank(bacui.Actioned_Contact__c)) {
                Contact existingContact;
                if (String.isNotBlank(bacui.Existing_Contact__c)) {
                    existingContact = mapExistingContactsById.get(bacui.Existing_Contact__c);
                }

                if (bacui.Final_Company__c == null) {
                    lstIssues.add('*Missing Company');
                }
                if (bacui.Final_Contact_Type__c == null) {
                    lstIssues.add('*Missing Contact Type');
                }
                if (bacui.Final_Last_Name__c == null) {
                    lstIssues.add('*Missing Last Name');
                }
                if (bacui.Final_Portal_Email__c == null) {
                    lstIssues.add('*Missing Portal Email');
                }
                if (String.isNotBlank(bacui.Final_Portal_Email__c) && !bacui.Final_Portal_Email__c.contains('@')) {
                    lstIssues.add('Invalid Portal Email');
                }
                if (bacui.Final_Title__c == null) {
                    lstIssues.add('Missing Contact Title');
                }

                // Issues from match
                System.debug('bacui.Last_Name_Match__c: ' + bacui.Last_Name_Match__c);
                System.debug('bacui.Form_Last_Name__c : ' + bacui.Form_Last_Name__c );
                System.debug('bacui.Existing_Last_Name__c: ' + bacui.Existing_Last_Name__c);
                System.debug('bacui.Existing_Contact__c : ' + bacui.Existing_Contact__c );
                if (existingContact != null) {
                    if (existingContact.LastName != bacui.Form_Last_Name__c) {
                        lstIssues.add('Last Name mismatch');
                    }
                    if (!bacui.Contact_Type_Match__c){
                    //existingContact.PCMS_Contact_Type__c != bacui.Form_Contact_Type__c) {
                        lstIssues.add('Contact Type mismatch');
                    }
                    // FECS-10449 - "Username Mismatch" should not populate if "Existing Username" is blank
                    if (String.isNotBlank(existingContact.Portal_Username__c) && existingContact.Portal_Username__c != bacui.Form_Portal_Email__c) {
                        lstIssues.add('Username mismatch');
                    }
                }

                if (bacui.Id != null && String.isBlank(bacui.Final_Work_Phone__c)) {
                    List<Bulk_Action_Permission_Upload_Item__c> lstRelatedBAPUI = mapBACUI_BAPUI.get(bacui.Id);
                    if (lstRelatedBAPUI != null && !lstRelatedBAPUI.isEmpty()) {
                        for (Bulk_Action_Permission_Upload_Item__c bapui : lstRelatedBAPUI) {
                            if (bapui.Wire_Instructions__c == 'M') {
                                lstIssues.add('Missing Phone Number for Wire Contact');
                                break;
                            }
                        }
                    }
                }

                system.debug('lstIssues: ' + lstIssues);
                if (lstIssues.size() > 0) {
                    bacui.Issues__c = String.join(lstIssues, '; ');
                } else {
                    bacui.Issues__c = null;
                }
            }
        }
    }

    public void bacuiFieldChanges(Map<Id, Bulk_Action_Contact_Upload_Item__c> mapOld, List<Bulk_Action_Contact_Upload_Item__c> lstRecords) {
        List<Bulk_Action_Contact_Upload_Item__c> lstUpdatedBACUIs = new List<Bulk_Action_Contact_Upload_Item__c>();
        Map<Id, Boolean> mapBulkAction_NeedsContactCreation = new Map<Id, Boolean>();
        Set<Id> setBulkActionsWithUpdatedContact = new Set<Id>();
        for (Bulk_Action_Contact_Upload_Item__c bacui : lstRecords) {
            if (bacui.Final_Contact_Type__c == 'Client' && mapOld != null && mapOld.get(bacui.Id) != null && mapOld.get(bacui.Id).Final_Contact_Type__c != 'Client') {
                lstUpdatedBACUIs.add(bacui);
            }
            system.debug('bacui.Contact_Created__c: ' + bacui.Contact_Created__c);
            if (mapBulkAction_NeedsContactCreation.get(bacui.Bulk_Action__c) == null || !mapBulkAction_NeedsContactCreation.get(bacui.Bulk_Action__c)) {
                mapBulkAction_NeedsContactCreation.put(bacui.Bulk_Action__c, !bacui.Contact_Created__c);
            }

            setBulkActionsWithUpdatedContact.add(bacui.Bulk_Action__c);
        }

        if (lstUpdatedBACUIs.size() > 0) {
            setFinalFields(lstUpdatedBACUIs);
        }

        List<Bulk_Action__c> lstBulkActionsToUpdate = new List<Bulk_Action__c>();
        for (Bulk_Action__c ba : [SELECT Id, Needs_Contact_Creation__c FROM Bulk_Action__c WHERE Id in :setBulkActionsWithUpdatedContact]) {
            system.debug('ba.Needs_Contact_Creation__c: ' + ba.Needs_Contact_Creation__c);
            system.debug('mapBulkAction_NeedsContactCreation.get(ba.Id): ' + mapBulkAction_NeedsContactCreation.get(ba.Id));
            if (ba.Needs_Contact_Creation__c != mapBulkAction_NeedsContactCreation.get(ba.Id)) {
                lstBulkActionsToUpdate.add(new Bulk_Action__c(Id=ba.Id, Needs_Contact_Creation__c=mapBulkAction_NeedsContactCreation.get(ba.Id)));
            }
        }

        if (lstBulkActionsToUpdate.size() > 0) {
            update lstBulkActionsToUpdate;
        }
    }

    public void setBulkActionReady(List<Bulk_Action_Contact_Upload_Item__c> lstBACUIs) {
        Map<Id, Boolean> mapBulkAction_NeedsContactCreation = new Map<Id, Boolean>();
        for (Bulk_Action_Contact_Upload_Item__c bacui : lstBACUIs) {
            if (mapBulkAction_NeedsContactCreation.get(bacui.Bulk_Action__c) != false) {
                mapBulkAction_NeedsContactCreation.put(bacui.Bulk_Action__c, bacui.Contact_Created__c);
            }
        }

        if (!mapBulkAction_NeedsContactCreation.isEmpty()) {
            List<Bulk_Action__c> lstBulkActionsToUpdate = new List<Bulk_Action__c>();
            for (Id bulkActionId : mapBulkAction_NeedsContactCreation.keySet()) {
                lstBulkActionsToUpdate.add(new Bulk_Action__c(Id = bulkActionId, Needs_Contact_Creation__c = !mapBulkAction_NeedsContactCreation.get(bulkActionId)));
            }
            update lstBulkActionsToUpdate;
        }
    }

    public void updateParentIssues(Map<Id, Bulk_Action_Contact_Upload_Item__c> mapOld, List<Bulk_Action_Contact_Upload_Item__c> lstRecords) {
        Set<Id> setBulkActionIds = new Set<Id>();
        for (Bulk_Action_Contact_Upload_Item__c bacui : lstRecords) {
            if (mapOld == null || mapOld.get(bacui.Id) == null || mapOld.get(bacui.Id).Issues__c != bacui.Issues__c) {
                setBulkActionIds.add(bacui.Bulk_Action__c);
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

    public void updateBAPUIFinalContactType(Map<Id, Bulk_Action_Contact_Upload_Item__c> mapOld, List<Bulk_Action_Contact_Upload_Item__c> lstRecords) {
        Set<Id> setBACUIIds = new Set<Id>();
        for (Bulk_Action_Contact_Upload_Item__c bacui : lstRecords) {
            if (mapOld == null || mapOld.get(bacui.Id) == null
                    || (mapOld.get(bacui.Id).Final_Contact_Subtype__c != bacui.Final_Contact_Subtype__c)
                    || (mapOld.get(bacui.Id).Final_Contact_Type__c != bacui.Final_Contact_Type__c)
                    || (mapOld.get(bacui.Id).Form_Title__c != bacui.Form_Title__c)) {
                setBACUIIds.add(bacui.Id);
            }
        }

        if (!setBACUIIds.isEmpty()) {
            List<Bulk_Action_Permission_Upload_Item__c> lstBAPUIToUpdate = new List<Bulk_Action_Permission_Upload_Item__c>();
            for (Bulk_Action_Permission_Upload_Item__c bapui : [SELECT Id, Wirehouse__c, Signatory__c, Interested_Party__c, Related_BACUI__c from Bulk_Action_Permission_Upload_Item__c
            where Related_BACUI__c in :setBACUIIds AND Bulk_Action__r.RecordType.DeveloperName = 'Automated_Contact_Permission_Onboarding' AND Bulk_Action__r.Type__c = 'Retail']) {
                lstBAPUIToUpdate.add(bapui);
            }

            if (lstBAPUIToUpdate.size() > 0) {
                update lstBAPUIToUpdate;
            }
        }
    }
}