public with sharing class KcsBulkTagUnTagAttributesCtrl {

    //method to get all Active Contact Attribute Types
    @AuraEnabled(cacheable=true)
    public static List<Contact_Attribute_Type__c> getAllContactAttributeTypes() {
        //List<Attribute_Group__c> parentArrGrpLis = [SELECT Id FROM Attribute_Group__c WHERE Parent__r.Name = 'KKR Meeting Correspondence'];
        return [
            SELECT Id, Name
            FROM Contact_Attribute_Type__c
            WHERE Active__c = TRUE
        ];
    }
    // method to check if the selected attribute type is PPM or not.
    @AuraEnabled(cacheable=true)
    public static Boolean isPpmAttribute(List<Id> recordIds) {
        if (recordIds == null || recordIds.isEmpty()) {
            return false; 
        }
        
        List<Contact_Attribute_Type__c> records = [
            SELECT Attribute_Group__r.Parent__r.Name, Attribute_Group__r.Name
            FROM Contact_Attribute_Type__c
            WHERE Id IN :recordIds
        ];

        List<String> ppmAttributeGroups = getPPMAttributes();             //get all PPM attributes list
        for(Contact_Attribute_Type__c contactAttribute : records){
            String parentName = contactAttribute.Attribute_Group__r?.Parent__r?.Name;
            String attrGroupName = contactAttribute.Attribute_Group__r?.Name;
            if(ppmAttributeGroups.contains(parentName) || ppmAttributeGroups.contains(attrGroupName)){
                return true;
            }
        }
        return false;
    }
    
    //Method to get all PPM related attributes
    @AuraEnabled(cacheable=true)
    public static list<string> getPPMAttributes(){
        Map<String, PPM_Attributes__mdt> attributes = PPM_Attributes__mdt.getAll();
        List<String> ppmAttributes = new List<String>();
        for(PPM_Attributes__mdt attribute : attributes.values()){
            ppmAttributes.add(attribute.Value__c);
        }
        return ppmAttributes;
    }


    //Method to get seperate lists of eligibile, ineligible and untagged contacts based on uploaded contact Ids.
    @AuraEnabled
    public static Map<String, List<Contact>> processContacts(String attributeTypeId, List<Id> contactIds) {
        Boolean isPPM = false;
        Set<Id> eligibleKcsProducts = new Set<Id>();
        Set<Id>accountsWithSales = new set<Id>();
        Map<Id, Id> accountToKcsProductMap = new Map<Id, Id>();
        List<Contact> eligibleContacts = new List<Contact>();
        List<Contact> ineligibleContacts = new List<Contact>();
        List<Contact> taggedContacts = new List<Contact>();
        List<Contact> untaggedContacts = new List<Contact>();
        Set<Id> accountIds = new Set<Id>();
        Map<Id, Id> contactToAccountMap = new Map<Id, Id>();
        Map<Id, Contact> contactMap = new Map<Id, Contact>();
         //  Get AccountIds for uploaded ContactIds
        for (Contact contact : [
            SELECT Id, Name, AccountId, Account.Name, Portal_Email__c, Account.RecordType.Name
            FROM Contact
            WHERE Id IN :contactIds
        ]) {
            accountIds.add(contact.AccountId);
            contactToAccountMap.put(contact.Id, contact.AccountId);
            contactMap.put(contact.Id, contact);
        }
        //Check whether the selected contact attribute is related to KKR Meeting Correspondence parent attribute group.
        List<Contact_Attribute_Type__c> KkrAttrList = [Select Id from Contact_Attribute_Type__c 
											where Id =: attributeTypeId and Usage__c = 'Fund - Investor' and Attribute_Group__r.Parent__r.Name = 'KKR Annual Meeting LP Invitees' limit 1]; // KS1-4344 : Replace KKR Meeting Correspondence to KKR Annual Meeting LP Invitees
		If(!KkrAttrList.isEmpty()){
			//Get eligible KCS_Product__c records for the selected Contact Attribute Type
           
			for (Fund_Attribute__c fundAttr : [
				SELECT KCS_Product__c
				FROM Fund_Attribute__c
				WHERE Contact_Attribute_Type__c = :attributeTypeId
				AND Active__c = TRUE
			]) {
				eligibleKcsProducts.add(fundAttr.KCS_Product__c);
			}
			//Get Sales__c records and map AccountId to KCS_Product__c
			for (Sales__c sale : [
				SELECT Company_CKA__c, KCS_Product__c
				FROM Sales__c
				WHERE Company_CKA__c IN :accountIds
				AND KCS_Product__c IN: eligibleKcsProducts
			]) {
				//accountToKcsProductMap.put(sale.Company_CKA__c, sale.KCS_Product__c);
                accountsWithSales.add(sale.Company_CKA__c);
			}
		}else{
            isPPM = true;
		}

         // Fetch Tagged Contacts from Contact_Attribute__c
         Set<Id> taggedContactIds = new Set<Id>();
         for (Contact_Attribute__c taggedContact : [
             SELECT Contact__c
             FROM Contact_Attribute__c
             WHERE Contact_Attribute_Type__c = :attributeTypeId And Contact__c <> null
             AND Active__c = TRUE
         ]) {
             taggedContactIds.add(taggedContact.Contact__c);
         }
         // Separate contacts into eligible, ineligible, and tagged lists
 
       for (Id contactId : contactIds) {
            if (taggedContactIds.contains(contactId)) {
                taggedContacts.add(contactMap.get(contactId));
            } else {
                Id accountId = contactToAccountMap.get(contactId);
                //Id kcsProductId = accountToKcsProductMap.get(accountId);
                if ((accountsWithSales.contains(accountId)) || isPPM ) {
                    eligibleContacts.add(contactMap.get(contactId));
                } else {
                    ineligibleContacts.add(contactMap.get(contactId));
                }
                untaggedContacts.add(contactMap.get(contactId));
            }
        }
        // return map to lwc
        return new Map<String, List<Contact>>{
            'eligible' => eligibleContacts,
            'ineligible' => ineligibleContacts,
            'tagged' => taggedContacts,
            'untagged' => untaggedContacts
        };
    }

    // method to perform bulk override of contacts
    @AuraEnabled
    public static void overrideInEligibleContacts(String contactAttrTypeId, String reason, List<String> contactIds) {
        List<Contact_Attribute__c> listConAttToInsert = new List<Contact_Attribute__c>();
        List<Contact_Attribute__c> existingConAttList = new List<Contact_Attribute__c>();
        Integer counter = 0;
        String contactAttrType;//to store attribute id of the selected attribite type
		String contactId;
        
        //get selected attribute type and upload contact records
        Contact_Attribute_Type__c contactAttrTypeRecord = [SELECT Id, Attribute_Id__c  FROM Contact_Attribute_Type__c WHERE Id = :contactAttrTypeId Limit 1];
        List<Contact> listCons = [SELECT Id, Contact_Id__c FROM Contact WHERE Id IN :contactIds];
		
		 if (contactAttrTypeRecord != null) {
            Decimal mapValueDecimal = contactAttrTypeRecord.Attribute_Id__c;
            if (mapValueDecimal == null) {
                contactAttrType = String.valueOf(contactAttrTypeRecord.Id);
            } else {
                contactAttrType = String.valueOf(contactAttrTypeRecord.Attribute_Id__c);
            }
			
		 }
        Map<String, Contact_Attribute__c> existingAllConAttrMap = new Map<String, Contact_Attribute__c>();

        // Fetch existing Contact Attribute records for selected Contact Attri types of a Contact.
        for (Contact_Attribute__c ca : [
            SELECT Id, CompositeKey__c
            FROM Contact_Attribute__c
            WHERE Contact_Attribute_Type__c  =:contactAttrTypeId AND Contact__c IN : contactIds
        ]) {
            existingAllConAttrMap.put(String.valueOf(ca.CompositeKey__c), ca);
        }
        //loop though the contacts and create new contact attributes, if CA is already exists use that instead creating new.
        If(!listCons.isEmpty() && listCons.size() > 0 && String.isNotBlank(reason)){
            for(Contact con: listCons){
                counter++;
                Contact_Attribute__c conAttr = new Contact_Attribute__c();
                conAttr.Name = 'ConAttrKKR'+counter;
				contactId = (con.Contact_Id__c != null) ? con.Contact_Id__c : con.Id;
                conAttr.CompositeKey__c = contactId+'_'+contactAttrType;
                conAttr.Contact__c = con.Id;
                conAttr.Contact_Attribute_Type__c = contactAttrTypeId;
                conAttr.KCS_Override_Reason__c = reason;
                if(existingAllConAttrMap.containsKey(conAttr.CompositeKey__c)){
                    existingConAttList.add(existingAllConAttrMap.get(conAttr.CompositeKey__c));
                }else{
                    listConAttToInsert.add(conAttr);
                }
                
            }

        }
        
        try {
            If(!listConAttToInsert.isEmpty() && listConAttToInsert.size() > 0){
                Insert listConAttToInsert;
            }
            
        } catch (Exception e) {
            KCSExceptionHandler.logException(e,'KcsBulkTagUnTagAttributesCtrl.overrideInEligibleContacts','Apex Controller');
            system.debug('An error occurred: ' + e.getMessage());
            throw new AuraHandledException('An error occurred while overriding contacts: ' + e.getMessage());
        }
        List<Id> listInsertedConAttIds = new List<Id>();
        //add all existing contact attributes to inserted list to trigger approval process.
        if(!existingConAttList.isEmpty()){
            listConAttToInsert.addAll(existingConAttList);
        }
        // Get all the records that are already in approval processes
        Set<Id> alreadyInApprovalProcess = new Set<Id>();
        List<ProcessInstance> activeProcesses = [SELECT TargetObjectId FROM ProcessInstance WHERE TargetObjectId IN :listConAttToInsert AND Status = 'Pending'];

        for (ProcessInstance pi : activeProcesses) {
            alreadyInApprovalProcess.add(pi.TargetObjectId);
        }

        for (Contact_Attribute__c conAtt : listConAttToInsert) {
            if (conAtt.Id != null && !alreadyInApprovalProcess.contains(conAtt.Id)) {
                listInsertedConAttIds.add(conAtt.Id);
            }
        }   
      
        If(!listInsertedConAttIds.isEmpty() && listInsertedConAttIds.size() > 0 && String.isNotBlank(reason)){
            for(Id recordAttId:listInsertedConAttIds){
                Approval.ProcessSubmitRequest req1 = new Approval.ProcessSubmitRequest();
                req1.setComments(reason);
                req1.setObjectId(recordAttId);
                req1.setProcessDefinitionNameOrId('KCS_Contact_Attribute_Process');
                req1.setSkipEntryCriteria(true);
                Approval.ProcessResult result = Approval.process(req1);
                system.debug('Success'+result.isSuccess());
                if(!result.isSuccess()){
                    System.debug('Error while submitting approval');
                }
    
            }

        }


    }
    @AuraEnabled
    public static void tagEligibleContacts(String contactAttrTypeId, List<String> contactIds) {
        // To store records for upsert
        List<Contact_Attribute__c> listConAttToUpsert = new List<Contact_Attribute__c>();
    
        Integer counter = 0;
        String contactAttrType;
    
        // Fetch the Contact Attribute Type record
        Contact_Attribute_Type__c contactAttrTypeRecord = [
            SELECT Id, Attribute_Id__c
            FROM Contact_Attribute_Type__c
            WHERE Id = :contactAttrTypeId
            LIMIT 1
        ];
    
        // Fetch the list of Contacts
        List<Contact> listCons = [
            SELECT Id, Contact_Id__c
            FROM Contact
            WHERE Id IN :contactIds
        ];
    
        if (contactAttrTypeRecord != null) {
            contactAttrType = contactAttrTypeRecord.Attribute_Id__c != null
                ? String.valueOf(contactAttrTypeRecord.Attribute_Id__c)
                : String.valueOf(contactAttrTypeRecord.Id);
        }
        System.debug('Attribute Id -->'+contactAttrTypeRecord.Attribute_Id__c);
        // Fetch existing Contact Attributes
        Map<String, Contact_Attribute__c> existingAllConAttrMap = new Map<String, Contact_Attribute__c>();
        for (Contact_Attribute__c ca : [
            SELECT Id, CompositeKey__c, Active__c
            FROM Contact_Attribute__c
            WHERE Contact_Attribute_Type__c = :contactAttrTypeId
            AND Contact__c IN :contactIds
        ]) {
            existingAllConAttrMap.put(ca.CompositeKey__c, ca);
        }
    
        // Process each contact and decide whether to create or update a record
        if (!listCons.isEmpty()) {
            for (Contact con : listCons) {
                counter++;
    
                // Generate Composite Key
                String contactId = con.Contact_Id__c != null ? con.Contact_Id__c : con.Id;
                String compositeKey = contactId + '_' + contactAttrType;
                System.debug('compositeKey:---> ' + compositeKey);
                system.debug('existingAllConAttrMap----->'+existingAllConAttrMap);
                if (existingAllConAttrMap.containsKey(compositeKey)) {
                    // If the record exists, update Active__c to true
                    Contact_Attribute__c existingConAttr = existingAllConAttrMap.get(compositeKey);
                    existingConAttr.Active__c = true;
                    listConAttToUpsert.add(existingConAttr);
                } else {
                    // If the record does not exist, create a new one
                    Contact_Attribute__c newConAttr = new Contact_Attribute__c();
                    newConAttr.Name = 'ConAttrKKR' + counter;
                    newConAttr.CompositeKey__c = compositeKey;
                    newConAttr.Contact__c = con.Id;
                    newConAttr.Contact_Attribute_Type__c = contactAttrTypeId;
                    newConAttr.Active__c = true;
    
                    listConAttToUpsert.add(newConAttr);
                }
            }
        }
    
        // Upsert the records
        try {
            if (!listConAttToUpsert.isEmpty()) {
                upsert listConAttToUpsert;
            }
        } catch (Exception e) {
            KCSExceptionHandler.logException(e, 'KcsBulkTagUnTagAttributesCtrl.tagEligibleContacts', 'Apex Controller');
            System.debug('An error occurred: ' + e.getMessage());
           throw new AuraHandledException('An error occurred while tagging contacts: ' + e.getMessage());
        }
    }
    @AuraEnabled
    public static void unTagContacts(String contactAttrTypeId, List<String> contactIds) {
        // List to store records to update
        List<Contact_Attribute__c> contactAttributesToUpdate = new List<Contact_Attribute__c>();
    
        try {
            // Query active Contact Attributes matching the given Contact IDs and Contact Attribute Type
            List<Contact_Attribute__c> activeContactAttributes = [
                SELECT Id, Active__c
                FROM Contact_Attribute__c
                WHERE Contact_Attribute_Type__c = :contactAttrTypeId
                AND Contact__c IN :contactIds
                AND Active__c = true
            ];
    
            // Mark each record as inactive
            for (Contact_Attribute__c contactAttr : activeContactAttributes) {
                contactAttr.Active__c = false;
                contactAttributesToUpdate.add(contactAttr);
            }
    
            // Update the records if any changes are required
            if (!contactAttributesToUpdate.isEmpty()) {
                update contactAttributesToUpdate;
            }
        } catch (Exception e) {
            // Log the exception for debugging
            KCSExceptionHandler.logException(e, 'KcsBulkTagUnTagAttributesCtrl.UnTagContacts', 'Apex Controller');
            System.debug('An error occurred while untagging contacts: ' + e.getMessage());
            throw new AuraHandledException('An error occurred while Untagging contacts: ' + e.getMessage());
        }
    }
    @AuraEnabled
    public static void sendEmail(String attributeName, String action, String reason, String fileContent, String fileName, Map<String, List<String>> contactMap){

        // Extract values from the map
        List<String> eligibleIds = contactMap.containsKey('eligibleContactIds') ? contactMap.get('eligibleContactIds') : new List<String>();
        List<String> ineligibleIds = contactMap.containsKey('ineligibleContactIds') ? contactMap.get('ineligibleContactIds') : new List<String>();
        List<String> selectedEligible = contactMap.containsKey('selectedEligibleContactIds') ? contactMap.get('selectedEligibleContactIds') : new List<String>();
        List<String> selectedIneligible = contactMap.containsKey('selectedInEligibleContactIds') ? contactMap.get('selectedInEligibleContactIds') : new List<String>();
        List<String> taggedContactIds = contactMap.containsKey('taggedContactIds') ? contactMap.get('taggedContactIds') : new List<String>();
        List<String> selectedTaggedContactIds = contactMap.containsKey('selectedTaggedContactIds') ? contactMap.get('selectedTaggedContactIds') : new List<String>();
        List<String> alreadyTaggedContactIds = contactMap.containsKey('taggedContactIds') ? contactMap.get('taggedContactIds') : new List<String>();
        List<String> alreadyUntagedContactIds = contactMap.containsKey('alreadyUntaggedContactIds') ? contactMap.get('alreadyUntaggedContactIds') : new List<String>();

        KCS_Contact_Attribute_Audit__c CAA = new KCS_Contact_Attribute_Audit__c(KCS_Contact_Attribute_type__c = attributeName,
                                                                        KCS_Action__c= Action,
                                                                        KCS_Override_Reason__c = Reason,
                                                                        Kcs_Eligible_Ids__c = String.join(eligibleIds, ','),
                                                                        Kcs_InEligible_Ids__c = String.join(ineligibleIds, ','),
                                                                        Kcs_Selected_Eligible_Ids__c = String.join(selectedEligible, ','),
                                                                        Kcs_Selected_InEligible_Ids__c = String.join(selectedIneligible, ','),
                                                                        Kcs_Tagged_Ids__c = String.join(taggedContactIds, ','),
                                                                        Kcs_Selected_Tagged_Ids__c = string.join(selectedTaggedContactIds, ','),
                                                                        Kcs_already_tagged_Ids__c = String.join(alreadyTaggedContactIds, ','),
                                                                        Kcs_already_untagged_Ids__c = String.join(alreadyUntagedContactIds, ',')
                                                                        );
  	    insert CAA;
        //system.debug('CAA----->'+CAA);
		User currentUser = [SELECT Email, FirstName FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
 
        String emailTemplateName = 'KCS_Bulk_Tag_Untag_request_for_Attribute';
 
        EmailTemplate emailTemplate = [SELECT Id, Subject, HtmlValue, Body FROM EmailTemplate WHERE DeveloperName = :emailTemplateName LIMIT 1];
 
        String emailBody = emailTemplate.HtmlValue; 
        String subject = emailTemplate.Subject;
 
		String recordUrl = URL.getOrgDomainUrl().toExternalForm() + '/' + CAA.Id;

        String untagBody1 = 'A bulk untag request has been submitted for '+attributeName+'.'; 
        String untagBody2 = 'Please note the eligible contacts will be untagged immediately.';
        String tagBody1 = 'A bulk tag request has been submitted for '+attributeName+'.';
        String tagBody2 = 'Please note the eligible contacts will be tagged immediately. The ineligible contacts will be tagged after the override request is approved by the regional sales champion.';

        if(action == 'untag'){
            emailBody = emailBody.replace('{Body1}', untagBody1);
            emailBody = emailBody.replace('{Body2}', untagBody2);
        }else if(action == 'tag'){
            emailBody = emailBody.replace('{Body1}', tagBody1);
            emailBody = emailBody.replace('{Body2}', tagBody2);
        }
 
        //emailBody = emailBody.replace('{!KCS_Contact_Attribute_Audit__c.KCS_Action__c}', CAA.KCS_Action__c);
        emailBody = emailBody.replace('{!KCS_Contact_Attribute_Audit__c.Id}',recordUrl);
		subject = subject.replace('{!KCS_Contact_Attribute_Audit__c.KCS_Action__c}', CAA.KCS_Action__c)
                       .replace('{!KCS_Contact_Attribute_Audit__c.KCS_Contact_Attribute_type__c}', CAA.KCS_Contact_Attribute_type__c);

        OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address = 'salesforce@kkr.com'];
 
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(new String[] { currentUser.Email });
        mail.setOrgWideEmailAddressId(owea.get(0).Id);
        mail.setCcAddresses(new String[] { 'KCSSalesforce@KKR.com' });
        mail.setSubject(subject);
        mail.setHtmlBody(emailbody);
        // Convert fileContent to Blob
        Blob fileBlob = Blob.valueOf(fileContent);
         // Create ContentVersion (File) and link it to the CAA record
        ContentVersion Cv = new ContentVersion(
            Title = fileName,  
            PathOnClient = fileName,  
            VersionData = fileBlob,  
            IsMajorVersion = true
        );
        try{
            insert Cv;
        }catch (Exception e) {
            KCSExceptionHandler.logException(e,'KcsBulkTagUnTagAttributesCtrl.sendEmail','Apex Controller');
            system.debug('An error occurred: ' + e.getMessage());
            throw new AuraHandledException('An error occurred while inserting Content version: ' + e.getMessage());
        }
        

        // Query the ContentDocumentId from ContentVersion
        ContentVersion insertedVersion = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :Cv.Id];

        // Create a ContentDocumentLink to link the ContentVersion to the CAA record
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = insertedVersion.ContentDocumentId,
            LinkedEntityId = CAA.Id,  // Link to the CAA record
            ShareType = 'V',  // Viewer access
            Visibility = 'AllUsers'
        );
        try{
            insert cdl;
        }catch (Exception e) {
            KCSExceptionHandler.logException(e,'KcsBulkTagUnTagAttributesCtrl.sendEmail','Apex Controller');
            system.debug('An error occurred: ' + e.getMessage());
            throw new AuraHandledException('An error occurred while inserting Content document link: ' + e.getMessage());
        }
        
         // Create the attachment
        Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
        attachment.setFileName(fileName);  
        attachment.setBody(fileBlob);
        mail.setFileAttachments(new Messaging.EmailFileAttachment[] { attachment });
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
    
}