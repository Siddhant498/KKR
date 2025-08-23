/**
 * Created by duytran on 2/12/19.
 */

public without sharing class ICMeetingRequest_Trigger_Handler {
    //=========
    // CORE
    //=========
    public void generateMeetingTeamMembers(List<IC_Meeting_Request__c> oldList, Map<Id,IC_Meeting_Request__c> newMap) {
        System.debug('*** generateMeetingTeamMember ***');
        List<IC_Meeting_Request_Team_Member__c> newMeetingMembers = new List<IC_Meeting_Request_Team_Member__c>();

        Set<String> whereClauses = new Set<String>();
        for (IC_Meeting_Request__c oldRequest : oldList) {
            Set<String> oldContactIds = new Set<String>();
            if(oldRequest.Presenter_Ids__c != null) {
                oldContactIds.addAll(oldRequest.Presenter_Ids__c.split('\\;'));
                for (String newContactId : newMap.get(oldRequest.Id).Presenter_Ids__c.split('\\;')) {
                    if (!oldContactIds.remove(newContactId)) {
                        newMeetingMembers.add(new IC_Meeting_Request_Team_Member__c(
                            Employee__c = newContactId, IC_Meeting_Request__c = oldRequest.Id
                        ));
                    }
                }
                System.debug('Old Presenters: ' + oldRequest.Presenter_Ids__c + ' ---- New Presenters: ' + newMap.get(oldRequest.Id).Presenter_Ids__c);
            }
            if(oldRequest.Other_Invitee_Ids__c != null && newMap.get(oldRequest.Id) != null && newMap.get(oldRequest.Id).Other_Invitee_Ids__c != null) {
                oldContactIds.addAll(oldRequest.Other_Invitee_Ids__c.split('\\;'));
                for (String newContactId : newMap.get(oldRequest.Id).Other_Invitee_Ids__c.split('\\;')) {
                    if (!oldContactIds.remove(newContactId)) {
                        newMeetingMembers.add(new IC_Meeting_Request_Team_Member__c(
                                Employee__c = newContactId, IC_Meeting_Request__c = oldRequest.Id
                        ));
                    }
                }
                System.debug('Old Other Invitees: ' + oldRequest.Other_Invitee_Ids__c + ' ---- New Other Invitees: ' + newMap.get(oldRequest.Id).Other_Invitee_Ids__c);
            }
            if (!oldContactIds.isEmpty()) {
                whereClauses.add(
                    '(IC_Meeting_Request__c = \'' + oldRequest.Id
                        + '\' AND Employee__c IN (\'' + String.join(new List<String>(oldContactIds), '\',\'') + '\'))'
                );
            }
        }
        List<IC_Meeting_Request_Team_Member__c> deleteMeetingMembers = new List<IC_Meeting_Request_Team_Member__c>();
        if (!whereClauses.isEmpty()) {
            String query = 'SELECT Id, Name, Employee__c, IC_Meeting_Request__c FROM IC_Meeting_Request_Team_Member__c'
                + ' WHERE ' + String.join(new List<String>(whereClauses), ' OR ');
            System.debug(query);
            Integer newIndex = 0;
            for (IC_Meeting_Request_Team_Member__c tm : Database.query(query)) {
                if (newMeetingMembers.size() > newIndex) {
                    newMeetingMembers[newIndex].Id = tm.Id;
                    newIndex++;
                } else {
                    deleteMeetingMembers.add(tm);
                }
            }
        }
        whereClauses = null;
        System.debug('Delete member size: ' + deleteMeetingMembers.size());
        delete deleteMeetingMembers;

        upsert newMeetingMembers;
    }

    public void processMeetingRequests_Insert(Map<Id,IC_Meeting_Request__c> newMap) {
        System.debug('*** processMeetingRequests_Insert ***');
        List<IC_Meeting_Request_Team_Member__c> newMeetingMembers = new List<IC_Meeting_Request_Team_Member__c>();
        Set<Id> icMeetingDayIdSet = new Set<Id>();

        for (IC_Meeting_Request__c mr : newMap.values()) {
            icMeetingDayIdSet.add(mr.IC_Meeting_Day__c);
            if (String.isNotEmpty(mr.Presenter_Ids__c)) {
                for (String contactId : mr.Presenter_Ids__c.split('\\;')) {
                    IC_Meeting_Request_Team_Member__c newMember = new IC_Meeting_Request_Team_Member__c(
                        IC_Meeting_Request__c = mr.Id,
                        Employee__c = contactId
                    );

                    newMeetingMembers.add(newMember);
                }
            }
            if (String.isNotEmpty(mr.Other_Invitee_Ids__c)) {
                for (String contactId : mr.Other_Invitee_Ids__c.split('\\;')) {
                    IC_Meeting_Request_Team_Member__c newMember = new IC_Meeting_Request_Team_Member__c(
                            IC_Meeting_Request__c = mr.Id,
                            Employee__c = contactId
                    );

                    newMeetingMembers.add(newMember);
                }
            }
        }
        System.debug('Meeting Day set: ' + icMeetingDayIdSet);

        Map<String,IC_Meeting_Day_Offset__c> offsetMap = new Map<String,IC_Meeting_Day_Offset__c>();
        for (IC_Meeting_Day_Offset__c os : [
            SELECT Id, IC_Meeting_Day__c, IC_Meeting_Group__c, Hours__c, Minutes__c
            FROM IC_Meeting_Day_Offset__c WHERE IC_Meeting_Day__c IN :icMeetingDayIdSet
            ORDER BY CreatedDate ASC
        ]) {
            offsetMap.put(os.IC_Meeting_Day__c + '' + os.IC_Meeting_Group__c, os);
        }

        List<IC_Meeting_Request__c> updateList = new List<IC_Meeting_Request__c>();
        Map<String,List<RequestWrapper>> requestMap = new Map<String,List<RequestWrapper>>();
        List<RequestWrapper> newRequestList = new List<RequestWrapper>();
        for (IC_Meeting_Request__c mr : [
            SELECT Id, Name, Time_Requested__c, Time_Requested_Reason__c, IC_Meeting_Group__c, IC_Meeting_Groups__c,
                Company__c,IC_Meeting_Group__r.Earliest_Start_Time__c, IC_Meeting_Group__r.Latest_End_Time__c,
                Project__c,Meeting_Date__c, Presenter_Ids__c, Other_Invitee_Ids__c, IC_Meeting_Group__r.Order__c, IC_Meeting_Group__r.Name,
                IC_Meeting_Day__c, IC_Meeting_Day__r.IC_Meeting_Date__c, CreatedById,
                Last_Time_Changed_Datetime__c, Pending_Approval__c, IC_Meeting_Day__r.Pending_Period_Start__c,
                IC_Meeting_Day__r.Pending_Period_End__c, IC_Meeting_Day__r.Force_Pending_Period__c, Canceled__c,
                Ad_Hoc_IC_Meeting__c
            FROM IC_Meeting_Request__c
            WHERE IC_Meeting_Day__c IN :icMeetingDayIdSet AND Pending_Approval__c = FALSE AND Canceled__c = FALSe
            ORDER BY IC_Meeting_Group__r.Order__c ASC, Meeting_Date__c ASC NULLS LAST, CreatedDate ASC
        ]) {
            if (requestMap.get(mr.IC_Meeting_Day__c) == null)
                requestMap.put(mr.IC_Meeting_Day__c, new List<RequestWrapper>());

            RequestWrapper rw = new RequestWrapper(mr);
            rw.setMeetingDayOffset(offsetMap.get(mr.IC_Meeting_Day__c + '' + mr.IC_Meeting_Group__c));
            rw.setPendingStatus();

            if (newMap.containsKey(mr.Id)) {
                System.debug('------ NEW ------ ' + mr.Id);
                if (rw.isPending) {
                    System.debug('pending');
                    updateList.add(rw.request);
                } else {
                    newRequestList.add(rw);
                }
            } else {
                System.debug('****** RELATED ****** ' + mr.Id);
                rw.setValidForDailyBatch(true);
                if (!rw.isPending) {
                    requestMap.get(mr.IC_Meeting_Day__c).add(rw);
                }
            }
        }

        for (RequestWrapper newRequest : newRequestList) {
            orderingMeetingRequests(newRequest, requestMap);
        }
        schedulingMeetingRequests(requestMap);

        for (String dateKey : requestMap.keySet()) {
            for (RequestWrapper rw : requestMap.get(dateKey)) {
                if(rw.meetingDateChanged) {
                    updateList.add(rw.request);
                    System.debug('Updated ICMR: ' + rw.request.Name + ' ' + rw.request.meeting_date__c);
                }
            }
        }
        System.debug('Request list size: ' + updateList.size());
        update updateList;
        System.debug('Member list size: ' + newMeetingMembers.size());
        insert newMeetingMembers;

        //Generate notification emails
        List<Notification_Creator.NotificationWrapper> notifications = new List<Notification_Creator.NotificationWrapper>();
        for (IC_Meeting_Request__c icmr : updateList) {
            if (newMap.get(icmr.Id) != null) {
                String notificationType = icmr.Pending_Approval__c ? 'ICMR_Confirmation_Pending' : 'ICMR_Confirmation_New';
                notifications.add(new Notification_Creator.NotificationWrapper(icmr, notificationType));
            }
        }
        if (!notifications.isEmpty()) {
            Notification_Creator creator = new Notification_Creator();
            creator.processMeetingRequests(notifications, null);
        }
    }

    public void processMeetingRequests_Update(List<IC_Meeting_Request__c> oldList, Map<Id,IC_Meeting_Request__c> newMap) {
        System.debug('*** processMeetingRequests_Update ***');
        Set<Id> icmdIds = new Set<Id>();
        //Set<Id> icmgIds = new Set<Id>();

        Map<String, Set<Id>> changesMap = new Map<String, Set<Id>>();
        changesMap.put('IC_Meeting_Day__c', new Set<Id>());
        changesMap.put('IC_Meeting_Group__c', new Set<Id>());
        changesMap.put('Time_Requested__c', new Set<Id>());
        changesMap.put('Pending_Approval__c', new Set<Id>());
        changesMap.put('Canceled__c', new Set<Id>());
        changesMap.put('MeetingDayIdSet', new Set<Id>());
        changesMap.put('NewIdSet', newMap.keySet());
        // Processing requests for updates
        for (IC_Meeting_Request__c oldRequest : oldList) {
            if (oldRequest.IC_Meeting_Day__c != newMap.get(oldRequest.Id).IC_Meeting_Day__c) {
                changesMap.get('MeetingDayIdSet').add(oldRequest.IC_Meeting_Day__c);
                changesMap.get('MeetingDayIdSet').add(newMap.get(oldRequest.Id).IC_Meeting_Day__c);
                //icMeetingDayIdSet.add(oldRequest.IC_Meeting_Day__c);
                //icMeetingDayIdSet.add(newMap.get(oldRequest.Id).IC_Meeting_Day__c);
                changesMap.get('IC_Meeting_Day__c').add(oldRequest.Id);
                //icmrMeetingDayChanged.add(oldRequest.Id);
            } else if (oldRequest.IC_Meeting_Group__c != newMap.get(oldRequest.Id).IC_Meeting_Group__c) {
                changesMap.get('MeetingDayIdSet').add(oldRequest.IC_Meeting_Day__c);
                changesMap.get('IC_Meeting_Group__c').add(oldRequest.Id);
            } else if (oldRequest.Time_Requested__c != newMap.get(oldRequest.Id).Time_Requested__c) {
                changesMap.get('MeetingDayIdSet').add(newMap.get(oldRequest.Id).IC_Meeting_Day__c);
                changesMap.get('Time_Requested__c').add(oldRequest.Id);
            } else if (oldRequest.Canceled__c != newMap.get(oldRequest.Id).Canceled__c) {
                changesMap.get('MeetingDayIdSet').add(newMap.get(oldRequest.Id).IC_Meeting_Day__c);
                changesMap.get('Canceled__c').add(oldRequest.Id);
            }

            icmdIds.add(newMap.get(oldRequest.Id).IC_Meeting_Day__c);
            icmdIds.add(oldRequest.IC_Meeting_Day__c);
            //icmgIds.add(newMap.get(oldRequest.Id).IC_Meeting_Group__c);

            if (oldRequest.Pending_Approval__c == true) {
                //idToEmailRequest.put(oldRequest.Id, newMap.get(oldRequest.Id));
                changesMap.get('Pending_Approval__c').add(oldRequest.Id);
            }
        }
        System.debug('Meeting Day set: ' + changesMap.get('MeetingDayIdSet'));

        Map<String,IC_Meeting_Day_Offset__c> offsetMap = new Map<String,IC_Meeting_Day_Offset__c>();
        for (IC_Meeting_Day_Offset__c os : [
            SELECT Id, IC_Meeting_Day__c, IC_Meeting_Group__c, Hours__c, Minutes__c
            FROM IC_Meeting_Day_Offset__c
            WHERE IC_Meeting_Day__c IN :icmdIds
            ORDER BY CreatedDate ASC
        ]) {
            offsetMap.put(os.IC_Meeting_Day__c + '' + os.IC_Meeting_Group__c, os);
        }

        // Process Meeting Requests for update
        updateMeetingRequests(changesMap, offsetMap);
    }

    public void processMeetingRequests_Delete(List<IC_Meeting_Request__c> oldList) {
        System.debug('*** processMeetingRequests_Delete ***');
        Set<Id> icmdIds = new Set<Id>();
        //Set<Id> icmgIds = new Set<Id>();

        Map<String, Set<Id>> changesMap = new Map<String, Set<Id>>();
        changesMap.put('IC_Meeting_Day__c', new Set<Id>());
        changesMap.put('IC_Meeting_Group__c', new Set<Id>());
        changesMap.put('Time_Requested__c', new Set<Id>());
        changesMap.put('Pending_Approval__c', new Set<Id>());
        changesMap.put('MeetingDayIdSet', new Set<Id>());
        changesMap.put('NewIdSet', new Set<Id>());
        for (IC_Meeting_Request__c mr : oldList) {
            changesMap.get('IC_Meeting_Day__c').add(mr.IC_Meeting_Day__c);
            icmdIds.add(mr.IC_Meeting_Day__c);
            //icmgIds.add(mr.IC_Meeting_Group__c);
        }
        System.debug('Meeting Day set: ' + changesMap.get('IC_Meeting_Day__c'));

        Map<String,IC_Meeting_Day_Offset__c> offsetMap = new Map<String,IC_Meeting_Day_Offset__c>();
        for (IC_Meeting_Day_Offset__c os : [
            SELECT Id, IC_Meeting_Day__c, IC_Meeting_Group__c, Hours__c, Minutes__c
            FROM IC_Meeting_Day_Offset__c
            WHERE IC_Meeting_Day__c IN :icmdIds
            ORDER BY CreatedDate ASC
        ]) {
            offsetMap.put(os.IC_Meeting_Day__c + '' + os.IC_Meeting_Group__c, os);
        }

        updateMeetingRequests(changesMap, offsetMap);

        //generateEmailForDeletedRequests(oldList);
    }

    //=========
    // HELPERS
    //=========
    private void updateMeetingRequests(Map<String, Set<Id>> changesMap, Map<String,IC_Meeting_Day_Offset__c> offsetMap) {
        List<Notification_Creator.NotificationWrapper> notifications = new List<Notification_Creator.NotificationWrapper>();
        Map<Id,IC_Meeting_Request__c> idToEmailRequest = new Map<Id,IC_Meeting_Request__c>();
        List<IC_Meeting_Request__c> updateList = new List<IC_Meeting_Request__c>();
        Map<String,List<RequestWrapper>> requestMap = new Map<String,List<RequestWrapper>>();
        List<RequestWrapper> newRequestList = new List<RequestWrapper>();
        for (IC_Meeting_Request__c mr : [
            SELECT Id, Name, Time_Requested__c, Time_Requested_Reason__c, IC_Meeting_Group__c,IC_Meeting_Groups__c, Company__c,
                IC_Meeting_Group__r.Earliest_Start_Time__c, IC_Meeting_Group__r.Latest_End_Time__c, Project__c,
                Meeting_Date__c, Presenter_Ids__c, Other_Invitee_Ids__c, IC_Meeting_Group__r.Order__c, IC_Meeting_Group__r.Name,
                IC_Meeting_Day__c, IC_Meeting_Day__r.IC_Meeting_Date__c, CreatedById,
                Last_Time_Changed_Datetime__c, Pending_Approval__c, IC_Meeting_Day__r.Pending_Period_Start__c,
                IC_Meeting_Day__r.Pending_Period_End__c, IC_Meeting_Day__r.Force_Pending_Period__c, Canceled__c,
                Ad_Hoc_IC_Meeting__c
            FROM IC_Meeting_Request__c
            WHERE IC_Meeting_Day__c IN :changesMap.get('MeetingDayIdSet') OR Id IN :changesMap.get('NewIdSet')
            ORDER BY IC_Meeting_Group__r.Order__c ASC, Meeting_Date__c ASC NULLS LAST, LastModifiedDate ASC
        ]) {
            if (requestMap.get(mr.IC_Meeting_Day__c) == null)
                requestMap.put(mr.IC_Meeting_Day__c, new List<RequestWrapper>());

            RequestWrapper rw = new RequestWrapper(mr);
            rw.setMeetingDayOffset(offsetMap.get(mr.IC_Meeting_Day__c + '' + mr.IC_Meeting_Group__c));
            rw.setPendingStatus();
            rw.setValidForDailyBatch(true);

            if (changesMap.get('Pending_Approval__c').contains(mr.Id) || changesMap.get('Canceled__c').contains(mr.Id)) {
                idToEmailRequest.put(mr.Id, mr);
            }

            if (changesMap.get('NewIdSet').contains(mr.Id)) {
                System.debug('------ NEW ------ ' + mr.Id);
                if (mr.Canceled__c) {
                    System.debug('cancel');
                    if (mr.Last_Time_Changed_Datetime__c != null) {
                        mr.Last_Time_Changed_Datetime__c = null;
                        mr.Pending_Approval__c = false;
                        updateList.add(mr);

                        idToEmailRequest.put(mr.Id, mr);
                    }
                } else if (rw.isPending) {
                    System.debug('pending');
                    if (rw.pendingChanged) {
                        if (changesMap.get('IC_Meeting_Day__c').contains(mr.Id)) {
                            updateList.add(rw.request);
                        } else {
                            rw.pendingChanged = false;
                            rw.request.Pending_Approval__c = false;
                        }
                    }
                    idToEmailRequest.put(mr.Id, rw.request);
                } else {
                    if (rw.pendingChanged || changesMap.get('IC_Meeting_Day__c').contains(mr.Id)
                        || changesMap.get('IC_Meeting_Group__c').contains(mr.Id)) {
                        newRequestList.add(rw);
                    } else if (changesMap.get('MeetingDayIdSet').contains(mr.IC_Meeting_Day__c)) {
                        requestMap.get(mr.IC_Meeting_Day__c).add(rw);
                    }
                }
            } else {
                System.debug('****** RELATED ****** ' + mr.Id);
                if (!rw.isPending && !mr.Canceled__c) {
                    requestMap.get(mr.IC_Meeting_Day__c).add(rw);
                }
            }
        }
        for (RequestWrapper newRequest : newRequestList) {
            orderingMeetingRequests(newRequest, requestMap);
        }
        schedulingMeetingRequests(requestMap);

        for (String key : requestMap.keySet()) {
            for (RequestWrapper rw : requestMap.get(key)) {
                if (rw.meetingDateChanged || rw.pendingChanged) {
                    /*System.debug('===========================');
                    if (changesMap.get('IC_Meeting_Day__c').contains(rw.request.Id)) {
                        System.debug('ICMR icmrMeetingDayChanged: ' + rw.request.Name + ' '
                            + rw.request.Id + ' meetingDateChanged-' + rw.meetingDateChanged
                            + ' pendingChanged-' + rw.pendingChanged);
                    }
                    if (changesMap.get('NewIdSet').contains(rw.request.Id)) {
                        System.debug('ICMR newIdSet: ' + rw.request.Name + ' '
                            + rw.request.Id + ' meetingDateChanged-' + rw.meetingDateChanged
                            + ' pendingChanged-' + rw.pendingChanged);
                    }
                    */
                    updateList.add(rw.request);
                    idToEmailRequest.put(rw.request.Id, rw.request);
                }
            }
        }

        System.debug('Request list size: ' + updateList.size());
        update updateList;

        System.debug('Email List Size: '+ idToEmailRequest.size());
        for (IC_Meeting_Request__c icmr : idToEmailRequest.values()) {
            if (icmr.Canceled__c == true) {
                Notification_Creator.NotificationWrapper emailWrapper = new Notification_Creator.NotificationWrapper(icmr,'ICMR_Confirmation_Canceled');
                notifications.add(emailWrapper);
            } else if (EntitlementMapping_Helper.userUpdatedRecords.contains(icmr.Id)) {
                Notification_Creator.NotificationWrapper emailWrapper;
                if (icmr.Pending_Approval__c) {
                    emailWrapper = new Notification_Creator.NotificationWrapper(icmr, 'ICMR_Pending_Approval_update');
                } else {
                    emailWrapper = new Notification_Creator.NotificationWrapper(icmr, 'ICMR_Confirmation_Updated');
                }
                notifications.add(emailWrapper);
            } else {
                System.debug('Record modified by system, or user is not owner; skipping update email for: '+icmr.Id);
                System.debug('Request ID: ' + icmr.Id + ' - UI Updated Records: ' + EntitlementMapping_Helper.userUpdatedRecords);
            }
        }

        if(!notifications.isEmpty()) {
            Notification_Creator creator = new Notification_Creator();
            creator.processMeetingRequests(notifications, null);
        }
    }

    private void orderingMeetingRequests(RequestWrapper newRequest, Map<String,List<RequestWrapper>> requestMap) {
        if (newRequest.isPending) return;

        String key = newRequest.request.IC_Meeting_Day__c;
        requestMap.get(key).add(newRequest);
        for (Integer i = requestMap.get(key).size() - 2; i >= 0; i--) {
            RequestWrapper lowOrder = requestMap.get(key).get(i);
            if (lowOrder.order > newRequest.order) {
                requestMap.get(key).set(i + 1, lowOrder);
                requestMap.get(key).set(i, newRequest);
            } else {
                break;
            }
        }
    }

    private void schedulingMeetingRequests(Map<String,List<RequestWrapper>> requestMap) {
        system.debug('schedulingMeetingRequests: ' + requestMap);
        for (String key : requestMap.keySet()) {
            RequestWrapper lowOrder = null;
            for (RequestWrapper rw : requestMap.get(key)) {
                if (lowOrder == null) {
                    system.debug('list has no item: ' + rw.request.Name);
                    rw.setMeetingTime(null, 0);
                } else {
                    system.debug('list has items: ' + rw.request.Name);
                    rw.setMeetingTime(lowOrder.request.Meeting_Date__c, lowOrder.timeRequested);
                }
                lowOrder = rw;
            }
        }
    }

    //==========
    // WRAPPERS
    //==========
    public class RequestWrapper {
        private IC_Meeting_Request__c request {get; set;}
        private Decimal order {get; set;}
        private Integer timeRequested {get; set;}
        private Integer hourOffset {get; set;}
        private DateTime oldMeetingDate {get; set;}
        private DateTime baseMeetingDate {get; set;}
        private Boolean isPending {get; set;}
        private Boolean pendingChanged {get; set;}
        private Boolean validForDailyBatch {get; set;}
        private Boolean meetingDateChanged {get; set;}

        public RequestWrapper(IC_Meeting_Request__c mr) {
            hourOffset = 0;
            request = mr;
            order = mr.IC_Meeting_Group__r.Order__c;
            timeRequested = Integer.valueOf(mr.Time_Requested__c.replaceAll('\\D+', ''));
            oldMeetingDate = mr.Meeting_Date__c;
            isPending = mr.Pending_Approval__c;
            baseMeetingDate = generateMeetingDatetime(mr.IC_Meeting_Day__r.IC_Meeting_Date__c, mr.IC_Meeting_Group__r.Earliest_Start_Time__c);
            pendingChanged = false;
            validForDailyBatch = false;
            meetingDateChanged = false;
        }

        public void setMeetingDayOffset(IC_Meeting_Day_Offset__c os) {
            if (os != null)
                baseMeetingDate = baseMeetingDate.addHours(Integer.valueOf(os.Hours__c)).addMinutes(Integer.valueOf(os.Minutes__c));
        }

        public void setValidForDailyBatch(Boolean isValid) {
            validForDailyBatch = isValid;
        }

        public void setMeetingTime(Datetime dt, Integer minutes) {
            if (dt == null) {
                request.Meeting_Date__c = baseMeetingDate;
            } else {
                request.Meeting_Date__c = dt.addMinutes(minutes);
                if (request.Meeting_Date__c < baseMeetingDate) {
                    request.Meeting_Date__c = baseMeetingDate;
                }
            }

            if (request.Ad_Hoc_IC_Meeting__c) {
            	system.debug('request.Meeting_Date__c: ' + request.Meeting_Date__c);
                Date meetingWednesday = request.Meeting_Date__c.date().toStartOfWeek().addDays(3);
            	system.debug('meetingWednesday: ' + meetingWednesday);
                request.Meeting_Date__c = DateTime.newInstance(meetingWednesday.year(), meetingWednesday.month(), meetingWednesday.day());
            	system.debug('request.Meeting_Date__c: ' + request.Meeting_Date__c);
            }

            if (oldMeetingDate != request.Meeting_Date__c) {
                meetingDateChanged = true;
                if (validForDailyBatch) {
                    request.Last_Time_Changed_Datetime__c = Datetime.now();
                }
            }

            if ((oldMeetingDate != request.Meeting_Date__c) || (!isPending && pendingChanged)) {
                String timeFormat = 'h:mm aaa z';
                Datetime meetingDateGMT = Datetime.newInstance(request.Meeting_Date__c.date(), request.Meeting_Date__c.time());
                request.Meeting_Date_CT__c = meetingDateGMT.format(timeFormat, 'America/Chicago');
                request.Meeting_Date_ET__c = meetingDateGMT.format(timeFormat, 'America/New_York');
                request.Meeting_Date_PT__c = meetingDateGMT.format(timeFormat, 'America/Los_Angeles');
                request.Meeting_Date_HK__c = meetingDateGMT.format(timeFormat, 'Asia/Hong_Kong');
                request.Meeting_Date_GMT__c = meetingDateGMT.format(timeFormat, 'GMT');
                request.Email_Meeting_Date__c = meetingDateGMT.format('MMMMM d, yyyy', 'America/New_York');
            }
        }

        public Decimal getOrder() {
            return order;
        }

        public Integer getTimeRequested() {
            return timeRequested;
        }

        public IC_Meeting_Request__c getRequest() {
            return request;
        }

        private Datetime generateMeetingDatetime(Date d, Time t) {
            TimeZone nycTZ = TimeZone.getTimeZone('America/New_York');
            TimeZone gmtTZ = TimeZone.getTimeZone('GMT');

            Datetime result = Datetime.newInstanceGMT(d.year(),d.month(),d.day(),t.hour(),t.minute(),t.second());
            hourOffset = (gmtTZ.getOffset(result) - nycTZ.getOffset(result)) / 3600000;
            result = result.addHours(hourOffset);

            //System.debug(result);
            //System.debug(result.format('MMMMM d, yyyy  h:mm aaa z', 'America/New_York'));
            //System.debug(result.format('MMMMM d, yyyy  h:mm aaa z', 'GMT'));
            return result;
        }

        public void setPendingStatus(){
            isPending = (request.IC_Meeting_Day__r.Force_Pending_Period__c == true
                || request.IC_Meeting_Day__r.Pending_Period_Start__c == null
                || request.IC_Meeting_Day__r.Pending_Period_End__c == null
                || (System.now() < request.IC_Meeting_Day__r.Pending_Period_End__c && System.now() > request.IC_Meeting_Day__r.Pending_Period_Start__c)
                || request.Ad_Hoc_IC_Meeting__c
            );
            pendingChanged = request.Pending_Approval__c != isPending;
            request.Pending_Approval__c = isPending;

            if (isPending) {
                request.Meeting_Date_CT__c = '';
                request.Meeting_Date_ET__c = '';
                request.Meeting_Date_PT__c = '';
                request.Meeting_Date_HK__c = '';
                request.Meeting_Date_GMT__c = '';
                request.Email_Meeting_Date__c = '';
            }
        }
    }
}