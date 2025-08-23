public class ContentVersionTriggerHandler {
	public void emailCVToTalentTeam(List<ContentVersion> fileList) {
        
        // CONTAINER TO SEND EMAIL
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        
        for(ContentVersion newDoc:fileList){            
            // MAIL OBJECT
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            // RECIPIENTS
            List<String> sendTo = new List<String>();
            List<String> sendCc = new List<String>();
            // FIND USER WHO UPLOADED THE FILE
            User u = [select firstName,lastName,email from User where Id = :newdoc.createdById];
            // THIS SHOULD BE TALENT@KKR.COM IN PROD
            sendTo.add(System.Label.Email_Recipient_for_CV);
            sendCc.add(u.Email);
            mail.setToAddresses(sendTo);
            mail.setCcAddresses(sendCc);
            // REPLY TO THIS EMAIL WILL GO TO THE PERSON WHO UPLOADED THE CV FOR THE CONTACT
            OrgWideEmailAddress owa = [select id, Address, DisplayName from OrgWideEmailAddress where Address = 'polaris@kkr.com' limit 1];
            mail.setOrgWideEmailAddressId(owa.id);
            // SUBJECT AND BODY
            mail.setSubject('New CV Added to Polaris');
            mail.setHtmlBody('Please note: A new CV has been uploaded to Polaris by '+ u.FirstName +' '+ u.LastName + '<br>  ' + '<BR>This email was generated automatically from Polaris.<br>');
            
            // ADD CV AS ATTACHMENT
            List<Messaging.EmailFileAttachment> attachments = new List<Messaging.EmailFileAttachment>{};
            Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();

            // GET REFERENCE TO THE OBJECT THAT CONTAINS THE ACTUAL FILE CONTENT
            ContentVersion doc = [SELECT Id, Title, FileType, VersionData, isLatest, ContentDocumentId,ContentSize FROM ContentVersion WHERE isLatest = true AND Id = :newdoc.id];
        
            // ADDING ACTUAL FILE DATA
            attachment.setBody(doc.VersionData);
            
            // DOING THIS TO GET FILE EXTENSION FOR THE DOCUMENT UPLOADED
            ContentDocument cd = [SELECT Id, Title, FileType, FileExtension,ContentSize FROM ContentDocument WHERE Id = :newdoc.ContentDocumentId];
            // SET FILENAME TO TITLE + EXTENSION
            attachment.setFileName(doc.Title+'.'+cd.FileExtension);
            attachments.add(attachment);
            
            mail.setFileAttachments(attachments);
            
            // FIND ALL REFERENCES TO THE DOCUMENT UPLOADED
            List<ContentDocumentLink> conLinks = new List<ContentDocumentLink>{};
            conLinks.addAll([SELECT Id, LinkedEntityId FROM ContentDocumentLink WHERE ContentDocumentId = :newdoc.ContentDocumentId]);
            
            for(ContentDocumentLink conLink:conLinks){
               if( !(String.valueOf(conLink.LinkedEntityId)).startsWith('a27') ) continue;
               // LIST OF REFERENCES TO CONTACT DOCUMENT OBJECT WHICH ARE OF TYPE 'CV'
               List<Contact_Document__c> conDocs = new List<Contact_Document__c>{};
               conDocs.addAll([SELECT Id, Type__c FROM Contact_Document__c WHERE Id = :conLink.LinkedEntityId and Type__c = 'CV']);
               // SET THE FLAG TO INDICATE THAT IT IS OF TYPE CV
               if( conDocs.size() != 0 ){
                   // IF THE DOC IS ASSOCIATED WITH CONTACT AND IS OF TYPE 'CV' - ADD THE MAIL TO BE SENT
                   mails.add(mail);
               }            
            }     
        }
        Messaging.sendEmail(mails);
    }
}