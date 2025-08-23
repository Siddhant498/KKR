public class Lead_Handler {
    private static final String WEB_LEAD_SOURCE_MCVEY = 'McVey';
    private static final String CONTACT_RECORDTYPE_FA_CONTACT = 'FA_Contact';
    private static final String INVALID_EMAIL = 'invalid@invalid.invalid';

    // 489 KKR Automatic Lead Conversion
    // We are using Web-to-Lead forms to capture site visitors who demonstrate strong marketing qualification.
    // Many of these incoming Leads already exist as Contacts in KKR's org. We want to introduce an automatic lead conversion process to help manage Lead data better.
    //
    // Process flow is attached. Key callouts:
    // - Match Email from Lead on Contact Email, Portal Email, and Email 3
    // - If there is more than one match, create an email alert that notifies todd.segal@kkr.com and alexandra.lazar@kkr.com, and do no action for converting
    // - If there is no match, no action should happen. Lead stays as a Lead.
    // Mapping from Lead to Contact
    // - Need new field on Contact called "Web Lead Source" that's populated with value from Lead
    // - Need new field called "Converted from Contact" that auto-populates from a converted lead
    // - Should only map to existing Contact, there should be no net new Accounts, Contact, or Opportunity created
    public void automaticLeadConversion(List<Lead> lstRecords) {
        // HER-119 & HER-1081
        Id webLeadRecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('Web_Subscription_Lead').getRecordTypeId();
        Id socialLeadRecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('Social_Subscription_Lead').getRecordTypeId();

        List<Lead> lstLeads = new List<Lead>();
        for (Lead l : lstRecords) {
            if (l.RecordTypeId == webLeadRecordTypeId || l.RecordTypeId == socialLeadRecordTypeId) {
                lstLeads.add(l);
            }
        }

        if (!lstLeads.isEmpty()) {

            Set<String> setEmails = new Set<String>();
            Map<Id, Lead> mapLeads = new Map<Id, Lead>();
            for (Lead l : lstLeads) {
                if (l.Email != null && !l.Email.equalsIgnoreCase(INVALID_EMAIL)) {
                    setEmails.add(l.Email);
                    mapLeads.put(l.Id, l);
                }
            }

            Map<String, Contact> mapContactEmail_Contact = new Map<String, Contact>();
            // Match Email from Lead on Contact Email, Portal Email, and Email 3
            Boolean sendEmail = false;
            for (Contact c : [
                    SELECT Id, AccountId, Email, Portal_Email__c, CT_PE__Email_3__c
                    FROM Contact
                    WHERE Email IN :setEmails OR Portal_Email__c IN :setEmails OR CT_PE__Email_3__c IN :setEmails
            ]) {
                if (c.Email != null) {
                    if (mapContactEmail_Contact.get(c.Email) != null && mapContactEmail_Contact.get(c.Email).Id != c.Id) {
                        sendEmail = true;
                    } else {
                        mapContactEmail_Contact.put(c.Email, c);
                    }
                }
                if (c.Portal_Email__c != null) {
                    if (mapContactEmail_Contact.get(c.Portal_Email__c) != null && mapContactEmail_Contact.get(c.Portal_Email__c).Id != c.Id) {
                        sendEmail = true;
                    } else {
                        mapContactEmail_Contact.put(c.Portal_Email__c, c);
                    }
                }
                if (c.CT_PE__Email_3__c != null) {
                    if (mapContactEmail_Contact.get(c.CT_PE__Email_3__c) != null && mapContactEmail_Contact.get(c.CT_PE__Email_3__c).Id != c.Id) {
                        sendEmail = true;
                    } else {
                        mapContactEmail_Contact.put(c.CT_PE__Email_3__c, c);
                    }
                }
            }

            // Removed 7/21/2023
            /*if (sendEmail) {
            sendDuplicateLeadContactEmail();
        }*/

            EventLogger logger = new EventLogger(IndividualEmailResult_Trigger_Handler.class.getName(), 'handleLeadConversion');
            List<Database.LeadConvert> lstLeadConvert = new List<Database.LeadConvert>();
            try {
                LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted = true LIMIT 1];
                for (Lead objLead : lstLeads) {
                    if (objLead.Email != null && mapContactEmail_Contact.get(objLead.Email) != null) {
                        lstLeadConvert.add(
                                createLeadConvertRecord(
                                        objLead,
                                        mapContactEmail_Contact.get(objLead.Email),
                                        convertStatus.MasterLabel
                                )
                        );
                    }
                }
            } catch (Exception ex) {
                logger.addExceptionLine(ex.getMessage());
                logger.writeLog();
                return;
            }
            if (lstLeadConvert.isEmpty()) return;
            List<Database.LeadConvertResult> lstLeadConvertResult = Database.convertLead(lstLeadConvert, false);
            List<String> lstError = new List<String>();
            List<Contact> lstContactsToUpdate = new List<Contact>();
            for (Database.LeadConvertResult objLeadConvertResult : lstLeadConvertResult) {
                if (!objLeadConvertResult.isSuccess()) {
                    List<String> errorMessages = new List<String>();
                    for (Database.Error objError : objLeadConvertResult.getErrors()) {
                        errorMessages.add(objError.getMessage());
                    }
                    lstError.add(String.join(errorMessages, '\n'));
                } else {
                    Contact updatedContact = new Contact(Id = objLeadConvertResult.contactId);
                    updatedContact.Web_Lead_Fund__c = mapLeads.get(objLeadConvertResult.leadId).Web_lead_Fund__c;
                    updatedContact.Converted_from_Lead__c = true;
                    if (updatedContact.Web_lead_Fund__c != null && updatedContact.Web_lead_Fund__c == WEB_LEAD_SOURCE_MCVEY) {
                        updatedContact.McVey_Market_Update__c = true;
                    }
                    lstContactsToUpdate.add(updatedContact);
                }
            }

            if (!lstContactsToUpdate.isEmpty()) {
                update lstContactsToUpdate;
            }

            if (!lstError.isEmpty()) {
                for (String errorMsg : lstError) {
                    logger.addExceptionLine(errorMsg);
                }
                logger.writeLog();
            }
        }
    }

    // 674
    // Criteria for adding contact attribute:
    //  Lead is converted from McVey. Web Lead Source = "McVey"
    //  Contact Record Type <> FA Contact
    //  Contact does not have the Market Update Call attribute
    // All new contact attribute records need to have:
    //  Contact Attribute Type = Market Update Calls
    //  Contact Attribute Name = name of contact
    //  Composite Key = name of contact
    public void createContactAttributesAfterLeadConvert(List<Lead> lstLeads) {
        Set<Id> setConvertedContactIds = new Set<Id>();
        for (Lead l : lstLeads) {
            if (l.IsConverted && l.Web_lead_Fund__c == WEB_LEAD_SOURCE_MCVEY) {
                setConvertedContactIds.add(l.ConvertedContactId);
            }
        }

        if (!setConvertedContactIds.isEmpty()) {
            Contact_Attribute_Type__c marketUpdateCallsType = [SELECT Id FROM Contact_Attribute_Type__c WHERE Name='Market Update Calls' LIMIT 1];
            Map<Id, Contact> mapContacts = new Map<Id, Contact>(
                    [SELECT Id, Name FROM Contact WHERE Id IN :setConvertedContactIds
                    AND RecordType.DeveloperName != :CONTACT_RECORDTYPE_FA_CONTACT
                    AND McVey_Market_Update__c = false]
            );

            List<Contact_Attribute__c> lstContactAttribute = new List<Contact_Attribute__c>();
            for (Lead l : lstLeads) {
                Contact convertedContact = mapContacts.get(l.ConvertedContactId);
                if (convertedContact != null) {
                    lstContactAttribute.add(new Contact_Attribute__c(
                            Contact_Attribute_Type__c = marketUpdateCallsType.Id,
                            Name = convertedContact.Name,
                            CompositeKey__c = convertedContact.Name,
                            Contact__c = l.ConvertedContactId
                    ));
                }
            }
            if (!lstContactAttribute.isEmpty()) {
                CT_UI.Common_Database.secureInsert2(lstContactAttribute);
            }
        }
    }

    private Database.LeadConvert createLeadConvertRecord(Lead l, Contact c, String convertStatus) {
        Database.LeadConvert objLeadConvert = new Database.LeadConvert();
        objLeadConvert.setLeadId(l.Id);
        objLeadConvert.setAccountId(c.AccountId);
        objLeadConvert.setContactId(c.Id);
        objLeadConvert.setDoNotCreateOpportunity(true);
        objLeadConvert.setConvertedStatus(convertStatus);
        return objLeadConvert;
    }

    /*private void sendDuplicateLeadContactEmail() {
        String emailLabel = System.Label.Automatic_Lead_Convert_Emails;
        if (String.isNotEmpty(emailLabel)) {
            List<String> lstEmails = CT_UI.Common_Type.convertDelimitedStringToTrimmedList(emailLabel, ';');

            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(lstEmails);
            mail.setSubject('Test');
            mail.setHtmlBody('Test');
            Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{mail});
        } else {
            System.debug('Automatic_Lead_Convert_Emails label must be populated to send an email.');
        }
    }*/
}