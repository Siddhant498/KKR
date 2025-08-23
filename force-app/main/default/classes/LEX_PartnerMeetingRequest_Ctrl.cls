public with sharing class LEX_PartnerMeetingRequest_Ctrl{
	@AuraEnabled
	public static Map<String, String> initialize(Map<String, String> params){
		String recordId = params.get('recordId');
		if (String.isNotBlank(params.get('dealForeignId'))){
			CT_PE__Project__c deal = [SELECT Id, Name
			                          FROM CT_PE__Project__c
			                          WHERE Name = :params.get('dealForeignId')
			                          LIMIT 1];
			recordId = deal.Id;
		}
		String sObjName = CT_UI.Common_Schema.getObjectNameFromId(recordId);
		System.debug(sObjName + ' Id: ' + recordId);

		
		Map<String, String> response = new Map<String, String>();
		//Get Users Profile
		Id profileId=userinfo.getProfileId();
		String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
		System.debug('ProfileName ' + profileName);
		response.put('profileName', JSON.serialize(profileName));

		String dealId = recordId;
		
		Boolean REEcheck = (profileName == 'System Administrator' || profileName == 'Investment Professional - Real Estate V2' || profileName == 'Investment Professional - Real Estate V2 (EMEA)' || profileName == 'Investment Professional - Real Estate V2 (Asia)' 
                           || profileName == 'Investment Professional - Real Estate V2 (External)') ? true : false;

		// Initialize Partner_Meeting_Request__c
		Partner_Meeting_Request__c meetingRequest = null;
		Set<String> selectedIds = new Set<String>();
		Set<String> selectedICGroups = new Set<String>();
		if (sObjName.equalsIgnoreCase('Partner_Meeting_Request__c')){
			meetingRequest = [SELECT Id, Name, Deal__c, Meeting_Day__c, Comments__c, Partner_Meeting_Group__c,Partner_Meeting_Group__r.Name, Partner_Meeting_Groups__c, Presenter_Ids__c 
			                  FROM Partner_Meeting_Request__c
			                  WHERE Id = :recordId ];
			for (String presenterId : meetingRequest.Presenter_Ids__c.split('\\;')){
				selectedIds.add(presenterId);
			}
			for (String icGroup : (meetingRequest.Partner_Meeting_Groups__c + '').split('\\,')){
				selectedICGroups.add(icGroup.trim());
			}
			dealId = meetingRequest.Deal__c;
		}
		if (sObjName.equalsIgnoreCase('Partner_Meeting_Request__c') && REEcheck){
			meetingRequest = [SELECT Id, Name, Deal__c, Meeting_Day__c, Comments__c, Partner_Meeting_Group__c, Partner_Meeting_Group__r.Name, Partner_Meeting_Groups__c, Presenter_Ids__c, Include_GA_Colleagues__c, Equity_Check_Size__c, Requested_DD_Budget__c, Day_of_the_Week__c
			                  FROM Partner_Meeting_Request__c
			                  WHERE Id = :recordId ];
			for (String presenterId : meetingRequest.Presenter_Ids__c.split('\\;')){
				selectedIds.add(presenterId);
			}
			for (String icGroup : (meetingRequest.Partner_Meeting_Groups__c + '').split('\\,')){
				selectedICGroups.add(icGroup.trim());
			}
			dealId = meetingRequest.Deal__c;
		} 
		
		// Initialize Deal Team Member wrappers
		List<String> dtmIds = new List<String>();
		List<PresenterWrapper> selectedResults = new List<PresenterWrapper>();
		List<PresenterWrapper> dealTeamMembers = new List<PresenterWrapper>();
		for (CT_PE__Project_Team_Member__c dtm : [SELECT Id, Name, CT_PE__Team_Member__r.Name, CT_PE__Team_Member__r.Title, CT_PE__Team_Member__r.Initials__c, CT_PE__Team_Member__r.Report_Sort__c, CT_PE__Team_Member__c
		                                          FROM CT_PE__Project_Team_Member__c
		                                          WHERE CT_PE__Project__c = :dealId]){
			PresenterWrapper pw = new PresenterWrapper();
			pw.presenterName = dtm.CT_PE__Team_Member__r.Name;
			pw.presenterId = dtm.CT_PE__Team_Member__c;
			//pw.title = dtm.CT_PE__Team_Member__r.Title;
			pw.attributeName = 'dealTeamMembers';
			pw.presenterContact = new Contact(Id = dtm.CT_PE__Team_Member__c, Title = dtm.CT_PE__Team_Member__r.Title, Initials__c = dtm.CT_PE__Team_Member__r.Initials__c, Report_Sort__c = dtm.CT_PE__Team_Member__r.Report_Sort__c);
			pw.setReportSort();
			if (selectedIds.remove(dtm.CT_PE__Team_Member__c) || !sObjName.equalsIgnoreCase('Partner_Meeting_Request__c')){
				pw.selected = true;
				selectedResults.add(pw);
			} else{
				dealTeamMembers.add(pw);
			}
			dtmIds.add(dtm.CT_PE__Team_Member__c);
		}
		response.put('dtmIdsJSON', JSON.serialize(dtmIds));
		System.debug(dtmIds);
		response.put('dealTeamMembers', JSON.serialize(orderPresenters(dealTeamMembers)));
		System.debug(dealTeamMembers);
		


		// Initialize Meeting Groups
		String topDayGroup = null;
		String PartnerName = null;
		List<MeetingGroupWrapper> meetingGroups = new List<MeetingGroupWrapper>();
		Map<String, String> partnerGroupName = new Map<String,String>();
		for (Partner_Meeting_Group__c icmg : [SELECT Id, Name, Order__c, Default_Day_Group__c, PMR_Date_Transition_Offset__c
		                                      FROM Partner_Meeting_Group__c
											where Hide_From_Page__c = false
											ORDER BY Order__c]){
			MeetingGroupWrapper mgw = new MeetingGroupWrapper(icmg);
			mgw.selected = selectedICGroups.remove(icmg.Name);
			meetingGroups.add(mgw);
			partnerGroupName.put(icmg.id,icmg.name);

			if (mgw.selected){
				if (String.isBlank(topDayGroup)){
					topDayGroup = icmg.Default_Day_Group__c;
					PartnerName = icmg.Name;
				}
			}
		}
		response.put('partnerGroupName', JSON.serialize(partnerGroupName));
		response.put('meetingGroups', JSON.serialize(meetingGroups));
		System.debug(meetingGroups);
		// Initialize Meeting Days
		List<MeetingDayWrapper> meetingDays = new List<MeetingDayWrapper>();
		DateTime myDateTime = Datetime.now();
		System.debug(myDateTime);
		String dayOfWeek = dayOfWeek(convertDateTimeToDate(myDateTime));
		System.debug(myDateTime.formatGMT('HH'));
		//Set<String> setAsiaGroups = CT_UI.Common_Type.convertDelimitedStringToTrimmedSet(System.Label.Asia_PMR_Groups, ';');



		meetingDays = getMeetingDaysFromGroup(meetingGroups, topDayGroup);
		/*for (MeetingGroupWrapper thisMeetingGroupWrapper : meetingGroups){
			if (setAsiaGroups.contains(thisMeetingGroupWrapper.icmg.Name)){
				system.debug(system.now().format('EEEE'));
				system.debug('dayOfWeek: ' + dayOfWeek);
				system.debug('Integer.valueOf(myDateTime.formatGMT(\'HH\')): ' + Integer.valueOf(myDateTime.formatGMT('HH')));
				if ((system.now().formatGMT('EEEE').equalsIgnoreCase('Tuesday') && Integer.valueOf(myDateTime.formatGMT('HH')) < 10) || system.now().formatGMT('EEEE').equalsIgnoreCase('Monday') || system.now().formatGMT('EEEE').equalsIgnoreCase('Sunday')){
					for (IC_Meeting_Day__c icmd : [SELECT Id, Name, IC_Meeting_Date__c, Day_Group__c
					                               FROM IC_Meeting_Day__c
					                               WHERE IC_Meeting_Date__c > LAST_WEEK AND Day_Group__c =: thisMeetingGroupWrapper.icmg.Default_Day_Group__c
					                               ORDER BY IC_Meeting_Date__c ASC
					                               LIMIT 4]){
						MeetingDayWrapper mdw = new MeetingDayWrapper(icmd, topDayGroup, thisMeetingGroupWrapper.icmg);
						meetingDays.add(mdw);
					}
				} else{
					for (IC_Meeting_Day__c icmd : [SELECT Id, Name, IC_Meeting_Date__c, Day_Group__c
					                               FROM IC_Meeting_Day__c
					                               WHERE IC_Meeting_Date__c > TODAY AND Day_Group__c =: thisMeetingGroupWrapper.icmg.Default_Day_Group__c
					                               ORDER BY IC_Meeting_Date__c ASC
					                               LIMIT 4]){
						System.debug(topDayGroup);
						MeetingDayWrapper mdw = new MeetingDayWrapper(icmd, topDayGroup, thisMeetingGroupWrapper.icmg);
						System.debug(mdw.display);
						meetingDays.add(mdw);
					}
				}
			} else{
				for (IC_Meeting_Day__c icmd : [SELECT Id, Name, IC_Meeting_Date__c, Day_Group__c
				                               FROM IC_Meeting_Day__c
				                               WHERE IC_Meeting_Date__c > TODAY AND Day_Group__c =: thisMeetingGroupWrapper.icmg.Default_Day_Group__c
				                               ORDER BY IC_Meeting_Date__c ASC
				                               LIMIT 4]){
					MeetingDayWrapper mdw = new MeetingDayWrapper(icmd, topDayGroup, thisMeetingGroupWrapper.icmg);
					meetingDays.add(mdw);
				}
			}
		}*/


		response.put('meetingDays', JSON.serialize(meetingDays));
		System.debug(meetingDays);

		if(meetingRequest == null && REEcheck){
			meetingRequest = new Partner_Meeting_Request__c(
					Deal__c = dealId,
					Equity_Check_Size__c = 0, 
                	Requested_DD_Budget__c = 0
			);
			response.put('meetingRequest', JSON.serialize(meetingRequest)); System.debug(meetingRequest);
		}
		if (meetingRequest != null) {
			if (REEcheck) {
					response.put('gaCheckbox', JSON.serialize(String.valueOf(meetingRequest.Include_GA_Colleagues__c)));
					response.put('equityCheckSize', JSON.serialize(String.valueOf(meetingRequest.Equity_Check_Size__c)));
					response.put('requestedDDBudget', JSON.serialize(String.valueOf(meetingRequest.Requested_DD_Budget__c)));
					response.put('dayOfTheWeek', JSON.serialize(String.valueOf(meetingRequest.Day_of_the_Week__c)));
					System.debug(meetingRequest.Include_GA_Colleagues__c);
					System.debug(meetingRequest.Equity_Check_Size__c);
					System.debug(meetingRequest.Requested_DD_Budget__c);
			}
		} 

		if (meetingRequest == null){
			meetingRequest = new Partner_Meeting_Request__c(Comments__c = '', Partner_Meeting_Group__c = null, Partner_Meeting_Groups__c = null, Deal__c = dealId, Meeting_Day__c = null, Presenter_Ids__c = '');
			response.put('gaCheckbox', JSON.serialize('false'));
		}
		response.put('meetingRequest', JSON.serialize(meetingRequest));
		System.debug(meetingRequest);

		List<PresenterWrapper> searchResults = new List<PresenterWrapper>();
		if (!selectedIds.isEmpty()){
			for (Contact internalContact : [SELECT Id, Name, Title, Initials__c, Report_Sort__c
			                                FROM Contact
			                                WHERE Id IN :selectedIds]){
				PresenterWrapper pw = new PresenterWrapper();
				pw.presenterName = internalContact.Name;
				pw.presenterId = internalContact.Id;
				pw.title = internalContact.Title;
				pw.selected = true;
				pw.attributeName = 'filteredResults';
				pw.presenterContact = internalContact;
				pw.setReportSort();
				selectedResults.add(pw);
			}
		}
		response.put('selectedResults', JSON.serialize(orderPresenters(selectedResults)));
		System.debug(selectedResults);
		response.put('searchResults', JSON.serialize(searchResults));
		System.debug(searchResults);
		response.put('sObjName', sObjName);
		System.debug(sObjName);

		//Initialize Picklist Values Section
		List<PicklistEntryWrapper> dayOfTheWeek = new List<PicklistEntryWrapper>();
        Schema.DescribeFieldResult dOWfieldResult = Partner_Meeting_Request__c.Day_of_the_Week__c.getDescribe();
        for(Schema.PicklistEntry c : dOWfieldResult.getPicklistValues()) {
            dayOfTheWeek.add(new PicklistEntryWrapper(c));
            System.debug(c.getLabel());
        }
        System.debug('TEST '+dayOfTheWeek);
        response.put('dayOfTheWeek', JSON.serialize(dayOfTheWeek));



		return response;
	}

	private static List<MeetingDayWrapper> getMeetingDaysFromGroup(List<MeetingGroupWrapper> meetingGroups, String topDayGroup) {
		List<MeetingDayWrapper> meetingDays = new List<MeetingDayWrapper>();
		Date startOfWeek = System.today().toStartOfWeek();
		DateTime dateTimeStartOfWeek = Datetime.newInstanceGMT(
				startOfWeek.year(),
				startOfWeek.month(),
				startOfWeek.day()
		);
		String startDay = dateTimeStartOfWeek.formatGMT('EEEE');
		if (startDay == 'Sunday') {
			dateTimeStartOfWeek = dateTimeStartOfWeek.addDays(2);
		} else if (startDay == 'Monday') {
			dateTimeStartOfWeek = dateTimeStartOfWeek.addDays(1);
		}


		for (MeetingGroupWrapper thisMeetingGroupWrapper : meetingGroups){
			Integer offset = thisMeetingGroupWrapper.icmg.PMR_Date_Transition_Offset__c==NULL?0:Integer.valueOf(thisMeetingGroupWrapper.icmg.PMR_Date_Transition_Offset__c);

			system.debug('offset: ' + offset);
			Datetime datetimeNow = system.now();
			Integer counter = 0;
			for (IC_Meeting_Day__c icmd : [SELECT Id, Name, IC_Meeting_Date__c, IC_Meeting_Date_Time__c, Day_Group__c
				FROM IC_Meeting_Day__c
				WHERE (IC_Meeting_Date_Time__c = THIS_WEEK OR IC_Meeting_Date_Time__c = LAST_N_WEEKS:5 OR IC_Meeting_Date_Time__c = NEXT_N_WEEKS:5)
				AND Day_Group__c =: thisMeetingGroupWrapper.icmg.Default_Day_Group__c
				ORDER BY IC_Meeting_Date__c ASC])
			{
					DateTime meetingDateWithOffset = icmd.IC_Meeting_Date_Time__c;
					if (offset != null) {
						meetingDateWithOffset = meetingDateWithOffset.addHours(offset);
					}

				if (meetingDateWithOffset > datetimeNow) {
					MeetingDayWrapper mdw = new MeetingDayWrapper(icmd, topDayGroup, thisMeetingGroupWrapper.icmg);
					System.debug(mdw.display);

					if (counter < 4) {
						meetingDays.add(mdw);
						counter++;
					} else {
						break;
					}
				}
			}

		}
		return meetingDays;
	}
	@AuraEnabled
	public static Partner_Meeting_Request__c getMeetingRequestName(String value){
		Partner_Meeting_Request__c pmrRecord; 
		if(value!=null){
			String query = 'SELECT Id, Name FROM '+value ;
			pmrRecord = database.query(query);
		}
		return pmrRecord;
	}

	@AuraEnabled
	public static Map<String, String> saveMeetingRequest(Map<String, String> params){
		Map<String, String> response = new Map<String, String>();
		Savepoint sp = Database.setSavepoint();
		try{
			Partner_Meeting_Request__c newRequest = (Partner_Meeting_Request__c)JSON.deserialize(params.get('meetingRequestJSON'), Partner_Meeting_Request__c.class);

			Set<String> selectedIds = new Set<String>();
			List<String> selectedPresenterNames = new List<String>();
			List<PresenterWrapper> selectedResults = orderPresenters((List<PresenterWrapper>)JSON.deserialize(params.get('selectedResultsJSON'), List<PresenterWrapper>.class));
			for (PresenterWrapper pw : selectedResults){
				selectedIds.add(pw.presenterId);
				selectedPresenterNames.add(pw.presenterName);
			}
			selectedResults = null;

			List<String> contactIds = new List<String>();
			contactIds.addAll(selectedIds);
			newRequest.Presenter_Ids__c = String.join(contactIds, ';');
			newRequest.Presenter_Names__c = String.join(selectedPresenterNames, ', ');

			Database.SaveResult result;
			if (String.isEmpty(newRequest.Id)){
				result = CT_UI.Common_Database.secureInsert2(newRequest);
			} else{
				EntitlementMapping_Helper.userUpdatedRecords.add(newRequest.Id);
				system.debug('Record updated from UI: ' + newRequest.Id);
				result = CT_UI.Common_Database.secureUpdate2(newRequest);
			}

			if (result.isSuccess()){
				response.put('success', 'Your meeting request has been saved successfully.');
			} else{
				if (result.getErrors()[0].getMessage().contains('FIELD_CUSTOM_VALIDATION_EXCEPTION')){
					String errorString = result.getErrors()[0].getMessage();
					errorString = errorString.subStringAfter('FIELD_CUSTOM_VALIDATION_EXCEPTION,');
					errorString = errorString.substringBefore(':');
					response.put('error', 'Error on Save: ' + errorString);
				} else{
					response.put('error', result.getErrors()[0].getMessage());
				}
			}
		} catch (Exception e){
			Database.rollback(sp);
			System.debug(e.getStackTraceString());
			String errorMsg = e.getMessage();
			if (errorMsg.contains('FIELD_CUSTOM_VALIDATION_EXCEPTION')){
				errorMsg = errorMsg.subStringAfter('FIELD_CUSTOM_VALIDATION_EXCEPTION,');
				errorMsg = errorMsg.substringBefore(':');
				response.put('error', 'Error on Save: ' + errorMsg);
			} else{
				response.put('error', errorMsg);
			}
		}
		System.debug(response);
		return response;
	}

	@AuraEnabled
	public static Map<String, String> getInternalContacts(Map<String, String> params){
		Map<String, String> response = new Map<String, String>();
		// Deal Team Member Ids
		List<String> dtmIds = (List<String>)JSON.deserialize(params.get('dtmIdsJSON'), List<String>.class);
		// Selected Ids from both deal team members and internal contacts
		List<String> selectedIds = (List<String>)JSON.deserialize(params.get('selectedIdsJSON'), List<String>.class);
		Set<String> ignoreIdSet = new Set<String>();
		ignoreIdSet.addAll(dtmIds);
		ignoreIdSet.addAll(selectedIds);
		System.debug('Ignore Id Set: ' + ignoreIdSet);
		dtmIds = null;
		selectedIds = null;

		List<String> searchKeysClause = new List<String>();

		searchKeysClause.add('Name LIKE \'%' + params.get('searchValue')+'%\'');

		System.debug(searchKeysClause);

		String query = 'SELECT Id, Name, Title, Initials__c, Report_Sort__c FROM Contact WHERE RecordTypeId = \'' + 
						Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId()+'\'';
		if (!searchKeysClause.isEmpty()){
			query += ' AND (' + String.join(searchKeysClause, ' AND ')+')';
		}
		query += ' AND Current_Employee__c = true AND Id NOT IN :ignoreIdSet';
		query += ' ORDER BY Name LIMIT 50';
		System.debug(query);

		List<PresenterWrapper> searchResults = new List<PresenterWrapper>();
		for (Contact c : Database.query(query)){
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

		if (searchResults.size() == 0){
			response.put('searchResultMsg', 'There is 0 result found for your search');
			response.put('searchResultCssClass', 'search_result_error');
		} else if (searchResults.size() >= 50){
			response.put('searchResultMsg', 'There are more than 50 results found for your search. Make your search more specific for better result.');
			response.put('searchResultCssClass', 'search_result_warning');
		} else{
			if (searchResults.size() == 1){
				response.put('searchResultMsg', 'There is 1 result returned for your search');
			} else{
				response.put('searchResultMsg', 'There are ' + searchResults.size()+' results returned for your search');
			}

			response.put('searchResultCssClass', 'search_result_success');
		}

		return response;
	}

	private static List<PresenterWrapper> orderPresenters(List<PresenterWrapper> lstPresenters){
		Map<String, List<PresenterWrapper>> mapSort_Presenter = new Map<String, List<PresenterWrapper>>();
		List<String> lstReportSort = new List<String>();
		for (PresenterWrapper pw : lstPresenters){
			if (mapSort_Presenter.get(pw.ReportSort) == null)
				mapSort_Presenter.put(pw.ReportSort, new List<PresenterWrapper>());
			mapSort_Presenter.get(pw.ReportSort).add(pw);
		}
		lstReportSort.addAll(mapSort_Presenter.keySet());
		lstReportSort.sort();

		lstPresenters = new List<PresenterWrapper>();
		for (String sortOrder : lstReportSort){
			lstPresenters.addAll(mapSort_Presenter.get(sortOrder));
		}
		return lstPresenters;
	}

	public class MeetingGroupWrapper{
		public Boolean selected{ get; set; }

		public Partner_Meeting_Group__c icmg{ get; set; }

		public MeetingGroupWrapper(Partner_Meeting_Group__c meetingGroup){
			icmg = meetingGroup;
		}
	}

	public class MeetingDayWrapper{
		public Boolean display{ get; set; }

		public String label{ get; set; }

		public IC_Meeting_Day__c icmd{ get; set; }

		public Partner_Meeting_Group__c PartnerMeetingGroup{ get; set; }

		public MeetingDayWrapper(IC_Meeting_Day__c meetingDay, String topDayGroup, Partner_Meeting_Group__c thisPartnerMeetingGroup){
			label = meetingDay.Name;
			icmd = meetingDay;
			icmd.IC_Meeting_Date__c = null;
			display = String.isNotBlank(topDayGroup) && (icmd.Day_Group__c + '').contains(topDayGroup);
			this.PartnerMeetingGroup = thisPartnerMeetingGroup;
		}
	}

	public class PresenterWrapper{
		public String presenterName{ get; set; }

		public String presenterId{ get; set; }

		public String title{ get; set; }

		public Boolean selected{ get; set; }

		public String attributeName{ get; set; }

		public Contact presenterContact{ get; set; }

		public String reportSort{ get; set; }

		public PresenterWrapper(){
			selected = false;
			title = '';
		}

		private void setReportSort(){
			reportSort = 'Z';
			if (presenterContact != null){
				if (presenterContact.Title == 'Partner' || presenterContact.Title == 'Member'){
					reportSort = 'A - ';
				} else if (presenterContact.Title == 'Managing Director'){
					reportSort = 'B - ';
				} else if (presenterContact.Title == 'Director'){
					reportSort = 'C - ';
				} else if (presenterContact.Title == 'Principal'){
					reportSort = 'D - ';
				} else if (presenterContact.Title == 'Associate'){
					reportSort = 'E - ';
				} else if (presenterContact.Title == 'Analyst'){
					reportSort = 'F - ';
				} else{
					return;
				}

				if (presenterContact.Report_Sort__c > 0){
					reportSort += presenterContact.Report_Sort__c + ' - ';
				}
				reportSort += presenterContact.Initials__c;
			}
		}
	}
	/**
     * Convert a DateTime object to a Date object.
     */
    public static Date convertDateTimeToDate(DateTime dt) {
        if (dt == null) return null;
        
        return Date.newInstance(dt.year(), dt.month(), dt.day());
    }
	/**
     * returns day of week as a string ('Monday', 'Tuesday', etc)
     */

	public static String dayOfWeek(Date d) {
        Datetime dt = DateTime.newInstance(d.year(), d.month(), d.day());
        return dt.formatGMT('EEEE'); 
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