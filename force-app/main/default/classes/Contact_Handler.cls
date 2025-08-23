public class Contact_Handler {

    public void clearFieldsOnClone(List<Contact> lstContacts) {
        for (Contact c : lstContacts) {
            if (c.isClone()) {
                c.CT_PE__Migration_Id__c = null;
                c.HRDM_Id__c = null;
                c.Employee_Id__c = null;
                c.Contact_Id__c = null;
                c.CPGContactID__c = null;
            }
        }
    }

    public void deleteCPGContactPermissions(Map<Id, Contact> mapOld, List<Contact> lstContacts) {
        Map<String, Schema.RecordTypeInfo> mapContactRecordTypes = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName();
        Set<Id> setChangedContacts = new Set<Id>();
        
        for (Contact c : lstContacts) {
            // if recordtype: External_Contact -> CPG_Contact or Mailing_Only_Contact -> CPG_Contact
            if (c.RecordTypeId == mapContactRecordTypes.get('CPG_Contact').getRecordTypeId() &&
                    mapOld.get(c.Id) != null &&
                    ((mapOld.get(c.Id).RecordTypeId == mapContactRecordTypes.get('External_Contact').getRecordTypeId()) ||
                            (mapOld.get(c.Id).RecordTypeId == mapContactRecordTypes.get('Mailing_Only_Contact').getRecordTypeId()))) {
                setChangedContacts.add(c.Id);
            }
        }

        if (!setChangedContacts.isEmpty()) {
            BatchApex_DeleteContactPermissions_Job batchJob = new BatchApex_DeleteContactPermissions_Job(setChangedContacts);
            Database.executeBatch(batchJob);
        }
    }

    /*public void updateRelatedBulkActionContactUploadItems(Map<Id, Contact> mapOld, List<Contact> lstContacts) {
        List<String> lstTrackedFields = new List<String>{
                'AccountId', 'Email', 'Portal_Email__c', 'FirstName',
                'LastName', 'CT_PE__Middle_Name__c', 'CT_PE__Nickname__c', 'PCMS_Contact_Type__c', 'Contact_Sub_Type__c',
                'Department', 'Title', 'Phone'
        };
        Set<Id> setUpdatedContactIds = new Set<Id>();
        for (Contact c : lstContacts) {
            for (String trackedField : lstTrackedFields) {
                if (mapOld.get(c.Id).get(trackedField) != c.get(trackedField)) {
                    setUpdatedContactIds.add(c.Id);
                }
            }
        }

        if (setUpdatedContactIds.size() > 0) {
            List<Bulk_Action_Contact_Upload_Item__c> lstBACUIs = [select Id, Existing_Contact__c, Bulk_Action__c, Issues__c, Holding_Company__c,
                    Final_Contact_Type__c, Form_Contact_Type__c, Form_Contact_Subtype__c, Form_Department__c, Form_Email__c, Form_First_Name__c,
                    Form_Middle_Name__c, Form_Last_Name__c, Form_Nickname__c, Form_Title__c, Form_Portal_Email__c, Form_Mailing_Address_Temp__c, Form_Work_Phone__c
                from Bulk_Action_Contact_Upload_Item__c where Existing_Contact__c in :setUpdatedContactIds and Bulk_Action__r.Status__c = null];
            BulkActionContactUploadItem_Handler bacuiHandler = new BulkActionContactUploadItem_Handler();
            bacuiHandler.setFinalFields(lstBACUIs);
            update lstBACUIs;
        }
    }*/
    public void disableWSNonRIO(Map<Id, Contact> mapOld, List<Contact> lstContacts) {

        for (Contact c : lstContacts) {
        Contact oldrec=mapOld.get(c.id);
            if(oldrec!=null && oldrec.RIO_Contact__c != null && oldrec.RIO_Contact__c == true &&  c.RIO_Contact__c == false ) {
            c.Discretionary_Website_Access__c=false;
                  c.Web_Access__c=false;
             }

            if(oldrec!=null && oldrec.RIO_Override__c != null && oldrec.RIO_Override__c == true &&
               c.RIO_Override__c == false ) {
                c.Web_Access__c=false;
            }
            if(oldrec!=null && String.isnotblank(oldrec.Email)&& String.isnotblank(c.Email) && oldrec.Email != c.Email){
               c.Has_hard_bounced__c=false;
            }
            }
     }

    // FECS-10404
    // RIO should delete all of the Contact’s Permissions
    // [asynchronous batch job] when RIO Contact is false
    public void deletePermissionsOnRIOContactChange(Map<Id, Contact> mapContacts) {
        system.debug('deletePermissionsOnRIOContactChange');
        List<Id> lstNonRIOContacts = new List<Id>();
        for (Id contactId : mapContacts.keySet()) {
            if (!mapContacts.get(contactId).RIO_Contact__c) {
                lstNonRIOContacts.add(contactId);
            }
        }

        system.debug('lstNonRIOContacts: ' + lstNonRIOContacts);
        // Done this way so a query won't fire if all contacts are RIO
        if (!lstNonRIOContacts.isEmpty()) {
            List<Contact> lstContacts = new List<Contact>();
            Map<Id, String> mapContactNames = new Map<Id, String>();
            List<Id> lstContactIds = new List<Id>();

            // Check if running Contact is not RIO and that it has permissions related to it
            for (Contact c : [SELECT Id, Name, (SELECT Id FROM CT_PE__Permissions__r LIMIT 1) FROM Contact WHERE Id IN :lstNonRIOContacts]) {
                if (c.CT_PE__Permissions__r.size() > 0) {
                    lstContacts.add(c);
                    mapContactNames.put(c.Id, c.Name);
                    lstContactIds.add(c.Id);
                }
            }

            if (!lstContacts.isEmpty()) {
                // Check for Dupes
                Set<Id> setDuplicateIds = new Set<Id>();
                system.debug('lstContactIds: ' + lstContactIds);
                for (CT_PE__Bulk_Action_Item__c bai : [SELECT Id, CT_PE__Unique_Key_Values__c FROM CT_PE__Bulk_Action_Item__c WHERE CT_PE__Unique_Key_Fields__c='CT_PE__Contact__c' AND CT_PE__Unique_Key_Values__c IN :lstContactIds AND Contact__c IN :lstContactIds and CT_PE__Bulk_Action__r.CT_PE__Status__c!='Completed']) {
                    setDuplicateIds.add(bai.CT_PE__Unique_Key_Values__c);
                }

                system.debug('setDuplicateIds: ' + setDuplicateIds);

                List<String> lstFilters = new List<String>();
                List<String> lstContactNames = new List<String>();
                for (Contact c : lstContacts) {
                    if (!setDuplicateIds.contains(c.Id)) {
                        lstFilters.add('CT_PE__Contact__c=\'' + c.Id + '\'');
                        lstContactNames.add(mapContactNames.get(c.Id));
                    }
                }

                if (lstFilters.size() > 0) {

                    List<CT_PE__Bulk_Action__c> lstDeleteBulkActions = new List<CT_PE__Bulk_Action__c>();
                    while (lstFilters.size() > 50) {
                        List<String> lstTempNames = new List<String>();
                        List<String> lstTempFilters = new List<String>();
                        List<String> lstNewNames = new List<String>();
                        List<String> lstNewFilters = new List<String>();
                        for (Integer i=0; i < lstFilters.size(); i++) {
                            if (i < 50) {
                                lstTempNames.add(lstContactNames[i]);
                                lstTempFilters.add(lstFilters[i]);
                            } else {
                                lstNewNames.add(lstContactNames[i]);
                                lstNewFilters.add(lstFilters[i]);
                            }
                        }

                        CT_PE__Bulk_Action__c deleteBulkAction = new CT_PE__Bulk_Action__c(
                                Name = truncateString('Delete Permissions from ' + String.join(lstTempNames, ', '), 80),
                                CT_PE__Type__c = 'Permission',
                                CT_PE__Filter__c = '(' + String.join(lstTempFilters, ' AND ') + ')',
                                CT_PE__Status__c = 'Submitted'
                        );
                        lstDeleteBulkActions.add(deleteBulkAction);

                        lstContactNames = lstNewNames;
                        lstFilters = lstNewFilters;
                    }

                    CT_PE__Bulk_Action__c deleteBulkAction = new CT_PE__Bulk_Action__c(
                            Name = truncateString('Delete Permissions from ' + String.join(lstContactNames, ', '), 80),
                            CT_PE__Type__c = 'Permission',
                            CT_PE__Filter__c = '(' + String.join(lstFilters, ' AND ') + ')',
                            CT_PE__Status__c = 'Submitted'
                    );
                    lstDeleteBulkActions.add(deleteBulkAction);

                    insert lstDeleteBulkActions;

                    List<CT_PE__Bulk_Action_Item__c> lstBulkActionItemsToInsert = new List<CT_PE__Bulk_Action_Item__c>();
                    for (Contact c : lstContacts) {
                        if (!setDuplicateIds.contains(c.Id)) {
                            CT_PE__Bulk_Action_Item__c deleteBAI = new CT_PE__Bulk_Action_Item__c(
                                    CT_PE__Bulk_Action__c = deleteBulkAction.Id,
                                    CT_PE__Source_Field__c = 'CT_PE__Contact__c',
                                    CT_PE__Source_Value__c = c.Id,
                                    CT_PE__Source_Label__c = mapContactNames.get(c.Id),
                                    CT_PE__Unique_Key_Fields__c = 'CT_PE__Contact__c',
                                    CT_PE__Unique_Key_Values__c = c.Id,
                                    CT_PE__Unique_Key_Labels__c = mapContactNames.get(c.Id),
                                    CT_PE__Type__c = 'Delete',
                                    Contact__c = c.Id
                            );
                            lstBulkActionItemsToInsert.add(deleteBAI);
                        }
                    }
                    insert lstBulkActionItemsToInsert;
                }
            }
        }
    }

    private String truncateString(String s, Integer len) {
        if (String.isNotBlank(s)) {
            Integer maxSize = len!=null?len:255;
            if (s.length() > maxSize) {
                s = s.substring(0,maxSize);
            }
        }
        return s;
    }

    // PR-3926
    // After Save
    public void cpgUpdates(Map<Id, Contact> mapOld, List<Contact> lstContacts) {
        //Need to turn this into a label or something
        //String dataAdministratorUsername = 'kkr_if_dataadmin@kkr.com.deal.full';
        String dataAdministratorUsername = System.Label.CT_Data_Admin;

        // Start Condition: bypass for Data Administrator user
        if (UserInfo.getUserName().equalsIgnoreCase(dataAdministratorUsername)) return;

        // Get RecordType List
        Map<Id, String> mapRecordTypeId_DeveloperName = new Map<Id, String>();
        for (RecordTypeInfo rti : Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().values()) {
            mapRecordTypeId_DeveloperName.put(rti.getRecordTypeId(), rti.getDeveloperName());
        }

        // Get Account List
        Set<Id> setAccountsIds = new Set<Id>();
        for (Contact newContact : lstContacts) {
            Contact oldContact = mapOld != null ? mapOld.get(newContact.Id) : null;
            setAccountsIds.add(newContact.AccountId);
            if(oldContact!=null) setAccountsIds.add(oldContact.AccountId);
        }
        Map<Id, Account> mapAccounts = new Map<Id, Account>([SELECT Id, Name, RecordType.DeveloperName FROM Account WHERE Id IN :setAccountsIds]);

        Set<String> setAllowedRecordTypes = new Set<String>{
                'Internal_Contact',
                'CPG_Contact',
                'FA_Contact',
                'External_Contact',
                'CKA'
        };

        List<Record_Event__e> lstRecordEventsToPublish = new List<Record_Event__e>();
        List<Contact> lstContactsToUpdate = new List<Contact>();
        for (Contact newContact : lstContacts) {
            Contact oldContact = mapOld != null ? mapOld.get(newContact.Id) : null;

            // Contact New
            // Necessary to be on After save because Autonumbers aren't calculated until after insert
            System.debug(LoggingLevel.FINEST, 'newContact.Contact_Id__c: ' + newContact.Contact_Id__c);
            System.debug(LoggingLevel.FINEST, 'newContact.RecordTypeId: ' + mapRecordTypeId_DeveloperName.get(newContact.RecordTypeId));
            if (newContact.Contact_Id__c == null && setAllowedRecordTypes.contains(mapRecordTypeId_DeveloperName.get(newContact.RecordTypeId))) {
                Contact updatedContact = new Contact(Id=newContact.Id);
                updatedContact.Contact_Id__c = newContact.Contact_ID_AutoNumber__c;
                lstContactsToUpdate.add(updatedContact);
                // continue;
            }

            // Contact Update
            if (isContactUpdate(oldContact, newContact, mapRecordTypeId_DeveloperName)) {
                lstRecordEventsToPublish.add(new Record_Event__e(
                        Event_Type__c = 'update',
                        Object_Name__c = 'Contact',
                        Record_Id__c = newContact.Contact_Id__c,
                        Record_Name__c = newContact.Name
                ));
                // continue;
            }

            // Contact Convert
            System.debug('isRIOContact new: ' + isRIOContact(newContact, mapRecordTypeId_DeveloperName, mapAccounts));
            System.debug('isRIOContact old: ' + isRIOContact(oldContact, mapRecordTypeId_DeveloperName, mapAccounts));
            if (isRIOContact(newContact, mapRecordTypeId_DeveloperName, mapAccounts) && !isRIOContact(oldContact, mapRecordTypeId_DeveloperName, mapAccounts)) {
                System.debug('in this if statement');
                lstRecordEventsToPublish.add(new Record_Event__e(
                        Event_Type__c = 'convert',
                        Object_Name__c = 'Contact',
                        Record_Id__c = newContact.Contact_Id__c,
                        Record_Name__c = newContact.Name
                ));
                continue;
            }

            // Contact Release
            if (!newContact.RIO_Contact__c && (oldContact == null || oldContact.RIO_Contact__c != newContact.RIO_Contact__c)) {
                lstRecordEventsToPublish.add(new Record_Event__e(
                        Event_Type__c = 'release',
                        Object_Name__c = 'Contact',
                        Record_Id__c = newContact.Contact_Id__c,
                        Record_Name__c = newContact.Name
                ));
                Contact updatedContact = new Contact(Id=newContact.Id);
                updatedContact.ConvertedToCPG__c = true;
                updatedContact.Discretionary_Website_Access__c = false;
                updatedContact.Web_Access__c = false;
                lstContactsToUpdate.add(updatedContact);
                continue;
            }

            // Contact Delete
            if (newContact.Deleted__c && (oldContact==null || !oldContact.Deleted__c) && newContact.CPGContactID__c != null) {
                lstRecordEventsToPublish.add(new Record_Event__e(
                        Event_Type__c = 'delete',
                        Object_Name__c = 'Contact',
                        Record_Id__c = newContact.Contact_Id__c,
                        Record_Name__c = newContact.Name
                ));
                Contact updatedContact = new Contact(Id=newContact.Id);
                updatedContact.CPGContactID__c = null;
                lstContactsToUpdate.add(updatedContact);
                continue;
            }

            // Contact Archive
            if (newContact.Archived__c && (oldContact==null || !oldContact.Archived__c)) {
                lstRecordEventsToPublish.add(new Record_Event__e(
                        Event_Type__c = 'archive',
                        Object_Name__c = 'Contact',
                        Record_Id__c = newContact.Contact_Id__c,
                        Record_Name__c = newContact.Name
                ));
            }
        }
        if (!lstContactsToUpdate.isEmpty()) {
            System.debug(LoggingLevel.FINE, 'Updating Contacts: ' + lstContactsToUpdate);
            update lstContactsToUpdate;
        }
        System.debug('lstRecordEventsToPublish: ' + lstRecordEventsToPublish);
        if (!lstRecordEventsToPublish.isEmpty()) {
            List<Database.SaveResult> results = EventBus.publish(lstRecordEventsToPublish);

            // Inspect publishing result for each event
            for (Database.SaveResult sr : results) {
                if (sr.isSuccess()) {
                    System.debug('Successfully published event.');
                } else {
                    for (Database.Error err : sr.getErrors()) {
                        System.debug('Error returned: ' +
                                err.getStatusCode() +
                                ' - ' +
                                err.getMessage());
                    }
                }
            }
        }
    }

    private Boolean isContactUpdate(Contact oldContact, Contact newContact, Map<Id, String> mapRecordTypes) {
        String recordTypeDeveloperName = mapRecordTypes.get(newContact.RecordTypeId);
        if ((recordTypeDeveloperName == 'Internal_Contact' || recordTypeDeveloperName == 'CPG_Contact' || recordTypeDeveloperName == 'FA_Contact' || newContact.RIO_Contact__c)
            &&
            (
                oldContact == null ||
                oldContact.Id == null ||
                oldContact.MailingStreet            != newContact.MailingStreet ||
                oldContact.MobilePhone              != newContact.MobilePhone ||
                oldContact.MailingCity              != newContact.MailingCity ||
                oldContact.MailingCountry           != newContact.MailingCountry ||
                oldContact.Department               != newContact.Department ||
                oldContact.Portal_Email__c          != newContact.Portal_Email__c ||
                oldContact.Email                    != newContact.Email ||
                oldContact.Fax                      != newContact.Fax ||
                oldContact.FirstName                != newContact.FirstName ||
                oldContact.LastName                 != newContact.LastName ||
                oldContact.CT_PE__Middle_Name__c    != newContact.CT_PE__Middle_Name__c ||
                oldContact.Salutation               != newContact.Salutation ||
                oldContact.CT_PE__Nickname__c       != newContact.CT_PE__Nickname__c ||
                oldContact.Phone                    != newContact.Phone ||
                oldContact.MailingState             != newContact.MailingState ||
                oldContact.Suffix__c                != newContact.Suffix__c ||
                oldContact.AccountId                != newContact.AccountId ||
                oldContact.Portal_Username__c       != newContact.Portal_Username__c ||
                oldContact.Discretionary_Website_Access__c    != newContact.Discretionary_Website_Access__c ||
                oldContact.Web_Access__c            != newContact.Web_Access__c ||
                oldContact.OPL_Access__c            != newContact.OPL_Access__c ||
                oldContact.Use_Windows_ID__c        != newContact.Use_Windows_ID__c ||
                oldContact.PE_Trigger__c            != newContact.PE_Trigger__c ||
                oldContact.PCMS_Contact_Type__c     != newContact.PCMS_Contact_Type__c ||
                oldContact.Contact_Sub_Type__c      != newContact.Contact_Sub_Type__c ||
                oldContact.X2FA_Exempt__c           != newContact.X2FA_Exempt__c ||
                oldContact.Title                    != newContact.Title
            )
        ) {
            return true;
        }
        if(oldContact != null && newContact != null &&
            (
                oldContact.Committees__c    != newContact.Committees__c ||
                oldContact.Citizenship__c   != newContact.Citizenship__c ||
                oldContact.Country_Team__c  != newContact.Country_Team__c ||
                oldContact.Cost_Center__c   != newContact.Cost_Center__c ||
                oldContact.Functional_Area__c != newContact.Functional_Area__c ||
                oldContact.Entity__c        != newContact.Entity__c ||
                oldContact.Inquiry_Team__c  != newContact.Inquiry_Team__c ||
                oldContact.Industry__c      != newContact.Industry__c ||
                oldContact.Job_Group__c     != newContact.Job_Group__c ||
                oldContact.Job_Title__c     != newContact.Job_Title__c ||
                oldContact.Profit_Center__c != newContact.Profit_Center__c ||
                oldContact.Title_Group__c   != newContact.Title_Group__c ||
                oldContact.Status_Category__c != newContact.Status_Category__c ||
                (oldContact.Archived__c != newContact.Archived__c && !newContact.Archived__c) ||
                (oldContact.Deleted__c != newContact.Deleted__c && !newContact.Deleted__c) ||
                (recordTypeDeveloperName == 'CPG_Contact' && (oldContact.OPL_Access__c != newContact.OPL_Access__c || oldContact.Web_Access__c != newContact.Web_Access__c || oldContact.Discretionary_Website_Access__c != newContact.Discretionary_Website_Access__c))
            )
        ) {
            return true;
        }
        return false;
    }
    /*
    OR(
        AND(
            OR(
                ({!$Record.RecordType.Name} ='Internal Contact'),
                ({!$Record.RecordType.Name} ='CPG Contact'),
                ({!$Record.RecordType.Name} ='FA Contact'),
                {!$Record.RIO_Contact__c}
            ),
            OR(
                ISNEW(),
                ISCHANGED({!$Record.MailingStreet}),
                ISCHANGED({!$Record.MobilePhone}),
                ISCHANGED({!$Record.MailingCity}),
                ISCHANGED({!$Record.MailingCountry}),
                ISCHANGED({!$Record.Department}),
                ISCHANGED({!$Record.Portal_Email__c}),
                ISCHANGED({!$Record.Email}),
                ISCHANGED({!$Record.Fax}),
                ISCHANGED({!$Record.FirstName}),
                ISCHANGED({!$Record.LastName}),
                ISCHANGED({!$Record.CT_PE__Middle_Name__c} ),
                ISCHANGED({!$Record.Salutation}),
                ISCHANGED({!$Record.CT_PE__Nickname__c}),
                ISCHANGED({!$Record.Phone}),
                ISCHANGED({!$Record.MailingState}),
                ISCHANGED({!$Record.Suffix__c}),
                ISCHANGED({!$Record.Account.Id}),
                ISCHANGED({!$Record.Portal_Username__c}),
                ISCHANGED({!$Record.Discretionary_Website_Access__c}),
                ISCHANGED({!$Record.Web_Access__c}),
                ISCHANGED({!$Record.OPL_Access__c}),
                ISCHANGED({!$Record.Use_Windows_ID__c}),
                ISCHANGED({!$Record.PE_Trigger__c}),
                ISCHANGED({!$Record.PCMS_Contact_Type__c}),
                ISCHANGED({!$Record.Contact_Sub_Type__c}),
                ISCHANGED({!$Record.X2FA_Exempt__c}),
                ISCHANGED({!$Record.Title})
            )
        ),
        ISCHANGED({!$Record.Committees__c}),
        ISCHANGED({!$Record.Citizenship__c}),
        ISCHANGED({!$Record.Country_Team__c}),
        ISCHANGED({!$Record.Cost_Center__c}),
        ISCHANGED({!$Record.Functional_Area__c}),
        ISCHANGED({!$Record.Entity__c}),
        ISCHANGED({!$Record.Inquiry_Team__c}),
        ISCHANGED({!$Record.Industry__c}),
        ISCHANGED({!$Record.Job_Group__c}),
        ISCHANGED({!$Record.Job_Title__c}),
        ISCHANGED({!$Record.Profit_Center__c}),
        ISCHANGED({!$Record.Title_Group__c}),
        ISCHANGED({!$Record.Status_Category__c}),
        AND(
            {!$Record.Archived__c}= FALSE,
            ISCHANGED({!$Record.Archived__c})
        ),
        AND(
            {!$Record.Deleted__c} = FALSE,
            ISCHANGED({!$Record.Deleted__c} )
        ),
        AND(
            ({!$Record.RecordType.Name}  ='CPG Contact'),
            OR(
                ISCHANGED({!$Record.OPL_Access__c}),
                ISCHANGED({!$Record.Web_Access__c}),
                ISCHANGED({!$Record.Discretionary_Website_Access__c})
            )
        )
    )
     */

    private Boolean isRIOContact(Contact newContact, Map<Id, String> mapRecordTypes, Map<Id, Account> mapAccounts) {
        String recordTypeDeveloperName = mapRecordTypes.get(newContact.RecordTypeId);
        Account contactAccount = mapAccounts.get(newContact.AccountId);
        if (recordTypeDeveloperName == 'Internal_Contact' || (newContact.RIO_Override__c && !newContact.Archived__c && !newContact.Deleted__c)) {
            return true;
        }
        if (
            (contactAccount != null && (contactAccount.RecordType.DeveloperName == 'CKA' || contactAccount.RecordType.DeveloperName == 'FA' || contactAccount.Name == 'KKR')) &&
            recordTypeDeveloperName != 'CPG_Contact' &&
            recordTypeDeveloperName != 'FA_Contact' &&
            !newContact.Archived__c &&
            !newContact.Deleted__c
        ) {
            return true;
        }
        return false;
    }

    /*
    OR(
        AND(
            {!$Record.RIO_Override__c},
            {!$Record.Archived__c}= False,
            {!$Record.Deleted__c}= False
        ),
        AND(
            OR(
                {!$Record.Account.RecordType.Name}= 'CKA',
                {!$Record.Account.Name} = 'KKR',
                {!$Record.Account.RecordType.Name}= 'FA'
            ),
            AND(
                {!$Record.RecordType.Name} != 'CPG Contact',
                {!$Record.RecordType.Name}!= 'FA Contact'
            ),
            {!$Record.Archived__c} = False,
            {!$Record.Deleted__c} = False
        ),
        {!$Record.RecordType.Name} = 'Internal Contact'
    )
     */

 public void rioFalseContactcleanup(Map<Id, Contact> mapOld, List<Contact> lstContacts) {
	 List<Contact> clenupcon=new List<Contact>();
	   for (Contact c : lstContacts) {
        Contact oldrec=mapOld.get(c.id);
           system.debug('oldRIO_Contact__c'+oldrec.RIO_Contact__c);
           system.debug('oldRIO_Contact__c'+c.RIO_Contact__c);
            if(oldrec!=null && oldrec.RIO_Contact__c != null && oldrec.RIO_Contact__c == true &&  c.RIO_Contact__c == false ) {
              clenupcon.add(c);


            }
			}
     if(!clenupcon.isEmpty()){
      RIOFlagFalseContactCleanup riofalsecleanup=new RIOFlagFalseContactCleanup(clenupcon);
      System.enqueueJob(riofalsecleanup);
     }
  }

    

  private User currentUser;
  private Id systemAdminProfileId;

  // If Contact is LPAC Contact (LPAC Contact = True) and user is not a System Admin 
  // and Bypass User Flag (On User) = false, then if user doesn't have LPAC Permission Set, 
  // they should not be able to update the fields from the document on Contact
  public void fieldEditabilityValidation(Map<Id, Contact> mapOld, List<Contact> lstContacts) {
      if (currentUser == null) {
          currentUser = [SELECT Id, CT_PE__Bypass_User_Validations__c FROM User WHERE Id = :UserInfo.getUserId()];
      }
      if (systemAdminProfileId == null) {
          systemAdminProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1].Id;
      }        

      // If Current User is not a System Admin, does not have Bypass User Validations, and doesn't have LPAC Permission Set
      if (UserInfo.getProfileId() != systemAdminProfileId && !currentUser.CT_PE__Bypass_User_Validations__c && !FeatureManagement.checkPermission('LPAC_Permission')) {
          Map<String, Boolean> mapFieldName_Editability = new Map<String, Boolean>();
          for (Field_Editability__mdt fieldEditability : [SELECT Id, Field_API__c, Active__c FROM Field_Editability__mdt WHERE Object_Name__c='Contact' AND Active__c=TRUE]) {
              mapFieldName_Editability.put(fieldEditability.Field_API__c, fieldEditability.Active__c);
          }

          Map<String, Schema.SObjectField> fieldDescribeMap = Contact.SObjectType.getDescribe().fields.getMap();

          for (Contact thisContact : lstContacts) {
              // If it's a RIO Contact
              system.debug('RIO Contact: ' + thisContact.RIO_Contact__c);
              system.debug('RIO Override: ' + thisContact.RIO_Override__c);
              system.debug('LPAC Member: ' + thisContact.LPAC_Member_Flag__c);
              if (thisContact.RIO_Contact__c && thisContact.LPAC_Member_Flag__c) {

                  Contact oldContact = (thisContact.Id != null && mapOld != null) ? mapOld.get(thisContact.Id) : null;
                  for (String fieldName : mapFieldName_Editability.keySet()) {
                      // If field is populated, and either record is inserted or field value is changed
                      if ((thisContact.get(fieldName) != null && oldContact == null) || (oldContact != null && thisContact.get(fieldName) != oldContact.get(fieldName))) {
                          // Use the cached field descriptions from fieldDescribeMap
                          String fieldLabel = fieldDescribeMap.get(fieldName).getDescribe().getLabel();

                          // Add error message with the field's label
                          thisContact.addError('You do not have permission to modify the "' + fieldLabel + '" field.  Please Contact a System Administrator.');
                      }
                  }
              }
          }
      }  
  }
    
    //RIO -> FECS-11156 -> If Email is updated on Invalid Email Review contact, then Invalid Email Review flag should be removed
    public void updateInvalidEmailReviewOnContact(List<Contact> newContacts, Map<Id, Contact> oldContactsMap) {
        for (Contact newContact : newContacts) {
             Contact oldContact = oldContactsMap.get(newContact.Id);

            // Check if Email is updated and Invalid Email Review is TRUE
            if (newContact.Email != oldContact.Email && oldContact.Contact_Bounce__c == true) {
                newContact.Contact_Bounce__c = false; // Set flag to FALSE
            }
        }     
        
    }

    /*
        Created by Steve Avon - Investor Flow - 4/8/25
        User Story: 1067
        Description:  Moved from Contact - After Save - Create Employment History flow - create Employment History record when 
            Contact is created or Account is changed

    */
    public void createEmploymentHistory(Map<Id, Contact> oldContactsMap, List<Contact> newContacts) {

        Map<String, Schema.RecordTypeInfo> mapContactRecordTypes = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName();
        Map<String, Schema.RecordTypeInfo> mapAccountRecordTypes = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName();
        Map<Id, Contact> contactsNeedAccountCheck = new Map<Id, Contact>();
        Set<Id> contactIds = new Set<Id>();
        

        for (Contact newContact : newContacts) {
            Contact oldContact = oldContactsMap != null ? oldContactsMap.get(newContact.Id) : null;
            if (newContact.AccountId != null && newContact.RecordTypeId != mapContactRecordTypes.get('Internal_Contact').getRecordTypeId() &&
                (oldContact == null || (newContact.AccountId != oldContact.AccountId))) 
            {
                contactsNeedAccountCheck.put(newContact.Id, newContact);
            }
        }

        if (contactsNeedAccountCheck.size() > 0) {

            Map<Id, Contact> contactsNeedEHCheck = new Map<Id, Contact>();
            Set<Id> accountIds = new Set<Id>();

            List<Contact> contactAccountCheck = [SELECT Id, AccountId, Account.RecordTypeId, RecordTypeId FROM Contact 
                    WHERE Id IN :contactsNeedAccountCheck.keySet()];

            for (Contact contact : contactAccountCheck) {

                if (contact.Account.RecordTypeId == mapAccountRecordTypes.get('CKA').getRecordTypeId()) {
                    contactsNeedEHCheck.put(contact.Id, contact);
                    accountIds.add(contact.AccountId);
                }
            }

            if (contactsNeedEHCheck.size() > 0) {
                Map<Id, Employment_History__c> ehMap = new Map<Id, Employment_History__c>();
                for (Employment_History__c eh : [SELECT Id, Advisor__c, Company_Platform__c FROM Employment_History__c WHERE 
                        Advisor__c IN: contactsNeedEHCheck.keySet() AND Company_Platform__c IN: accountIds]) 
                {
                    ehMap.put(eh.Advisor__c, eh);
                }

                List<Employment_History__c> lstEHToInsert = new List<Employment_History__c>();

                for (Contact newContact : newContacts) {
                    if (contactsNeedEHCheck.containsKey(newContact.Id)) {
                        if (!ehMap.containsKey(newContact.Id)) {
                            Employment_History__c eh = new Employment_History__c();
                            eh.Advisor__c = newContact.Id;
                            eh.Company_Platform__c = newContact.AccountId;
                            lstEHToInsert.add(eh);
                        }
                        else if (ehMap.containsKey(newContact.Id) && newContact.AccountId != ehMap.get(newContact.Id).Company_Platform__c) {
                            Employment_History__c eh = new Employment_History__c();
                            eh.Advisor__c = newContact.Id;
                            eh.Company_Platform__c = newContact.AccountId;
                            lstEHToInsert.add(eh);
                        }
                    }
                }

                if (lstEHToInsert.size() > 0) {
                    insert lstEHToInsert;
                }
            }
        }
    }
    
    /*
        Created by Steve Avon - Investor Flow - 4/8/25
        User Story: 1067
        Description:  Moved from Contact-After Update-Main Point of Contact flow - 
            update Wealth Team main point of contact
            update Trade records

    */
    public void updateMainPointOfContact(Map<Id, Contact> oldContactsMap, List<Contact> newContacts) {
        Map<Id, Contact> contactsNeedWTCheck = new Map<Id, Contact>();
        Map<Id, Contact> wealthTeamIdsToContact = new Map<Id, Contact>();
        Map<Id, List<Contact>> accountIdsToContact = new Map<Id, List<Contact>>();

        for (Contact newContact : newContacts) {
            Contact oldContact = oldContactsMap != null ? oldContactsMap.get(newContact.Id) : null;

            if (oldContact != null) {
                //wealth team update
                if (oldContact.Wealth_Team__c != null && newContact.Wealth_Team__c == null) {
                    contactsNeedWTCheck.put(oldContact.Id, oldContact);
                    wealthTeamIdsToContact.put(oldContact.Wealth_Team__c, oldContact);
                }

                // //credit RM on Trade
                // if (String.isNotBlank(newContact.Generalist_RM__c) && String.isBlank(oldContact.Generalist_RM__c)) {
                //     if (accountIdsToContact.containsKey(newContact.AccountId)) {
                //         accountIdsToContact.get(newContact.AccountId).add(newContact);
                //     }
                //     else {
                //         accountIdsToContact.put(newContact.AccountId, new List<Contact>{newContact});
                //     }
                // }
            }

        }

        if (wealthTeamIdsToContact.size() > 0) {
            List<Wealth_Team__c> wealthTeamUpdates = new List<Wealth_Team__c>();
            for (Wealth_Team__c wt : [SELECT Id, Main_Point_of_Contact__c FROM Wealth_Team__c WHERE Id IN :wealthTeamIdsToContact.keySet()]) {
                if (wt.Main_Point_of_Contact__c != null && wealthTeamIdsToContact.get(wt.Id) != null && wt.Main_Point_of_Contact__c == wealthTeamIdsToContact.get(wt.Id).Id) {
                    wt.Main_Point_of_Contact__c = null;
                    wealthTeamUpdates.add(wt);
                }
            }
            update wealthTeamUpdates;
        }

        // if (accountIdsToContact.size() > 0) {
        //     Map<Id, Account> accountMap = new Map<Id, Account>([SELECT Id, GWS_Account__c FROM Account WHERE Id IN: accountIdsToContact.keySet()]);
        //     List<String> salesChannels = new List<String>{'IBD', 'RIA', 'Wirehouse', 'AMER Home Office'};
        //     Map<Id, Contact> contactsForTrade = new Map<Id, Contact>();
        //     // Set<Id> contactIdsForTrade = new Set<Id>();

        //     for (Contact newContact : newContacts) {
        //         Contact oldContact = oldContactsMap != null ? oldContactsMap.get(newContact.Id) : null;

        //         if (accountMap.get(newContact.AccountId) != null && String.isNotBlank(newContact.Generalist_RM__c) && String.isBlank(oldContact.Generalist_RM__c) && salesChannels.contains(accountMap.get(newContact.AccountId).GWS_Account__c)) {
        //             contactsForTrade.put(newContact.Id, newContact);
        //             // contactIdsForTrade.add(newContact.Id);
        //         }
        //     }

        //     if (contactsForTrade.size() > 0) {
        //         Date last10Days = System.today().addDays(-10);
        //         List<Trade__c> trades = [SELECT Id, Advisor__c FROM Trade__c WHERE Advisor__c IN :contactsForTrade.keySet() AND CreatedDate >= :last10Days AND Credit_RM__c = null];
        //         for (Trade__c trade : trades) {
        //             trade.Credit_RM__c = contactsForTrade.get(trade.Advisor__c).Generalist_RM__c;
        //         }
        //         if (trades.size() > 0) {
        //             update trades;
        //         }
        //     }
        // }
    }

    /*
        Created by Steve Avon - Investor Flow - 4/8/25
        User Story: 1067
        Description:  Moved from Contact-After Update-Main Point of Contact flow - 
            update Wealth Team main point of contact
            update Trade records

    */
    public void updateTradeRecords(Map<Id, Contact> oldContactsMap, List<Contact> newContacts) {
        Map<Id, List<Contact>> accountIdsToContact = new Map<Id, List<Contact>>();

        for (Contact newContact : newContacts) {
            Contact oldContact = oldContactsMap != null ? oldContactsMap.get(newContact.Id) : null;

            if (oldContact != null) {

                //credit RM on Trade
                if (String.isNotBlank(newContact.Generalist_RM__c) && String.isBlank(oldContact.Generalist_RM__c)) {
                    if (accountIdsToContact.containsKey(newContact.AccountId)) {
                        accountIdsToContact.get(newContact.AccountId).add(newContact);
                    }
                    else {
                        accountIdsToContact.put(newContact.AccountId, new List<Contact>{newContact});
                    }
                }
            }

        }


        if (accountIdsToContact.size() > 0) {
            Map<Id, Account> accountMap = new Map<Id, Account>([SELECT Id, GWS_Account__c FROM Account WHERE Id IN: accountIdsToContact.keySet()]);
            List<String> salesChannels = new List<String>{'IBD', 'RIA', 'Wirehouse', 'AMER Home Office'};
            Map<Id, Contact> contactsForTrade = new Map<Id, Contact>();
            // Set<Id> contactIdsForTrade = new Set<Id>();

            for (Contact newContact : newContacts) {
                Contact oldContact = oldContactsMap != null ? oldContactsMap.get(newContact.Id) : null;

                if (accountMap.get(newContact.AccountId) != null && String.isNotBlank(newContact.Generalist_RM__c) && String.isBlank(oldContact.Generalist_RM__c) && salesChannels.contains(accountMap.get(newContact.AccountId).GWS_Account__c)) {
                    contactsForTrade.put(newContact.Id, newContact);
                }
            }

            if (contactsForTrade.size() > 0) {
                Date last10Days = System.today().addDays(-10);
                List<Trade__c> trades = [SELECT Id, Advisor__c FROM Trade__c WHERE Advisor__c IN :contactsForTrade.keySet() AND CreatedDate >= :last10Days AND Credit_RM__c = null];
                for (Trade__c trade : trades) {
                    trade.Credit_RM__c = contactsForTrade.get(trade.Advisor__c).Generalist_RM__c;
                }
                if (trades.size() > 0) {
                    update trades;
                }
            }
        }
    }
}