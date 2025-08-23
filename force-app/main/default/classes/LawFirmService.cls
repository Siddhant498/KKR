public with sharing class LawFirmService {
    private final static String APPROVAL_EMAIL_TEMPLATE = 'Law_Firm_Approval_Request_Deal_Team';

    public static void sendApprovalEmail(List<Law_Firm_Approval_Request__c> lstLawFirm) {
        List<Law_Firm_Approval_Request__c> lstLawFirmForEmail = new List<Law_Firm_Approval_Request__c>();
        for (Law_Firm_Approval_Request__c objLawFirm : lstLawFirm) {
            if (objLawFirm.GA_Law_Firm_Deal_Team_Notification__c == 'Submitted') {
                lstLawFirmForEmail.add(objLawFirm);
            }
        }
        if (lstLawFirmForEmail.isEmpty())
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
            Label.GA_LawFirm_Recipients.split(';')
        );

        //create 3 links
        Set<Id> setLawFirmIds = new Set<Id>();
        for (Law_Firm_Approval_Request__c objLawFirm : lstLawFirmForEmail) {
            setLawFirmIds.add(objLawFirm.Id);
        }
        Map<Id, List<ProcessInstanceWorkItem>> mapLawFirm_WorkItem = new Map<Id, List<ProcessInstanceWorkItem>>();
        for (ProcessInstanceWorkitem workitem : [SELECT Id, ProcessInstance.TargetObjectId, ActorId, Actor.Name FROM ProcessInstanceWorkItem WHERE ProcessInstance.TargetObjectId in :setLawFirmIds order by Actor.Name]) {
            if (mapLawFirm_WorkItem.get(workitem.ProcessInstance.TargetObjectId) == null)
                mapLawFirm_WorkItem.put(workitem.ProcessInstance.TargetObjectId, new List<ProcessInstanceWorkItem>());
            mapLawFirm_WorkItem.get(workitem.ProcessInstance.TargetObjectId).add(workitem);
        }

        String baseUrl = URL.getOrgDomainUrl().toExternalForm();
        for (Law_Firm_Approval_Request__c objLawFirm : lstLawFirmForEmail) {
            List<ProcessInstanceWorkItem> workitems = mapLawFirm_WorkItem.get(objLawFirm.Id);
            if (workitems != null) {
                List<String> lstLinks = new List<String>();
                for (ProcessInstanceWorkItem workitem : workitems) {
                    lstLinks.add('<a href="'+ baseUrl + '/' +workitem.Id + '">Link to approve/reject for '+workitem.Actor.Name+ '</a>');
                }
                objLawFirm.User_Approval_URL__c = String.join(lstLinks, '<br/>');
            }
        }

        update lstLawFirmForEmail;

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
        for (Law_Firm_Approval_Request__c objLawFirm : lstLawFirmForEmail) {
            mapDealEmailRecipients.put(objLawFirm.Deal__c, lstGADealDocRecipient);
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
        for (Law_Firm_Approval_Request__c objLawFirm : lstLawFirmForEmail) {
            Messaging.SingleEmailMessage msg = new Messaging.SingleEmailMessage();
            msg.setWhatId(objLawFirm.Id);
            msg.setToAddresses(mapDealEmailRecipients.get(objLawFirm.Deal__c));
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
                for (Law_Firm_Approval_Request__c objLawFirm : lstLawFirmForEmail) {
                    objLawFirm.GA_Law_Firm_Deal_Team_Notification__c = 'Sent';
                }
            }
        }
        update lstLawFirmForEmail;
    }

    public class DealDocumentServiceException extends Exception {
    }
}