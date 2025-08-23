/**
 * @description To update the Key Contacts field on CT_PE__Office__c when a Contact is marked/unmarked as a Key Contact. (PLUS-3672)
 * @author Ness Digital Engineering
 * @date 2025-04-17
 * @lastModifiedBy Ness Digital Engineering
 * @lastModifiedDate 2025-04-17
 * @since 
 */
public with sharing class GWS_ContactTriggerHandler {
    
    /**
     * @description     To update the Key Contacts field on CT_PE__Office__c when a Contact is marked as a Key Contact.
     * @param contactsMap 
     * @param oldContactsMap 
     */
    public static void updateKeyContacts(Map<Id, Contact> contactsMap, Map<Id, Contact> oldContactsMap) {
        
        // Set to hold Branch IDs that need updating
        Set<Id> branchIdset = new Set<Id>();

        // Iterate through the contacts to find those marked as Key Contacts and collect Branch IDs
        for (Contact cont : contactsMap.values()) {
            // Check if the Key Contact field and CT_PE__Office__c field are updated and CT_PE__Office__c is not null
            if(((oldContactsMap != null && oldContactsMap.get(cont.Id).key_contact__c != cont.key_contact__c)
                || (oldContactsMap != null && oldContactsMap.get(cont.Id).CT_PE__Office__c != cont.CT_PE__Office__c))
                && cont.CT_PE__Office__c != null) {
                    branchIdset.add(cont.CT_PE__Office__c);
            }
        }
        
        updateKeyContactsFieldOnBranch(branchIdset);
    }

    /**
     * @description     To delete the Key Contacts field on CT_PE__Office__c when a Key Contact is deleted/inserted/undeleted.
     * @param contactsMap 
     */
    public static void validateKeyContacts(Map<Id, Contact> contactsMap) {
        // Set to hold Branch IDs that need updating
        Set<Id> branchIdset = new Set<Id>();

        // Iterate through the contacts to find those marked as Key Contacts and collect Branch IDs
        for (Contact cont : contactsMap.values()) {
            // Check if the CT_PE__Office__c field is not null and Key Contact field is true
            if (cont.CT_PE__Office__c != null && cont.key_contact__c == true) {
                branchIdset.add(cont.CT_PE__Office__c);
            }
        }
        
        updateKeyContactsFieldOnBranch(branchIdset);
    }

    /**
     * @description Updates the Key Contacts fields on CT_PE__Office__c for the given set of branch IDs.
     * @param branchIdset Set of CT_PE__Office__c record IDs to update
     */
    private static void updateKeyContactsFieldOnBranch(Set<Id> branchIdset) {
        if (branchIdset == null || branchIdset.isEmpty()) {
            return;
        }
        try {
            // Query the contacts that are marked as Key Contacts for the given branches
            List<Contact> contacts = [
                SELECT Id, Name, key_contact__c, CT_PE__Office__c
                FROM Contact
                WHERE CT_PE__Office__c IN :branchIdset
                  AND key_contact__c = true
                  AND CT_PE__Office__c != null
            ];

            // Maps to hold branchId to key contact links and names
            Map<Id, List<String>> branchToKeyContacts = new Map<Id, List<String>>();
            Map<Id, List<String>> branchToKeyContactNames = new Map<Id, List<String>>();

            for (Contact con : contacts) {
                Id branchId = con.CT_PE__Office__c;
                if (!branchToKeyContacts.containsKey(branchId)) {
                    branchToKeyContacts.put(branchId, new List<String>());
                    branchToKeyContactNames.put(branchId, new List<String>());
                }
                // Create clickable link for the contact
                String contactLink = '<a href="/lightning/r/Contact/' + con.Id + '/view" target="_blank">' + con.Name + '</a>';
                branchToKeyContacts.get(branchId).add(contactLink);
                branchToKeyContactNames.get(branchId).add(con.Name);
            }

            List<CT_PE__Office__c> branchesToUpdate = new List<CT_PE__Office__c>();

            for (Id branchId : branchIdset) {
                if (branchToKeyContacts.containsKey(branchId)) {
                    CT_PE__Office__c branch = new CT_PE__Office__c(Id = branchId);
                    branch.Key_Contacts_RTF__c = String.join(branchToKeyContacts.get(branchId), '; ');
                    branch.Key_Contacts__c = String.join(branchToKeyContactNames.get(branchId), '; ');
                    branchesToUpdate.add(branch);
                } else {
                    // If no key contacts, set the fields to null
                    CT_PE__Office__c branch = new CT_PE__Office__c(Id = branchId);
                    branch.Key_Contacts_RTF__c = null;
                    branch.Key_Contacts__c = null;
                    branchesToUpdate.add(branch);
                }
            }

            // Only update if there are records and the object is updateable
            if (!branchesToUpdate.isEmpty() && Schema.sObjectType.CT_PE__Office__c.isUpdateable()) {
                update branchesToUpdate;
            }
        } catch (Exception e) {
            KCSExceptionHandler.logException(e, 'GWS_ContactTriggerHandler', 'Apex Controller');
            throw new AuraHandledException(e.getMessage());
        }
    }
}