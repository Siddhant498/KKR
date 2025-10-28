@JsonAccess(serializable='always' deserializable='always')
global with sharing class BatchApex_BulkContacts_Job extends CT_PE.BatchApex_Base_Job {

    private EventLogWrapper logWrapper {get; set;}
    private List<Bulk_Action__c> lstBulkActions;
    private Set<Id> setBulkActionIds;
    private Map<Id, Set<String>> mapBulkAction_Errors;


    global override Database.QueryLocator start(Database.BatchableContext BC) {
        logWrapper = new EventLogWrapper();
        logWrapper.addDescriptionLine('=== start ===');
        logWrapper.addDescriptionLine('Start Time: ' + Datetime.now());

        mapBulkAction_Errors = new Map<Id, Set<String>>();
        lstBulkActions = [select Id from Bulk_Action__c where Status__c='Submitted' and Needs_Contact_Creation__c=true];
        setBulkActionIds = new Set<Id>();

        for (Bulk_Action__c ba : lstBulkActions) {
            setBulkActionIds.add(ba.Id);
        }

        String queryString = 'select Id, Actioned_Contact__c, Bulk_Action__c, Existing_Contact__c, Final_First_Name__c, Final_Middle_Name__c, Final_Last_Name__c, Final_Nickname__c, Final_Contact_Type__c, ' +
                'Final_Contact_Subtype__c, Final_Title__c, Final_Department__c, Final_Work_Phone__c, Final_Email__c, Final_Portal_Email__c, Final_Username__c, Final_Company__c, Issues__c ' +
                'from Bulk_Action_Contact_Upload_Item__c where Bulk_Action__c in :setBulkActionIds';
        return Database.getQueryLocator(queryString);
    }

    global override void execute(Database.BatchableContext info, List<SObject> scope) {
        system.debug('scope size: ' + scope.size());
        logWrapper.addDescriptionLine('=== execute ===');
        logWrapper.addDescriptionLine('scope size: ' + scope.size());

        System.Savepoint objSavePoint = Database.setSavepoint();
        List<Bulk_Action_Contact_Upload_Item__c> lstRecords = (List<Bulk_Action_Contact_Upload_Item__c>) scope;
        List<Bulk_Action_Contact_Upload_Item__c> lstRecordsWithoutIssues = new List<Bulk_Action_Contact_Upload_Item__c>();

        for (Bulk_Action_Contact_Upload_Item__c bacui : lstRecords) {
            Boolean hasIssues = false;
            if (String.isNotBlank(bacui.Issues__c) && bacui.Issues__c.contains(';')) {
                for (String issue : bacui.Issues__c.split(';')) {
                    if (String.isNotBlank(issue) && !issue.containsIgnoreCase('mismatch') && !issue.containsIgnoreCase('multiple existing')) {
                        hasIssues = true;
                    }
                }
            }
            if (!hasIssues) {
                lstRecordsWithoutIssues.add(bacui);
            }
        }
        try {
            Set<Id> setContactIds = new Set<Id>();
            for (Bulk_Action_Contact_Upload_Item__c uploadItem : lstRecordsWithoutIssues) {
                setBulkActionIds.add(uploadItem.Bulk_Action__c);
                setContactIds.add(uploadItem.Existing_Contact__c);
            }

            Id externalRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('External_Contact').getRecordTypeId();
            Map<Id, Contact> mapContacts = new Map<Id, Contact>([SELECT Id, AccountId, FirstName, LastName, CT_PE__Middle_Name__c, CT_PE__Nickname__c,
                    PCMS_Contact_Type__c, Contact_Sub_Type__c, Title, Department, Phone, Email, Portal_Email__c, Portal_Username__c from Contact where Id in :setContactIds]);
            List<Contact> lstContactsToUpsert = new List<Contact>();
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

                lstContactsToUpsert.add(updateContact);
                lstBACUItoUpdate.add(uploadItem);
            }


            system.debug('lstContactsToUpsert: ' + lstContactsToUpsert);
            List<Database.UpsertResult> results = Database.upsert(lstContactsToUpsert, false);
            Map<String, List<String>> mapPortalEmail_Errors = new Map<String, List<String>>(); // FECS-8173
            if (results != null) {
                system.debug('results: ' + results);
                for(Integer i = 0; i < results.size(); i++) {
                    if(!results[i].isSuccess()) {
                        for(Database.Error objError : results[i].getErrors()) {
                            if (mapPortalEmail_Errors.get(lstContactsToUpsert[i].Portal_Email__c) == null) {
                                mapPortalEmail_Errors.put(lstContactsToUpsert[i].Portal_Email__c, new List<String>());
                            }
                            mapPortalEmail_Errors.get(lstContactsToUpsert[i].Portal_Email__c).add(objError.getMessage());
                        }
                    }
                }
            }


            for (Bulk_Action_Contact_Upload_Item__c uploadItem : lstBACUItoUpdate) {
                if (mapPortalEmail_Errors.get(uploadItem.Final_Portal_Email__c) != null) {
                    uploadItem.Contact_Created__c = false;
                    uploadItem.Issues__c = String.join(mapPortalEmail_Errors.get(uploadItem.Final_Portal_Email__c), '\n');

                    if (mapBulkAction_Errors.get(uploadItem.Bulk_Action__c) == null) {
                        mapBulkAction_Errors.put(uploadItem.Bulk_Action__c, new Set<String>());
                    }
                    mapBulkAction_Errors.get(uploadItem.Bulk_Action__c).addAll(mapPortalEmail_Errors.get(uploadItem.Final_Portal_Email__c));
                } else {
                    uploadItem.Contact_Created__c = true;
                    if (uploadItem.Actioned_Contact__c == null) {
                        for (Contact c : lstContactsToUpsert) {
                            if (c.Email == uploadItem.Final_Email__c) {
                                uploadItem.Actioned_Contact__c = c.Id;
                                break;
                            }
                        }
                    }
                }
            }

            update lstBACUItoUpdate;

        } catch (exception e) {
            Database.rollback(objSavePoint);
            logWrapper.addDescriptionLine('*** Exception Occurred ***');
            logWrapper.addException(e);

            Set<Id> setBulkActionIdsWithErrors = new Set<Id>();
            for (Bulk_Action_Contact_Upload_Item__c bapui : lstRecordsWithoutIssues) {
                if (!setBulkActionIdsWithErrors.contains(bapui.Bulk_Action__c)) {
                    mapBulkAction_Errors.get(bapui.Bulk_Action__c).add(e.getMessage());
                    setBulkActionIdsWithErrors.add(bapui.Bulk_Action__c);
                }
            }
        }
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
            } else {
                //bulkAction.Status__c = 'Completed';
                bulkAction.Error_Log__c = null;
                bulkAction.Needs_Contact_Creation__c = false;
            }
            lstBulkActionsToUpdate.add(bulkAction);
        }

        update lstBulkActionsToUpdate;

        logWrapper.addDescriptionLine('=== finish ===');
        logWrapper.addDescriptionLine('End Time: ' + Datetime.now());
        logWrapper.writeLog();
    }

    //private class BatchApex_BulkContacts_Job_Exception extends Exception { }

    private class EventLogWrapper {
        private Map<String,String> params {get; set;}
        private String description {get; set;}
        private String exceptionDescription {get; set;}

        public EventLogWrapper() {
            params = new Map<String,String>();
            description = '';
            exceptionDescription = '';
        }

        public void addDescriptionLine(String value) {
            description += value + '\n';
        }

        public void addException(Exception e) {
            exceptionDescription += '[line ' + e.getLineNumber() + '] : ' + e.getMessage() + '\n';
            exceptionDescription += e.getStackTraceString() + '\n';
            exceptionDescription += e.getTypeName() + '\n';
            exceptionDescription += e.getCause() + '\n';
        }

        public void writeLog() {
            if (description.length() >= 32768) description = description.substring(0, 32767);

            CT_PE__System_Event_Log__c eventLog = new CT_PE__System_Event_Log__c(
                    CT_PE__Source_Type__c = 'Batch Apex',
                    CT_PE__Source_Name__c = 'BatchApex_BulkContact_Job',
                    CT_PE__Event_Description__c = description,
                    CT_PE__Source_Parameters__c = params + ''
            );
            if (String.isNotEmpty(exceptionDescription)) {
                eventLog.CT_PE__Exception_Occured__c = true;
                eventLog.CT_PE__Exception_Description__c = exceptionDescription;
            }
            CT_UI.Common_Database.secureInsert2(eventLog);
        }
    }
}