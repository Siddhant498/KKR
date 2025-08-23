public with sharing class DealDocumentService {
    private final static String APPROVAL_EMAIL_TEMPLATE = 'DL_Deal_Document_Approval_Request';

    /*public static void sendApprovalEmail(List<Deal_Document__c> lstDealDoc) {
        List<Deal_Document__c> lstDealDocForEmail = new List<Deal_Document__c>();
        for (Deal_Document__c objDealDoc : lstDealDoc) {
            if (objDealDoc.GA_Doc_Approval_Email_Status__c == 'Submitted') {
                lstDealDocForEmail.add(objDealDoc);
            }
        }
        if (lstDealDocForEmail.isEmpty())
            return;

        List<EmailTemplate> lstEmailTemplate = [
            SELECT Id
            FROM EmailTemplate
            WHERE DeveloperName = :APPROVAL_EMAIL_TEMPLATE
        ];
        if (lstEmailTemplate.isEmpty())
            throw new DealDocumentServiceException(
                'Email template not found: ' + APPROVAL_EMAIL_TEMPLATE
            );
        Id idEmailTemplate = lstEmailTemplate[0].Id;

        List<String> lstGADealDocRecipient = new List<String>(
            Label.GA_Deal_Doc_Email_Recipients.split(';')
        );

        //create 3 links
        Set<Id> setDealDocIds = new Set<Id>();
        for (Deal_Document__c objDealDoc : lstDealDocForEmail) {
            setDealDocIds.add(objDealDoc.Id);
        }
        Map<Id, List<ProcessInstanceWorkItem>> mapDealDoc_WorkItem = new Map<Id, List<ProcessInstanceWorkItem>>();
        for (ProcessInstanceWorkitem workitem : [SELECT Id, ProcessInstance.TargetObjectId, ActorId, Actor.Name FROM ProcessInstanceWorkItem WHERE ProcessInstance.TargetObjectId in :setDealDocIds order by Actor.Name]) {
            if (mapDealDoc_WorkItem.get(workitem.ProcessInstance.TargetObjectId) == null)
                mapDealDoc_WorkItem.put(workitem.ProcessInstance.TargetObjectId, new List<ProcessInstanceWorkItem>());
            mapDealDoc_WorkItem.get(workitem.ProcessInstance.TargetObjectId).add(workitem);
        }

        String baseUrl = URL.getOrgDomainUrl().toExternalForm();
        //String mobileUrl = 'com.salesforce.salesforce1://entity/view?entityId=';//'salesforce1://sObject/';
        String mobileUrl = 'salesforce1://sObject/';
        String mobileUrl2 = '/view';
        for (Deal_Document__c objDealDoc : lstDealDocForEmail) {
            List<ProcessInstanceWorkItem> workitems = mapDealDoc_WorkItem.get(objDealDoc.Id);
            if (workitems != null) {
                List<String> lstLinks = new List<String>();
                for (ProcessInstanceWorkItem workitem : workitems) {
                    String mobileLink = EncodingUtil.urlEncode(mobileUrl + workitem.Id + mobileUrl2, 'UTF-8');
                    lstLinks.add('<a href="'+ baseUrl + '/' +workitem.Id + '">Link to approve/reject for '+workitem.Actor.Name+ '</a>');
                }
                //objDealDoc.User_Approval_URL__c = String.join(lstLinks, '\n');
                objDealDoc.User_Approval_URL__c = String.join(lstLinks, '<br/>');
            }
        }

        update lstDealDocForEmail;

        // Get a contact associated to the GA Deal Document Recipient list to set as Target Object Id (required for sending email using template)
        List<Contact> lstContact = [
            SELECT Id
            FROM Contact
            WHERE Email IN :lstGADealDocRecipient
            LIMIT 1
        ];
        if (lstContact.isEmpty())
            throw new DealDocumentServiceException(
                'At least one these email must have a contact record: ' + lstGADealDocRecipient
            );
        Contact objContact = lstContact[0];

        // Get Deal from Deal Document and map Deal to Recipients
        Map<Id, List<String>> mapDealEmailRecipients = new Map<Id, List<String>>();
        for (Deal_Document__c objDealDoc : lstDealDocForEmail) {
            mapDealEmailRecipients.put(objDealDoc.Deal__c, lstGADealDocRecipient);
        }
        for (CT_PE__Project_Team_Member__c dealTeamMember : [
            SELECT Id, CT_PE__Project__c, CT_PE__Team_Member__r.Email
            FROM CT_PE__Project_Team_Member__c
            WHERE
                CT_PE__Team_Member__r.Email != NULL
                AND CT_PE__Team_Member__r.Current_Employee__c = TRUE
                AND CT_PE__Project__c IN :mapDealEmailRecipients.keySet()
        ]) {
            mapDealEmailRecipients.get(dealTeamMember.CT_PE__Project__c)
                .add(dealTeamMember.CT_PE__Team_Member__r.Email);
        }

        Id orgWideAddressId;
        for(OrgWideEmailAddress owa : [select id, Address, DisplayName from OrgWideEmailAddress where DisplayName = 'Polaris']) {
            orgWideAddressId = owa.Id;
        }

        if (orgWideAddressId == null) {
            throw new DealDocumentServiceException(
                    'No Org Wide Address Named \'Polaris\' found.'
            );
        }

        List<Messaging.SingleEmailMessage> lstTempMsg = new List<Messaging.SingleEmailMessage>();
        for (Deal_Document__c objDealDoc : lstDealDocForEmail) {
            Messaging.SingleEmailMessage msg = new Messaging.SingleEmailMessage();
            msg.setWhatId(objDealDoc.Id);
            msg.setToAddresses(mapDealEmailRecipients.get(objDealDoc.Deal__c));
            msg.setTemplateId(idEmailTemplate);
            msg.setTargetObjectId(objContact.Id);
            msg.setSaveAsActivity(false);
            msg.setOrgWideEmailAddressId(orgWideAddressId);
            lstTempMsg.add(msg);
        }
        Messaging.SendEmailResult[] lstSendEmailResult = Messaging.sendEmail(lstTempMsg);
        Integer i = 0;
        for (Messaging.SendEmailResult result : lstSendEmailResult) {
            if (result.isSuccess()) {
                for (Deal_Document__C objDealDoc : lstDealDocForEmail) {
                    objDealDoc.GA_Doc_Approval_Email_Status__c = 'Sent';
                }
            }
        }
        update lstDealDocForEmail;
    }*/

    public class DealDocumentServiceException extends Exception {
    }


    public static void sendApprovalEmail(List<Deal_Document__c> lstDealDoc) {
        List<Deal_Document__c> lstDealDocForEmail = new List<Deal_Document__c>();
        Set<Id> setDealDocIds = new Set<Id>();
        for (Deal_Document__c objDealDoc : lstDealDoc) {
            if (objDealDoc.GA_Doc_Approval_Email_Status__c == 'Submitted') {
                lstDealDocForEmail.add(objDealDoc);
                setDealDocIds.add(objDealDoc.Id);
            }
        }
        if (lstDealDocForEmail.isEmpty())
            return;

        List<EmailTemplate> lstEmailTemplate = [
                SELECT Id
                FROM EmailTemplate
                WHERE DeveloperName = :APPROVAL_EMAIL_TEMPLATE
        ];
        if (lstEmailTemplate.isEmpty())
            throw new DealDocumentServiceException(
                    'Email template not found: ' + APPROVAL_EMAIL_TEMPLATE
            );
        Id idEmailTemplate = lstEmailTemplate[0].Id;

        //create 3 links
        Map<Id, List<ProcessInstanceWorkItem>> mapDealDoc_WorkItem = new Map<Id, List<ProcessInstanceWorkItem>>();
        for (ProcessInstanceWorkitem workitem : [SELECT Id, ProcessInstance.TargetObjectId, ActorId, Actor.Name FROM ProcessInstanceWorkItem WHERE ProcessInstance.TargetObjectId in :setDealDocIds order by Actor.Name]) {
            if (mapDealDoc_WorkItem.get(workitem.ProcessInstance.TargetObjectId) == null)
                mapDealDoc_WorkItem.put(workitem.ProcessInstance.TargetObjectId, new List<ProcessInstanceWorkItem>());
            mapDealDoc_WorkItem.get(workitem.ProcessInstance.TargetObjectId).add(workitem);
        }

        String baseUrl = URL.getOrgDomainUrl().toExternalForm();
        //String mobileUrl = 'com.salesforce.salesforce1://entity/view?entityId=';//'salesforce1://sObject/';
        String mobileUrl = 'salesforce1://sObject/';
        String mobileUrl2 = '/view';
        Set<String> setDealIds = new Set<String>();
        for (Deal_Document__c objDealDoc : lstDealDocForEmail) {
            List<ProcessInstanceWorkItem> workitems = mapDealDoc_WorkItem.get(objDealDoc.Id);
            if (workitems != null) {
                List<String> lstLinks = new List<String>();
                for (ProcessInstanceWorkItem workitem : workitems) {
                    String mobileLink = EncodingUtil.urlEncode(mobileUrl + workitem.Id + mobileUrl2, 'UTF-8');
                    lstLinks.add(workitem.Actor.Name + '<a href="'+ baseUrl + '/' +workitem.Id + '"> (Link to Approve)</a>');
                }
                //objDealDoc.User_Approval_URL__c = String.join(lstLinks, '\n');
                objDealDoc.User_Approval_URL__c = String.join(lstLinks, '<br/>');
            }
            setDealIds.add(objDealDoc.Deal__c);
        }

        update lstDealDocForEmail;

        // Get a contact associated to the GA Deal Document Recipient list to set as Target Object Id (required for sending email using template)
        Set<String> setEmails = new Set<String>();
        setEmails.addAll(Label.GA_BidRequest_Doc_Email_Recipients.split(';'));
        setEmails.addAll(Label.GA_BidRequest_Doc_Email_EMEA.split(';'));
        setEmails.addAll(Label.GA_TermSheet_Doc_Email_Recipients.split(';'));
        setEmails.addAll(Label.GA_TermSheet_Doc_Email_EMEA.split(';'));
        setEmails.addAll(Label.GA_SEC_BIG_Doc_Email_Recipients.split(';'));
        setEmails.addAll(Label.GA_SEC_BIGSASB_Email_Recipients.split(';'));
        setEmails.addAll(Label.GA_SEC_IG_Doc_Email_Recipients.split(';'));
        setEmails.addAll(Label.GA_IC_Level_1_Email.split(';'));
        setEmails.addAll(Label.GA_IC_Level_1_Email_Europe.split(';'));
        setEmails.addAll(Label.GA_IC_Level_2_Email.split(';'));
        setEmails.addAll(Label.GA_IC_Level_2_Email_Europe.split(';'));
        setEmails.addAll(Label.GA_IC_Level_3_Email.split(';'));

        Map<String, Id> mapEmail_ContactId = new Map<String, Id>();
        for (Contact c : [select Id, Email from Contact where Email in :setEmails]) {
            mapEmail_ContactId.put(c.Email, c.Id);
        }

        system.debug('mapEmail_ContactId: ' + mapEmail_ContactId);

        // Get Deal from Deal Document and map Deal to Recipients
        Map<Id, List<String>> mapDealEmailRecipients = new Map<Id, List<String>>();
        for (CT_PE__Project_Team_Member__c dealTeamMember : [
                SELECT Id, CT_PE__Project__c, CT_PE__Team_Member__r.Email
                FROM CT_PE__Project_Team_Member__c
                WHERE
                CT_PE__Team_Member__r.Email != NULL
                AND CT_PE__Team_Member__r.Current_Employee__c = TRUE
                AND CT_PE__Project__c IN :setDealIds
                AND CT_PE__Team_Member__r.Status_Workday__c != 'Terminated' 
            	ORDER BY CT_PE__Team_Member__r.Title_Sort__c ASC
        ]) {
            if (mapDealEmailRecipients.get(dealTeamMember.CT_PE__Project__c) == null) {
                mapDealEmailRecipients.put(dealTeamMember.CT_PE__Project__c, new List<String>());
            }

            mapDealEmailRecipients.get(dealTeamMember.CT_PE__Project__c)
                    .add(dealTeamMember.CT_PE__Team_Member__r.Email);
        }

        Id orgWideAddressId;
        for(OrgWideEmailAddress owa : [select id, Address, DisplayName from OrgWideEmailAddress where DisplayName = 'Polaris']) {
            orgWideAddressId = owa.Id;
        }

        if (orgWideAddressId == null) {
            throw new DealDocumentServiceException(
                    'No Org Wide Address Named \'Polaris\' found.'
            );
        }

        // Attachments
        // PR-2717 - First email that is sent to team (custom label) should have the attachments from the deal doc attached to the email, along with a link for team members to navigate to Polaris to also download the documents
        Set<Id> setContentDocumentIds = new Set<Id>();
        Map<Id, List<Id>> mapDealDoc_ContentDocumentIds = new Map<Id, List<Id>>();
        Map<Id, Id> mapContentDocument_ContentVersionIds = new Map<Id, Id>();
        for (ContentDocumentLink cdl : [select Id, ContentDocumentId, LinkedEntityId from ContentDocumentLink where LinkedEntityId in :setDealDocIds]) {
            setContentDocumentIds.add(cdl.ContentDocumentId);

            if (mapDealDoc_ContentDocumentIds.get(cdl.LinkedEntityId) == null) {
                mapDealDoc_ContentDocumentIds.put(cdl.LinkedEntityId, new List<Id>());
            }
            mapDealDoc_ContentDocumentIds.get(cdl.LinkedEntityId).add(cdl.ContentDocumentId);
        }

        for (ContentVersion cv : [select Id, ContentDocumentId from ContentVersion where ContentDocumentId in :setContentDocumentIds order by VersionNumber desc]) {
            if (mapContentDocument_ContentVersionIds.get(cv.ContentDocumentId) == null) {
                mapContentDocument_ContentVersionIds.put(cv.ContentDocumentId, cv.Id);
            }
        }


        List<Messaging.SingleEmailMessage> lstTempMsg = new List<Messaging.SingleEmailMessage>();
        for (Deal_Document__c objDealDoc : lstDealDocForEmail) {
            Set<String> setToEmails = new Set<String>(); // Used to remove duplicates - PR-2717 - The order of the email addresses should always be approvers first, sorted by alpha.
            List<String> lstToEmails = new List<String>();
            if (objDealDoc.Type__c == 'Bid Request' && objDealDoc.Europe_Deal__c == FALSE) {
                if (setToEmails.addAll(Label.GA_BidRequest_Doc_Email_Recipients.split(';'))) {
                    lstToEmails.addAll(Label.GA_BidRequest_Doc_Email_Recipients.split(';'));
                }
            }
            if (objDealDoc.Type__c == 'Bid Request' && objDealDoc.Europe_Deal__c == TRUE) {
                if (setToEmails.addAll(Label.GA_BidRequest_Doc_Email_EMEA.split(';'))) {
                    lstToEmails.addAll(Label.GA_BidRequest_Doc_Email_EMEA.split(';'));
                }
            }
            if (objDealDoc.Type__c == 'Discussion Materials' && objDealDoc.Europe_Deal__c == FALSE) {
                if (setToEmails.addAll(Label.GA_BidRequest_Doc_Email_Recipients.split(';'))) {
                    lstToEmails.addAll(Label.GA_BidRequest_Doc_Email_Recipients.split(';'));
                }
            }
            if (objDealDoc.Type__c == 'Discussion Materials' && objDealDoc.Europe_Deal__c == TRUE) {
                if (setToEmails.addAll(Label.GA_BidRequest_Doc_Email_EMEA.split(';'))) {
                    lstToEmails.addAll(Label.GA_BidRequest_Doc_Email_EMEA.split(';'));
                }
            }
            if (objDealDoc.Type__c == 'Below Investment Grade' && objDealDoc.Investment_Type__c != 'Securities – SASB (BIG + Non Control)') {
                if (setToEmails.addAll(Label.GA_SEC_BIG_Doc_Email_Recipients.split(';'))) {
                    lstToEmails.addAll(Label.GA_SEC_BIG_Doc_Email_Recipients.split(';'));
                }
            }
            if (objDealDoc.Type__c == 'Below Investment Grade' && objDealDoc.Investment_Type__c == 'Securities – SASB (BIG + Non Control)') {
                if (setToEmails.addAll(Label.GA_SEC_BIGSASB_Email_Recipients.split(';'))) {
                    lstToEmails.addAll(Label.GA_SEC_BIGSASB_Email_Recipients.split(';'));
                }
            }
            if (objDealDoc.Type__c == 'Investment Grade') {
                if (setToEmails.addAll(Label.GA_SEC_IG_Doc_Email_Recipients.split(';'))) {
                    lstToEmails.addAll(Label.GA_SEC_IG_Doc_Email_Recipients.split(';'));
                }
            }
            if (objDealDoc.Type__c == 'IC Approval' && objDealDoc.IC_Approval_Level__c	== 'Level 1' && objDealDoc.Europe_Deal__c == FALSE) {
                if (setToEmails.addAll(Label.GA_IC_Level_1_Email.split(';'))) {
                    lstToEmails.addAll(Label.GA_IC_Level_1_Email.split(';'));
                    System.debug('did it get here?');
                }
            }
            if (objDealDoc.Type__c == 'IC Approval' && objDealDoc.IC_Approval_Level__c	== 'Level 1' && objDealDoc.Europe_Deal__c == TRUE) {
                if (setToEmails.addAll(Label.GA_IC_Level_1_Email_Europe.split(';'))) {
                    lstToEmails.addAll(Label.GA_IC_Level_1_Email_Europe.split(';'));
                    System.debug('or only here?');
                }
            }
            if (objDealDoc.Type__c == 'IC Approval' && objDealDoc.IC_Approval_Level__c	== 'Level 2' && objDealDoc.Europe_Deal__c == FALSE) {
                if (setToEmails.addAll(Label.GA_IC_Level_2_Email.split(';'))) {
                    lstToEmails.addAll(Label.GA_IC_Level_2_Email.split(';'));
                }
            }
            if (objDealDoc.Type__c == 'IC Approval' && objDealDoc.IC_Approval_Level__c	== 'Level 2' && objDealDoc.Europe_Deal__c == TRUE) {
                if (setToEmails.addAll(Label.GA_IC_Level_2_Email_Europe.split(';'))) {
                    lstToEmails.addAll(Label.GA_IC_Level_2_Email_Europe.split(';'));
                }
            }
            if (objDealDoc.Type__c == 'IC Approval' && objDealDoc.IC_Approval_Level__c	== 'Level 3') {
				if (setToEmails.addAll(Label.GA_IC_Level_3_Email.split(';'))) {
                    lstToEmails.addAll(Label.GA_IC_Level_3_Email.split(';'));
                }
            }
            if (objDealDoc.Type__c == 'Term Sheet' && objDealDoc.Europe_Deal__c == TRUE) {
                if (setToEmails.addAll(Label.GA_TermSheet_Doc_Email_EMEA.split(';'))) {
                    lstToEmails.addAll(Label.GA_TermSheet_Doc_Email_EMEA.split(';'));
                }
            }
            else if (objDealDoc.Type__c == 'Term Sheet' && objDealDoc.Europe_Deal__c == FALSE) {
                if (setToEmails.addAll(Label.GA_TermSheet_Doc_Email_Recipients.split(';'))) {
                    lstToEmails.addAll(Label.GA_TermSheet_Doc_Email_Recipients.split(';'));
                }
            }

            system.debug('setToEmails: ' + setToEmails);
            system.debug('lstToEmails: ' + lstToEmails);

            if (mapDealEmailRecipients.get(objDealDoc.Deal__c) != null) {
                for (String sEmail : mapDealEmailRecipients.get(objDealDoc.Deal__c)) {
                    if (setToEmails.add(sEmail)) {
                        lstToEmails.add(sEmail);
                    }
                }
            }
            system.debug('setToEmails2: ' + setToEmails);
            system.debug('lstToEmails2: ' + lstToEmails);


            String targetId;
            List<String> lstFinalToEmails = new List<String>();
            for (String sEmail : lstToEmails) {
                system.debug('mapEmail_ContactId.get(sEmail): ' + mapEmail_ContactId.get(sEmail));
                if (targetId == null && mapEmail_ContactId.get(sEmail) != null) {
                    targetId = mapEmail_ContactId.get(sEmail);
                } else {
                    lstFinalToEmails.add(sEmail);
                }
            }
            if (targetId == null) {
                throw new DealDocumentServiceException(
                        'At least one these email must have a contact record: ' + mapDealEmailRecipients.get(objDealDoc.Deal__c)
                );
            }
            system.debug('targetId: ' + targetId);
            system.debug('lstFinalToEmails: ' + lstFinalToEmails);

            Messaging.SingleEmailMessage msg = new Messaging.SingleEmailMessage();
            msg.setWhatId(objDealDoc.Id);
            msg.setToAddresses(lstFinalToEmails);
            msg.setTemplateId(idEmailTemplate);
            msg.setTargetObjectId(targetId);
            msg.setSaveAsActivity(false);
            msg.setOrgWideEmailAddressId(orgWideAddressId);

            //Add Attachments
            List<Id> lstContentDocumentIds = mapDealDoc_ContentDocumentIds.get(objDealDoc.Id);
            List<Id> lstContentVersionIds = new List<Id>();
            if (lstContentDocumentIds != null && lstContentDocumentIds.size() > 0) {
                for (Id contentDocumentId : lstContentDocumentIds) {
                    lstContentVersionIds.add(mapContentDocument_ContentVersionIds.get(contentDocumentId));
                }
            }
            msg.setEntityAttachments(lstContentVersionIds);

            lstTempMsg.add(msg);
        }
        Messaging.SendEmailResult[] lstSendEmailResult = Messaging.sendEmail(lstTempMsg);
        Integer i = 0;
        for (Messaging.SendEmailResult result : lstSendEmailResult) {
            if (result.isSuccess()) {
                for (Deal_Document__C objDealDoc : lstDealDocForEmail) {
                    objDealDoc.GA_Doc_Approval_Email_Status__c = 'Sent';
                }
            }
        }
        update lstDealDocForEmail;
    }
}