public with sharing class LEX_ICMeetingRequest_REE_Ctrl {
    @AuraEnabled
    public static Map<String,String> initialize(Map<String,String> params) {
        String recordId = params.get('recordId');
        if (String.isNotBlank(params.get('dealForeignId'))) {
            CT_PE__Project__c deal = [SELECT Id, Name FROM CT_PE__Project__c WHERE Name = :params.get('dealForeignId') LIMIT 1];
            recordId = deal.Id;
            System.debug('QQQQQQ');
        }
        System.debug('RRRRRRRR');
        String sObjName = CT_UI.Common_Schema.getObjectNameFromId(recordId);
        System.debug(sObjName + ' Id: ' + recordId);

        Map<String,String> response = new Map<String,String>();
        String dealId = recordId;
        // Initialize IC_Meeting_Request__c
        IC_Meeting_Request__c meetingRequest = null;
        Set<String> selectedIds = new Set<String>();
        Set<String> selectedOtherIds = new Set<String>();
        Set<String> selectedICGroups = new Set<String>();
        
        //Set<Id> existingMeetingDays = new Set<Id>();
        if (sObjName.equalsIgnoreCase('IC_Meeting_Request__c')) {
            meetingRequest = [
                    SELECT Id, Name, Project__c, IC_Meeting_Day__c, Comments__c, IC_Meeting_Group__c, IC_Meeting_Groups__c, Equity_Check_Size__c, Requested_DD_Budget__c,
                            Time_Requested__c, Time_Requested_Reason__c, Presenter_Ids__c, Other_Invitee_Ids__c, External_Attendee_Names_Titles__c, Country_Sub_Committee__c, Include_GA_Colleagues__c,
                            Time_Restrictions_for_External_Attendee__c, Number_of_External_Attendees__c, Ad_Hoc_IC_Meeting__c, Project__r.GICS_Id__c, Project__r.GICS_Name__c, Project__r.CT_PE__Account__c
                    FROM IC_Meeting_Request__c WHERE Id = :recordId
            ];
            System.debug(recordId);
            for (String presenterId : meetingRequest.Presenter_Ids__c.split('\\;')) {
                selectedIds.add(presenterId);
            }
            if (meetingRequest.Other_Invitee_Ids__c != null) {
                for (String inviteeId : meetingRequest.Other_Invitee_Ids__c.split('\\;')) {
                    selectedOtherIds.add(inviteeId);
                }
            }
            for (String icGroup : (meetingRequest.IC_Meeting_Groups__c + '').split('\\,')) {
                selectedICGroups.add(icGroup.trim());
            }
            dealId = meetingRequest.Project__c;
            //existingMeetingDays.add(meetingRequest.IC_Meeting_Day__c);
        }
        System.debug(selectedICGroups);
        System.debug(meetingRequest);
        if (meetingRequest != null) {
            response.put('adhoc', JSON.serialize(String.valueOf(meetingRequest.Ad_Hoc_Ic_Meeting__c)));
            response.put('gaCheckbox', JSON.serialize(String.valueOf(meetingRequest.Include_GA_Colleagues__c)));
            CT_PE__Project__c thisProject = [SELECT ID, GICS_Id__c, GICS_Name__c, CT_PE__Account__r.GICS_Id__c, CT_PE__Account__r.GICS_Name__c, Industry_Team__c FROM CT_PE__Project__c WHERE ID =: meetingRequest.Project__c LIMIT 1];
            response.put('Industry', thisProject.Industry_Team__c); 
            if (meetingRequest.Project__r.GICS_Id__c != NULL) {
                System.debug('DOS');
                CT_PE__XN_Option__c thisOption = [select Id , Name, CT_PE__External_Id__c, CT_PE__Display_Label__c from CT_PE__XN_Option__c WHERE CT_PE__External_Id__c =: meetingRequest.Project__r.GICS_Id__c LIMIT 1];
                response.put('GICS_Id__c', thisOption.ID);
                response.put('GICSName', thisOption.CT_PE__Display_Label__c);
            } else {
                if (meetingRequest.Project__r.CT_PE__Account__c != NULL) {
                    System.debug('TRES');
                    Account thisAccount = [SELECT ID, GICS_Id__c, GICS_Name__c FROM Account WHERE ID =: meetingRequest.Project__r.CT_PE__Account__c];
                    if (thisAccount.GICS_Id__c != NULL) {
                        System.debug('QUATRO');
                        CT_PE__XN_Option__c thisOption = [select Id , Name, CT_PE__External_Id__c, CT_PE__Display_Label__c from CT_PE__XN_Option__c WHERE CT_PE__External_Id__c =: thisAccount.GICS_Id__c LIMIT 1];
                        response.put('GICS_Id__c', thisOption.ID);
                        response.put('GICSName', thisOption.CT_PE__Display_Label__c);
                    } else {
                        System.debug('CINCO');
                        response.put('GICS_Id__c', '');
                        response.put('GICSName', '');                        
                    }
                }
            }
        } else {
            System.debug('SIES');
            response.put('adhoc', JSON.serialize('false'));
            response.put('gaCheckbox', JSON.serialize('false'));
            CT_PE__Project__c Project = [SELECT Id, GICS_Id__c, GICS_Name__c, CT_PE__Account__c, Industry_Team__c
            FROM CT_PE__Project__c WHERE Id = :recordId];
            response.put('Industry', Project.Industry_Team__c);
            if (Project.GICS_Id__c != NULL) {
                System.debug('DOS');
                CT_PE__XN_Option__c thisOption = [select Id , Name, CT_PE__External_Id__c, CT_PE__Display_Label__c from CT_PE__XN_Option__c WHERE CT_PE__External_Id__c =: Project.GICS_Id__c LIMIT 1];
                response.put('GICS_Id__c', thisOption.ID);
                response.put('GICSName', thisOption.CT_PE__Display_Label__c);
            } else {
                if (Project.CT_PE__Account__c != NULL) {
                    System.debug('TRES');
                    Account thisAccount = [SELECT ID, GICS_Id__c, GICS_Name__c FROM Account WHERE ID =: Project.CT_PE__Account__c];
                    if (String.isNotBlank(thisAccount.GICS_Id__c)) {
                        System.debug('QUATRO');
                        List<CT_PE__XN_Option__c> thisOption = [select Id , Name, CT_PE__External_Id__c, CT_PE__Display_Label__c from CT_PE__XN_Option__c WHERE CT_PE__External_Id__c =: thisAccount.GICS_Id__c LIMIT 1];
                        if (thisOption.size() > 0) {
                            response.put('GICS_Id__c', thisOption.get(0).ID);
                            response.put('GICSName', thisOption.get(0).CT_PE__Display_Label__c);
                        }
                    } else {
                        System.debug('CINCO');
                        response.put('GICS_Id__c', '');
                        response.put('GICSName', '');                        
                    }
                }
            }
        }

        System.debug(response);

        //Initialize GA Contacts
        // List<Contact> gaContacts = [SELECT Id, Name FROM Contact WHERE GA_IC_Meeting_Invitee__c = True];
        // System.debug('Contact is ' + gaContacts);
        // response.put('gaContacts', JSON.serialize(gaContacts));
        // Initialize GA Contacts using the utility method
        List<Contact> gaContacts = ContactUtility.initializeGAContacts();
        response.put('gaContacts', JSON.serialize(gaContacts));
    

        // Initialize Time Requested pickist values
        List<PicklistEntryWrapper> timeRequestedOptions = new List<PicklistEntryWrapper>();
        Schema.DescribeFieldResult fieldResult = IC_Meeting_Request__c.Time_Requested__c.getDescribe();
        for(Schema.PicklistEntry f : fieldResult.getPicklistValues()) {
            timeRequestedOptions.add(new PicklistEntryWrapper(f));
            System.debug(f.getLabel());
        }
        response.put('timeRequestedOptions', JSON.serialize(timeRequestedOptions));
        
        // Initialize Time Requested pickist values
        List<PicklistEntryWrapper> countrySubCommitteeOptions = new List<PicklistEntryWrapper>();
        Schema.DescribeFieldResult cSOfieldResult = IC_Meeting_Request__c.Country_Sub_Committee__c.getDescribe();
        for(Schema.PicklistEntry c : cSOfieldResult.getPicklistValues()) {
            countrySubCommitteeOptions.add(new PicklistEntryWrapper(c));
            System.debug(c.getLabel());
        }
        System.debug('TEST '+countrySubCommitteeOptions);
        response.put('countrySubCommitteeOptions', JSON.serialize(countrySubCommitteeOptions));

        // Initialize Deal Team Member wrappers
        List<String> dtmIds = new List<String>();
        List<PresenterWrapper> selectedResults = new List<PresenterWrapper>();
        List<PresenterWrapper> selectedResultsOther = new List<PresenterWrapper>();
        List<PresenterWrapper> dealTeamMembers = new List<PresenterWrapper>();
        for (CT_PE__Project_Team_Member__c dtm : [
                SELECT Id, Name, CT_PE__Team_Member__r.Name, CT_PE__Team_Member__r.Title, CT_PE__Team_Member__r.Initials__c,
                        CT_PE__Team_Member__r.Report_Sort__c, CT_PE__Team_Member__c
                FROM CT_PE__Project_Team_Member__c WHERE CT_PE__Project__c = :dealId
        ]) {
            PresenterWrapper pw = new PresenterWrapper();
            pw.presenterName = dtm.CT_PE__Team_Member__r.Name;
            pw.presenterId = dtm.CT_PE__Team_Member__c;
            //pw.title = dtm.CT_PE__Team_Member__r.Title;
            pw.attributeName = 'dealTeamMembers';
            pw.presenterContact = new Contact(Id=dtm.CT_PE__Team_Member__c, Title=dtm.CT_PE__Team_Member__r.Title, Initials__c=dtm.CT_PE__Team_Member__r.Initials__c, Report_Sort__c=dtm.CT_PE__Team_Member__r.Report_Sort__c);
            pw.setReportSort();
            if (selectedIds.remove(dtm.CT_PE__Team_Member__c) || !sObjName.equalsIgnoreCase('IC_Meeting_Request__c')) {
                pw.selected = true;
                selectedResults.add(pw);
            } else {
                dealTeamMembers.add(pw);
            }
            dtmIds.add(dtm.CT_PE__Team_Member__c);
        }
        response.put('dtmIdsJSON', JSON.serialize(dtmIds)); System.debug(dtmIds);
        response.put('dealTeamMembers', JSON.serialize(orderPresenters(dealTeamMembers))); System.debug(dealTeamMembers);

        // Initialize Meeting Groups
        String topDayGroup = null;
        System.debug(selectedICGroups);
        List<MeetingGroupWrapper> meetingGroups = new List<MeetingGroupWrapper>();
        for (IC_Meeting_Group__c icmg : [
                SELECT Id, Name, Order__c, Default_Day_Group__c
                FROM IC_Meeting_Group__c
                where Hide_From_Page__c = false and Group_Categories__c = 'Real Estate'
                ORDER BY Order__c
        ]) {
            MeetingGroupWrapper mgw = new MeetingGroupWrapper(icmg);
            mgw.selected = selectedICGroups.remove(icmg.Name);
            System.debug(mgw.selected);
            meetingGroups.add(mgw);
            

            if (mgw.selected) {
                if (String.isBlank(topDayGroup)) {
                    topDayGroup = icmg.Default_Day_Group__c;
                }
            }
        }
        System.debug(meetingGroups);
        if (meetingRequest != null && meetingRequest.Ad_Hoc_Ic_Meeting__c) {
            topDayGroup = 'Group 2';
        }
		System.debug(meetingGroups);
        response.put('meetingGroups', JSON.serialize(meetingGroups)); System.debug(meetingGroups);
        
        
        
        // Initialize Meeting Days
        List<MeetingDayWrapper> meetingDays = new List<MeetingDayWrapper>();           
        for (IC_Meeting_Day__c icmd : [
                SELECT Id, Name, IC_Meeting_Date__c, Day_Group__c
                FROM IC_Meeting_Day__c WHERE (IC_Meeting_Date__c > TODAY
                OR IC_Meeting_Date__c = THIS_WEEK) AND Day_Group__c != 'Group 2'
                ORDER BY IC_Meeting_Date__c ASC LIMIT 10
        ]) {
            system.debug('icmd: ' + icmd);
            //system.debug(meetingRequest.Ad_Hoc_Ic_Meeting__c);
            MeetingDayWrapper mdw;
            if (meetingRequest != null && meetingRequest.Ad_Hoc_Ic_Meeting__c)
                mdw = new MeetingDayWrapper(icmd, icmd.Day_Group__c == 'Group 2');
            else if (icmd.IC_Meeting_Date__c > System.today()) {
                mdw = new MeetingDayWrapper(icmd, String.isNotBlank(topDayGroup) && (icmd.Day_Group__c + '').contains(topDayGroup));
            } else {
                mdw = new MeetingDayWrapper(icmd, false);
            }
            system.debug('mdw: ' + mdw);
            meetingDays.add(mdw);
            system.debug(meetingDays);
        }
        response.put('meetingDays', JSON.serialize(meetingDays)); System.debug(meetingDays);

        if (meetingRequest == null) {
            meetingRequest = new IC_Meeting_Request__c(
                    Time_Restrictions_for_External_Attendee__c = '',
                    Number_of_External_Attendees__c = 0,
                    Comments__c = '',
                	Equity_Check_Size__c = 0, 
                	Requested_DD_Budget__c = 0,
                    IC_Meeting_Group__c = null,
                    IC_Meeting_Groups__c = null,
                    Project__c = dealId,
                    IC_Meeting_Day__c = null,
                    Time_Requested__c = '30 Minutes',
                    Time_Requested_Reason__c = '',
                    Presenter_Ids__c = '',
                    Other_Invitee_Ids__c = ''
            );
        }
        response.put('meetingRequest', JSON.serialize(meetingRequest)); System.debug(meetingRequest);

        List<PresenterWrapper> searchResults = new List<PresenterWrapper>();
        if (!selectedIds.isEmpty() || !selectedOtherIds.isEmpty()) {
            for (Contact internalContact : [SELECT Id, Name, Title, Initials__c, Report_Sort__c FROM Contact WHERE Id IN :selectedIds or Id IN :selectedOtherIds]) {
                PresenterWrapper pw = new PresenterWrapper();
                pw.presenterName = internalContact.Name;
                pw.presenterId = internalContact.Id;
                pw.title = internalContact.Title;
                pw.selected = true;
                pw.attributeName = 'filteredResults';
                pw.presenterContact = internalContact;
                pw.setReportSort();
                if (selectedIds.contains(internalContact.Id)) {
                    selectedResults.add(pw);
                } else if (selectedOtherIds.contains(internalContact.Id)) {
                    selectedResultsOther.add(pw);
                }
            }
        }
        

        response.put('selectedResults', JSON.serialize(orderPresenters(selectedResults))); System.debug(selectedResults);
        response.put('selectedResultsOther', JSON.serialize(orderPresenters(selectedResultsOther))); System.debug(selectedResultsOther);
        response.put('searchResults', JSON.serialize(searchResults)); System.debug(searchResults);
        response.put('sObjName', sObjName); System.debug(sObjName);

        return response;
    }


    @AuraEnabled
    public static Map<String,String> saveMeetingRequest(Map<String,String> params) {
        Map<String,String> response = new Map<String,String>();
        Savepoint sp = Database.setSavepoint();
        try {
            IC_Meeting_Request__c newRequest = (IC_Meeting_Request__c)JSON.deserialize(params.get('meetingRequestJSON'), IC_Meeting_Request__c.class);
            List<MeetingGroupWrapper> meetingGroups = (List<MeetingGroupWrapper>)JSON.deserialize(params.get('meetingGroupsJSON'), List<MeetingGroupWrapper>.class);

            Boolean adhoc = false;
            if (params.get('adhoc') != null)
                adhoc = Boolean.valueOf(params.get('adhoc'));

            List<String> icmgNames = new List<String>();
            //newRequest.IC_Meeting_Group__c = null;
            for (MeetingGroupWrapper mgw : meetingGroups) {
                if (mgw.selected) {
                    /*if (String.isBlank(newRequest.IC_Meeting_Group__c)) {
                        newRequest.IC_Meeting_Group__c = mgw.icmg.Id;
                    }*/
                    icmgNames.add(mgw.icmg.Name);
                }
            }
            newRequest.IC_Meeting_Groups__c = String.join(icmgNames, ', ');
            newRequest.Ad_Hoc_IC_Meeting__c = adhoc;

            Set<String> selectedIds = new Set<String>();
            Set<String> selectedOtherIds = new Set<String>();
            List<String> selectedPresenterNames = new List<String>();
            List<String> selectedOtherNames = new List<String>();
            List<PresenterWrapper> selectedResults = orderPresenters((List<PresenterWrapper>)JSON.deserialize(params.get('selectedResultsJSON'), List<PresenterWrapper>.class));
            List<PresenterWrapper> selectedResultsOther = orderPresenters((List<PresenterWrapper>)JSON.deserialize(params.get('selectedResultsOtherJSON'), List<PresenterWrapper>.class));
            for (PresenterWrapper pw : selectedResults) {
                selectedIds.add(pw.presenterId);
                selectedPresenterNames.add(pw.presenterName);
            }
            for (PresenterWrapper pw : selectedResultsOther) {
                selectedOtherIds.add(pw.presenterId);
                selectedOtherNames.add(pw.presenterName);
            }
            selectedResults = null;
            selectedResultsOther = null;

            List<String> contactIds = new List<String>();
            contactIds.addAll(selectedIds);
            newRequest.Presenter_Ids__c = String.join(contactIds,';');
            newRequest.Presenter_Names__c = String.join(selectedPresenterNames, ', ');

            List<String> otherContactIds = new List<String>();
            otherContactIds.addAll(selectedOtherIds);
            newRequest.Other_Invitee_Ids__c = String.join(otherContactIds,';');
            newRequest.Other_Invitee_Names__c = String.join(selectedOtherNames, ', ');
            System.debug(newRequest);
            Database.SaveResult result;
            if (String.isEmpty(newRequest.Id)) {
                result = CT_UI.Common_Database.secureInsert2(newRequest);
            } else {
                EntitlementMapping_Helper.userUpdatedRecords.add(newRequest.Id);
                system.debug('Record updated from UI: '+newRequest.Id);
                result = CT_UI.Common_Database.secureUpdate2(newRequest);
            }
            String TagID = params.get('currentTags');
            TagID = TagID.substringBetween('[\"','\"]');
            
            if (TagID != NULL) {
                CT_PE__XN_Option__c thisOption = [select Id , Name, CT_PE__External_Id__c, CT_PE__Display_Label__c from CT_PE__XN_Option__c WHERE ID =: TagID LIMIT 1];
                System.debug(thisOption);
                ID requestID = result.getId();
                System.debug(requestID);
                IC_Meeting_Request__c thisRequest  = [select Project__c from IC_Meeting_Request__c WHERE ID =:requestID LIMIT 1];
                System.debug(thisRequest);
                CT_PE__Project__c thisProject = new CT_PE__Project__c();
                thisProject.ID = thisRequest.Project__c;
                thisProject.GICS_Id__c = thisOption.CT_PE__External_Id__c;
                thisProject.GICS_Name__c = thisOption.CT_PE__Display_Label__c;
                update thisProject;
            } else {
                ID requestID = result.getId();
                System.debug(requestID);
                IC_Meeting_Request__c thisRequest  = [select Project__c from IC_Meeting_Request__c WHERE ID =:requestID LIMIT 1];
                System.debug(thisRequest);
                CT_PE__Project__c thisProject = new CT_PE__Project__c();
                thisProject.ID = thisRequest.Project__c;
                thisProject.GICS_Id__c = '';
                thisProject.GICS_Name__c = '';
                update thisProject;
            }

            if (result.isSuccess()) {
                response.put('success', 'Your meeting request has been saved successfully.');
            } else {
                if(result.getErrors()[0].getMessage().contains('FIELD_CUSTOM_VALIDATION_EXCEPTION')) {
                    String errorString = result.getErrors()[0].getMessage();
                    errorString = errorString.subStringAfter('FIELD_CUSTOM_VALIDATION_EXCEPTION,');
                    errorString = errorString.substringBefore(':');
                    response.put('error', 'Error on Save: ' + errorString);
                } else {
                    response.put('error', result.getErrors()[0].getMessage());
                }
            }
        } catch (Exception e) {
            Database.rollback(sp);
            System.debug(e.getStackTraceString());
            String errorMsg = e.getMessage();
            if(errorMsg.contains('FIELD_CUSTOM_VALIDATION_EXCEPTION')) {
                errorMsg = errorMsg.subStringAfter('FIELD_CUSTOM_VALIDATION_EXCEPTION,');
                errorMsg = errorMsg.substringBefore(':');
                response.put('error', 'Error on Save: ' + errorMsg);
            } else {
                response.put('error', errorMsg);
            }
        }
        System.debug(response);
        return response;
    }

    @AuraEnabled
    public static Map<String,String> getInternalContacts(Map<String,String> params) {
        Map<String,String> response = new Map<String,String>();
        // Deal Team Member Ids
        List<String> dtmIds = (List<String>)JSON.deserialize(params.get('dtmIdsJSON'), List<String>.class);
        // Selected Ids from both deal team members and internal contacts
        List<String> selectedIds = (List<String>)JSON.deserialize(params.get('selectedIdsJSON'), List<String>.class);
        Set<String> ignoreIdSet = new Set<String>();
        ignoreIdSet.addAll(dtmIds);
        ignoreIdSet.addAll(selectedIds);
        System.debug('Ignore Id Set: ' + ignoreIdSet);
        dtmIds = null; selectedIds = null;

        List<String> searchKeysClause = new List<String>();

        searchKeysClause.add('Name LIKE \'%' + params.get('searchValue') + '%\'');

        System.debug(searchKeysClause);

        String query = 'SELECT Id, Name, Title, Initials__c, Report_Sort__c FROM Contact WHERE RecordTypeId = \''
                + Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId() + '\'';
        if (!searchKeysClause.isEmpty()) {
            query += ' AND (' + String.join(searchKeysClause, ' AND ') + ')';
        }
        query += ' AND Current_Employee__c = true AND Id NOT IN :ignoreIdSet';
        query += ' ORDER BY Name LIMIT 50';
        System.debug(query);

        List<PresenterWrapper> searchResults = new List<PresenterWrapper>();
        for (Contact c : Database.query(query)) {
            PresenterWrapper pw = new PresenterWrapper();
            pw.presenterName = c.Name;
            pw.presenterId = c.Id;
            pw.title = c.Title;
            pw.selected = false;
            pw.attributeName = 'filteredResults';
            pw.presenterContact = c;
            pw.setReportSort();
            searchResults.add(pw);
        }
        response.put('searchResults', JSON.serialize(searchResults));

        if (searchResults.size() == 0) {
            response.put('searchResultMsg', 'There is 0 result found for your search');
            response.put('searchResultCssClass', 'search_result_error');
        } else if (searchResults.size() >= 50) {
            response.put('searchResultMsg', 'There are more than 50 results found for your search. Make your search more specific for better result.');
            response.put('searchResultCssClass', 'search_result_warning');
        } else {
            if (searchResults.size() == 1) {
                response.put('searchResultMsg', 'There is 1 result returned for your search');
            } else {
                response.put('searchResultMsg', 'There are ' + searchResults.size() + ' results returned for your search');
            }

            response.put('searchResultCssClass', 'search_result_success');
        }

        return response;
    }

    private static List<PresenterWrapper> orderPresenters(List<PresenterWrapper> lstPresenters) {
        Map<String, List<PresenterWrapper>> mapSort_Presenter = new Map<String, List<PresenterWrapper>>();
        List<String> lstReportSort = new List<String>();
        system.debug('Before Order: ' + lstPresenters);
        for (PresenterWrapper pw : lstPresenters) {
            if (mapSort_Presenter.get(pw.ReportSort) == null)
                mapSort_Presenter.put(pw.ReportSort, new List<PresenterWrapper>());
            mapSort_Presenter.get(pw.ReportSort).add(pw);
        }
        lstReportSort.addAll(mapSort_Presenter.keySet());
        lstReportSort.sort();

        system.debug('lstReportSort: ' + lstReportSort);

        lstPresenters = new List<PresenterWrapper>();
        for (String sortOrder : lstReportSort) {
            lstPresenters.addAll(mapSort_Presenter.get(sortOrder));
        }
        system.debug('After Order: ' + lstPresenters);
        return lstPresenters;
    }

    public class MeetingGroupWrapper {
        public Boolean selected {get; set;}
        public IC_Meeting_Group__c icmg {get; set;}

        public MeetingGroupWrapper(IC_Meeting_Group__c meetingGroup) {
            icmg = meetingGroup;
        }
    }

    public class MeetingDayWrapper {
        public Boolean display {get; set;}
        public String label {get; set;}
        public IC_Meeting_Day__c icmd {get; set;}

        public MeetingDayWrapper(IC_Meeting_Day__c meetingDay, Boolean d) {
            label = meetingDay.Name;
            icmd = meetingDay;
            //label = Datetime.newInstance(icmd.IC_Meeting_Date__c, Time.newInstance(0,0,0,0)).format('MMMM dd, yyyy (EEEE)');
            //icmd.IC_Meeting_Date__c = null;
            //display = String.isNotBlank(topDayGroup) && (icmd.Day_Group__c + '').contains(topDayGroup);
            display = d;
        }
    }

    public class PresenterWrapper {
        public String presenterName {get; set;}
        public String presenterId {get; set;}
        public String title {get; set;}
        public Boolean selected {get; set;}
        public String attributeName {get; set;}
        public Contact presenterContact {get; set;}
        public String reportSort {get; set;}

        public PresenterWrapper() {
            selected = false;
            title = '';
        }
        private void setReportSort() {
            reportSort = 'Z';
            if (presenterContact != null) {
                if (presenterContact.Title == 'Partner' || presenterContact.Title == 'Member') {
                    reportSort = 'A - ';
                } else if (presenterContact.Title == 'Managing Director') {
                    reportSort = 'B - ';
                } else if (presenterContact.Title == 'Director') {
                    reportSort = 'C - ';
                } else if (presenterContact.Title == 'Principal') {
                    reportSort = 'D - ';
                } else if (presenterContact.Title == 'Associate') {
                    reportSort = 'E - ';
                } else if (presenterContact.Title == 'Analyst') {
                    reportSort = 'F - ';
                } else {
                    return;
                }

                if (presenterContact.Report_Sort__c > 0) {
                    reportSort += presenterContact.Report_Sort__c + ' - ';
                }
                reportSort += presenterContact.Initials__c;
            }
        }
    }

    public class PicklistEntryWrapper {
        @AuraEnabled public String label {get; set;}
        @AuraEnabled public String value {get; set;}
        @AuraEnabled public Boolean selected {get; set;}
        @AuraEnabled public Boolean disabled {get; set;}
        public PicklistEntryWrapper() {
            this.label = 'Choose one...';
            this.value = '';
            this.selected = false;
            this.disabled = false;
        }
        public PicklistEntryWrapper(String peValue) {
            this.label = peValue;
            this.value = peValue;
            this.selected = false;
            this.disabled = false;
        }
        public PicklistEntryWrapper(Schema.PicklistEntry pe) {
            this.label = pe.getLabel();
            this.value = pe.getValue();
            this.selected = false;
            this.disabled = false;
        }
    }
}