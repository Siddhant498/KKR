/******************************************************************************************
 * @description       : Handler for the Contact Merge process.
 * @author            : william.hawkins@cloudtheoryinc.com
 * @group             :
 * @last modified on  : 12/15/2022
 * @last modified by  : Anand Vijayakumar (IF)
 * Modifications Log
 * Ver   Date         Author                               Modification
 * 1.0   2020-11-05   william.hawkins@cloudtheoryinc.com   Initial
 * 1.1   2020-11-23   william.hawkins@cloudtheoryinc.com   Platform Event
 * 1.2   2021-01-05   william.hawkins@cloudtheoryinc.com   update mappings
 * 1.3   2021-01-05   william.hawkins@cloudtheoryinc.com   update contact merge requests
 * 1.4   2021-03-19   Sachet Khanal (IF)                   Refactored MergeContacts method
 * 1.5   2022-12-27   Anand Vijayakumar (IF)               Refactored updateContactMergeRequest and MergeContacts methods. 
 *                                                         Added custom merge logic, null behavior (cpgc+, story 222),
 *                                                         reparenting of relationships, permissions, .
 ******************************************************************************************/
public without sharing class ContactMergeHandler {

    /******************************************************************************************
     * @description method that runs after save via trigger (Contact_Merge_Request).
     * @author william.hawkins@cloudtheoryinc.com | 2020-11-23
     * @param List<Contact_Merge__c> newContactMerge
     ******************************************************************************************/
    public static void mergeContacts(List<Contact_Merge_Request__c> newContactMerge) {
        System.debug('HERE 1');
        List<Contact_Merge_Request__c> lstApprovedMergeRequest = new List<Contact_Merge_Request__c>();
        Set<Id> setApprovedContactId = new Set<Id>();
        Set<Id> setLoserIds = new Set<Id>();
        Set<Id> setWinnerIds = new Set<Id>();
        Id winnerContactId;

        for (Contact_Merge_Request__c objMergeRequest : newContactMerge) {
            if (objMergeRequest.Approval_Status__c.equalsIgnoreCase('Approve')) {
                setApprovedContactId.add(objMergeRequest.Survivor_Contact__c);
                setApprovedContactId.add(objMergeRequest.Subsumed_Contact__c);
                setLoserIds.add(objMergeRequest.Subsumed_Contact__c);
                setWinnerIds.add(objMergeRequest.Survivor_Contact__c);
                lstApprovedMergeRequest.add(objMergeRequest);
                winnerContactId = objMergeRequest.Survivor_Contact__c;
            }
        }
        if (setApprovedContactId.isEmpty())
            return;

        Map<Id, Contact> mapContact = new Map<Id, Contact>([
                SELECT
                        Id,
                        RecordTypeId,
                        RecordType.Name,
                        OwnerId,
                        Contact_Id__c,
                        CPGContactID__c,
            			DST_Contact_Id__c
                FROM Contact
                WHERE Id IN :setApprovedContactId]
        );

        /****************************************************************************************
        * contact updates, Contact_Merge_Request__c checks
        ****************************************************************************************/
        Map<Id, Contact> mapContactToUpdate = new Map<Id, Contact>();
        Map<Id, List<Set<Contact>>> mapContactToMerge = new Map<Id, List<Set<Contact>>>();
        Map<String, String> mapContactMergeRequestor = new Map<String, String>();
        Map<Id, Set<Id>> mapSurvivorAccountIds = new Map<Id, Set<Id>>();
        Map<Id, Id> mapSubsumedToSurvivor = new Map<Id, Id>();

        Map<String, List<Id>> mapSurvivorId_ContactMergeId = new Map<String, List<Id>>();

        for(Contact_Merge_Request__c objMergeRequest : lstApprovedMergeRequest) {
            String sKey = objMergeRequest.Survivor_Contact__c + '|' + objMergeRequest.Subsumed_Contact__c;

            if (mapSurvivorId_ContactMergeId.get(sKey) == null) {
                mapSurvivorId_ContactMergeId.put(sKey, new List<Id>());
            }
            mapSurvivorId_ContactMergeId.get(sKey).add(objMergeRequest.Id);

            mapContactMergeRequestor.put(sKey, objMergeRequest.Requestor__c);
            mapSurvivorAccountIds.put(objMergeRequest.Survivor_Contact__c, new Set<Id>());
            mapSubsumedToSurvivor.put(objMergeRequest.Subsumed_Contact__c, objMergeRequest.Survivor_Contact__c);
            Contact mergeContact = mapContact.get(objMergeRequest.Subsumed_Contact__c);
            if (mergeContact.OwnerId != UserInfo.getUserId()) {
                mergeContact.OwnerId = UserInfo.getUserId();
                mapContactToUpdate.put(mergeContact.Id, mergeContact);
            }
            if (mapContactToMerge.get(objMergeRequest.Survivor_Contact__c) == null) {
                mapContactToMerge.put(objMergeRequest.Survivor_Contact__c, new List<Set<Contact>>());
            }
            List<Set<Contact>> mergeList = mapContactToMerge.get(objMergeRequest.Survivor_Contact__c);
            if (mergeList.isEmpty() || mergeList[mergeList.size() - 1].size() == 2) {
                // Can only merge at-most 2 duplicates into master
                mergeList.add(new Set<Contact>());
            }
            mergeList[mergeList.size() - 1].add(mergeContact);
        }

        //DML - UPDATE - updates mapContactToUpdate values
        if (!mapContactToUpdate.isEmpty()) {
            Database.update(mapContactToUpdate.values(), false);
        }

        /****************************************************************************************
        * relationship recreation (contactId on AccountContactRelations does not allow update)
        ****************************************************************************************/
        Map<Id, AccountContactRelation> survivorRelations = new Map<Id, AccountContactRelation>();
        List<AccountContactRelation> clonedRelations = new List<AccountContactRelation>();
        List<AccountContactRelation> relationsToDelete = new List<AccountContactRelation>();
        for(AccountContactRelation survivorRelation : [
                SELECT
                        Id,
                        AccountId,
                        ContactId
                FROM AccountContactRelation
                WHERE ContactId IN :setWinnerIds
                AND IsDirect = FALSE
        ]
        ) {
            survivorRelations.put(survivorRelation.AccountId, survivorRelation);
        }
        for(AccountContactRelation subsumedRelation : [
                SELECT
                        Id,
                        AccountId,
                        ContactId
                FROM AccountContactRelation
                WHERE ContactId IN :setLoserIds
                AND IsDirect = FALSE
        ]
        ) {
            if(survivorRelations.get(subsumedRelation.AccountId) != null) {
                relationsToDelete.add(subsumedRelation);
            } else {
                AccountContactRelation clonedRelation = subsumedRelation.clone(false, false, true, true);
                clonedRelation.ContactId = winnerContactId;
                clonedRelations.add(clonedRelation);
                relationsToDelete.add(subsumedRelation);
            }
        }

        //DML: delete, insert - deletes old AccountContactRelations and inserts clones
        if(!relationsToDelete.isEmpty()) {
            Database.delete(relationsToDelete, false);
        }
        if(!clonedRelations.isEmpty()) {
            Database.insert(clonedRelations, false);
        }

        /****************************************************************************************
        * Loser permissions reparenting
        ****************************************************************************************/
        List<CT_PE__Permission__c> lstLoserPermissions = new List<CT_PE__Permission__c>();
        Set<String> setWinnerPermissionKeys = new Set<String>();
        for (CT_PE__Permission__c permission : [
                SELECT
                        Id,
                        CT_PE__Contact__c,
                        Permission_Type_External_Id__c,
                        Company_External_Id__c,
                        Fund_External_Id__c,
                        Investor_External_Id__c,
                        LPAC_Membership__c
                FROM CT_PE__Permission__c
                WHERE CT_PE__Contact__c IN :setApprovedContactId
        ]
        ) {
            if (setLoserIds.contains(permission.CT_PE__Contact__c)) {
                lstLoserPermissions.add(permission);
            }
            if (setWinnerIds.contains(permission.CT_PE__Contact__c)) {
                setWinnerPermissionKeys.add(permission.Permission_Type_External_Id__c + '|' +
                        permission.Company_External_Id__c + '|' + permission.Fund_External_Id__c + '|' +
                        permission.Investor_External_Id__c + '|' + permission.LPAC_Membership__c);
            }
        }

        List<CT_PE__Permission__c> loserPermissionsToReparent = new List<CT_PE__Permission__c>();
        for (CT_PE__Permission__c permission : lstLoserPermissions) {
            if (setWinnerPermissionKeys.contains(permission.Permission_Type_External_Id__c + '|' +
                    permission.Company_External_Id__c + '|' + permission.Fund_External_Id__c + '|' +
                    permission.Investor_External_Id__c + '|' + permission.LPAC_Membership__c)) {
                loserPermissionsToReparent.add(permission);
            }
        }

        //DML: UPDATE - copies permission(s) from subsumed to survivor
        if(loserPermissionsToReparent.size() > 0) {
            Database.update(loserPermissionsToReparent,false);
        }

        /****************************************************************************************
        * prevent duplicated Contact Attributes on Survivor
        ****************************************************************************************/
        Map<String, Contact_Attribute__c> survivorAttributes = new Map<String, Contact_Attribute__c>();
        Map<String, Contact_Attribute__c> allCompositeKeys = new Map<String, Contact_Attribute__c>();
        List<Contact_Attribute__c> subsumedAttributes = new List<Contact_Attribute__c>();
        Set<Contact_Attribute__c> attributeDeletions = new Set<Contact_Attribute__c>();
        Set<Contact_Attribute__c> attributesToUpdate = new Set<Contact_Attribute__c>();
        Boolean updateAttributes = false;
        for (Contact_Attribute__c attribute : [
                SELECT
                        Id,
                        CompositeKey__c,
                        Name,
                        Contact__c,
                        Contact_Attribute_Type__c,
                        Contact_Attribute_Type__r.Name,
                        Contact_Attribute_Type__r.Attribute_Id__c
                FROM Contact_Attribute__c
                WHERE Contact__c IN :setApprovedContactId
        ]
        ) {
            allCompositeKeys.put(attribute.CompositeKey__c, attribute);
            Contact contact = mapContact.get(attribute.Contact__c);
            if(setLoserIds.contains(contact.Id)) {
                subsumedAttributes.add(attribute);
            }
            if(setWinnerIds.contains(contact.Id)) {
                survivorAttributes.put(attribute.Id, attribute);
            }
        }

        if(!survivorAttributes.isEmpty() && !subsumedAttributes.isEmpty()) {
            for(Contact_Attribute__c survivorAttribute : survivorAttributes.values()) {
                for(Contact_Attribute__c subsumedAttribute : subsumedAttributes) {
                    if(survivorAttribute.Contact_Attribute_Type__c == subsumedAttribute.Contact_Attribute_Type__c) {
                        attributeDeletions.add(subsumedAttribute);
                    } else if (
                            allCompositeKeys.get(subsumedAttribute.CompositeKey__c) != null &&
                                    allCompositeKeys.get(survivorAttribute.CompositeKey__c) != null
                    ) {
                        Contact survivorContact = mapContact.get(survivorAttribute.Contact__c);
                        String stringTerminus = (subsumedAttribute.Contact_Attribute_Type__r.Attribute_Id__c == null ?
                                String.valueOf(subsumedAttribute.Contact_Attribute_Type__r.Id) :
                                String.valueOf(subsumedAttribute.Contact_Attribute_Type__r.Attribute_Id__c));
                        subsumedAttribute.CompositeKey__c = survivorContact.Contact_Id__c + '_' + stringTerminus;
                        attributesToUpdate.add(subsumedAttribute);
                        updateAttributes = true;
                    }
                }
            }
        }

        //DML: UPDATE - update subsumed composite keys. called last to allow merge to finish first
        if(updateAttributes == true) {
            List<Contact_Attribute__c> attributes = new List<Contact_Attribute__c>();
            attributes.addAll(attributesToUpdate);
            Database.update(attributes, false);
        }

        //DML: DELETE - duplicated attributes
        if(!attributeDeletions.isEmpty()) {
            List<Contact_Attribute__c> lstAttributeDeletions = new List<Contact_Attribute__c>();
            lstAttributeDeletions.addAll(attributeDeletions);
            Database.delete(lstAttributeDeletions, false);
        }

        /****************************************************************************************
         * DML: MERGE - merges subsumed into survivor
         * logs errors or publishes PE on success
         * CPGC integration listens for PE
        ***************************************************************************************/
       	List<String> lstError = new List<String>();
        List<Record_Event__e> lstRecordEvent = new List<Record_Event__e>();
        Map<String, List<Record_Event__e>> mapMergeRequest_RecordEvents = new Map<String, List<Record_Event__e>>(); // Done like this to preserve existing code
        for (Id survivorContactId : mapContactToMerge.keySet()) {
            for (Set<Contact> mergeSet : mapContactToMerge.get(survivorContactId)) {
                List<Contact> subsumedContacts = new List<Contact>(mergeSet);
                Database.MergeResult[] mergeResults = Database.merge(
                        new Contact(Id = survivorContactId),
                        new List<Contact>(mergeSet),
                        false
                );
                for (Database.MergeResult mergeResult : mergeResults) {
                    if (mergeResult.isSuccess()) {
                        for (String mergedContactId : mergeResult.getMergedRecordIds()) {
                            Record_Event__e newRecordEvent = new Record_Event__e(
                                    Event_Type__c = 'merge',
                                    Object_Name__c = 'Contact',
                                    RIO_Winner_Id__c = mapContact.get(survivorContactId)?.Contact_Id__c,
                                    RIO_Loser_Id__c = mapContact.get(mergedContactId)?.Contact_Id__c,
                                    CPG_Winner_Id__c = mapContact.get(survivorContactId)
                                            ?.CPGContactID__c
                                            ?.toPlainString(),
                                    CPG_Loser_Id__c = mapContact.get(mergedContactId)?.CPGContactID__c?.toPlainString(),
                                    Requestor_ID__c = mapContactMergeRequestor.get(
                                            survivorContactId +
                                                    '|' +
                                                    mergedContactId
                                    )
                            );
                            lstRecordEvent.add(newRecordEvent);
                            
                            // 1/30/2025 PO - Done for logging purposes, using an additional map instead of altering existing List
                            String sKey = survivorContactId + '|' + mergedContactId;
                            if (mapMergeRequest_RecordEvents.get(sKey) == null) {
                                mapMergeRequest_RecordEvents.put(sKey, new List<Record_Event__e>());
                            }
                            mapMergeRequest_RecordEvents.get(sKey).add(newRecordEvent);
                        }
                        
                    } else {
                        for (Database.Error err : mergeResult.getErrors()) {
                            System.debug('Merge Error: ' + err.getStatusCode() + ' - ' + err.getMessage());
                            lstError.add('Merge Error: ' + err.getStatusCode() + ' - ' + err.getMessage());
                        }
                    }
                }
            }
        }

        if (!lstRecordEvent.isEmpty()) {
            KKRLogger KKL=New KKRLogger();
            for (String contactMergeKey : mapMergeRequest_RecordEvents.keySet()) {
                for (Id contactMergeId : mapSurvivorId_ContactMergeId.get(contactMergeKey)) {
                    String jsonRecordEvents = JSON.serialize(mapMergeRequest_RecordEvents.get(contactMergeKey));
                    KKL.log('ContactMergeHandler', KKRLogger.Level.INFO, jsonRecordEvents, '', 'RIO', 'Merge Request - ' + contactMergeId,'');
                }
            }
            List<Database.SaveResult> saveResults = EventBus.publish(lstRecordEvent);
            // Inspect publishing result for each event//
            for (Database.SaveResult sr : saveResults) {
                if (sr.isSuccess()) {
                    System.debug('Successfully published event.');
                } else {
                    for (Database.Error err : sr.getErrors()) {
                        System.debug('Publish RecordEvent error: ' + err.getStatusCode() + ' - ' + err.getMessage());
                        lstError.add('Publish RecordEvent error: ' + err.getStatusCode() + ' - ' + err.getMessage());
                    }
                }
            }
        }

        if (!lstError.isEmpty()) {
            EventLogger logger = new EventLogger('Trigger Handler', 'Contact Merge Trigger');
            for (String errorMsg : lstError) {
                logger.addExceptionLine(errorMsg);
            }
            logger.writeLog();
            throw new AuraHandledException(lstError[0]);
        }

    }
 
    
    /******************************************************************************************
     * @description method that runs before save via trigger (Contact_Merge_Request__c).
     * Determines if user has access to use contact merge.
     * Determines the winner of a contact merge - winner can be user chosen or programmatically decided.
     * @param List<Contact_Merge__c> newContactMerge
     ******************************************************************************************/
    public static void updateContactMergeRequest(List<Contact_Merge_Request__c> newContactMerge) {
        Set<Id> contactIDSet = new Set<Id>();
        for (Contact_Merge_Request__c thisContactMergeRequest : newContactMerge) {
            contactIDSet.add(thisContactMergeRequest.Subsumed_Contact__c);
            contactIDSet.add(thisContactMergeRequest.Survivor_Contact__c);
        }

        List<User> userList = [SELECT Id, ContactId FROM User WHERE Id = :UserInfo.getUserId()];
        List<Contact> contactList = [
                SELECT
                        Id,
                        CT_PE__Employee_User__c,
                        Portal_Username__c,
                        Portal_Email__c,
                        Web_Access__c,
                        Last_Logged_In__c,
                        Name,
            			Offshore_Advisor__c,
            			Country__c,
                        Email,
                        AccountId,
                        Account.Name,
                        RecordTypeId,
                        RecordType.Name,
                        RIO_Contact__c,
                        CT_PE__Email_2__c,
                        Personal_Email__c,
                        CT_PE__Email_3__c,
                        CT_PE__Email_4__c,
                        CT_PE__Office__c,
                        Team_Group__c,
                        Data_Link2__DDL_RepID__c,
                        CRD__c,
                        Data_Link2__DDL_FirmID__c,
                        Wealth_Team__c,
                        DST_Contact_Id__c,
                        DoNotCall,
                        HasOptedOutOfEmail,
                        MailingCity,
                        MailingCountry,
                        MailingPostalCode,
                        MailingState,
                        MailingStreet,
                        Grade__c
                FROM Contact
                WHERE Id IN :contactIDSet
        ];

        Map<Id, Contact> contactMap = new Map<Id, Contact>(contactList);
		List<Contact> subsumedContactsToUpdate = new List<Contact>(); // New list to hold subsumedContact updates
        List<Contact> contactsToUpdate = new List<Contact>();
        for (Contact_Merge_Request__c thisContactMergeRequest : newContactMerge) {
            Contact subsumedContact = contactMap.get(thisContactMergeRequest.Subsumed_Contact__c);
            Contact survivorContact = contactMap.get(thisContactMergeRequest.Survivor_Contact__c);

            String appName = thisContactMergeRequest.Originating_App__c;
            Contact loser = new Contact();
            Contact winner = new Contact();

            //winner is autodetermined in certain scenarios for CPGC
            if(appName == 'CPGC+') {
                winner = determineWinner(subsumedContact, survivorContact, thisContactMergeRequest);
                if(winner.Id == survivorContact.Id) {
                    loser = subsumedContact;
                } else {
                    loser = survivorContact;
                }
            } else {
                winner = survivorContact;
                loser = subsumedContact;
            }

            //survivor fields
            thisContactMergeRequest.Survivor_Username__c = winner.Portal_Username__c;
            thisContactMergeRequest.Survivor_Record_Type__c = winner.RecordType.Name;
            thisContactMergeRequest.Survivor_Portal_Email__c = winner.Portal_Email__c;
            thisContactMergeRequest.Survivor_Name__c = winner.Name;
            thisContactMergeRequest.Survivor_Email__c = winner.Email;
            thisContactMergeRequest.Survivor_Company__c = winner.Account.Name;
            thisContactMergeRequest.Survivor_Web_Access__c = winner.Web_Access__c;
            thisContactMergeRequest.Survivor_Last_Logged_In__c = winner.Last_Logged_In__c;
            thisContactMergeRequest.Survivor_Salesforce_Id__c = (String)winner.Id;

            //subsumed fields
            thisContactMergeRequest.Subsumed_Username__c = loser.Portal_Username__c;
            thisContactMergeRequest.Subsumed_Record_Type__c = loser.RecordType.Name;
            thisContactMergeRequest.Subsumed_Portal_Email__c = loser.Portal_Email__c;
            thisContactMergeRequest.Subsumed_Name__c = loser.Name;
            thisContactMergeRequest.Subsumed_Email__c = loser.Email;
            thisContactMergeRequest.Subsumed_Company__c = loser.Account.Name;
            thisContactMergeRequest.Subsumed_Web_Access__c = loser.Web_Access__c;
            thisContactMergeRequest.Subsumed_Last_Logged_In__c = loser.Last_Logged_In__c;
            thisContactMergeRequest.Subsumed_Contact__c = loser.Id;
            thisContactMergeRequest.Subsumed_Salesforce_Id__c = (String)loser.Id;
            if (userList.get(0).ContactId != null) {
                thisContactMergeRequest.Requestor__c = userList.get(0).ContactId;
            }

            //transfer null values to winner
            for(Contact con : contactList) {
                if(thisContactMergeRequest.Survivor_Contact__c == con.Id) {
                    if(survivorContact.CT_PE__Email_2__c == null && subsumedContact.CT_PE__Email_2__c != null) {
                        survivorContact.CT_PE__Email_2__c = subsumedContact.CT_PE__Email_2__c;
                    }
                    if(survivorContact.Personal_Email__c == null && subsumedContact.Personal_Email__c != null) {
                        survivorContact.Personal_Email__c = subsumedContact.Personal_Email__c;
                    }
                    if(survivorContact.CT_PE__Email_3__c == null && subsumedContact.CT_PE__Email_3__c != null) {
                        survivorContact.CT_PE__Email_3__c = subsumedContact.CT_PE__Email_3__c;
                    }
                    if(survivorContact.CT_PE__Email_4__c == null && subsumedContact.CT_PE__Email_4__c != null) {
                        survivorContact.CT_PE__Email_4__c = subsumedContact.CT_PE__Email_4__c;
                    }
                    if(survivorContact.CT_PE__Office__c == null && subsumedContact.CT_PE__Office__c != null) {
                        survivorContact.CT_PE__Office__c = subsumedContact.CT_PE__Office__c;
                    }
                    if(survivorContact.Data_Link2__DDL_RepID__c == null && subsumedContact.Data_Link2__DDL_RepID__c != null) {
                        survivorContact.Data_Link2__DDL_RepID__c = subsumedContact.Data_Link2__DDL_RepID__c;
                    }
                    if(survivorContact.CRD__c == null && subsumedContact.CRD__c != null) {
                        survivorContact.CRD__c = subsumedContact.CRD__c;
                    }
                    if (!survivorContact.Offshore_Advisor__c  && subsumedContact.Offshore_Advisor__c ) {
                         survivorContact.Offshore_Advisor__c = subsumedContact.Offshore_Advisor__c;
        			}
                    if(survivorContact.Data_Link2__DDL_FirmID__c == null && subsumedContact.Data_Link2__DDL_FirmID__c != null) {
                        survivorContact.Data_Link2__DDL_FirmID__c = subsumedContact.Data_Link2__DDL_FirmID__c;
                    }
                    // Removed 3/14/2025 as it conflicts with duplicate blocker
                    //if(survivorContact.Portal_Email__c == null && subsumedContact.Portal_Email__c != null) {
                        //survivorContact.Portal_Email__c = subsumedContact.Portal_Email__c;
                    //}
                    if(survivorContact.Portal_Username__c == null && subsumedContact.Portal_Username__c != null) {
                        survivorContact.Portal_Username__c = subsumedContact.Portal_Username__c;
                    }
                    if(survivorContact.Wealth_Team__c == null && subsumedContact.Wealth_Team__c != null) {
                        survivorContact.Wealth_Team__c = subsumedContact.Wealth_Team__c;
                    }
                     if (survivorContact.DST_Contact_Id__c == null && subsumedContact.DST_Contact_Id__c != null) {
                         survivorContact.DST_Contact_Id__c = subsumedContact.DST_Contact_Id__c;
            			subsumedContact.DST_Contact_Id__c = ''; // Update DST_Contact_Id__c for subsumedContact
            			subsumedContactsToUpdate.add(subsumedContact); // Add subsumedContact to the separate list
        			}
                     if (survivorContact.Country__c == null && subsumedContact.Country__c != null) {
                         survivorContact.Country__c = subsumedContact.Country__c;
        			}
                    if(survivorContact.DoNotCall == null && subsumedContact.DoNotCall != null) {
                        survivorContact.DoNotCall = subsumedContact.DoNotCall;
                    }
                    if(survivorContact.HasOptedOutOfEmail == null && subsumedContact.HasOptedOutOfEmail != null) {
                        survivorContact.HasOptedOutOfEmail = subsumedContact.HasOptedOutOfEmail;
                    }
                    if(survivorContact.Grade__c == null && subsumedContact.Grade__c != null) {
                        survivorContact.Grade__c = subsumedContact.Grade__c;
                    }
                    if(
                            (
                                    survivorContact.MailingCity == null && survivorContact.MailingCountry == null &&
                                    survivorContact.MailingPostalCode == null && survivorContact.MailingState == null && survivorContact.MailingStreet == null
                            ) &&
                                    (
                                            subsumedContact.MailingCity != null && subsumedContact.MailingCountry != null &&
                                            subsumedContact.MailingPostalCode != null && subsumedContact.MailingState != null && subsumedContact.MailingStreet != null
                                    )
                    ) {
                        survivorContact.MailingCity = subsumedContact.MailingCity;
                        survivorContact.MailingCountry = subsumedContact.MailingCountry;
                        survivorContact.MailingPostalCode = subsumedContact.MailingPostalCode;
                        survivorContact.MailingState = subsumedContact.MailingState;
                        survivorContact.MailingStreet = subsumedContact.MailingStreet;
                    }
                    if(thisContactMergeRequest.Convert_to_FA_Contact__c = true && appName == 'CPGC+') {
                        Id rtId = [SELECT Id FROM RecordType WHERE DeveloperName = 'FA_Contact' AND SobjectType = 'Contact'].Id;
                        if(thisContactMergeRequest.Survivor_Contact__c == con.Id) {
                            con.RecordTypeId = rtId;
                        }
                    }
                    contactsToUpdate.add(con);
                }
            }
        }

        // Added for debugging purposes.  Consider removing
        for (Contact c : subsumedContactsToUpdate) {
            System.debug('Update Subsumed: ' + c);
        }
        for (Contact c : contactsToUpdate) {
            System.debug('Update Contact: ' + c);
        }

        update subsumedContactsToUpdate;
        update contactsToUpdate;

    }

    /******************************************************************************************
     * @description custom logic to determine winner of merge requests for CPGC+
     * @param Contact subsumedContact
     * @param Contact survivorContact
     * @param Contact_Merge_Request__c request
     * @return `Contact`
     ******************************************************************************************/
    public static Contact determineWinner (Contact subsumedContact, Contact survivorContact, Contact_Merge_Request__c request) {
        Boolean survivor = true;

        /**
         * scenarios where the winner is determined by the user
        **/
        if((survivorContact.RIO_Contact__c == true && survivorContact.RecordType.Name == 'FA Contact')
                && (subsumedContact.RIO_Contact__c == true && subsumedContact.RecordType.Name == 'FA Contact')) {
            survivor = true;

        } else if ((survivorContact.RIO_Contact__c == true && survivorContact.RecordType.Name == 'External Contact')
                && (subsumedContact.RIO_Contact__c == true && subsumedContact.RecordType.Name == 'External Contact')) {
            survivor = true;

        } else if ((survivorContact.RIO_Contact__c == false && survivorContact.RecordType.Name == 'CPG Contact')
                && (subsumedContact.RIO_Contact__c == false && subsumedContact.RecordType.Name == 'CPG Contact')) {
            survivor = true;

        } else if ((survivorContact.RIO_Contact__c == false && survivorContact.RecordType.Name == 'FA Contact')
                && (subsumedContact.RIO_Contact__c == false && subsumedContact.RecordType.Name == 'FA Contact')) {
            survivor = true;

            /**
             * scenarios where the winner is determined by the user
            **/
        } else if ((survivorContact.RIO_Contact__c == true && survivorContact.RecordType.Name == 'External Contact')
                && (subsumedContact.RIO_Contact__c == true && subsumedContact.RecordType.Name == 'FA Contact')) {
            survivor = true;
            request.Convert_to_FA_Contact__c = true;

        } else if ((survivorContact.RIO_Contact__c == true && survivorContact.RecordType.Name == 'FA Contact')
                && (subsumedContact.RIO_Contact__c == true && subsumedContact.RecordType.Name == 'External Contact')) {
            survivor = false;

        } else if ((survivorContact.RIO_Contact__c == true && survivorContact.RecordType.Name == 'FA Contact')
                && (subsumedContact.RIO_Contact__c == false && subsumedContact.RecordType.Name == 'CPG Contact')) {
            survivor = true;

        } else if ((survivorContact.RIO_Contact__c == false && survivorContact.RecordType.Name == 'CPG Contact')
                && (subsumedContact.RIO_Contact__c == true && subsumedContact.RecordType.Name == 'FA Contact')) {
            survivor = false;
            request.Convert_to_FA_Contact__c = true;

        } else if ((survivorContact.RIO_Contact__c == true && survivorContact.RecordType.Name == 'External Contact')
                && (subsumedContact.RIO_Contact__c == false && subsumedContact.RecordType.Name == 'FA Contact')) {
            survivor = true;

        } else if ((survivorContact.RIO_Contact__c == false && survivorContact.RecordType.Name == 'FA Contact')
                && (subsumedContact.RIO_Contact__c == true && subsumedContact.RecordType.Name == 'External Contact')) {
            survivor = false;

        } else if ((survivorContact.RIO_Contact__c == false && survivorContact.RecordType.Name == 'FA Contact')
                && (subsumedContact.RIO_Contact__c == false && subsumedContact.RecordType.Name == 'CPG Contact')) {
            survivor = true;

        } else if ((survivorContact.RIO_Contact__c == false && survivorContact.RecordType.Name == 'CPG Contact')
                && (subsumedContact.RIO_Contact__c == false && subsumedContact.RecordType.Name == 'FA Contact')) {
            survivor = false;

        } else if ((survivorContact.RIO_Contact__c == true && survivorContact.RecordType.Name == 'External Contact')
                && (subsumedContact.RIO_Contact__c == false && subsumedContact.RecordType.Name == 'CPG Contact')) {
            survivor = true;

        } else if ((survivorContact.RIO_Contact__c == false && survivorContact.RecordType.Name == 'CPG Contact')
                && (subsumedContact.RIO_Contact__c == true && subsumedContact.RecordType.Name == 'External Contact')) {
            survivor = false;

        } else if ((survivorContact.RIO_Contact__c == true && survivorContact.RecordType.Name == 'FA Contact')
                && (subsumedContact.RIO_Contact__c == false && subsumedContact.RecordType.Name == 'FA Contact')) {
            survivor = true;

        } else if ((survivorContact.RIO_Contact__c == false && survivorContact.RecordType.Name == 'FA Contact')
                && (subsumedContact.RIO_Contact__c == true && subsumedContact.RecordType.Name == 'FA Contact')) {
            survivor = false;
        }

        if(!survivor) {
            return subsumedContact;
        }
        return survivorContact;

    }

    /******************************************************************************************
     * @description custom logic to determine winner of merge requests for CPGC+
     * @param String objectName
     * @param String strRecordTypeName
     * @return `Id`
     ******************************************************************************************/
    public static Id getRecordTypeIdbyName(String objectName, String strRecordTypeName) {
        return Schema.getGlobalDescribe()
                .get(objectName)
                .getDescribe()
                .getRecordTypeInfosByName()
                .get(strRecordTypeName)
                .getRecordTypeId();
    }

}