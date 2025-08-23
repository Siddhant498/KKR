({
	doInit : function(cmp, event, helper) {
		var action = cmp.get("c.initialize");
		var params = {
			recordId : cmp.get("v.recordId"),
			dealForeignId : cmp.get("v.dealForeignId")
		};
		action.setParam("params", params);
		action.setCallback(this, function(response) {
			var state = response.getState();

			if (state === "SUCCESS") {
				var returnValue = response.getReturnValue();

				console.log("===================== RETURN VALUE");
				for (var returnKey in returnValue) {
					console.log("---------- " + returnKey);
					try {
						console.log(JSON.parse(returnValue[returnKey]));
					} catch (e) {
						console.log(returnValue[returnKey]);
					}
				}
				console.log("==================================");

				cmp.set("v.selectedResults", JSON.parse(returnValue.selectedResults));
				cmp.set("v.filteredResults", JSON.parse(returnValue.searchResults));
				cmp.set("v.searchResults", JSON.parse(returnValue.searchResults));
				cmp.set("v.dealTeamMembers", JSON.parse(returnValue.dealTeamMembers));
				cmp.set("v.sObjName", returnValue.sObjName);
				cmp.set("v.dtmIdsJSON", returnValue.dtmIdsJSON);
				cmp.set("v.dayOfTheWeek", JSON.parse(returnValue.dayOfTheWeek));
				cmp.set("v.meetingGroups", JSON.parse(returnValue.meetingGroups));
				cmp.set("v.meetingDays", JSON.parse(returnValue.meetingDays));
				cmp.set("v.meetingRequest", JSON.parse(returnValue.meetingRequest));
				cmp.set("v.profileName", JSON.parse(returnValue.profileName));
				cmp.set("v.partnerGroupName", JSON.parse(returnValue.partnerGroupName));
				
				
				console.log(JSON.parse(returnValue.profileName));

				console.log(cmp.get("v.meetingRequest.Partner_Meeting_Group__r.Name"));
				var partnerGroup = cmp.get("v.meetingRequest.Partner_Meeting_Group__r.Name");
				if(partnerGroup === 'US RE Greenlight IC' || partnerGroup === 'EMEA RE Greenlight IC' || partnerGroup === 'APAC RE Greenlight IC'){
					cmp.set("v.isPartnerGroupRE", true);
				}

				

				var profileName = JSON.parse(returnValue.profileName);
				if (profileName === 'System Administrator' || profileName === 'Investment Professional - Real Estate V2' || profileName === 'Investment Professional - Real Estate V2 (EMEA)' 
                    || profileName === 'Investment Professional - Real Estate V2 (Asia)' || profileName === 'Investment Professional - Real Estate V2 (External)') {
					cmp.set("v.isAdmin", true);
					cmp.set("v.gaCheckbox", (JSON.parse(returnValue.gaCheckbox) == 'true'?true:false));
					console.log("PROFILE NAME IS REEV2");
					console.log(JSON.parse(returnValue.gaCheckbox));
				} else {
					cmp.set("v.isAdmin", false);
					console.log("PROFILE NAME IS NOT REEV2");
				}
				
				console.log(JSON.parse(returnValue.meetingDays));
				console.log(JSON.parse(returnValue.meetingRequest));

				// Set up styling for edit mode
				if (returnValue.sObjName == 'Partner_Meeting_Request__c') {
					var editModeStyle = "padding-top: 2em;" +
						"margin: auto;" +
						"border-radius: 0.5em;" +
						"box-shadow: 0 2px 2px 0 rgba(0, 0, 0, 0.10);" +
						"border: 1px solid rgb(221, 219, 218);" +
						"padding: 2em 2em 5em 2em;";
					if (!$A.get("$Browser.isPhone")) {
						editModeStyle += "width: 60%;min-width: 700px;";
					}
					cmp.set("v.editModeStyle", editModeStyle);
				}
			} else {
				console.log(response.getError());
			}
			cmp.set("v.pageIsReady", true);
		});
		$A.enqueueAction(action);
	},

	onkeyupSearchInternalContact : function(cmp, event, helper) {
		event.preventDefault();
		var keyCode = event.keyCode;
		var searchValue = event.target.value;
		if (keyCode === 13) {
			helper.searchInternalContactsAction(cmp, searchValue);
		} else {
			cmp.set("v.searchResultMsg", "");
			var searchResults = cmp.get("v.searchResults");
			if (!$A.util.isEmpty(searchResults) && searchResults.length > 0) {
				if (keyCode === 8 || keyCode === 46) {
					helper.filterSearchResults(cmp, searchValue, searchResults);
				} else {
					helper.filterSearchResults(cmp, searchValue, cmp.get("v.filteredResults"));
				}
			}
		}
	},

	unselectResult : function(cmp, event, helper) {
		var selectedItem = event.currentTarget;
		if (!$A.util.isEmpty(selectedItem) && !$A.util.isEmpty(selectedItem.dataset)) {
			var index = selectedItem.dataset.index;
			var selectedResults = cmp.get("v.selectedResults");
			var presenter = selectedResults[index];
			selectedResults.splice(index, 1);
			presenter.selected = false;
			console.log(presenter);

			var originAttribute = "v." + presenter.attributeName;
			var originList = cmp.get(originAttribute);
			originList.push(presenter);
			if (presenter.attributeName == 'filteredResults') {
				var searchResults = cmp.get("v.searchResults");
				searchResults.push(presenter);
				cmp.set("v.searchResults", searchResults);
			}
			cmp.set("v.selectedResults", selectedResults);
			cmp.set(originAttribute, originList);
		}

		//helper.reevaluateFieldLevelError(cmp);
	},

	selectResult : function(cmp, event, helper) {
		var selectedItem = event.currentTarget;
		if (!$A.util.isEmpty(selectedItem) && !$A.util.isEmpty(selectedItem.dataset)) {
			var index = selectedItem.dataset.index;
			var originAttribute = "v." + selectedItem.dataset.origin;
			var originList = cmp.get(originAttribute);
			var presenter = originList[index];
			if (presenter.attributeName == 'filteredResults') {
				helper.removeFromSearchResults(cmp, presenter.presenterId);
			}
			originList.splice(index, 1);
			presenter.selected = true;
			console.log(presenter);

			var selectedResults = cmp.get("v.selectedResults");
			selectedResults.push(presenter);
			cmp.set("v.selectedResults", selectedResults);
			cmp.set(originAttribute, originList);

			var searchInput = document.getElementById("search-internal-contact");
			searchInput.value = "";
			searchInput.focus();
		}

		//helper.reevaluateFieldLevelError(cmp);
	},

	onchangeMeetingGroup : function(cmp, event, helper) {
		console.log("IN IT");
		console.log("Ahmad LINE 156 " +cmp.get("v.meetingRequest.Partner_Meeting_Group__c"));
		console.log("Ahmad LINE 157 " +JSON.stringify(cmp.get("v.partnerGroupName")));
		
		var partnerName = cmp.get("v.partnerGroupName");
		var keyKey = cmp.get("v.meetingRequest.Partner_Meeting_Group__c");
		var partnerGroup;
		if (partnerName != null && partnerName.hasOwnProperty(keyKey)) {
            console.log("Ahmad LINE 159 " + partnerName[keyKey]);
			partnerGroup = partnerName[keyKey];
        } else {
            console.log("Ahmad LINE 160 " );
        }
		
		//var partnerGroup = cmp.get("v.meetingRequest.Partner_Meeting_Group__r.Name");
		if(partnerGroup === 'US RE Greenlight IC' || partnerGroup === 'EMEA RE Greenlight IC' || partnerGroup === 'APAC RE Greenlight IC'){
			if(cmp.get("v.isPartnerGroupRE") === false){
				cmp.set("v.isPartnerGroupRE", true);
			}
		} else if(partnerGroup !== 'US RE Greenlight IC' && partnerGroup !== 'EMEA RE Greenlight IC' && partnerGroup !== 'APAC RE Greenlight IC'){
			if(cmp.get("v.isPartnerGroupRE") === true){
			cmp.set("v.isPartnerGroupRE", false);
			}
		}
		var value = cmp.get("v.meetingRequest.Partner_Meeting_Group__c");

		var meetingDays = cmp.get("v.meetingDays");

		console.log('value: ' + value);
		console.log(meetingDays);
		if ($A.util.isEmpty(value)) {
			meetingDays.forEach(function(md) {
				md.display = false;
			});
			cmp.set("v.meetingRequest.Meeting_Day__c", null);
		} else {
			console.log('test');
			var primaryDayGroup = "NOT FOUND";
			cmp.get("v.meetingGroups").forEach(function(mg) {
				if (mg.icmg.Id == value) {
					primaryDayGroup = mg.icmg.Default_Day_Group__c;
				}
			});
			meetingDays.forEach(function(md) {
				console.log(md.PartnerMeetingGroup.Id);
				console.log(value);
				if (md.PartnerMeetingGroup.Id == value) {
					md.display = true;
					console.log(md);
				} else {
					md.display = false;
					console.log(md);
				}
			});
		}

		console.log(meetingDays);
		cmp.set("v.meetingDays", meetingDays);
	},
	setGACheckbox : function(cmp, event, helper) {
		var gaCheckbox = cmp.get("v.gaCheckbox");
		console.log(gaCheckbox);
        cmp.set("v.meetingRequest.Include_GA_Colleagues__c", gaCheckbox);
    
    },
	saveRecord : function(cmp, event, helper) {

		var fieldLevelError = helper.fieldLevelErrorCheck(cmp);
		if ($A.util.isEmpty(fieldLevelError)) {
			var action = cmp.get("c.saveMeetingRequest");
			var params = {
				'meetingRequestJSON' : JSON.stringify(cmp.get("v.meetingRequest")),
				'selectedResultsJSON' : JSON.stringify(cmp.get("v.selectedResults"))
			};
			action.setParam('params', params);
			action.setCallback(this, function(response) {
				console.log("LEX_PartnerMeetingRequest.saveRecord");
				var state = response.getState();
				var toastEvent = $A.get("e.force:showToast");
				var errorMsg = null;
				if (state === "SUCCESS") {
					var returnValue = response.getReturnValue();
					if (!$A.util.isEmpty(returnValue.success)) {
						if ($A.util.isEmpty(cmp.get("v.dealForeignId"))) {
							toastEvent.setParams({
								"type": "success",
								"title": "Success!",
								"message": returnValue.success
							});
							toastEvent.fire();

							if (cmp.get("v.sObjName") == "CT_PE__Project__c") {
								$A.get("e.force:closeQuickAction").fire();
								window.location.reload();
							} else if (cmp.get("v.sObjName") == "Partner_Meeting_Request__c") {
								cmp.set("v.showSpinner", false);
								var navEvent = $A.get("e.force:navigateToSObject");
								navEvent.setParam("recordId", cmp.get("v.recordId"));
								navEvent.fire();
							}
						} else {
							cmp.set("v.pageIsReady", false);
							cmp.set("v.lightningOutMsg", "Your PMR was successfully created. Please close the modal.");
						}
					} else if (!$A.util.isEmpty(returnValue.error)) {
						errorMsg = returnValue.error;
					}
				} else {
					errorMsg = response.getError();
				}
				cmp.set("v.showSpinner", false);
				if (!$A.util.isEmpty(errorMsg)) {
					helper.displayErrorMessage(cmp, errorMsg, true);
				}
			});

			$A.enqueueAction(action);
		} else {
			helper.displayErrorMessage(cmp, fieldLevelError, true);
			cmp.set("v.showSpinner", false);
		}
	},

	closeModal : function(cmp, event, helper) {
		if (cmp.get("v.sObjName") == "CT_PE__Project__c") {
			$A.get("e.force:closeQuickAction").fire();
		} else {
			var navEvent = $A.get("e.force:navigateToSObject");
			navEvent.setParam("recordId", cmp.get("v.recordId"));
			navEvent.fire();
		}
	}
})