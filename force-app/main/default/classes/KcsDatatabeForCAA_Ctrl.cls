public with sharing class KcsDatatabeForCAA_Ctrl {
    public class ContactWrapper {
        @AuraEnabled public String contactId;
        @AuraEnabled public String contactName;
        @AuraEnabled public String companyName;
        @AuraEnabled public String contactEmail;
        @AuraEnabled public Boolean isSelected;
    }

    @AuraEnabled(cacheable=true)
    public static List<ContactWrapper> fetchTableData(String tableName, String recordId) {
        system.debug('fetchTableData(' + tableName + ', ' + recordId );
        if (String.isEmpty(tableName) || String.isEmpty(recordId)) {
            throw new AuraHandledException('Invalid table name or record ID.');
        }

        // Fetch the CAA record
        KCS_Contact_Attribute_Audit__c caaRecord = [
            SELECT 	Kcs_Eligible_Ids__c, 	Kcs_Selected_Eligible_Ids__c,KCS_Action__c,
            Kcs_InEligible_Ids__c, Kcs_Selected_InEligible_Ids__c, Kcs_Tagged_Ids__c, Kcs_Selected_Tagged_Ids__c,
            Kcs_already_tagged_Ids__c,Kcs_already_untagged_Ids__c
            FROM KCS_Contact_Attribute_Audit__c 
            WHERE Id = :recordId 
            LIMIT 1
        ];

        List<String> contactIds;
        List<String> selectedContactIds;

        // Determine which fields to use based on tableName
        if (tableName == 'Eligible Contacts' && caaRecord.KCS_Action__c == 'Tag') {
            contactIds = (caaRecord.Kcs_Eligible_Ids__c != null) ? caaRecord.Kcs_Eligible_Ids__c.split(',') : new List<String>();
            selectedContactIds = (caaRecord.Kcs_Selected_Eligible_Ids__c != null) ? caaRecord.Kcs_Selected_Eligible_Ids__c.split(',') : new List<String>();
             // Add already tagged contacts as selected
            if (caaRecord.Kcs_already_tagged_Ids__c != null) {
                List<String> alreadyTagged = new List<String>(caaRecord.Kcs_already_tagged_Ids__c.split(','));
                contactIds.addAll(alreadyTagged);
                selectedContactIds.addAll(alreadyTagged);
                system.debug('ContactIds('+contactIds.size()+')');
                system.debug('SelectedContactIds('+selectedContactIds.size()+')');
            }
            
        } else if (tableName == 'Ineligible Contacts') {
            contactIds = (caaRecord.Kcs_InEligible_Ids__c != null) ? caaRecord.Kcs_InEligible_Ids__c.split(',') : new List<String>();
            selectedContactIds = (caaRecord.Kcs_Selected_InEligible_Ids__c != null) ? caaRecord.Kcs_Selected_InEligible_Ids__c.split(',') : new List<String>();
        } else if(tableName == 'Eligible Contacts' && caaRecord.KCS_Action__c == 'Untag'){
            contactIds = (caaRecord.Kcs_Tagged_Ids__c != null) ? caaRecord.Kcs_Tagged_Ids__c.split(',') : new List<String>();
            selectedContactIds = (caaRecord.Kcs_Selected_Tagged_Ids__c != null) ? caaRecord.Kcs_Selected_Tagged_Ids__c.split(',') : new List<String>();
           // Add already untagged contacts as selected
            if (caaRecord.Kcs_already_untagged_Ids__c != null) {
                List<String> alreadyUntagged = new List<String>(caaRecord.Kcs_already_untagged_Ids__c.split(','));
                contactIds.addAll(alreadyUntagged);
                selectedContactIds.addAll(alreadyUntagged);
                system.debug('ContactIds('+contactIds.size()+')');
                system.debug('SelectedContactIds('+selectedContactIds.size()+')');
            }
        }else {
            throw new AuraHandledException('Invalid table name provided.');
        }

        // Fetch contacts based on extracted IDs
        List<ContactWrapper> contactList = new List<ContactWrapper>();
        if (!contactIds.isEmpty()) {
            Map<Id, Contact> contactMap = new Map<Id, Contact>(
                [SELECT Id, Name, Account.Name, Portal_Email__c 
                 FROM Contact 
                 WHERE Id IN :contactIds]
            );

            // Construct wrapper records
            for (Id contactId : contactIds) {
                ContactWrapper contactWrapper = new ContactWrapper();
                Contact contactRecord = contactMap.get(contactId);

                if (contactRecord != null) {
                    contactWrapper.contactId = contactRecord.Id;
                    contactWrapper.contactName = contactRecord.Name;
                    contactWrapper.companyName = contactRecord.Account != null ? contactRecord.Account.Name : '';
                    contactWrapper.contactEmail = contactRecord.Portal_Email__c;
                    contactWrapper.isSelected = selectedContactIds.contains(contactId);
                    
                    contactList.add(contactWrapper);
                }
            }
        }
        
        system.debug('contactList:: ' + contactList.size());

        return contactList;
    }
}