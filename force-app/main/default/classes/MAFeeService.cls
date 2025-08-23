public with sharing class MAFeeService {
	private final static String APPROVAL_EMAIL_TEMPLATE = 'IB_Fees_Info_Request_Reminder_Update';
    private final static String APPROVAL_EMAIL_TEMPLATER7 = 'IB_Fees_Info_Request_Reminder_Update7';
    private final static String APPROVAL_EMAIL_TEMPLATEN = 'IB_Fees_Info_Request_Reminder_No_Entry';
    private final static String APPROVAL_EMAIL_TEMPLATE7 = 'IB_Fees_Info_Request_Reminder_No_Entry7';
    private final static String APPROVAL_EMAIL_TEMPLATE14 = 'IB_Fees_Info_Request_Reminder_No_Entry14';
    
    public class MAFeeServiceException extends Exception {
    }
    
    public static void sendReminderEmail(List<M_A_Fee__c> listMAFee, integer remindernum) {
        //add pending M&A fees --------------------------------------//
        List<M_A_Fee__c> listMAFeeForEmail = new List<M_A_Fee__c>();
        for (M_A_Fee__c objMAFee : listMAFee) {
            if (objMAFee.Status__c == 'Pending') {
                listMAFeeForEmail.add(objMAFee);
            }
        }
        System.debug('the deal size is '+ listMAFeeForEmail.size());
        if (listMAFeeForEmail.isEmpty())
            return;
        String approvalemailtemp ='';
        if (remindernum == 3){
            approvalemailtemp = APPROVAL_EMAIL_TEMPLATE;
        }
        else if (remindernum == 7){
            approvalemailtemp = APPROVAL_EMAIL_TEMPLATER7;
        }
       
        List<EmailTemplate> lstEmailTemplate = [
                SELECT Id
                FROM EmailTemplate
                WHERE DeveloperName = :approvalemailtemp
        ];
        if (lstEmailTemplate.isEmpty())
            throw new MAFeeServiceException(
                    'Email template not found: ' + approvalemailtemp
            );
        Id idEmailTemplate = lstEmailTemplate[0].Id;
        //--------------------------------------------------------//
        //move list to set
        Set<Id> setMAFeeIds = new Set<Id>();
        for (M_A_Fee__c objMAFee : listMAFeeForEmail) {
            setMAFeeIds.add(objMAFee.Id);
        }
        //find deal ids
        Map<Id, List<M_A_Fee__c>> mapMAFee_WorkItem = new Map<Id, List<M_A_Fee__c>>();
        for (M_A_Fee__c workitem : [SELECT Id, Deal__c FROM M_A_Fee__c WHERE Deal__c in :setMAFeeIds]) {
            mapMAFee_WorkItem.get(workitem.Deal__c).add(workitem);
        }
        Set<String> setDealIds = new Set<String>();
        for (M_A_Fee__c objMAFee : listMAFeeForEmail) {
            List<M_A_Fee__c> workitems = mapMAFee_WorkItem.get(objMAFee.Id);
            setDealIds.add(objMAFee.Deal__c);
        }

        Set<String> setEmails = new Set<String>();
        setEmails.addAll(Label.MA_Fee_Reminder.split(';'));
        
        Map<String, Id> mapEmail_ContactId = new Map<String, Id>();
        for (Contact c : [select Id, Email from Contact where Email in :setEmails]) {
            mapEmail_ContactId.put(c.Email, c.Id);
        }

        system.debug('mapEmail_ContactId: ' + mapEmail_ContactId);
            
        // Get Deal from MA Fee and map Deal to Recipients
        Map<Id, List<String>> mapDealEmailRecipients = new Map<Id, List<String>>();
        for (CT_PE__Project_Team_Member__c dealTeamMember : [
                SELECT Id, CT_PE__Project__c, CT_PE__Team_Member__r.Email
                FROM CT_PE__Project_Team_Member__c
                WHERE
                CT_PE__Team_Member__r.Email != NULL
                AND CT_PE__Team_Member__r.Current_Employee__c = TRUE
            	AND CT_PE__Team_Member__r.Title != 'Managing Director'
            	AND CT_PE__Team_Member__r.Title != 'Partner'
                AND CT_PE__Team_Member__r.Status_Workday__c != 'Terminated'
                AND CT_PE__Project__c IN :setDealIds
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
            throw new MAFeeServiceException(
                    'No Org Wide Address Named \'Polaris\' found.'
            );
        }
        
        List<Messaging.SingleEmailMessage> lstTempMsg = new List<Messaging.SingleEmailMessage>();
        for (M_A_Fee__c objMAFee : listMAFeeForEmail) {
            Set<String> setToEmails = new Set<String>();
            setToEmails.addAll(Label.MA_Fee_Reminder.split(';'));

            system.debug('setToEmails: ' + setToEmails);

            if (mapDealEmailRecipients.get(objMAFee.Deal__c) != null) {
                for (String sEmail : mapDealEmailRecipients.get(objMAFee.Deal__c)) {
                    setToEmails.add(sEmail);
                }
            }
            system.debug('setToEmails2: ' + setToEmails);


            String targetId;
            List<String> lstFinalToEmails = new List<String>();
            for (String sEmail : setToEmails) {
                system.debug('mapEmail_ContactId.get(sEmail): ' + mapEmail_ContactId.get(sEmail));
                if (targetId == null && mapEmail_ContactId.get(sEmail) != null) {
                    targetId = mapEmail_ContactId.get(sEmail);
                } else {
                    lstFinalToEmails.add(sEmail);
                }
            }
            if (targetId == null) {
                throw new MAFeeServiceException(
                        'At least one these email must have a contact record: ' + mapDealEmailRecipients.get(objMAFee.Deal__c)
                );
            }
            system.debug('targetId: ' + targetId);
            system.debug('lstFinalToEmails: ' + lstFinalToEmails);

            Messaging.SingleEmailMessage msg = new Messaging.SingleEmailMessage();
            msg.setWhatId(objMAFee.Id);
            msg.setToAddresses(lstFinalToEmails);
            msg.setTemplateId(idEmailTemplate);
            msg.setTargetObjectId(targetId);
            msg.setSaveAsActivity(false);
            msg.setOrgWideEmailAddressId(orgWideAddressId);
            lstTempMsg.add(msg);
        }
        Messaging.SendEmailResult[] lstSendEmailResult = Messaging.sendEmail(lstTempMsg);
        Integer i = 0;
        for (Messaging.SendEmailResult result : lstSendEmailResult) {
            if (result.isSuccess()) {
                for (M_A_Fee__c objMAFee : listMAFeeForEmail) {
                    if (remindernum == 3){
                    	objMAFee.MA_Fee_Reminder_Email__c = '3 Day Sent';
                    }
                    if (remindernum == 7){
                    	objMAFee.MA_Fee_Reminder_Email__c = '7 Day Sent';
                    }
                }
            }
        }
        update listMAFeeForEmail;
    }

    public static void sendNoEntryEmail(List<CT_PE__Project__c> listMAFee, integer remindernum) {
        //add pending M&A fees --------------------------------------//
        List<CT_PE__Project__c> listMAFeeForEmail = new List<CT_PE__Project__c>();
        for (CT_PE__Project__c objMAFee : listMAFee) {
                listMAFeeForEmail.add(objMAFee);
        }
        System.debug('the deal size is '+ listMAFeeForEmail.size());
        if (listMAFeeForEmail.isEmpty()){
            System.debug('Theres no data at all');
            return;
        }
        String approvalemailtemp ='';
        if (remindernum == 3){
            approvalemailtemp = APPROVAL_EMAIL_TEMPLATEN;
        }
        else if (remindernum == 7){
            approvalemailtemp = APPROVAL_EMAIL_TEMPLATE7;
        }
        else if (remindernum == 14){
            approvalemailtemp = APPROVAL_EMAIL_TEMPLATE14;
        }

        List<EmailTemplate> lstEmailTemplate = [
                SELECT Id
                FROM EmailTemplate
                WHERE DeveloperName = :approvalemailtemp
        ];
        if (lstEmailTemplate.isEmpty())
            throw new MAFeeServiceException(
                    'Email template not found: ' + approvalemailtemp
            );
        Id idEmailTemplate = lstEmailTemplate[0].Id;
        //--------------------------------------------------------//
        //move list to set
        Set<String> setDealIds = new Set<String>();
        for (CT_PE__Project__c objMAFee : listMAFeeForEmail) {
            setDealIds.add(objMAFee.id);
        }

        Set<String> setEmails = new Set<String>();
        if (remindernum < 14){
            System.debug('use the non 14 label == ' + remindernum);
        	setEmails.addAll(Label.MA_Fee_Reminder.split(';'));
        }
        else if (remindernum == 14){
            System.debug('use the 14 label == ' + remindernum);
            setEmails.addAll(Label.MA_Fee_14Reminder.split(';'));
        }
        
        Map<String, Id> mapEmail_ContactId = new Map<String, Id>();
        for (Contact c : [select Id, Email from Contact where Email in :setEmails]) {
            mapEmail_ContactId.put(c.Email, c.Id);
        }

        system.debug('mapEmail_ContactId: ' + mapEmail_ContactId);
            
        // Get Deal from MA Fee and map Deal to Recipients
        Map<Id, List<String>> mapDealEmailRecipients = new Map<Id, List<String>>();
        for (CT_PE__Project_Team_Member__c dealTeamMember : [
                SELECT Id, CT_PE__Project__c, CT_PE__Team_Member__r.Email
                FROM CT_PE__Project_Team_Member__c
                WHERE
                CT_PE__Team_Member__r.Email != NULL
                AND CT_PE__Team_Member__r.Current_Employee__c = TRUE
            	AND CT_PE__Team_Member__r.Title != 'Managing Director'
            	AND CT_PE__Team_Member__r.Title != 'Partner'
                AND CT_PE__Team_Member__r.Status_Workday__c != 'Terminated'
                AND CT_PE__Project__c IN :setDealIds
        ]) {
            if (mapDealEmailRecipients.get(dealTeamMember.CT_PE__Project__c) == null) {
                mapDealEmailRecipients.put(dealTeamMember.CT_PE__Project__c, new List<String>());
            }

            mapDealEmailRecipients.get(dealTeamMember.CT_PE__Project__c)
                    .add(dealTeamMember.CT_PE__Team_Member__r.Email);
        }
        System.debug('size of email recipients' + mapDealEmailRecipients.size());

        Id orgWideAddressId;
        for(OrgWideEmailAddress owa : [select id, Address, DisplayName from OrgWideEmailAddress where DisplayName = 'Polaris']) {
            orgWideAddressId = owa.Id;
        }

        if (orgWideAddressId == null) {
            throw new MAFeeServiceException(
                    'No Org Wide Address Named \'Polaris\' found.'
            );
        }
        
        List<Messaging.SingleEmailMessage> lstTempMsg = new List<Messaging.SingleEmailMessage>();
        for (CT_PE__Project__c objMAFee : listMAFeeForEmail) {
            Set<String> setToEmails = new Set<String>();
            if (remindernum < 14){
            	setToEmails.addAll(Label.MA_Fee_Reminder.split(';'));
            }
            else if (remindernum == 14){
                setToEmails.addAll(Label.MA_Fee_14Reminder.split(';'));
            }

            system.debug('setToEmails: ' + setToEmails);

            if (mapDealEmailRecipients.get(objMAFee.id) != null) {
                for (String sEmail : mapDealEmailRecipients.get(objMAFee.id)) {
                    setToEmails.add(sEmail);
                }
            }
            system.debug('setToEmails2: ' + setToEmails);


            String targetId;
            List<String> lstFinalToEmails = new List<String>();
            for (String sEmail : setToEmails) {
                system.debug('mapEmail_ContactId.get(sEmail): ' + mapEmail_ContactId.get(sEmail));
                if (targetId == null && mapEmail_ContactId.get(sEmail) != null) {
                    targetId = mapEmail_ContactId.get(sEmail);
                } else {
                    lstFinalToEmails.add(sEmail);
                }
            }
            if (targetId == null) {
                throw new MAFeeServiceException(
                        'At least one these email must have a contact record: ' + mapDealEmailRecipients.get(objMAFee.id)
                );
            }
            system.debug('targetId: ' + targetId);
            system.debug('lstFinalToEmails: ' + lstFinalToEmails);

            Messaging.SingleEmailMessage msg = new Messaging.SingleEmailMessage();
            msg.setWhatId(objMAFee.Id);
            msg.setToAddresses(lstFinalToEmails);
            msg.setTemplateId(idEmailTemplate);
            msg.setTargetObjectId(targetId);
            msg.setSaveAsActivity(false);
            msg.setOrgWideEmailAddressId(orgWideAddressId);
            lstTempMsg.add(msg);
        }
        Messaging.SendEmailResult[] lstSendEmailResult = Messaging.sendEmail(lstTempMsg);
        Integer i = 0;
        for (Messaging.SendEmailResult result : lstSendEmailResult) {
            if (result.isSuccess()) {
                for (CT_PE__Project__c objMAFee : listMAFeeForEmail) {
                    if (remindernum == 3){
                    	objMAFee.MA_Fee_Status__c = '3 Day Reminder Sent';
                    }
                    else if (remindernum == 7){
                    	objMAFee.MA_Fee_Status__c = '7 Day Reminder Sent';
                    }
                    else if (remindernum == 14){
                    	objMAFee.MA_Fee_Status__c = '14 Day Reminder Sent';
                    }
                }
            }
        }
        update listMAFeeForEmail;
    }
}