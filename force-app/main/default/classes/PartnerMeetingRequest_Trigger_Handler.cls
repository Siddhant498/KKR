public without sharing class PartnerMeetingRequest_Trigger_Handler {
    //=========
    // CORE
    //=========
    public void processMeetingRequests_Insert(Map<Id,Partner_Meeting_Request__c> newMap) {
        System.debug('*** processMeetingRequests_Insert ***');
        List<IC_Meeting_Request_Team_Member__c> newMeetingMembers = new List<IC_Meeting_Request_Team_Member__c>();
        Set<Id> icMeetingDayIdSet = new Set<Id>();

        for (Partner_Meeting_Request__c mr : newMap.values()) {
            icMeetingDayIdSet.add(mr.Meeting_Day__c);
        }
        System.debug('Meeting Day set: ' + icMeetingDayIdSet);

        List<Partner_Meeting_Request__c> updateList = new List<Partner_Meeting_Request__c>();
        Map<String,List<RequestWrapper>> requestMap = new Map<String,List<RequestWrapper>>();
        List<RequestWrapper> newRequestList = new List<RequestWrapper>();
        for (Partner_Meeting_Request__c mr : [
                SELECT Id, 
                        Name, 
                        Partner_Meeting_Group__c, 
                        Partner_Meeting_Groups__c,
                        Company__c, 
                        Deal__c,
                        Meeting_Date__c, 
                        Presenter_Ids__c, 
                        Partner_Meeting_Group__r.Order__c, 
                        Partner_Meeting_Group__r.Name,
                        Partner_Meeting_Group__r.Pending_Period_Offset__c,
                        Meeting_Day__c, 
                        Meeting_Day__r.IC_Meeting_Date__c, 
                        CreatedById, 
                        Pending_Approval__c, 
                        Meeting_Day__r.Pending_Period_Start__c,
                        Meeting_Day__r.Pending_Period_End__c, 
                        Meeting_Day__r.Force_Pending_Period__c, 
                        Canceled__c
                FROM Partner_Meeting_Request__c
                WHERE Meeting_Day__c IN :icMeetingDayIdSet AND Pending_Approval__c = FALSE AND Canceled__c = FALSE
                ORDER BY Partner_Meeting_Group__r.Order__c ASC, Meeting_Date__c ASC NULLS LAST, CreatedDate ASC
        ]) {
            if (requestMap.get(mr.Meeting_Day__c) == null)
                requestMap.put(mr.Meeting_Day__c, new List<RequestWrapper>());

            RequestWrapper rw = new RequestWrapper(mr);
            //rw.setMeetingDayOffset(offsetMap.get(mr.IC_Meeting_Day__c + '' + mr.IC_Meeting_Group__c));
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
                //rw.setValidForDailyBatch(true);
                if (!rw.isPending) {
                    requestMap.get(mr.Meeting_Day__c).add(rw);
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
                    System.debug('Updated PMR: ' + rw.request.Name + ' ' + rw.request.meeting_date__c);
                }
            }
        }
        System.debug('Request list size: ' + updateList.size());
        update updateList;

        //Generate notification emails
        List<Notification_Creator.NotificationWrapper> notifications = new List<Notification_Creator.NotificationWrapper>();
        for (Partner_Meeting_Request__c pmr : updateList) {
            system.debug('newMap: ' + newMap);
            if (newMap.get(pmr.Id) != null) {
                system.debug('newMap.get(icmr.Id): ' + newMap.get(pmr.Id));
                String notificationType = pmr.Pending_Approval__c ? 'PMR_Confirmation_Pending' : 'PMR_Confirmation_New';
                notifications.add(new Notification_Creator.NotificationWrapper(pmr, notificationType));
            }
        }
        if (!notifications.isEmpty()) {
            Notification_Creator creator = new Notification_Creator();
            creator.processMeetingRequests(notifications, null);
        }
    }

    public void processMeetingRequests_Update(List<Partner_Meeting_Request__c> oldList, Map<Id,Partner_Meeting_Request__c> newMap) {
        System.debug('*** processMeetingRequests_Update ***');
        Set<Id> icmdIds = new Set<Id>();

        Map<String, Set<Id>> changesMap = new Map<String, Set<Id>>();
        changesMap.put('Meeting_Day__c', new Set<Id>());
        changesMap.put('Partner_Meeting_Group__c', new Set<Id>());
        changesMap.put('Presenter_Ids__c', new Set<Id>());
        changesMap.put('Pending_Approval__c', new Set<Id>());
        changesMap.put('Canceled__c', new Set<Id>());
        changesMap.put('Comments__c', new Set<Id>());
        changesMap.put('MeetingDayIdSet', new Set<Id>());
        changesMap.put('NewIdSet', newMap.keySet());
        // Processing requests for updates
        for (Partner_Meeting_Request__c oldRequest : oldList) {
            if (oldRequest.Meeting_Day__c != newMap.get(oldRequest.Id).Meeting_Day__c) {
                changesMap.get('MeetingDayIdSet').add(oldRequest.Meeting_Day__c);
                changesMap.get('MeetingDayIdSet').add(newMap.get(oldRequest.Id).Meeting_Day__c);
                changesMap.get('Meeting_Day__c').add(oldRequest.Id);
            } else if (oldRequest.Partner_Meeting_Group__c != newMap.get(oldRequest.Id).Partner_Meeting_Group__c) {
                changesMap.get('MeetingDayIdSet').add(oldRequest.Meeting_Day__c);
                changesMap.get('Partner_Meeting_Group__c').add(oldRequest.Id);
            } else if (oldRequest.Presenter_Ids__c != newMap.get(oldRequest.Id).Presenter_Ids__c) {
                changesMap.get('MeetingDayIdSet').add(oldRequest.Meeting_Day__c);
                changesMap.get('Presenter_Ids__c').add(oldRequest.Id);
            } else if (oldRequest.Comments__c != newMap.get(oldRequest.Id).Comments__c) {
                changesMap.get('MeetingDayIdSet').add(oldRequest.Meeting_Day__c);
                changesMap.get('Comments__c').add(oldRequest.Id);
            } else if (oldRequest.Canceled__c != newMap.get(oldRequest.Id).Canceled__c) {
                changesMap.get('MeetingDayIdSet').add(newMap.get(oldRequest.Id).Meeting_Day__c);
                changesMap.get('Canceled__c').add(oldRequest.Id);
            }

            icmdIds.add(newMap.get(oldRequest.Id).Meeting_Day__c);
            icmdIds.add(oldRequest.Meeting_Day__c);

            if (oldRequest.Pending_Approval__c == true) {
                //idToEmailRequest.put(oldRequest.Id, newMap.get(oldRequest.Id));
                changesMap.get('Pending_Approval__c').add(oldRequest.Id);
            }
        }
        System.debug('Meeting Day set: ' + changesMap.get('MeetingDayIdSet'));

        // Process Meeting Requests for update
        updateMeetingRequests(changesMap);
    }

    public void processMeetingRequests_Delete(List<Partner_Meeting_Request__c> oldList) {
        System.debug('*** processMeetingRequests_Delete ***');
        Set<Id> icmdIds = new Set<Id>();

        Map<String, Set<Id>> changesMap = new Map<String, Set<Id>>();
        changesMap.put('Meeting_Day__c', new Set<Id>());
        changesMap.put('Partner_Meeting_Group__c', new Set<Id>());
        changesMap.put('Pending_Approval__c', new Set<Id>());
        changesMap.put('MeetingDayIdSet', new Set<Id>());
        changesMap.put('NewIdSet', new Set<Id>());
        for (Partner_Meeting_Request__c mr : oldList) {
            changesMap.get('Meeting_Day__c').add(mr.Meeting_Day__c);
            icmdIds.add(mr.Meeting_Day__c);
        }
        System.debug('Meeting Day set: ' + changesMap.get('Meeting_Day__c'));

        updateMeetingRequests(changesMap);
    }

    //=========
    // HELPERS
    //=========
    private void updateMeetingRequests(Map<String, Set<Id>> changesMap) {
        List<Notification_Creator.NotificationWrapper> notifications = new List<Notification_Creator.NotificationWrapper>();
        Map<Id,Partner_Meeting_Request__c> idToEmailRequest = new Map<Id,Partner_Meeting_Request__c>();
        List<Partner_Meeting_Request__c> updateList = new List<Partner_Meeting_Request__c>();
        Map<String,List<RequestWrapper>> requestMap = new Map<String,List<RequestWrapper>>();
        List<RequestWrapper> newRequestList = new List<RequestWrapper>();
        System.debug(changesMap.get('MeetingDayIdSet'));
        System.debug(changesMap.get('NewIdSet'));
        for (Partner_Meeting_Request__c mr : [
                SELECT Id, 
                        Name, 
                        Partner_Meeting_Group__c,
                        Partner_Meeting_Groups__c, 
                        Company__c, 
                        Deal__c,
                        Meeting_Date__c, 
                        Presenter_Ids__c,  
                        Partner_Meeting_Group__r.Order__c, 
                        Partner_Meeting_Group__r.Name,
                        Meeting_Day__c, 
                        Meeting_Day__r.IC_Meeting_Date__c, 
                        CreatedById, 
                        Pending_Approval__c, 
                        Meeting_Day__r.Pending_Period_Start__c,
                        Meeting_Day__r.Pending_Period_End__c, 
                        Meeting_Day__r.Force_Pending_Period__c, 
                        Canceled__c,
                        Partner_Meeting_Group__r.Pending_Period_Offset__c
                FROM Partner_Meeting_Request__c
                WHERE Meeting_Day__c IN :changesMap.get('MeetingDayIdSet') OR Id IN :changesMap.get('NewIdSet')
                ORDER BY Partner_Meeting_Group__r.Order__c ASC, Meeting_Date__c ASC NULLS LAST, LastModifiedDate ASC
        ]) {
            if (requestMap.get(mr.Meeting_Day__c) == null)
                requestMap.put(mr.Meeting_Day__c, new List<RequestWrapper>());

            RequestWrapper rw = new RequestWrapper(mr);
            rw.setPendingStatus();

            if (changesMap.get('Pending_Approval__c').contains(mr.Id) || changesMap.get('Canceled__c').contains(mr.Id)) {
                idToEmailRequest.put(mr.Id, mr);
            }

            if (changesMap.get('NewIdSet').contains(mr.Id)) {
                System.debug('------ NEW ------ ' + mr.Id);
                if (mr.Canceled__c) {
                    System.debug('cancel');
                    updateList.add(mr);

                    idToEmailRequest.put(mr.Id, mr);
                } else if (rw.isPending) {
                    System.debug('pending');
                    if (rw.pendingChanged) {
                        //if (changesMap.get('Meeting_Day__c').contains(mr.Id)) {
                            updateList.add(rw.request);
                        //} else {
                            //rw.pendingChanged = false;
                            //rw.request.Pending_Approval__c = false;
                        //}
                    }
                    idToEmailRequest.put(mr.Id, rw.request);
                } else {
                    if (rw.pendingChanged
                            || changesMap.get('Meeting_Day__c').contains(mr.Id)
                            || changesMap.get('Partner_Meeting_Group__c').contains(mr.Id)
                            || changesMap.get('Presenter_Ids__c').contains(mr.Id)
                            || changesMap.get('Comments__c').contains(mr.Id)) {
                        newRequestList.add(rw);
                        idToEmailRequest.put(rw.request.Id, rw.request);
                    } else if (changesMap.get('MeetingDayIdSet').contains(mr.Meeting_Day__c)) {
                        requestMap.get(mr.Meeting_Day__c).add(rw);
                    }
                }
            } else if (!rw.isPending && !mr.Canceled__c) {
                System.debug('****** RELATED ****** ' + mr.Id);
                requestMap.get(mr.Meeting_Day__c).add(rw);
            }
        }
        for (RequestWrapper newRequest : newRequestList) {
            orderingMeetingRequests(newRequest, requestMap);
        }
        schedulingMeetingRequests(requestMap);

        for (String key : requestMap.keySet()) {
            for (RequestWrapper rw : requestMap.get(key)) {
                if (rw.meetingDateChanged || rw.pendingChanged) {
                    updateList.add(rw.request);
                    idToEmailRequest.put(rw.request.Id, rw.request);
                }
            }
        }

        System.debug('Request list size: ' + updateList.size());
        update updateList;

        System.debug('Email List Size: '+ idToEmailRequest.size());
        for (Partner_Meeting_Request__c pmr : idToEmailRequest.values()) {
            if (pmr.Canceled__c == true) {
                notifications.add(new Notification_Creator.NotificationWrapper(pmr,'PMR_Confirmation_Canceled'));
            } else if (EntitlementMapping_Helper.userUpdatedRecords.contains(pmr.Id)) {
                Notification_Creator.NotificationWrapper emailWrapper;
                if (pmr.Pending_Approval__c) {
                    emailWrapper = new Notification_Creator.NotificationWrapper(pmr, 'PMR_Pending_Approval_update');
                } else {
                    emailWrapper = new Notification_Creator.NotificationWrapper(pmr, 'PMR_Confirmation_Updated');
                }
                notifications.add(emailWrapper);
            } else {
                System.debug('Record modified by system, or user is not owner; skipping update email for: '+pmr.Id);
                System.debug('Request ID: ' + pmr.Id + ' - UI Updated Records: ' + EntitlementMapping_Helper.userUpdatedRecords);
            }
        }

        if(!notifications.isEmpty()) {
            Notification_Creator creator = new Notification_Creator();
            creator.processMeetingRequests(notifications, null);
        }
    }

    private void orderingMeetingRequests(RequestWrapper newRequest, Map<String,List<RequestWrapper>> requestMap) {
        if (newRequest.isPending) return;

        String key = newRequest.request.Meeting_Day__c;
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
        for (String key : requestMap.keySet()) {
            //RequestWrapper lowOrder = null;
            for (RequestWrapper rw : requestMap.get(key)) {
                rw.setMeetingDate();
                /*if (lowOrder == null) {
                    system.debug('list has no item: ' + rw.request.Name);
                    rw.setMeetingDate(null);
                } else {
                    system.debug('list has items: ' + rw.request.Name);
                    rw.setMeetingDate(lowOrder.request.Meeting_Date__c);
                }
                lowOrder = rw;*/
            }
        }
    }

    //==========
    // WRAPPERS
    //==========
    public class RequestWrapper {
        private Partner_Meeting_Request__c request {get; set;}
        private Decimal order {get; set;}
        private DateTime oldMeetingDate {get; set;}
        private DateTime baseMeetingDate {get; set;}
        private Boolean isPending {get; set;}
        private Boolean pendingChanged {get; set;}
        private Boolean meetingDateChanged {get; set;}

        public RequestWrapper(Partner_Meeting_Request__c mr) {
            request = mr;
            order = mr.Partner_Meeting_Group__r.Order__c;
            oldMeetingDate = mr.Meeting_Date__c;
            isPending = mr.Pending_Approval__c;
            baseMeetingDate = mr.Meeting_Day__r.IC_Meeting_Date__c;
            pendingChanged = false;
            meetingDateChanged = false;
        }

        public void setMeetingDate() {
            /*if (dt == null) {
                request.Meeting_Date__c = baseMeetingDate;
            } else {*/
                //request.Meeting_Date__c = dt;
            //if (request.Meeting_Date__c < baseMeetingDate) {
                request.Meeting_Date__c = baseMeetingDate;
            //}
            //}

            if (oldMeetingDate != request.Meeting_Date__c) {
                meetingDateChanged = true;
            }
        }

        public Decimal getOrder() {
            return order;
        }

        public Partner_Meeting_Request__c getRequest() {
            return request;
        }

        public void setPendingStatus(){
            DateTime PeriodStart = request.Meeting_Day__r.Pending_Period_Start__c;
            if (PeriodStart != NULL && request.Partner_Meeting_Group__r.Pending_Period_Offset__c != NULL) {
                PeriodStart = PeriodStart.addDays(Integer.valueOf(request.Partner_Meeting_Group__r.Pending_Period_Offset__c));
            }
            DateTime PeriodEnd = request.Meeting_Day__r.Pending_Period_End__c;
            if (PeriodEnd != NULL && request.Partner_Meeting_Group__r.Pending_Period_Offset__c != NULL) {
                PeriodEnd = PeriodEnd.addDays(Integer.valueOf(request.Partner_Meeting_Group__r.Pending_Period_Offset__c));
            }
            isPending = (request.Meeting_Day__r.Force_Pending_Period__c == true
                    || request.Meeting_Day__r.Pending_Period_Start__c == null
                    || request.Meeting_Day__r.Pending_Period_End__c == null
                    || (System.now() < PeriodEnd && System.now() > PeriodStart)
            );
            pendingChanged = request.Pending_Approval__c != isPending;
            request.Pending_Approval__c = isPending;
        }
    }
}