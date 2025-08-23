({
	searchInternalContactsAction : function(cmp, searchValue) {
		console.log(searchValue);
		if (!$A.util.isEmpty(searchValue)) {
			cmp.set("v.showSpinner", true);
			var selectedResults = cmp.get("v.selectedResults");
			var selectedIds = [];
			selectedResults.forEach(function(selected) {
				selectedIds.push(selected.presenterId);
			});

			var params = {
				"searchValue": searchValue,
				"dtmIdsJSON": cmp.get("v.dtmIdsJSON"),
				"selectedIdsJSON" : JSON.stringify(selectedIds)
			};
			var action = cmp.get("c.getInternalContacts");
			action.setParam("params", params);
			action.setCallback(this, function(response) {
				var state = response.getState();

				if (state === "SUCCESS") {
					var returnValue = response.getReturnValue();
					cmp.set("v.filteredResults", JSON.parse(returnValue.searchResults));
					cmp.set("v.searchResults", JSON.parse(returnValue.searchResults));
					cmp.set("v.searchResultMsg", returnValue.searchResultMsg);
					cmp.set("v.searchResultCssClass", returnValue.searchResultCssClass);
				} else {
					console.log(response.getError());
				}
				cmp.set("v.showSpinner", false);
			});

			$A.enqueueAction(action);
		}
	},

	filterSearchResults : function(cmp, searchValue, filteredResults) {
		var searchKeys = searchValue.split(/[^a-zA-Z0-9]+/);
		var newResults = [];

		var i,j;
		for (i = 0; i < filteredResults.length; i++) {
			var name = filteredResults[i].presenterName.toLowerCase() + "";
			var matched = true;
			for (j = 0; j < searchKeys.length; j++) {
				var key = searchKeys[j].toLowerCase();
				if (!name.includes(key)) {
					matched = false;
					break;
				}
			}
			if (matched) {
				newResults.push(filteredResults[i]);
			}
		}
		cmp.set("v.filteredResults", newResults);
	},

	removeFromSearchResults : function(cmp, presenterId) {
		var index = 0;
		var searchResults = cmp.get("v.searchResults");
		for (index = 0; index < searchResults.length; index++) {
			if (searchResults[index].presenterId == presenterId) {
				break;
			}
		}
		searchResults.splice(index, 1);
		cmp.set("v.searchResults", searchResults);
	},

	fieldLevelErrorCheck : function(cmp) {
		var errorMsgList = [];
		var meetingGroups = cmp.get("v.meetingGroups");
		var selectedResults = cmp.get("v.selectedResults");
		var dayOfTheWeek = cmp.get("v.dayOfTheWeek");
		var profileName = cmp.get("v.profileName");
		var requireIfRee = cmp.get("v.isPartnerGroupRE");
		console.log(profileName);

		if ($A.util.isEmpty(cmp.get("v.meetingRequest.Partner_Meeting_Group__c"))) {
			errorMsgList.push('a primary Partner group');	
		}

		if ($A.util.isEmpty(cmp.get("v.meetingRequest.Meeting_Day__c"))) {
			errorMsgList.push('a Meeting Day');
		}

		if (($A.util.isEmpty(cmp.get("v.meetingRequest.Day_of_the_Week__c"))) && (profileName === 'System Administrator' || profileName === 'Investment Professional - Real Estate V2' || profileName === 'Investment Professional - Real Estate V2 (EMEA)' || profileName === 'Investment Professional - Real Estate V2 (Asia)')&& requireIfRee){
			//profileName = JSON.parse(returnValue.profileName);
			console.log(profileName);
			console.log(cmp.get("v.isPartnerGroupRE"));
			console.log(cmp.get("v.meetingRequest.Day_of_the_Week__c"));
			errorMsgList.push('a Day of the Week');
		}

		if (selectedResults.length <= 0) {
			errorMsgList.push('at least one presenter');
		}

		if (errorMsgList.length <= 0) {
			return null;
		}

		var errorMsg = 'Please select ';
		var i = 0;
		if (errorMsgList.length > 1) {
			for (i = 0; i < errorMsgList.length - 1; i++) {
				errorMsg += errorMsgList[i] + ', ';
			}
			errorMsg += ' and ';
		}
		errorMsg += errorMsgList[i] + '.';
		return errorMsg;
	},

	displayErrorMessage : function(cmp, errorMsg, scrollToTop) {
		cmp.set("v.errorMessage", errorMsg);
		var topElement = document.getElementById("top-divider");
		if (scrollToTop && !$A.util.isEmpty(topElement)) {
			topElement.scrollIntoView();
		}
	},

	reevaluateFieldLevelError : function(cmp) {
		if (!$A.util.isEmpty(cmp.get("v.errorMessage"))) {
			var errorMsg = this.fieldLevelErrorCheck(cmp);
			if (!$A.util.isEmpty(errorMsg)) {
				this.displayErrorMessage(cmp, errorMsg, false);
			} else {
				cmp.set("v.errorMessage", null);
			}
		}
	}
})