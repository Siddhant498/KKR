public with sharing class ContactAssociation_Handler {
    
    public void cloneGroupContactPermissions(List<Contact_Association__c> lstContactAssociations) {
        Map<Id, Set<Id>> mapGroupContactId_SetIndividualContactIds = new Map<Id, Set<Id>>();
        Set<Id> setContactAssociationIds = new Set<Id>();
        for (Contact_Association__c contactAssociation : lstContactAssociations) {
            if (contactAssociation.Clone_Permissions__c) {
                if (mapGroupContactId_SetIndividualContactIds.get(contactAssociation.Group_Contact__c) == null) {
                    mapGroupContactId_SetIndividualContactIds.put(contactAssociation.Group_Contact__c, new Set<Id>());
                }
                mapGroupContactId_SetIndividualContactIds.get(contactAssociation.Group_Contact__c).add(contactAssociation.Individual_Contact__c);
                setContactAssociationIds.add(contactAssociation.Id);
            }
        }
        
        if (!mapGroupContactId_SetIndividualContactIds.isEmpty()) {
            Map<Id, Contact_Association__c> mapContactAssociations = new Map<Id, Contact_Association__c>([SELECT Id, Group_Contact__c, Group_Contact__r.FirstName, Group_Contact__r.LastName,
                                                                                                          Individual_Contact__c, Individual_Contact__r.FirstName, Individual_Contact__r.LastName FROM Contact_Association__c where Id in :setContactAssociationIds]);
            
            Map<Id, List<CT_PE__Permission__c>> mapGroupContact_Permissions = new Map<Id, List<CT_PE__Permission__c>>();
            for (CT_PE__Permission__c permission : [SELECT Id, CT_PE__Contact__c, CT_PE__Account_Vehicle__c, CT_PE_Fund_Vehicle__c from CT_PE__Permission__c where CT_PE__Contact__c IN :mapGroupContactId_SetIndividualContactIds.keySet()]) {
                if (mapGroupContact_Permissions.get(permission.CT_PE__Contact__c) == null) {
                    mapGroupContact_Permissions.put(permission.CT_PE__Contact__c, new List<CT_PE__Permission__c>());
                }
                mapGroupContact_Permissions.get(permission.CT_PE__Contact__c).add(permission);
            }
            
            Map<Id, CT_PE__Bulk_Action__c> mapGroupContact_BulkActionsToInsert = new Map<Id, CT_PE__Bulk_Action__c>();
            for (Id groupContactId : mapGroupContactId_SetIndividualContactIds.keySet()) {
                CT_PE__Bulk_Action__c newBulkAction = new CT_PE__Bulk_Action__c();
                newBulkAction.Name = 'Group Contact Sync';
                newBulkAction.CT_PE__Filter__c = '(CT_PE__Contact__c=\'' + groupContactId + '\')';
                newBulkAction.CT_PE__Type__c = 'Permission';
                newBulkAction.CT_PE__Status__c = 'Submitted';
                newBulkAction.Group_Contact__c = true;
                mapGroupContact_BulkActionsToInsert.put(groupContactId, newBulkAction);
            }
            insert mapGroupContact_BulkActionsToInsert.values();
            
            List<CT_PE__Bulk_Action_Item__c> lstBulkActionItemsToInsert = new List<CT_PE__Bulk_Action_Item__c>();
            for (Contact_Association__c contactAssociation : lstContactAssociations) {
                if (mapGroupContact_Permissions.get(contactAssociation.Group_Contact__c) != null) {
                    CT_PE__Bulk_Action__c bulkAction = mapGroupContact_BulkActionsToInsert.get(contactAssociation.Group_Contact__c);
                    Set<String> setKeyValues = new Set<String>();
                    for (CT_PE__Permission__c permission : mapGroupContact_Permissions.get(contactAssociation.Group_Contact__c)) {
                        if (!setKeyValues.contains(permission.CT_PE__Account_Vehicle__c + ';' + permission.CT_PE_Fund_Vehicle__c)) {
                            CT_PE__Bulk_Action_Item__c bai = new CT_PE__Bulk_Action_Item__c(CT_PE__Bulk_Action__c = bulkAction.Id);
                            bai.CT_PE__Source_Field__c = 'CT_PE__Contact__c';
                            bai.CT_PE__Source_Value__c = contactAssociation.Group_Contact__c;
                            bai.CT_PE__Target_Value__c = contactAssociation.Individual_Contact__c;
                            bai.CT_PE__Type__c = 'Clone';
                            bai.CT_PE__Source_Label__c = mapContactAssociations.get(contactAssociation.Id).Group_Contact__r.FirstName + ' ' + mapContactAssociations.get(contactAssociation.Id).Group_Contact__r.LastName;
                            bai.CT_PE__Target_Label__c = mapContactAssociations.get(contactAssociation.Id).Individual_Contact__r.FirstName + ' ' + mapContactAssociations.get(contactAssociation.Id).Individual_Contact__r.LastName;
                            bai.CT_PE__Unique_Key_Fields__c = 'CT_PE__Account_Vehicle__c;CT_PE_Fund_Vehicle__c';
                            bai.CT_PE__Unique_Key_Values__c = permission.CT_PE__Account_Vehicle__c + ';' + permission.CT_PE_Fund_Vehicle__c;
                            setKeyValues.add(permission.CT_PE__Account_Vehicle__c + ';' + permission.CT_PE_Fund_Vehicle__c);
                            
                            lstBulkActionItemsToInsert.add(bai);
                        }
                    }
                }
            }
            
            if (lstBulkActionItemsToInsert.size() > 0) {
                insert lstBulkActionItemsToInsert;
            }
        }
    }
    
    public void checkDuplicateRecordContactAssociation(List<Contact_Association__c> contactAssociations) {
        Set<Id> groupContactIds = new Set<Id>();
        
        for (Contact_Association__c assoc : contactAssociations) {
            if (assoc.Group_Contact__c != null && assoc.Individual_Contact__c != null) {
                groupContactIds.add(assoc.Group_Contact__c);
            }
        }
        
        // Query existing contact associations::
        Map<Id, Set<Id>> existingGroupToIndividuals = new Map<Id, Set<Id>>();
        for (Contact groupContact : [ SELECT Id, (SELECT Individual_Contact__c FROM Contact_Associations__r)FROM Contact WHERE Id IN :groupContactIds]) {
            Set<Id> existingIndividuals = new Set<Id>();
            for (Contact_Association__c assoc : groupContact.Contact_Associations__r) {
                if (assoc.Individual_Contact__c != null) {
                    existingIndividuals.add(assoc.Individual_Contact__c);
                }
            }
            existingGroupToIndividuals.put(groupContact.Id, existingIndividuals);
        }
        system.debug('Line number 94 '+ existingGroupToIndividuals);
        
        for (Contact_Association__c assoc : contactAssociations) {
            if (assoc.Group_Contact__c != null && assoc.Individual_Contact__c != null) {
                Set<Id> existingIndividuals = existingGroupToIndividuals.get(assoc.Group_Contact__c);
                if (existingIndividuals != null && existingIndividuals.contains(assoc.Individual_Contact__c)) {
                    assoc.addError('A contact with this Individual Contact already exists under the Group Contact.');
                }
            }
        }
    }
    
}