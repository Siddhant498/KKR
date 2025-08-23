public with sharing class DealLawFirmTriggerHandler {

    private final static String APPROVAL_EMAIL_TEMPLATE = 'Law_Firm_Approval_Request_Team_Notification';

    public static boolean reEntry = false;
    public void sendApprovalEmail(List<Law_Firm_Approval_Request__c> lstNew, Map<Id, Law_Firm_Approval_Request__c> mapOld) {

        List<Law_Firm_Approval_Request__c> lstLawFirmsForEmail = new List<Law_Firm_Approval_Request__c>();
        for (Law_Firm_Approval_Request__c objNew : lstNew) {
            Law_Firm_Approval_Request__c objOld = mapOld?.get(objNew.Id);
            if (objNew.Send_Actor_Approve_Reject_Email__c && objOld != null && objOld.Send_Actor_Approve_Reject_Email__c != objNew.Send_Actor_Approve_Reject_Email__c) {
                lstLawFirmsForEmail.add(objNew);
            }
        }
        if (lstLawFirmsForEmail.isEmpty()) return;
        system.debug('lstLawFirmsForEmail: ' + lstLawFirmsForEmail);

        List<EmailTemplate> lstEmailTemplate = [SELECT Id FROM EmailTemplate WHERE DeveloperName = :APPROVAL_EMAIL_TEMPLATE];
        if (lstEmailTemplate.isEmpty()) throw new DealLawFirmTriggerHandlerException('Email template not found: ' + APPROVAL_EMAIL_TEMPLATE);
        Id idEmailTemplate = lstEmailTemplate[0].Id;
        
        OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address = 'polaris@kkr.com'];

        List<String> lstGALawFirmRecipient = new List<String>(Label.GA_LawFirm_Recipients.split(';'));

        // Get a contact associated to the GA Deal Document Recipient list to set as Target Object Id (required for sending email using template)
        List<Contact> lstContact = [SELECT Id FROM Contact WHERE Email IN :lstGALawFirmRecipient LIMIT 1];
        if (lstContact.isEmpty()) throw new DealLawFirmTriggerHandlerException('At least one these email must have a contact record: ' + lstGALawFirmRecipient);
        Contact objContact = lstContact[0];

        // Get Deal from Deal Document and map Deal to Recipients
        Map<Id, List<String>> mapDealEmailRecipients = new Map<Id, List<String>>();
        for (Law_Firm_Approval_Request__c objLawFirm : lstLawFirmsForEmail) {
            mapDealEmailRecipients.put(objLawFirm.Deal__c, lstGALawFirmRecipient);
        }
        for (CT_PE__Project_Team_Member__c dealTeamMember : [
                SELECT Id, CT_PE__Project__c, CT_PE__Team_Member__r.Email
                FROM CT_PE__Project_Team_Member__c
                WHERE CT_PE__Team_Member__r.Email != null
                AND CT_PE__Team_Member__r.Current_Employee__c = TRUE
                AND CT_PE__Project__c IN :mapDealEmailRecipients.keySet()
        ]
        ) {
            mapDealEmailRecipients.get(dealTeamMember.CT_PE__Project__c).add(dealTeamMember.CT_PE__Team_Member__r.Email);
        }

        List<Messaging.SingleEmailMessage> lstTempMsg = new List<Messaging.SingleEmailMessage>();
        for (Law_Firm_Approval_Request__c objLawFirm : lstLawFirmsForEmail) {
            Messaging.SingleEmailMessage msg = new Messaging.SingleEmailMessage();
            msg.setWhatId(objLawFirm.Id);
            msg.setOrgWideEmailAddressId(owea.get(0).Id);
            msg.setToAddresses(mapDealEmailRecipients.get(objLawFirm.Deal__c));
            msg.setTemplateId(idEmailTemplate);
            msg.setTargetObjectId(objContact.Id);
            msg.setSaveAsActivity(false);
            lstTempMsg.add(msg);

            // Set Checkbox back to false
            objLawFirm.Send_Actor_Approve_Reject_Email__c = false;
        }
        Messaging.sendEmail(lstTempMsg);

        // update lstLawFirmsForEmail;
    }

    public class DealLawFirmTriggerHandlerException extends Exception {}
}