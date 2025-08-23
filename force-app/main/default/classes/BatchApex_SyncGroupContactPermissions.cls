@JsonAccess(serializable='always' deserializable='always')
global with sharing class BatchApex_SyncGroupContactPermissions extends CT_PE.BatchApex_Base_Job {
    global Id groupContactId;

    global BatchApex_SyncGroupContactPermissions(Id gcId) {
        groupContactId = gcId;
    }

    global override Database.QueryLocator start(Database.BatchableContext BC) {

        //Remove this section after first sync
        if (groupContactId == null) {
            for (Contact groupContact : [SELECT Id from Contact WHERE Group_Contact__c = TRUE AND Group_Contact_Permissions_Synced__c = FALSE LIMIT 1]) {
                groupContactId = groupContact.Id;
            }
        }
        //


        /*if (groupContactId == null) {
            system.debug('Need a Group Contact Id');
            return null;
        }*/


        Set<Id> setRelatedContactIds = new Set<Id>();
        for (Contact relatedContact : [SELECT Id from Contact where Id in (SELECT Individual_Contact__c from Contact_Association__c where Group_Contact__c=:groupContactId)]) {
            setRelatedContactIds.add(relatedContact.Id);
        }

        String sQuery = 'SELECT Id, CT_PE__Contact__c, CT_PE__Permission_Type__c, CT_PE__Account__c, CT_PE_Fund_Vehicle__c, CT_PE__Account_Vehicle__c, LPAC_Membership__c, CT_PE__Status__c, CT_PE__Alert_Status__c from CT_PE__Permission__c where CT_PE__Contact__c=:groupContactId';


        return Database.getQueryLocator(sQuery);
    }

    global override void execute(Database.BatchableContext info, List<SObject> scope) {
        List<CT_PE__Permission__c> lstGroupPermissions = (List<CT_PE__Permission__c>)scope;
        Set<Id> setPermissionTypes = new Set<Id>();
        Set<Id> setCompanyIds = new set<Id>();
        Set<Id> setFundIds = new Set<Id>();
        Set<Id> setInvestorIds = new Set<Id>();
        Set<Id> setLPACIds = new Set<Id>();
        for (CT_PE__Permission__c groupPermission : lstGroupPermissions) {
            setPermissionTypes.add(groupPermission.CT_PE__Permission_Type__c);
            setCompanyIds.add(groupPermission.CT_PE__Account__c);
            setFundIds.add(groupPermission.CT_PE_Fund_Vehicle__c);
            setInvestorIds.add(groupPermission.CT_PE__Account_Vehicle__c);
            setLPACIds.add(groupPermission.LPAC_Membership__c);
        }

        Set<Id> setIndividualContactIds = new Set<Id>();
        for (Contact_Association__c ca : [SELECT Id, Individual_Contact__c FROM Contact_Association__c WHERE Group_Contact__c=:groupContactId]) {
            setIndividualContactIds.add(ca.Individual_Contact__c);
        }

        Set<String> setDuplicatePermissions = new Set<String>();
        for (CT_PE__Permission__c individualPermission : [SELECT Id, CT_PE__Permission_Type__c, CT_PE__Contact__c, CT_PE__Account__c, CT_PE_Fund_Vehicle__c, CT_PE__Account_Vehicle__c, LPAC_Membership__c FROM CT_PE__Permission__c
            WHERE CT_PE__Permission_Type__c IN :setPermissionTypes AND CT_PE__Contact__c IN :setIndividualContactIds AND CT_PE__Account__c IN :setCompanyIds AND CT_PE_Fund_Vehicle__c IN :setFundIds AND CT_PE__Account_Vehicle__c IN :setInvestorIds AND LPAC_Membership__c IN :setLPACIds]) {
            setDuplicatePermissions.add(
                    individualPermission.CT_PE__Permission_Type__c + '|' +
                    individualPermission.CT_PE__Contact__c + '|' +
                    individualPermission.CT_PE__Account__c + '|' +
                    individualPermission.CT_PE_Fund_Vehicle__c + '|' +
                    individualPermission.CT_PE__Account_Vehicle__c + '|' +
                    individualPermission.LPAC_Membership__c
            );
        }

        List<Id> lstIndividualContactIds = new List<Id>(setIndividualContactIds);
        List<CT_PE__Permission__c> lstPermissionsToInsert = new List<CT_PE__Permission__c>();
        for (CT_PE__Permission__c groupPermission : lstGroupPermissions) {
            for (Id individualContactId : lstIndividualContactIds) {
                if (!setDuplicatePermissions.contains(
                        groupPermission.CT_PE__Permission_Type__c + '|' +
                        individualContactId + '|' +
                        groupPermission.CT_PE__Account__c + '|' +
                        groupPermission.CT_PE_Fund_Vehicle__c + '|' +
                        groupPermission.CT_PE__Account_Vehicle__c + '|' +
                        groupPermission.LPAC_Membership__c
                )) {
                    CT_PE__Permission__c newPermission = groupPermission.clone(false, true, false, false);
                    newPermission.CT_PE__Contact__c = individualContactId;
                    lstPermissionsToInsert.add(newPermission);
                }
            }
        }
        insert lstPermissionsToInsert;
    }    
    global override void finish(Database.BatchableContext BC) {
        // REMOVE THIS SECTION AFTER FIRST SYNC
        if (groupContactId != NULL) {
            update new Contact(Id=groupContactId, Group_Contact_Permissions_Synced__c=TRUE);
        }
    }
}