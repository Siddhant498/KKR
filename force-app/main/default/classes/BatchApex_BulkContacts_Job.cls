@JsonAccess(serializable='always' deserializable='always')
global with sharing class BatchApex_BulkContacts_Job extends CT_PE.BatchApex_Base_Job {

    private List<Bulk_Action__c> lstBulkActions;
    private Set<Id> setBulkActionIdsWithoutContacts;
    private Set<Id> setBulkActionIds;
    private Set<Id> setBulkActionsWithChannel;
    private Map<Id, Set<String>> mapBulkAction_Errors;
    private Id appianTaskRecordTypeId;


    global override Database.QueryLocator start(Database.BatchableContext BC) {
        initialize();
        if(log == null) {
            log = new CT_PE.EventLogger('BatchApex_BulkContacts_Job', 'Batch Apex');
            statistics = new BatchApex_Statistics();
            statistics.StartTime = Datetime.now();
            log.addMessage('Starting job at ' + statistics.StartTime);
        }

        if (appianTaskRecordTypeId == null) {
            appianTaskRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Appian Task').getRecordTypeId();
        }

        mapBulkAction_Errors = new Map<Id, Set<String>>();
        lstBulkActions = [select Id, Channel__c, (SELECT Id FROM Bulk_Action_Contact_Upload_Items__r) from Bulk_Action__c where Status__c='Submitted' and (Needs_Contact_Creation__c=true OR Channel__c = :System.Label.Inquiry_TBA_Channel)];
        setBulkActionIds = new Set<Id>();
        if (setBulkActionIdsWithoutContacts == null) {
            setBulkActionIdsWithoutContacts = new Set<Id>();
        }
        if (setBulkActionsWithChannel == null) {
            setBulkActionsWithChannel = new Set<Id>();
        }

        for (Bulk_Action__c ba : lstBulkActions) {
            Boolean noContacts = true;
            for (Bulk_Action_Contact_Upload_Item__c bacui : ba.Bulk_Action_Contact_Upload_Items__r) {
                noContacts = false;
                break;
            }
            if (noContacts) {
                setBulkActionIdsWithoutContacts.add(ba.Id);
                if (ba.Channel__c == System.Label.Inquiry_TBA_Channel) {
                    setBulkActionsWithChannel.add(ba.Id);
                }
            } else {
                setBulkActionIds.add(ba.Id);
            }
        }

        String queryString = 'select Id, Actioned_Contact__c, Bulk_Action__c, Bulk_Action__r.Contact_Issues__c, Bulk_Action__r.Bypass_Issues__c, Existing_Contact__c, Final_First_Name__c, Final_Middle_Name__c, Final_Last_Name__c, Final_Nickname__c, Final_Contact_Type__c, ' +
                'Final_Contact_Subtype__c, Final_Title__c, Final_Department__c, Final_Work_Phone__c, Final_Email__c, Final_Portal_Email__c, Final_Username__c, Final_Company__c, Issues__c ' +
                'from Bulk_Action_Contact_Upload_Item__c where Bulk_Action__c in :setBulkActionIds order by CreatedDate asc';
        return Database.getQueryLocator(queryString);
    }

    global override void execute(Database.BatchableContext info, List<SObject> scope) {
        system.debug('scope size: ' + scope.size());
        log.addMessage('=== execute ===');
        log.addMessage('scope size: ' + scope.size());

        System.Savepoint objSavePoint = Database.setSavepoint();
        List<Bulk_Action_Contact_Upload_Item__c> lstRecords = (List<Bulk_Action_Contact_Upload_Item__c>) scope;
        List<Bulk_Action_Contact_Upload_Item__c> lstRecordsWithoutIssues = new List<Bulk_Action_Contact_Upload_Item__c>();
        
        for (Bulk_Action_Contact_Upload_Item__c bacui : lstRecords) {
            String sIssues = bacui.Bulk_Action__r.Contact_Issues__c;
            Boolean hasIssues = false;
            if (String.isNotBlank(sIssues)) {
                for (String issue : sIssues.split(';')) {
                    if (String.isNotBlank(issue)) {
                        if ((bacui.Bulk_Action__r.Bypass_Issues__c && issue.contains('*')) || // FECS-11242 - If Bypass Issues and part of inclusion list
                            (!bacui.Bulk_Action__r.Bypass_Issues__c && !issue.containsIgnoreCase('mismatch') && !issue.containsIgnoreCase('multiple existing') && !issue.containsIgnoreCase('missing 2') && !issue.containsIgnoreCase('missing contact title') && !issue.containsIgnoreCase('missing phone number for wire contact'))) { // Ignore Mismatch and Multiple Existing
                            hasIssues = true;
                            system.debug('Issue: ' + issue);
                        }
                    }
                }
            }
            if (hasIssues) {
                if (mapBulkAction_Errors.get(bacui.Bulk_Action__c) == null) {
                    mapBulkAction_Errors.put(bacui.Bulk_Action__c, new Set<String>());
                }
                mapBulkAction_Errors.get(bacui.Bulk_Action__c).add('One or more Bulk Action Contact Upload Items have Issues.');
            }
        }

        for (Bulk_Action_Contact_Upload_Item__c bacui : lstRecords) {
            if (noIssues(bacui.Bulk_Action__c)) {
                lstRecordsWithoutIssues.add(bacui);
            }
        }

        Set<Id> setContactIds = new Set<Id>();
        Set<Id> setDuplicateContactIds = new Set<Id>();
        for (Bulk_Action_Contact_Upload_Item__c uploadItem : lstRecordsWithoutIssues) {
            setBulkActionIds.add(uploadItem.Bulk_Action__c);
            if (uploadItem.Existing_Contact__c != null) {
                if (!setContactIds.add(uploadItem.Existing_Contact__c)) {
                    setDuplicateContactIds.add(uploadItem.Existing_Contact__c);
                }
            }
        }

        Id externalRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('External_Contact').getRecordTypeId();
        Map<Id, Contact> mapContacts = new Map<Id, Contact>([SELECT Id, AccountId, FirstName, LastName, CT_PE__Middle_Name__c, CT_PE__Nickname__c,
                PCMS_Contact_Type__c, Contact_Sub_Type__c, Title, Department, Phone, Email, Portal_Email__c, Portal_Username__c from Contact where Id in :setContactIds]);
        List<Contact> lstContactsToUpsert = new List<Contact>();
        List<Contact> lstDuplicateContactsToUpsert = new List<Contact>();
        List<Bulk_Action_Contact_Upload_Item__c> lstBACUItoUpdate = new List<Bulk_Action_Contact_Upload_Item__c>();
        for (Bulk_Action_Contact_Upload_Item__c uploadItem : lstRecordsWithoutIssues) {
            Contact updateContact;
            if (uploadItem.Existing_Contact__c != null && mapContacts.get(uploadItem.Existing_Contact__c) != null) {
                updateContact = mapContacts.get(uploadItem.Existing_Contact__c);
                uploadItem.Actioned_Contact__c = updateContact.Id;
            } else {
                updateContact = new Contact(RecordTypeId=externalRecordTypeId);
            }


            if (String.isNotBlank(uploadItem.Final_First_Name__c) && updateContact.FirstName != uploadItem.Final_First_Name__c) {
                updateContact.FirstName = uploadItem.Final_First_Name__c;
            }

            if (String.isNotBlank(uploadItem.Final_Middle_Name__c) && updateContact.CT_PE__Middle_Name__c != uploadItem.Final_Middle_Name__c) {
                updateContact.CT_PE__Middle_Name__c = uploadItem.Final_Middle_Name__c;
            }

            if (String.isNotBlank(uploadItem.Final_Last_Name__c) && updateContact.LastName != uploadItem.Final_Last_Name__c) {
                updateContact.LastName = uploadItem.Final_Last_Name__c;
            }

            if (String.isNotBlank(uploadItem.Final_Nickname__c) && updateContact.CT_PE__Nickname__c != uploadItem.Final_Nickname__c) {
                updateContact.CT_PE__Nickname__c = uploadItem.Final_Nickname__c;
            }

            if (String.isNotBlank(uploadItem.Final_Contact_Type__c) && updateContact.PCMS_Contact_Type__c != uploadItem.Final_Contact_Type__c) {
                updateContact.PCMS_Contact_Type__c = uploadItem.Final_Contact_Type__c;
            }

            if (String.isNotBlank(uploadItem.Final_Contact_Subtype__c) && updateContact.Contact_Sub_Type__c != uploadItem.Final_Contact_Subtype__c) {
                updateContact.Contact_Sub_Type__c = uploadItem.Final_Contact_Subtype__c;
            }

            if (String.isNotBlank(uploadItem.Final_Title__c) && updateContact.Title != uploadItem.Final_Title__c) {
                updateContact.Title = uploadItem.Final_Title__c;
            }

            if (String.isNotBlank(uploadItem.Final_Department__c) && updateContact.Department != uploadItem.Final_Department__c) {
                updateContact.Department = uploadItem.Final_Department__c;
            }

            if (String.isNotBlank(uploadItem.Final_Work_Phone__c) && updateContact.Phone != uploadItem.Final_Work_Phone__c) {
                updateContact.Phone = uploadItem.Final_Work_Phone__c;
            }

            if (String.isNotBlank(uploadItem.Final_Email__c) && updateContact.Email != uploadItem.Final_Email__c) {
                updateContact.Email = uploadItem.Final_Email__c;
            }

            if (String.isNotBlank(uploadItem.Final_Portal_Email__c) && updateContact.Portal_Email__c != uploadItem.Final_Portal_Email__c) {
                updateContact.Portal_Email__c = uploadItem.Final_Portal_Email__c;
            }

            if (String.isNotBlank(uploadItem.Final_Username__c) && updateContact.Portal_Username__c != uploadItem.Final_Username__c) {
                updateContact.Portal_Username__c = uploadItem.Final_Username__c;
            }

            if (String.isNotBlank(uploadItem.Final_Company__c) && updateContact.AccountId != uploadItem.Final_Company__c) {
                updateContact.AccountId = uploadItem.Final_Company__c;
            }

            if (setDuplicateContactIds.contains(uploadItem.Existing_Contact__c)) {
                lstDuplicateContactsToUpsert.add(updateContact);
            } else {
                lstContactsToUpsert.add(updateContact);
            }
            lstBACUItoUpdate.add(uploadItem);
        }

        Set<Id> setBulkActionIdsWithErrors = new Set<Id>();
        Map<String, List<String>> mapPortalEmail_Errors = new Map<String, List<String>>(); // FECS-8173
        system.debug('lstContactsToUpsert: ' + lstContactsToUpsert);
        try {
            List<Database.UpsertResult> results = Database.upsert(lstContactsToUpsert, false);
            if (results != null) {
                system.debug('results: ' + results);
                for (Integer i = 0; i < results.size(); i++) {
                    if (!results[i].isSuccess()) {
                        for (Database.Error objError : results[i].getErrors()) {
                            if (mapPortalEmail_Errors.get(lstContactsToUpsert[i].Portal_Email__c) == null) {
                                mapPortalEmail_Errors.put(lstContactsToUpsert[i].Portal_Email__c, new List<String>());
                            }
                            mapPortalEmail_Errors.get(lstContactsToUpsert[i].Portal_Email__c).add(objError.getMessage());
                        }
                    } else {
                        log.addMessage('Contact upserted: ' + results[i].getId());
                    }
                }
            }
        } catch (exception e) {
            Database.rollback(objSavePoint);
            log.addMessage('*** Exception Occurred While Upserting Contacts***');
            log.addError(e.getMessage());

            // 1/15 Fix for error being attached to all records
            for (Bulk_Action_Contact_Upload_Item__c bapui : lstRecordsWithoutIssues) {
                List<String> lstErrors = mapPortalEmail_Errors.get(bapui.Final_Portal_Email__c);
                if (lstErrors != null && !lstErrors.isEmpty()) {
                    if (!setBulkActionIdsWithErrors.contains(bapui.Bulk_Action__c)) {
                        mapBulkAction_Errors.get(bapui.Bulk_Action__c).add(lstErrors[0]);
                        setBulkActionIdsWithErrors.add(bapui.Bulk_Action__c);
                    }
                }
            }
        }

        try {
            // Done like this to prevent updating 2 identical records
            system.debug('lstDuplicateContactsToUpsert: ' + lstDuplicateContactsToUpsert);
            for (Contact c : lstDuplicateContactsToUpsert) {
                List<Database.UpsertResult> resultsDupe = Database.upsert(new List<Contact>{c}, false);
                if (resultsDupe != null) {
                    system.debug('results: ' + resultsDupe);
                    for (Integer i = 0; i < resultsDupe.size(); i++) {
                        if (!resultsDupe[i].isSuccess()) {
                            if (String.isNotBlank(c.Portal_Email__c)) {
                                for (Database.Error objError : resultsDupe[i].getErrors()) {
                                    if (mapPortalEmail_Errors.get(c.Portal_Email__c) == null) {
                                        mapPortalEmail_Errors.put(c.Portal_Email__c, new List<String>());
                                    }
                                    mapPortalEmail_Errors.get(c.Portal_Email__c).add(objError.getMessage());
                                }
                            }
                            log.addMessage('Contact failed to upsert: ' + c.Portal_Email__c);
                        } else {
                            log.addMessage('Contact upserted: ' + resultsDupe[i].getId());
                        }
                    }
                }
            }
        } catch (exception e) {
            Database.rollback(objSavePoint);
            log.addMessage('*** Exception Occurred While Upserting Contacts***');
            log.addError(e.getMessage());

            // 1/15 Fix for error being attached to all records
            for (Bulk_Action_Contact_Upload_Item__c bapui : lstRecordsWithoutIssues) {
                List<String> lstErrors = mapPortalEmail_Errors.get(bapui.Final_Portal_Email__c);
                if (lstErrors != null && !lstErrors.isEmpty()) {
                    if (!setBulkActionIdsWithErrors.contains(bapui.Bulk_Action__c)) {
                        mapBulkAction_Errors.get(bapui.Bulk_Action__c).add(lstErrors[0]);
                        setBulkActionIdsWithErrors.add(bapui.Bulk_Action__c);
                    }
                }
            }
        }

        for (Bulk_Action_Contact_Upload_Item__c uploadItem : lstBACUItoUpdate) {
            if (mapPortalEmail_Errors.get(uploadItem.Final_Portal_Email__c) != null) {
                uploadItem.Contact_Created__c = false;
                uploadItem.Issues__c = truncateString(String.join(mapPortalEmail_Errors.get(uploadItem.Final_Portal_Email__c), '\n'), 255);

                if (mapBulkAction_Errors.get(uploadItem.Bulk_Action__c) == null) {
                    mapBulkAction_Errors.put(uploadItem.Bulk_Action__c, new Set<String>());
                }
                mapBulkAction_Errors.get(uploadItem.Bulk_Action__c).addAll(mapPortalEmail_Errors.get(uploadItem.Final_Portal_Email__c));
            } else {
                uploadItem.Contact_Created__c = true;
                if (uploadItem.Actioned_Contact__c == null) {
                    system.debug('uploadItem.Final_Email__c: ' + uploadItem.Final_Email__c);
                    for (Contact c : lstContactsToUpsert) {
                        system.debug('c.Email: ' + c.Email);
                        if (c.Email == uploadItem.Final_Email__c) {
                            uploadItem.Actioned_Contact__c = c.Id;
                            break;
                        }
                    }
                }
            }
        }
        

        try {
            system.debug('lstBACUItoUpdate: ' + lstBACUItoUpdate);
            update lstBACUItoUpdate;
        } catch (exception e) {
            Database.rollback(objSavePoint);
            log.addMessage('*** Exception Occurred While Updating BACUI ***');
            log.addError(e.getMessage());

            for (Bulk_Action_Contact_Upload_Item__c bapui : lstRecordsWithoutIssues) {
                if (!setBulkActionIdsWithErrors.contains(bapui.Bulk_Action__c)) {
                    mapBulkAction_Errors.get(bapui.Bulk_Action__c).add(e.getMessage());
                    setBulkActionIdsWithErrors.add(bapui.Bulk_Action__c);
                }
            }
        }

        if (setBulkActionIdsWithErrors.size() > 0) {
            log.addMessage('Bulk Actions with issues: ' + String.join(new List<Id>(setBulkActionIdsWithErrors), ', '));
        }
    }

    global override void finish(Database.BatchableContext BC) {
        List<Bulk_Action__c> lstBulkActionsToUpdate = new List<Bulk_Action__c>();
        for (Id bulkActionId : setBulkActionIds) {
            if (!setBulkActionIdsWithoutContacts.contains(bulkActionId)) {
                Bulk_Action__c bulkAction = new Bulk_Action__c(Id=bulkActionId);
                if (mapBulkAction_Errors.get(bulkActionId) != null) {
                    List<String> lstErrors = new List<String>(mapBulkAction_Errors.get(bulkActionId));
                    String errorMessage = String.join(lstErrors, '\n');
                    bulkAction.Status__c = 'Pending RIO Support';
                    bulkAction.Error_Log__c = errorMessage.length() > 130000 ? errorMessage.substring(0, 130000) : errorMessage;
                } else {
                    //bulkAction.Status__c = 'Completed';
                    bulkAction.Error_Log__c = null;
                    bulkAction.Needs_Contact_Creation__c = false;
                }
                lstBulkActionsToUpdate.add(bulkAction);
            }
        }

        if (setBulkActionIdsWithoutContacts.size() > 0) {
            Map<Id, Bulk_Action__c> mapBulkActions = new Map<Id, Bulk_Action__c>([SELECT Id, Related_Holding__c FROM Bulk_Action__c WHERE Id IN :setBulkActionIdsWithoutContacts]);
            List<Case> lstInquiriesToInsert = new List<Case>();
            List<Bulk_Action__c> lstBulkActionsToDelete = new List<Bulk_Action__c>();
            for (Id bulkActionId : setBulkActionIdsWithoutContacts) {
                if (setBulkActionsWithChannel.contains(bulkActionId)) {
                    lstInquiriesToInsert.add(createInquiryFromTBA(mapBulkActions.get(bulkActionId)));
                    lstBulkActionsToDelete.add(new Bulk_Action__c(Id=bulkActionId));
                } else {
                    Bulk_Action__c bulkAction = new Bulk_Action__c(Id=bulkActionId);
                    bulkAction.Status__c = 'Rejected';
                    bulkAction.Error_Log__c = 'No BACUI Found';
                    // bulkAction.Needs_Contact_Creation__c = false;
                    lstBulkActionsToUpdate.add(bulkAction);
                }
            }

            if (lstInquiriesToInsert.size() > 0) {
                try {
                    CT_UI.Common_Database.secureInsert2(lstInquiriesToInsert);
                } catch (Exception e) {
                    log.addMessage('Failed to insert Inquiry.');
                }
            }

            if (lstBulkActionsToDelete.size() > 0) {
                delete lstBulkActionsToDelete;
            }
        }

        update lstBulkActionsToUpdate;

        log.addMessage('=== finish ===');
        log.addMessage('End Time: ' + Datetime.now());
        log.writeLog();
    }

    // If ba has no Issues, return True
    private boolean noIssues(Id baId) {
        if (mapBulkAction_Errors.get(baId) == null) {
            return true;
        }
        return false;
    }

    // Record Type = "Appian Task"
    //L0 Inquiry Type = "Onboarding"
    //L1 Inquiry Type = "Automated Contact & Permission Onboarding"
    //L2 Inquiry Type = "Missing Contact Form"
    //Status = "Not Started"
    //Owner = Jasmine Law (SF User ID = 0051H000009hK9nQAE)
    private Id appianRecordTypeId;
    private Case createInquiryFromTBA(Bulk_Action__c currentTBA) {
        if (appianRecordTypeId == null) {
            appianRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Data_Governance').getRecordTypeId();
        }
        
        Case newInquiry = new Case();
        newInquiry.RecordTypeId = appianRecordTypeId;
        newInquiry.L0_L1_Inquiry_Type__c = 'Automated Contact & Permission Onboarding (Onboarding)';
        newInquiry.L2_Inquiry_Type__c = 'Missing Contact Form';
        newInquiry.ContactId = System.Label.Inquiry_NAContact;
        newInquiry.AccountId = System.Label.Inquiry_KKRCompanyId;
        newInquiry.OwnerId = System.Label.Inquiry_MWDOwner;
        newInquiry.Status = 'Not Started';
        newInquiry.Related_Holding__c = currentTBA.Related_Holding__c;
        newInquiry.Origin = 'TBA';
        newInquiry.Comments = currentTBA.Id;
        
        return newInquiry;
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
}