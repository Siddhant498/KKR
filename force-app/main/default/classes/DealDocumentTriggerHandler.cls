public with sharing class DealDocumentTriggerHandler {

    private final static String APPROVAL_EMAIL_TEMPLATE = 'DL_Deal_Document_Approval_Team_Notification';

    public static boolean reEntry1 = false;
    /*public void sendApprovalEmail(List<Deal_Document__c> lstNew, Map<Id, Deal_Document__c> mapOld) {
        List<Deal_Document__c> lstDealDocForEmail = new List<Deal_Document__c>();
        for (Deal_Document__c objNew : lstNew) {
            Deal_Document__c objOld = mapOld?.get(objNew.Id);
            if (objNew.Approval_Status__c == 'Approved' && objOld != null && objOld.Approval_Status__c != objNew.Approval_Status__c) {
                lstDealDocForEmail.add(objNew);
            }
        }
        if (lstDealDocForEmail.isEmpty()) return;
        system.debug('lstDealDocForEmail: ' + lstDealDocForEmail);

        if (!reEntry1) {
            reEntry1 = true;
            List<EmailTemplate> lstEmailTemplate = [SELECT Id FROM EmailTemplate WHERE DeveloperName = :APPROVAL_EMAIL_TEMPLATE];
            if (lstEmailTemplate.isEmpty()) throw new DealDocumentTriggerHandlerException('Email template not found: ' + APPROVAL_EMAIL_TEMPLATE);
            Id idEmailTemplate = lstEmailTemplate[0].Id;

            List<String> lstGADealDocRecipient = new List<String>(Label.GA_Deal_Doc_Email_Recipients.split(';'));

            // Get a contact associated to the GA Deal Document Recipient list to set as Target Object Id (required for sending email using template)
            List<Contact> lstContact = [SELECT Id FROM Contact WHERE Email IN :lstGADealDocRecipient LIMIT 1];
            if (lstContact.isEmpty()) throw new DealDocumentTriggerHandlerException('At least one these email must have a contact record: ' + lstGADealDocRecipient);
            Contact objContact = lstContact[0];

            // Get Deal from Deal Document and map Deal to Recipients
            Map<Id, List<String>> mapDealEmailRecipients = new Map<Id, List<String>>();
            for (Deal_Document__c objDealDoc : lstDealDocForEmail) {
                mapDealEmailRecipients.put(objDealDoc.Deal__c, lstGADealDocRecipient);
            }
            system.debug('mapDealEmailRecipients: ' + mapDealEmailRecipients);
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

            Id orgWideAddressId;
            for (OrgWideEmailAddress owa : [select id, Address, DisplayName from OrgWideEmailAddress where DisplayName = 'Polaris']) {
                orgWideAddressId = owa.Id;
            }

            if (orgWideAddressId == null) {
                throw new DealDocumentTriggerHandlerException(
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

                // Set Checkbox back to false
                //objDealDoc.Send_Actor_Approve_Reject_Email__c = false;
            }
            Messaging.sendEmail(lstTempMsg);
        }

        // update lstDealDocForEmail;
    }*/

    public static boolean reEntry = false;
    public void mostRecentApproverDealTeamEmail(Map<Id, Deal_Document__c> mapOld, List<Deal_Document__c> lstDealDocuments) {
        if (!reEntry) {
            reEntry = true;
            List<Deal_Document__c> lstChangedDealDocuments = new List<Deal_Document__c>();
            List<Deal_Document__c> lstRejectedDealDocuments = new List<Deal_Document__c>();
            Set<Id> setDealDocumentIds = new Set<Id>();
            Set<Id> setRejectedDealDocumentIds = new Set<Id>();
            Set<Id> setDealIds = new Set<Id>();
            for (Deal_Document__c dd : lstDealDocuments) {
                setDealDocumentIds.add(dd.Id);
                system.debug('dd.Approval_Status__c: ' + dd.Approval_Status__c);
                system.debug('dd.Most_Recent_Approver__c: ' + dd.Most_Recent_Approver__c);
                if (dd.Approval_Status__c == 'Rejected' && (mapOld == null || mapOld.get(dd.Id) == null || mapOld.get(dd.Id).Rejected_By__c != dd.Rejected_By__c)) {
                    lstRejectedDealDocuments.add(dd);
                    setDealIds.add(dd.Deal__c);
                    setRejectedDealDocumentIds.add(dd.Id);
                } else if (dd.Approval_Status__c != 'Rejected' && dd.Approval_Status__c != 'Approved' && dd.Most_Recent_Approver__c != null && (mapOld == null || mapOld.get(dd.Id) == null || mapOld.get(dd.Id).Most_Recent_Approver__c != dd.Most_Recent_Approver__c)) {
                    lstChangedDealDocuments.add(dd);
                    setDealIds.add(dd.Deal__c);
                }
            }

            // Delete Approval Emails when Rejected
            if (setDealDocumentIds.size() > 0) {
                List<CT_PE__Notification_Email__c> lstNotificationEmailsToUpdate = new List<CT_PE__Notification_Email__c>();
                Set<String> setUpdatedWhatIds = new Set<String>();
                for (CT_PE__Notification_Email__c notificationEmail : [select ID, CT_PE__What_Id__c, CT_PE__Template_Unique_Name__c from CT_PE__Notification_Email__c where CT_PE__What_Id__c in :setDealDocumentIds and CT_PE__Delivery_Status__c = 'Pending' ORDER BY CreatedDate DESC]) {
                    system.debug('Current Notification Email being added: ' + notificationEmail.Id + ' and the what id is ' + notificationEmail.CT_PE__What_Id__c);
                    if (setRejectedDealDocumentIds.contains(notificationEmail.CT_PE__What_Id__c)) {
                        notificationEmail.CT_PE__Delivery_Status_Detail__c = 'Deal Document was rejected';
                        notificationEmail.CT_PE__Delivery_Status__c = 'Failed';
                        system.debug('Added to failed ======= ' + notificationEmail.Id);
                        lstNotificationEmailsToUpdate.add(notificationEmail);
                    } else if (!setUpdatedWhatIds.add(notificationEmail.CT_PE__What_Id__c)) {
                        system.debug('Current Notification Email being added: ' + notificationEmail.Id + ' and the what id is ' + notificationEmail.CT_PE__What_Id__c);
                        notificationEmail.CT_PE__Delivery_Status_Detail__c = 'Deal Document was updated';
                        notificationEmail.CT_PE__Delivery_Status__c = 'Failed';
                        system.debug('Added to updated ======= ' + notificationEmail.Id);
                        lstNotificationEmailsToUpdate.add(notificationEmail);
                    }
                }

                if (lstNotificationEmailsToUpdate.size() > 0) {
                    update lstNotificationEmailsToUpdate;
                }
            }

            if (setDealIds.size() > 0) {
                Map<Id, CT_PE__Project__c> mapDeals = new Map<Id, CT_PE__Project__c>([select Id, Name, CT_PE__Type__c from CT_PE__Project__c where Id in :setDealIds]);

                List<Deal_Trigger_Handler.DealEmail> lstDealEmails = new List<Deal_Trigger_Handler.DealEmail>();
                for (Deal_Document__c dd : lstChangedDealDocuments) {
                    // Send Email
                    if (dd.Deal_RT__c == 'Real Estate Credit - Securities'){
                        List<String> lstGADealDocRecipient = CT_UI.Common_Type.convertDelimitedStringToTrimmedList(Label.GA_SEC_Deal_Doc_Email_Recipients, ';');
                        lstDealEmails.add(new Deal_Trigger_Handler.DealEmail(dd.Deal__c, mapDeals.get(dd.Deal__c).Name + ' ' + mapDeals.get(dd.Deal__c).CT_PE__Type__c + ' Approved By ' + dd.Most_Recent_Approver__c, 'DL_Deal_Document_MidApproval_Team_Notification', dd.Id, lstGADealDocRecipient));                    	
                    }
                    if (dd.Deal_RT__c == 'Real Estate Credit - Direct Lending' && dd.Type__c == 'IC Approval' && dd.IC_Approval_Level__c == 'Level 1' && dd.Europe_Deal__c == false && dd.Approval_Status__c == 'Pending'){
                        List<String> lstGADealDocRecipient = CT_UI.Common_Type.convertDelimitedStringToTrimmedList(Label.GA_IC_Level_1_MidApproval, ';');
                        lstDealEmails.add(new Deal_Trigger_Handler.DealEmail(dd.Deal__c, mapDeals.get(dd.Deal__c).Name + ' ' + mapDeals.get(dd.Deal__c).CT_PE__Type__c + ' Approved By ' + dd.Most_Recent_Approver__c, 'DL_Deal_Document_ICMidApproval_Team_Notification', dd.Id, lstGADealDocRecipient));
                    }
                    if (dd.Deal_RT__c == 'Real Estate Credit - Direct Lending' && dd.Type__c == 'IC Approval' && dd.IC_Approval_Level__c == 'Level 1' && dd.Europe_Deal__c == true && dd.Approval_Count__c <= 2 && dd.Approval_Status__c =='Pending'){
                        List<String> lstGADealDocRecipient = CT_UI.Common_Type.convertDelimitedStringToTrimmedList(Label.GA_IC_Level_1_MidApprovalEMEA, ';');
                        lstDealEmails.add(new Deal_Trigger_Handler.DealEmail(dd.Deal__c, mapDeals.get(dd.Deal__c).Name + ' ' + mapDeals.get(dd.Deal__c).CT_PE__Type__c + ' Approved By ' + dd.Most_Recent_Approver__c, 'DL_Deal_Document_ICMidApproval_Team_Notification', dd.Id, lstGADealDocRecipient));
                    }
                    if (dd.Deal_RT__c == 'Real Estate Credit - Direct Lending' && dd.Type__c == 'IC Approval' && dd.IC_Approval_Level__c == 'Level 2' && dd.Europe_Deal__c == false && dd.Approval_Count__c <= 2 && dd.Approval_Status__c == 'Pending'){
                        List<String> lstGADealDocRecipient = CT_UI.Common_Type.convertDelimitedStringToTrimmedList(Label.GA_IC_Level_2_MidApproval, ';');
                        lstDealEmails.add(new Deal_Trigger_Handler.DealEmail(dd.Deal__c, mapDeals.get(dd.Deal__c).Name + ' ' + mapDeals.get(dd.Deal__c).CT_PE__Type__c + ' Approved By ' + dd.Most_Recent_Approver__c, 'DL_Deal_Document_ICMidApproval_Team_Notification', dd.Id, lstGADealDocRecipient));
                    }
                    if (dd.Deal_RT__c == 'Real Estate Credit - Direct Lending' && dd.Type__c == 'IC Approval' && dd.IC_Approval_Level__c == 'Level 2' && dd.Europe_Deal__c == true && dd.Approval_Count__c <= 3 && dd.Approval_Status__c == 'Pending'){
                        List<String> lstGADealDocRecipient = CT_UI.Common_Type.convertDelimitedStringToTrimmedList(Label.GA_IC_Level_2_MidApprovalEMEA, ';');
                        lstDealEmails.add(new Deal_Trigger_Handler.DealEmail(dd.Deal__c, mapDeals.get(dd.Deal__c).Name + ' ' + mapDeals.get(dd.Deal__c).CT_PE__Type__c + ' Approved By ' + dd.Most_Recent_Approver__c, 'DL_Deal_Document_ICMidApproval_Team_Notification', dd.Id, lstGADealDocRecipient));
                    }
                    if (dd.Deal_RT__c == 'Real Estate Credit - Direct Lending' && dd.Type__c == 'IC Approval' && dd.IC_Approval_Level__c == 'Level 3' && dd.Europe_Deal__c == false){
                        List<String> lstGADealDocRecipient = CT_UI.Common_Type.convertDelimitedStringToTrimmedList(Label.GA_IC_Level_3_Email, ';');
                        lstDealEmails.add(new Deal_Trigger_Handler.DealEmail(dd.Deal__c, mapDeals.get(dd.Deal__c).Name + ' ' + mapDeals.get(dd.Deal__c).CT_PE__Type__c + ' Approved By ' + dd.Most_Recent_Approver__c, 'DL_Deal_Document_ICMidApproval_Team_Notification', dd.Id, lstGADealDocRecipient));
                    }
                    if (dd.Deal_RT__c == 'Real Estate Credit - Direct Lending' && dd.Type__c != 'IC Approval' && dd.Europe_Deal__c == FALSE){
                        List<String> lstGADealDocRecipient = CT_UI.Common_Type.convertDelimitedStringToTrimmedList(Label.GA_Deal_Doc_Email_Recipients, ';');
                        lstDealEmails.add(new Deal_Trigger_Handler.DealEmail(dd.Deal__c, mapDeals.get(dd.Deal__c).Name + ' ' + mapDeals.get(dd.Deal__c).CT_PE__Type__c + ' Approved By ' + dd.Most_Recent_Approver__c, 'DL_Deal_Document_MidApproval_Team_Notification', dd.Id, lstGADealDocRecipient));
                    }
                    else if (dd.Deal_RT__c == 'Real Estate Credit - Direct Lending' && dd.Type__c != 'IC Approval' && dd.Europe_Deal__c == TRUE){
                        List<String> lstGADealDocRecipient = CT_UI.Common_Type.convertDelimitedStringToTrimmedList(Label.GA_Deal_Doc_Email_EMEA, ';');
                        lstDealEmails.add(new Deal_Trigger_Handler.DealEmail(dd.Deal__c, mapDeals.get(dd.Deal__c).Name + ' ' + mapDeals.get(dd.Deal__c).CT_PE__Type__c + ' Approved By ' + dd.Most_Recent_Approver__c, 'DL_Deal_Document_MidApproval_Team_Notification', dd.Id, lstGADealDocRecipient));
                    }
                }
                for (Deal_Document__c dd : lstRejectedDealDocuments) {
                    // Send Email
                    List<String> lstFinalEmails = new List<String>();
                    if (dd.Type__c == 'Bid Request' && dd.Europe_Deal__c == FALSE) {
                        lstFinalEmails.addAll(CT_UI.Common_Type.convertDelimitedStringToTrimmedList(Label.GA_BidRequest_Doc_Email_Recipients,';'));
                    }
                    if (dd.Type__c == 'Bid Request' && dd.Europe_Deal__c == TRUE) {
                        lstFinalEmails.addAll(CT_UI.Common_Type.convertDelimitedStringToTrimmedList(Label.GA_BidRequest_Doc_Email_EMEA,';'));
                    }
                    if (dd.Type__c == 'Below Investment Grade' && dd.Investment_Type__c == 'Securities – SASB (BIG + Non Control)') {
                        lstFinalEmails.addAll(CT_UI.Common_Type.convertDelimitedStringToTrimmedList(Label.GA_SEC_BIGSASB_Email_Recipients,';'));
                    }
                    if (dd.Type__c == 'Below Investment Grade' && dd.Investment_Type__c != 'Securities – SASB (BIG + Non Control)') {
                        lstFinalEmails.addAll(CT_UI.Common_Type.convertDelimitedStringToTrimmedList(Label.GA_SEC_BIG_Doc_Email_Recipients,';'));
                    }
                    if (dd.Type__c == 'Discussion Materials' && dd.Europe_Deal__c == FALSE) {
                        lstFinalEmails.addAll(CT_UI.Common_Type.convertDelimitedStringToTrimmedList(Label.GA_BidRequest_Doc_Email_Recipients,';'));
                    }
                    if (dd.Type__c == 'Discussion Materials' && dd.Europe_Deal__c == TRUE) {
                        lstFinalEmails.addAll(CT_UI.Common_Type.convertDelimitedStringToTrimmedList(Label.GA_BidRequest_Doc_Email_EMEA,';'));
                    }
                    if (dd.Type__c == 'IC Approval' && dd.IC_Approval_Level__c	== 'Level 1' && dd.Europe_Deal__c == FALSE) {
                        lstFinalEmails.addAll(CT_UI.Common_Type.convertDelimitedStringToTrimmedList(Label.GA_IC_Level_1_Email,';'));
                    }
                    if (dd.Type__c == 'IC Approval' && dd.IC_Approval_Level__c	== 'Level 1' && dd.Europe_Deal__c == TRUE) {
                        lstFinalEmails.addAll(CT_UI.Common_Type.convertDelimitedStringToTrimmedList(Label.GA_IC_Level_1_Email_Europe,';'));
                        System.debug('rejected being added: ' + dd.Id);
                    }
                    if (dd.Type__c == 'IC Approval' && dd.IC_Approval_Level__c	== 'Level 2' && dd.Europe_Deal__c == FALSE) {
                        lstFinalEmails.addAll(CT_UI.Common_Type.convertDelimitedStringToTrimmedList(Label.GA_IC_Level_2_Email,';'));
                    }
                    if (dd.Type__c == 'IC Approval' && dd.IC_Approval_Level__c	== 'Level 2' && dd.Europe_Deal__c == TRUE) {
                        lstFinalEmails.addAll(CT_UI.Common_Type.convertDelimitedStringToTrimmedList(Label.GA_IC_Level_2_Email_Europe,';'));
                    }
                    if (dd.Type__c == 'IC Approval' && dd.IC_Approval_Level__c	== 'Level 3') {
                        lstFinalEmails.addAll(CT_UI.Common_Type.convertDelimitedStringToTrimmedList(Label.GA_IC_Level_3_Email,';'));
                    }
                    if (dd.Type__c == 'Investment Grade') {
                        lstFinalEmails.addAll(CT_UI.Common_Type.convertDelimitedStringToTrimmedList(Label.GA_SEC_IG_Doc_Email_Recipients,';'));
                    } 
                    else if (dd.Type__c == 'Term Sheet' && dd.Europe_Deal__c == FALSE) {
                        lstFinalEmails.addAll(CT_UI.Common_Type.convertDelimitedStringToTrimmedList(Label.GA_TermSheet_Doc_Email_Recipients,';'));
                    }
                    else if (dd.Type__c == 'Term Sheet' && dd.Europe_Deal__c == TRUE) {
                        lstFinalEmails.addAll(CT_UI.Common_Type.convertDelimitedStringToTrimmedList(Label.GA_TermSheet_Doc_Email_EMEA,';'));
                    }
                    lstDealEmails.add(new Deal_Trigger_Handler.DealEmail(dd.Deal__c, mapDeals.get(dd.Deal__c).Name + ' ' + dd.Type__c + ' Approval Request - ' + dd.Approval_Status__c, 'DL_Deal_Document_Approval_Team_Notification', dd.Id, lstFinalEmails));
                }
                
                //remove duplicate midapprovals - mir
                Set<Id> setIdEmailtoSend = new Set<Id>();
                for (Deal_Trigger_Handler.DealEmail dealEmail : lstDealEmails){
                    setIdEmailtoSend.add(dealEmail.WhatId);
                    System.debug('inside the duplicate midapproval process: ' + dealEmail.WhatId);
                }
                List<CT_PE__Notification_Email__c> lstNotificationEmailsToUpdate = new List<CT_PE__Notification_Email__c>();
                for (Integer i=0; i < lstDealEmails.size(); i++){
                    System.debug('Deal sent to notification email' + lstDealEmails[i]);
                    for (CT_PE__Notification_Email__c notificationEmail : [select ID, CT_PE__What_Id__c, CT_PE__Template_Unique_Name__c from CT_PE__Notification_Email__c where CT_PE__What_Id__c in :setDealDocumentIds and CT_PE__Delivery_Status__c = 'Pending' ORDER BY CreatedDate ASC]) {
                        if(setIdEmailtoSend.contains(notificationEmail.CT_PE__What_Id__c) && (notificationEmail.CT_PE__Template_Unique_Name__c == 'DL_Deal_Document_ICMidApproval_Team_Notification' || notificationEmail.CT_PE__Template_Unique_Name__c == 'DL_Deal_Document_MidApproval_Team_Notification')){
                            system.debug('Failing this duplicate id: ' + notificationEmail.Id);
                            notificationEmail.CT_PE__Delivery_Status_Detail__c = 'Deal Document was updated, older midapproval email';
                        	notificationEmail.CT_PE__Delivery_Status__c = 'Failed';
                            lstNotificationEmailsToUpdate.add(notificationEmail);
                        }
                    }
                }
                
                if (lstNotificationEmailsToUpdate.size() > 0) {
                    update lstNotificationEmailsToUpdate;
                }
                //------------------------------//
                System.debug('whats being inserted: '+lstDealEmails);
                insert Deal_Trigger_Handler.createNotificationEmailsFromDeals(lstDealEmails);
            }
        }
    }

    public class DealDocumentTriggerHandlerException extends Exception {}

    public void sendApprovalEmail(List<Deal_Document__c> lstNew, Map<Id, Deal_Document__c> mapOld) {
        system.debug('did it even get here??????? first  ' + mapOld);
        List<Deal_Document__c> lstDealDocForEmail = new List<Deal_Document__c>();
        Set<Id> setApprovedDealDocumentIds = new Set<Id>();
        for (Deal_Document__c objNew : lstNew) {
            Deal_Document__c objOld = mapOld?.get(objNew.Id);
            if (objNew.Approval_Status__c == 'Approved' && objOld != null && objOld.Approval_Status__c != objNew.Approval_Status__c) {
                system.debug('did it even get here??????? sec ' + objNew.Id);
                lstDealDocForEmail.add(objNew);
                setApprovedDealDocumentIds.add(objNew.Id);
                system.debug('approved id======' + objNew.Id);
            }
        }
        if (lstDealDocForEmail.isEmpty()) return;
        system.debug('lstDealDocForEmail: ' + lstDealDocForEmail);
        
        //delete midapproval emails, if approved
        if (setApprovedDealDocumentIds.size() > 0) {
            List<CT_PE__Notification_Email__c> lstNotificationEmailsToUpdate = new List<CT_PE__Notification_Email__c>();
            for (CT_PE__Notification_Email__c notificationEmail : [select ID, CT_PE__What_Id__c, CT_PE__Template_Unique_Name__c from CT_PE__Notification_Email__c where CT_PE__What_Id__c in :setApprovedDealDocumentIds and CT_PE__Delivery_Status__c = 'Pending' ORDER BY CreatedDate DESC]) {
            	if (setApprovedDealDocumentIds.contains(notificationEmail.CT_PE__What_Id__c) && (notificationEmail.CT_PE__Template_Unique_Name__c == 'DL_Deal_Document_ICMidApproval_Team_Notification' || notificationEmail.CT_PE__Template_Unique_Name__c == 'DL_Deal_Document_MidApproval_Team_Notification')){
                        notificationEmail.CT_PE__Delivery_Status_Detail__c = 'Deal Document was approved';
                        notificationEmail.CT_PE__Delivery_Status__c = 'Failed';
                        lstNotificationEmailsToUpdate.add(notificationEmail);
                    	system.debug('notification email to fail: '+notificationEmail.Id);
                } else {
                    return;
                }
            }
            if (lstNotificationEmailsToUpdate.size() > 0) {
                    update lstNotificationEmailsToUpdate;
            }
        }


        if (!reEntry1) {
            reEntry1 = true;
            List<EmailTemplate> lstEmailTemplate = [SELECT Id FROM EmailTemplate WHERE DeveloperName = :APPROVAL_EMAIL_TEMPLATE];
            if (lstEmailTemplate.isEmpty()) throw new DealDocumentTriggerHandlerException('Email template not found.');
            Id idEmailTemplate = lstEmailTemplate[0].Id;
            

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
            setEmails.addAll(Label.GA_IC_Level_1_MidApproval.split(';'));
             setEmails.addAll(Label.GA_IC_Level_1_MidApprovalEMEA.split(';'));
            setEmails.addAll(Label.GA_IC_Level_2_Email.split(';'));
            setEmails.addAll(Label.GA_IC_Level_2_Email_Europe.split(';'));
            setEmails.addAll(Label.GA_IC_Level_2_MidApproval.split(';'));
            setEmails.addAll(Label.GA_IC_Level_2_MidApprovalEMEA.split(';'));
            setEmails.addAll(Label.GA_IC_Level_3_Email.split(';'));

            Map<String, Id> mapEmail_ContactId = new Map<String, Id>();
            for (Contact c : [select Id, Email from Contact where Email in :setEmails]) {
                mapEmail_ContactId.put(c.Email, c.Id);
            }

            // Get Deal from Deal Document and map Deal to Recipients
            Set<String> setDealIds = new Set<String>();
            for (Deal_Document__c objDealDoc : lstDealDocForEmail) {
                setDealIds.add(objDealDoc.Deal__c);
            }
            Map<Id, List<String>> mapDealEmailRecipients = new Map<Id, List<String>>();
            for (CT_PE__Project_Team_Member__c dealTeamMember : [
                    SELECT Id, CT_PE__Project__c, CT_PE__Team_Member__r.Email
                    FROM CT_PE__Project_Team_Member__c
                    WHERE CT_PE__Team_Member__r.Email != null
                    AND CT_PE__Team_Member__r.Current_Employee__c = TRUE
                    AND CT_PE__Project__c IN :setDealIds
                    ORDER BY CT_PE__Team_Member__r.Title_Sort__c ASC
            ]
            ) {
                if (mapDealEmailRecipients.get(dealTeamMember.CT_PE__Project__c) == null) {
                    mapDealEmailRecipients.put(dealTeamMember.CT_PE__Project__c, new List<String>());
                }

                mapDealEmailRecipients.get(dealTeamMember.CT_PE__Project__c).add(dealTeamMember.CT_PE__Team_Member__r.Email);
            }
            system.debug('mapDealEmailRecipients: ' + mapDealEmailRecipients);

            Id orgWideAddressId;
            for (OrgWideEmailAddress owa : [select id, Address, DisplayName from OrgWideEmailAddress where DisplayName = 'Polaris']) {
                orgWideAddressId = owa.Id;
            }

            if (orgWideAddressId == null) {
                throw new DealDocumentTriggerHandlerException(
                        'No Org Wide Address Named \'Polaris\' found.'
                );
            }

            List<Messaging.SingleEmailMessage> lstTempMsg = new List<Messaging.SingleEmailMessage>();
            for (Deal_Document__c objDealDoc : lstDealDocForEmail) {
                Set<String> setToEmails = new Set<String>();
                List<String> lstToEmails = new List<String>();
                String targetId;
                if (objDealDoc.Type__c == 'Bid Request' && objDealDoc.Europe_Deal__c == FALSE) {
                    if (Label.GA_BidRequest_Doc_Email_Recipients != null) {
                        for (String sEmail : Label.GA_BidRequest_Doc_Email_Recipients.split(';')) {
                            if (setToEmails.add(sEmail)) {
                                if (targetId == null && mapEmail_ContactId.get(sEmail) != null) {
                                    targetId = mapEmail_ContactId.get(sEmail);
                                } else {
                                    lstToEmails.add(sEmail);
                                }
                            }
                        }
                    }
                }
                if (objDealDoc.Type__c == 'Bid Request' && objDealDoc.Europe_Deal__c == TRUE) {
                    if (Label.GA_BidRequest_Doc_Email_EMEA != null) {
                        for (String sEmail : Label.GA_BidRequest_Doc_Email_EMEA.split(';')) {
                            if (setToEmails.add(sEmail)) {
                                if (targetId == null && mapEmail_ContactId.get(sEmail) != null) {
                                    targetId = mapEmail_ContactId.get(sEmail);
                                } else {
                                    lstToEmails.add(sEmail);
                                }
                            }
                        }
                    }
                }
                if (objDealDoc.Type__c == 'Below Investment Grade' && objDealDoc.Investment_Type__c != 'Securities – SASB (BIG + Non Control)') {
                    if (Label.GA_SEC_BIG_Doc_Email_Recipients != null) {
                        for (String sEmail : Label.GA_SEC_BIG_Doc_Email_Recipients.split(';')) {
                            if (setToEmails.add(sEmail)) {
                                if (targetId == null && mapEmail_ContactId.get(sEmail) != null) {
                                    targetId = mapEmail_ContactId.get(sEmail);
                                } else {
                                    lstToEmails.add(sEmail);
                                }
                            }
                        }
                    }
                }
                if (objDealDoc.Type__c == 'Below Investment Grade' && objDealDoc.Investment_Type__c == 'Securities – SASB (BIG + Non Control)') {
                    if (Label.GA_SEC_BIGSASB_Email_Recipients != null) {
                        for (String sEmail : Label.GA_SEC_BIGSASB_Email_Recipients.split(';')) {
                            if (setToEmails.add(sEmail)) {
                                if (targetId == null && mapEmail_ContactId.get(sEmail) != null) {
                                    targetId = mapEmail_ContactId.get(sEmail);
                                } else {
                                    lstToEmails.add(sEmail);
                                }
                            }
                        }
                    }
                }
                if (objDealDoc.Type__c == 'Discussion Materials' && objDealDoc.Europe_Deal__c == FALSE) {
                    if (Label.GA_BidRequest_Doc_Email_Recipients != null) {
                        for (String sEmail : Label.GA_BidRequest_Doc_Email_Recipients.split(';')) {
                            if (setToEmails.add(sEmail)) {
                                if (targetId == null && mapEmail_ContactId.get(sEmail) != null) {
                                    targetId = mapEmail_ContactId.get(sEmail);
                                } else {
                                    lstToEmails.add(sEmail);
                                }
                            }
                        }
                    }
                }
                if (objDealDoc.Type__c == 'Discussion Materials' && objDealDoc.Europe_Deal__c == TRUE) {
                    if (Label.GA_BidRequest_Doc_Email_EMEA != null) {
                        for (String sEmail : Label.GA_BidRequest_Doc_Email_EMEA.split(';')) {
                            if (setToEmails.add(sEmail)) {
                                if (targetId == null && mapEmail_ContactId.get(sEmail) != null) {
                                    targetId = mapEmail_ContactId.get(sEmail);
                                } else {
                                    lstToEmails.add(sEmail);
                                }
                            }
                        }
                    }
                }
                if (objDealDoc.Type__c == 'Investment Grade') {
                    if (Label.GA_SEC_IG_Doc_Email_Recipients != null) {
                        for (String sEmail : Label.GA_SEC_IG_Doc_Email_Recipients.split(';')) {
                            if (setToEmails.add(sEmail)) {
                                if (targetId == null && mapEmail_ContactId.get(sEmail) != null) {
                                    targetId = mapEmail_ContactId.get(sEmail);
                                } else {
                                    lstToEmails.add(sEmail);
                                }
                            }
                        }
                    }
                } 
                if (objDealDoc.Type__c == 'IC Approval' && objDealDoc.IC_Approval_Level__c	== 'Level 1' && objDealDoc.Europe_Deal__c == FALSE) {
                    if (Label.GA_IC_Level_1_Email != null) {
                        for (String sEmail : Label.GA_IC_Level_1_Email.split(';')) {
                            if (setToEmails.add(sEmail)) {
                                if (targetId == null && mapEmail_ContactId.get(sEmail) != null) {
                                    targetId = mapEmail_ContactId.get(sEmail);
                                } else {
                                    lstToEmails.add(sEmail);
                                }
                            }
                        }
                    }
                } 
                if (objDealDoc.Type__c == 'IC Approval' && objDealDoc.IC_Approval_Level__c	== 'Level 1' && objDealDoc.Europe_Deal__c == TRUE) {
                    if (Label.GA_IC_Level_2_Email_Europe != null) {
                        for (String sEmail : Label.GA_IC_Level_1_Email_Europe.split(';')) {
                            if (setToEmails.add(sEmail)) {
                                if (targetId == null && mapEmail_ContactId.get(sEmail) != null) {
                                    targetId = mapEmail_ContactId.get(sEmail);
                                } else {
                                    lstToEmails.add(sEmail);
                                }
                            }
                        }
                    }
                } 
                if (objDealDoc.Type__c == 'IC Approval' && objDealDoc.IC_Approval_Level__c	== 'Level 2' && objDealDoc.Europe_Deal__c == FALSE) {
                    if (Label.GA_IC_Level_2_Email != null) {
                        for (String sEmail : Label.GA_IC_Level_2_Email.split(';')) {
                            if (setToEmails.add(sEmail)) {
                                if (targetId == null && mapEmail_ContactId.get(sEmail) != null) {
                                    targetId = mapEmail_ContactId.get(sEmail);
                                } else {
                                    lstToEmails.add(sEmail);
                                }
                            }
                        }
                    }
                }
                if (objDealDoc.Type__c == 'IC Approval' && objDealDoc.IC_Approval_Level__c	== 'Level 2' && objDealDoc.Europe_Deal__c == TRUE) {
                    if (Label.GA_IC_Level_2_Email_Europe != null) {
                        for (String sEmail : Label.GA_IC_Level_2_Email_Europe.split(';')) {
                            if (setToEmails.add(sEmail)) {
                                if (targetId == null && mapEmail_ContactId.get(sEmail) != null) {
                                    targetId = mapEmail_ContactId.get(sEmail);
                                } else {
                                    lstToEmails.add(sEmail);
                                }
                            }
                        }
                    }
                } 
                if (objDealDoc.Type__c == 'IC Approval' && objDealDoc.IC_Approval_Level__c	== 'Level 3') {
                    if (Label.GA_IC_Level_3_Email != null) {
                        for (String sEmail : Label.GA_IC_Level_3_Email.split(';')) {
                            if (setToEmails.add(sEmail)) {
                                if (targetId == null && mapEmail_ContactId.get(sEmail) != null) {
                                    targetId = mapEmail_ContactId.get(sEmail);
                                } else {
                                    lstToEmails.add(sEmail);
                                }
                            }
                        }
                    }
                }
                if (objDealDoc.Type__c == 'Term Sheet' && objDealDoc.Europe_Deal__c == TRUE) {
                    if (Label.GA_TermSheet_Doc_Email_EMEA != null) {
                        for (String sEmail : Label.GA_TermSheet_Doc_Email_EMEA.split(';')) {
                            if (setToEmails.add(sEmail)) {
                                if (targetId == null && mapEmail_ContactId.get(sEmail) != null) {
                                    targetId = mapEmail_ContactId.get(sEmail);
                                } else {
                                    lstToEmails.add(sEmail);
                                }
                            }
                        }
                    }
                }
                else if (objDealDoc.Type__c == 'Term Sheet' && objDealDoc.Europe_Deal__c == FALSE) {
                    if (Label.GA_TermSheet_Doc_Email_Recipients != null) {
                        for (String sEmail : Label.GA_TermSheet_Doc_Email_Recipients.split(';')) {
                            if (setToEmails.add(sEmail)) {
                                if (targetId == null && mapEmail_ContactId.get(sEmail) != null) {
                                    targetId = mapEmail_ContactId.get(sEmail);
                                } else {
                                    lstToEmails.add(sEmail);
                                }
                            }
                        }
                    }
                }

                system.debug('lstToEmails: ' + lstToEmails);

                if (mapDealEmailRecipients.get(objDealDoc.Deal__c) != null) {
                    for (String sEmail : mapDealEmailRecipients.get(objDealDoc.Deal__c)) {
                        if (setToEmails.add(sEmail)) {
                            if (targetId == null && mapEmail_ContactId.get(sEmail) != null) {
                                targetId = mapEmail_ContactId.get(sEmail);
                            } else {
                                lstToEmails.add(sEmail);
                            }
                        }
                    }
                }
                system.debug('targetId: ' + targetId);
                if (targetId == null) {
                    throw new DealDocumentTriggerHandlerException(
                            'At least one these email must have a contact record: ' + mapDealEmailRecipients.get(objDealDoc.Deal__c)
                    );
                }

                Messaging.SingleEmailMessage msg = new Messaging.SingleEmailMessage();
                msg.setWhatId(objDealDoc.Id);
                msg.setToAddresses(lstToEmails);
                msg.setTemplateId(idEmailTemplate);
                msg.setTargetObjectId(targetId);
                msg.setSaveAsActivity(false);
                msg.setOrgWideEmailAddressId(orgWideAddressId);
                lstTempMsg.add(msg);

                // Set Checkbox back to false
                //objDealDoc.Send_Actor_Approve_Reject_Email__c = false;
            }
            Messaging.sendEmail(lstTempMsg);
        }

        // update lstDealDocForEmail;
    }

    public void updateLatestComments(List<Deal_Document__c> lstDealDocuments) {
        Set<Id> setDealDocumentIds = new Set<Id>();
        for (Deal_Document__c dealDocument : lstDealDocuments) {
            setDealDocumentIds.add(dealDocument.Id);
        }

        Map<Id, List<String>> mapDealDocument_Comments = new Map<Id, List<String>>();
        Map<Id, String> mapDealDocument_MostRecentApprover = new Map<Id, String>();
        Map<Id, List<String>> mapDealDocument_AwaitingResponseFrom = new Map<Id, List<String>>();
        for (ProcessInstanceStep processInstanceStep : [select Id, OriginalActor.Name, StepStatus, ProcessInstanceId, ProcessInstance.TargetObjectId, Comments FROM ProcessInstanceStep WHERE ProcessInstance.TargetObjectId IN :setDealDocumentIds and ActorId != null ORDER BY CreatedDate ASC]) {
            if (!String.isBlank(processInstanceStep.Comments)) {
                if (mapDealDocument_Comments.get(processInstanceStep.ProcessInstance.TargetObjectId) == null) {
                    mapDealDocument_Comments.put(processInstanceStep.ProcessInstance.TargetObjectId, new List<String>());
                }
                mapDealDocument_Comments.get(processInstanceStep.ProcessInstance.TargetObjectId).add(processInstanceStep.OriginalActor.Name + ': ' + processInstanceStep.Comments);
            }

            if (processInstanceStep.StepStatus == 'Approved') {
                mapDealDocument_MostRecentApprover.put(processInstanceStep.ProcessInstance.TargetObjectId, processInstanceStep.OriginalActor.Name);
            }
        }

        for (ProcessInstanceWorkItem piStep : [select Id, OriginalActor.FirstName, OriginalActor.LastName, OriginalActor.Name, ProcessInstanceId, ProcessInstance.TargetObjectId FROM ProcessInstanceWorkItem WHERE ProcessInstance.TargetObjectId IN :setDealDocumentIds and ActorId != null ORDER BY CreatedDate DESC]) {
            if (mapDealDocument_AwaitingResponseFrom.get(piStep.ProcessInstance.TargetObjectId) == null) {
                mapDealDocument_AwaitingResponseFrom.put(piStep.ProcessInstance.TargetObjectId, new List<String>());
            }
            mapDealDocument_AwaitingResponseFrom.get(piStep.ProcessInstance.TargetObjectId).add(piStep.OriginalActor.Name);
        }

        system.debug('mapDealDocument_AwaitingResponseFrom: ' + mapDealDocument_AwaitingResponseFrom);

        for (Deal_Document__c dealDocument : lstDealDocuments) {
            if (mapDealDocument_Comments.get(dealDocument.Id) != null) {
                dealDocument.Latest_Comments__c = String.join(mapDealDocument_Comments.get(dealDocument.Id), '\n');
            }
            dealDocument.Most_Recent_Approver__c = mapDealDocument_MostRecentApprover.get(dealDocument.Id);

            system.debug('mapDealDocument_AwaitingResponseFrom.get(dealDocument.Id): ' + mapDealDocument_AwaitingResponseFrom.get(dealDocument.Id));
            if (mapDealDocument_AwaitingResponseFrom.get(dealDocument.Id) != null) {
                dealDocument.Awaiting_Response_From__c = String.join(mapDealDocument_AwaitingResponseFrom.get(dealDocument.Id), ', ');
            } else {
                dealDocument.Awaiting_Response_From__c = null;
            }
        }
    }
}