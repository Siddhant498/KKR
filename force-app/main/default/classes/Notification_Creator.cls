/**
 * Created by bradmosharo on 3/1/19.
 * Updated by duy on 3/21/19.
 * 9/19/19 - Added/wired Coordinator_Emails__c -Brad Mosharo
 */

public without sharing class Notification_Creator {
    public static Map<String,IC_Meeting_Group__c> icMeetingGroups {
        get {
            if(icMeetingGroups != null){
                return icMeetingGroups;
            }else{
                icMeetingGroups = new Map<String, IC_Meeting_Group__c>();
                List<IC_Meeting_Group__c> queriedGroups = [SELECT Name, Coordinator_Emails__c FROM IC_Meeting_Group__c];
                for(IC_Meeting_Group__c icGroup : queriedGroups){
                    icMeetingGroups.put(icGroup.Name,icGroup);
                }
                return icMeetingGroups;
            }
        }
        set;
    }
    public static Map<Id,Partner_Meeting_Group__c> partnerMeetingGroups {
        get {
            if(partnerMeetingGroups != null){
                return partnerMeetingGroups;
            }else{
                partnerMeetingGroups = new Map<Id, Partner_Meeting_Group__c>();
                List<Partner_Meeting_Group__c> queriedGroups = [SELECT Id, Name, Coordinator_Emails__c FROM Partner_Meeting_Group__c];
                for(Partner_Meeting_Group__c partnerGroup : queriedGroups){
                    partnerMeetingGroups.put(partnerGroup.Id,partnerGroup);
                }
                return partnerMeetingGroups;
            }
        }
        set;
    }

    public void processMeetingRequests(List<NotificationWrapper> nwList, EntitlementMapping_Helper.EventLogWrapper logWrapper){
        if (logWrapper != null) {
            logWrapper.addDescriptionLine('--- Notification_Creator.processMeetingRequests() ---');
        }
        //Get Deal Team Members and their EAs
        populate_DTM_EA_Emails(nwList);

        //Get Custom Setting CT_PE__Notification_Type__c
        Map<String, CT_PE__Notification_Type__c> notificationTypeMap = getNotificationTypeMap();
        if (logWrapper != null) {
            for (String key : notificationTypeMap.keySet()) {
                logWrapper.addDescriptionLine(key + ': ' + notificationTypeMap.get(key));
            }
        }

        //Generate CT_PE__Notification_Email__c for each wrapper
        List<CT_PE__Notification_Email__c> notificationEmails = new List<CT_PE__Notification_Email__c>();
        for (NotificationWrapper nw : nwList) {
            if (nw.setNotificationEmail(notificationTypeMap.get(nw.emailType))) {
                notificationEmails.add(nw.getNotificationEmail());
                System.debug(nw.getNotificationEmail());
            } else if (logWrapper != null) {
                logWrapper.addDescriptionLine('__INVALID_ICMR: ' + nw.getRequestRecord().Id);
                logWrapper.addDescriptionLine('targetId: ' + nw.getTargetId()
                        + ' | toAddresses: ' + nw.getToAddresses()
                        + ' | ccAddresses: ' + nw.getCCAddresses()
                );
                logWrapper.addDescriptionLine('notification type: [' + nw.emailType + '] ' + notificationTypeMap.get(nw.emailType));
            }
        }

        if (logWrapper != null) {
            logWrapper.addDescriptionLine('Notification Email size: ' + notificationEmails.size());
        }
        Integer successCount = 0;
        for (Database.SaveResult result : Database.insert(notificationEmails)) {
            if (result.isSuccess()) {
                successCount++;
            } else {
                if (logWrapper != null) {
                    logWrapper.addDescriptionLine('__FAILED_INSERT: ' + result.getErrors());
                }
                System.debug('__FAILED_INSERT: ' + result.getErrors());
            }
        }
        if (logWrapper != null) {
            logWrapper.addDescriptionLine('SUCCESS insert size: ' + successCount);
        }
    }

    private Map<String, CT_PE__Notification_Type__c> getNotificationTypeMap() {
        Map<String, CT_PE__Notification_Type__c> notificationTypeMap = new Map<String, CT_PE__Notification_Type__c>();

        for(CT_PE__Notification_Type__c notificationType : [
                SELECT Name, CT_PE__Org_Wide_Email_Address__c, CT_PE__Template_Unique_Name__c
                FROM CT_PE__Notification_Type__c WHERE (Name LIKE 'ICMR%' OR Name LIKE 'PMR%')
        ]){
            notificationTypeMap.put(notificationType.Name, notificationType);
        }

        System.debug('Notification setting map: '+notificationTypeMap);
        return notificationTypeMap;
    }

    private void populate_DTM_EA_Emails(List<NotificationWrapper> nwList) {
        //Set<Id> dealIds = new Set<Id>();
        Set<Id> createdByIds = new Set<Id>();
        Set<Id> presenterIds = new Set<Id>();
        for (NotificationWrapper nw : nwList) {
            //dealIds.add(nw.getProjectId());

            if (nw.emailType.equals('ICMR_Weekly_Reminder')) {
                createdByIds.add((Id)nw.getRequestRecord().get('CreatedById'));
            }

            if (nw.PartnerRequest != null) {
                for (String presenterId : CT_UI.Common_Type.convertDelimitedStringToTrimmedList(nw.PartnerRequest.Presenter_Ids__c, ';')) {
                    presenterIds.add(presenterId);
                }
            }
            if (nw.request != null){
                for (String presenterId : CT_UI.Common_Type.convertDelimitedStringToTrimmedList(nw.request.Presenter_Ids__c, ';')) {
                    presenterIds.add(presenterId);
                }
                for (String inviteeId : CT_UI.Common_Type.convertDelimitedStringToTrimmedList(nw.request.Other_Invitee_Ids__c, ';')) {
                    presenterIds.add(inviteeId);
                }
            }
        }

        //IC Creator and their EA
        Map<Id, Contact> creatorMap = new Map<Id, Contact>();
        if (!createdByIds.isEmpty()) {
            for (Contact creator : [
                    SELECT Id, Email, CT_PE__Employee_User__c,
                    (SELECT Id, Assistant__c, Assistant__r.Email FROM Contact_Assistants__r)
                    FROM Contact WHERE CT_PE__Employee_User__c IN :createdByIds
            ]) {
                creatorMap.put(creator.CT_PE__Employee_User__c, creator);
            }
        }

        //Map of Presenters
        Map<Id,List<Contact>> presentersMap = new Map<Id, List<Contact>>();
        Map<Id, Contact> mapContacts = new Map<Id, Contact>([select Id, Email, Send_IC_Meeting_Request_Emails__c from Contact where Id in :presenterIds]);

        for (NotificationWrapper nw : nwList) {
            if (nw.PartnerRequest != null) {
                for (String presenterId : CT_UI.Common_Type.convertDelimitedStringToTrimmedList(nw.PartnerRequest.Presenter_Ids__c, ';')) {
                    if (mapContacts.get(presenterId) != null) {
                        if (presentersMap.get(nw.PartnerRequest.Id) == null)
                            presentersMap.put(nw.PartnerRequest.Id, new List<Contact>());
                        presentersMap.get(nw.PartnerRequest.Id).add(mapContacts.get(presenterId));
                    }
                }
            }
            if (nw.request != null) {
                for (String presenterId : CT_UI.Common_Type.convertDelimitedStringToTrimmedList(nw.request.Presenter_Ids__c, ';')) {
                    if (mapContacts.get(presenterId) != null) {
                        if (presentersMap.get(nw.request.Id) == null)
                            presentersMap.put(nw.request.Id, new List<Contact>());
                        presentersMap.get(nw.request.Id).add(mapContacts.get(presenterId));
                    }
                }
                for (String inviteeId : CT_UI.Common_Type.convertDelimitedStringToTrimmedList(nw.request.Other_Invitee_Ids__c, ';')) {
                    if (mapContacts.get(inviteeId) != null) {
                        if (presentersMap.get(nw.request.Id) == null)
                            presentersMap.put(nw.request.Id, new List<Contact>());
                        presentersMap.get(nw.request.Id).add(mapContacts.get(inviteeId));
                    }
                }
            }
        }

        //Map of Deals and its Deal Team Members
        /*Map<Id,CT_PE__Project__c> dealsMap = new Map<Id,CT_PE__Project__c>([
                SELECT Id, Name,
                (SELECT Id, CT_PE__Team_Member__c, CT_PE__Team_Member__r.Send_IC_Meeting_Request_Emails__c,
                        CT_PE__Team_Member__r.Email, CT_PE__Team_Member__r.CT_PE__Employee_User__c
                FROM CT_PE__Project_Team_Members__r)
                FROM CT_PE__Project__c WHERE Id IN :dealIds
        ]);
        Set<Id> dtmContactIds = new Set<Id>();
        for (CT_PE__Project__c deal : dealsMap.values()) {
            system.debug('deal.CT_PE__Project_Team_Members__r: ' + deal.CT_PE__Project_Team_Members__r);
            for (CT_PE__Project_Team_Member__c dtm : deal.CT_PE__Project_Team_Members__r) {
                dtmContactIds.add(dtm.CT_PE__Team_Member__c);
            }
        }*/

        //Map of Deal Team Member's contact to its EA
        Map<Id,List<Contact_Assistant__c>> assistantsMap = new Map<Id,List<Contact_Assistant__c>>();
        for (Contact_Assistant__c ca : [
                SELECT Id, Contact__c, Assistant__c, Assistant__r.Email, Assistant__r.Send_IC_Meeting_Request_Emails__c,
                        Assistant__r.CT_PE__Employee_User__c
                FROM Contact_Assistant__c WHERE Contact__c IN :presenterIds
        ]) {
            if (assistantsMap.get(ca.Contact__c) == null)
                assistantsMap.put(ca.Contact__c, new List<Contact_Assistant__c>());
            assistantsMap.get(ca.Contact__c).add(ca);
        }

        //Determine targetId, toAddresses, and ccAddresses for each notification wrapper
        for (NotificationWrapper nw : nwList) {
            //system.debug('dealsMap: ' + dealsMap);
            system.debug('nw.getProjectId(): ' + nw.getProjectId());
            //if (dealsMap.get(nw.getProjectId()).CT_PE__Project_Team_Members__r != null) {
            Id requestId = nw.request != null ? nw.request.Id : nw.partnerRequest.Id;
                for (Contact dtm : presentersMap.get(requestId)) {
                    if (nw.emailType.equals('ICMR_Weekly_Reminder')) {
                        //Only IC creator and its EAs are receiving emails
                        Contact creator = creatorMap.get((Id)nw.getRequestRecord().get('CreatedById'));
                        if (creator != null) {
                            nw.addToAddress(creator.Email);
                            if(String.isNotBlank(creator.Email)){
                                nw.setTargetId(creator.Id);
                            }
                            if (creator.Contact_Assistants__r != null) {
                                //Get EA emails
                                for (Contact_Assistant__c ca : creator.Contact_Assistants__r) {
                                    nw.addCCAddress(ca.Assistant__r.Email);
                                    if(String.isNotBlank(ca.Assistant__r.Email)){
                                        nw.setTargetId(ca.Assistant__c);
                                    }
                                }
                            }
                        }
                    } else {
                        //Non Weekly Batch
                        system.debug('Team Member Send Emails (' + dtm.Id + '): ' + dtm.Send_IC_Meeting_Request_Emails__c);
                        if (dtm.Send_IC_Meeting_Request_Emails__c == true) {
                            nw.addToAddress(dtm.Email);
                            system.debug('Team Member Email (' + dtm.Id + '): ' + dtm.Email);
                            if(String.isNotBlank(dtm.Email)){
                                nw.setTargetId(dtm.Id);
                            }
                        }
                        if (assistantsMap.get(dtm.Id) != null) {
                            //Get EA emails
                            for (Contact_Assistant__c ca : assistantsMap.get(dtm.Id)) {
                                if (ca.Assistant__r.Send_IC_Meeting_Request_Emails__c == true) {
                                    nw.addCCAddress(ca.Assistant__r.Email);
                                    if(String.isNotBlank(ca.Assistant__r.Email)){
                                        nw.setTargetId(ca.Assistant__c);
                                    }
                                }
                            }
                        }
                    }
                }
            //}
            //Additional static list of email addresses
//            if (!nw.emailType.equals('ICMR_Weekly_Reminder')) {
            system.debug(nw.coordinatorEmails);
            if (
                    nw.coordinatorEmails != null
                            && !nw.coordinatorEmails.isEmpty()) {
                for(String coordinatorEmail : nw.coordinatorEmails){
                    nw.addCCAddress(coordinatorEmail);
                }
//                }
//                if (nw.getShouldSendToCoordinators() && Label.IC_Coordinators != null) {
//                    String coordinatorString = Label.IC_Coordinators;
//                    for(String coordinatorEmail : coordinatorString.split(';')){
//                        nw.addCCAddress(coordinatorEmail);
//                    }
//                }
                if(Label.IC_ExtraCCs != null){
                    String extraCCString = Label.IC_ExtraCCs;
                    for(String extraCC : extraCCString.split(';')){
                        nw.addCCAddress(extraCC);
                    }
                }
            }
        }
    }

    public class NotificationWrapper {
        public IC_Meeting_Request__c request { get; set; }
        public Partner_Meeting_Request__c partnerRequest { get; set; }
        private CT_PE__Notification_Email__c notificationEmail {get; set;}
        public String emailType {get; set;}
        private Boolean shouldSendToCoordinators {get; set;}
        private Set<String> toAddresses {get; set;}
        private Set<String> ccAddresses {get; set;}
        private String targetId {get; set;}
        private Set<string> coordinatorEmails {get;set;}

        public NotificationWrapper(IC_Meeting_Request__c icmr, String meetingEmailType) {
            toAddresses = new Set<String>();
            ccAddresses = new Set<String>();
            targetId = null;
            request = icmr;
            emailType = meetingEmailType;
            shouldSendToCoordinators = false;
            coordinatorEmails = new Set<String>();
            if(icmr.IC_Meeting_Groups__c != null){
                for(String groupName:icmr.IC_Meeting_Groups__c.split(', ')){
                    IC_Meeting_Group__c icGroup = icMeetingGroups.get(groupName);
                    if(icGroup != null && icGroup.Coordinator_Emails__c != null){
                        coordinatorEmails.addAll(icGroup.Coordinator_Emails__c.trim().split(';'));
                    }
                }
            }
            if (emailType != null && !emailType.containsIgnoreCase('Reminder')) {
                shouldSendToCoordinators = (request.IC_Meeting_Day__r.Force_Pending_Period__c == true
                        || request.IC_Meeting_Day__r.Pending_Period_Start__c == null
                        || request.IC_Meeting_Day__r.Pending_Period_End__c == null
                        || (System.now() < request.IC_Meeting_Day__r.Pending_Period_End__c && System.now() > request.IC_Meeting_Day__r.Pending_Period_Start__c)
                );
            }
        }

        public NotificationWrapper(Partner_Meeting_Request__c pmr, String meetingEmailType) {
            toAddresses = new Set<String>();
            ccAddresses = new Set<String>();
            targetId = null;
            partnerRequest = pmr;
            emailType = meetingEmailType;
            shouldSendToCoordinators = false;
            coordinatorEmails = new Set<String>();
            if(pmr.Partner_Meeting_Group__c != null){
                Partner_Meeting_Group__c partnerGroup = partnerMeetingGroups.get(pmr.Partner_Meeting_Group__c);
                if(partnerGroup != null && partnerGroup.Coordinator_Emails__c != null){
                    coordinatorEmails.addAll(partnerGroup.Coordinator_Emails__c.trim().split(';'));
                }
            }
        }


        public void addToAddress(String emailAddress) {
            if (String.isNotBlank(emailAddress))
                toAddresses.add(emailAddress);
        }
        public List<String> getToAddresses() {
            return new List<String>(toAddresses);
        }
        public void addCCAddress(String emailAddress) {
            if (String.isNotBlank(emailAddress) && !toAddresses.contains(emailAddress))
                ccAddresses.add(emailAddress);
        }
        public List<String> getCCAddresses() {
            return new List<String>(ccAddresses);
        }
        public void setTargetId(String objId) {
            if (String.isBlank(targetId))
                targetId = objId;
        }
        public String getTargetId() {
            return targetId;
        }
        public SObject getRequestRecord() {
            if (request != null)
                return request;
            else
                    return partnerRequest;
        }
        public Id getProjectId() {
            if (request != null)
                return request.Project__c;
            else
                    return partnerRequest.Deal__c;
        }
        public Boolean getShouldSendToCoordinators() {
            return shouldSendToCoordinators;
        }
        public Boolean setNotificationEmail(CT_PE__Notification_Type__c notificationType) {
            System.debug('Wrapper email type: [' + emailType + ']');
            System.debug('Setting: ' + notificationType);
            System.debug('Email Addresses: ' + targetId + ' | ' + toAddresses + ' | ' + ccAddresses);
            Boolean isValid = notificationType != null && String.isNotBlank(targetId) && (!toAddresses.isEmpty() || !ccAddresses.isEmpty());
            if (isValid) {
                notificationEmail = new CT_PE__Notification_Email__c();
                notificationEmail.CT_PE__Target_Id__c = targetId;//First Contact
                notificationEmail.CT_PE__CC_Addresses__c = String.join(getCCAddresses(), ';');
                notificationEmail.CT_PE__To_Addresses__c = String.join(getToAddresses(), ';');
                notificationEmail.CT_PE__What_Id__c = getRequestRecord().Id;
                notificationEmail.CT_PE__Template_Unique_Name__c = notificationType.CT_PE__Template_Unique_Name__c;
                notificationEmail.CT_PE__Delivery_Status__c = 'Pending';
            }
            return isValid;
        }
        public CT_PE__Notification_Email__c getNotificationEmail() {
            return notificationEmail;
        }
    }
}