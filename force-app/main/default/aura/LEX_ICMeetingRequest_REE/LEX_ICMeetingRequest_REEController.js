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
                console.log(returnValue.Industry);
                cmp.set("v.selectedResults", JSON.parse(returnValue.selectedResults));
                cmp.set("v.selectedResultsOther", JSON.parse(returnValue.selectedResultsOther));
                cmp.set("v.filteredResults", JSON.parse(returnValue.searchResults));
                cmp.set("v.searchResults", JSON.parse(returnValue.searchResults));
                cmp.set("v.dealTeamMembers", JSON.parse(returnValue.dealTeamMembers));
                cmp.set("v.sObjName", returnValue.sObjName);
                cmp.set("v.dtmIdsJSON", returnValue.dtmIdsJSON);
                cmp.set("v.adhoc", (JSON.parse(returnValue.adhoc) == 'true'?true:false));
                cmp.set("v.gaCheckbox", (JSON.parse(returnValue.gaCheckbox) == 'true'?true:false));
                cmp.set("v.meetingGroups", JSON.parse(returnValue.meetingGroups));
                cmp.set("v.meetingDays", JSON.parse(returnValue.meetingDays));
                cmp.set("v.timeRequestedOptions", JSON.parse(returnValue.timeRequestedOptions));
                cmp.set("v.countrySubCommitteeOptions", JSON.parse(returnValue.countrySubCommitteeOptions));
                cmp.set("v.gaContacts", JSON.parse(returnValue.gaContacts));
                cmp.set("v.meetingRequest", JSON.parse(returnValue.meetingRequest));
                cmp.set("v.Industry", returnValue.Industry);
                var GICSID = returnValue.GICS_Id__c;
                var GICSLIST = [];
                GICSLIST.push(GICSID);
                cmp.set('v.currentTags', GICSLIST);
                console.log(GICSLIST);
                var GICSNAME = returnValue.GICSName;
                cmp.set('v.currentFilterValue', GICSNAME);
                console.log(GICSNAME);
                var selectedMeetingGroups = cmp.get("v.selectedMeetingGroups");  //USE THIS ARRAY FOR UNIFORMITY
                var selectedMeetingGroup = cmp.get("v.meetingGroups");
                var isRequired = cmp.get("v.requireField");                			          
                var initialMeetingDays = cmp.get("v.meetingDays");
                var today = $A.localizationService.formatDate(new Date(), "YYYY-MM-DD");
                
                helper.logGAContactsNames(cmp);
                
                for (var i = 0; i < selectedMeetingGroup.length; i++) {
                    if(selectedMeetingGroup[i].selected){
                        selectedMeetingGroups.push(selectedMeetingGroup[i].icmg.Name);
                    }    
                }

                /*
                case 1: if user clicks edit and box (Include GA Colleagues?), in apex, query Include GA Colleagues? from ICMR is already checked, in inialize, check to see if box is checked, and if true, than call helper method to get names and put in fields
                case 2: when user checks the box from the start or edit button (doesnt matter), have a listener on check to see if box is check and if so, call the method in the main controller that calls the helper to loop through array of names and add to fields
                case 3: 

                */
                
                console.log(selectedMeetingGroups);
                console.log(selectedMeetingGroups.length === 0);
                console.log(selectedMeetingGroups.length > 0);
                console.log(selectedMeetingGroups.length);
                
                
                helper.handleMeetingGroupLogic(cmp, selectedMeetingGroups, initialMeetingDays, today, isRequired);
               
                
                // Set up styling for edit mode
                if (returnValue.sObjName == 'IC_Meeting_Request__c') {
                    var editModeStyle = "padding-top: 2em;" +
                        "margin: auto;" +
                        "border-radius: 0.5em;" +
                        "box-shadow: 0 2px 2px 0 rgba(0, 0, 0, 0.10);" +
                        "border: 1px solid rgb(221, 219, 218);" +
                        "padding: 2em 2em 5em 2em;";
                    if (!$A.get("$Browser.isPhone")) {
                        editModeStyle += "width: 60%;min-width: 100%;";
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

    onkeyupSearchInternalContactOther : function(cmp, event, helper) {
        event.preventDefault();
        var keyCode = event.keyCode;
        var searchValue = event.target.value;
        if (keyCode === 13) {
            helper.searchInternalContactsActionOther(cmp, searchValue);
        } else {
            cmp.set("v.searchResultMsgOther", "");
            var searchResults = cmp.get("v.searchResultsOther");
            if (!$A.util.isEmpty(searchResults) && searchResults.length > 0) {
                if (keyCode === 8 || keyCode === 46) {
                    helper.filterSearchResults(cmp, searchValue, searchResults);
                } else {
                    helper.filterSearchResults(cmp, searchValue, cmp.get("v.filteredResultsOther"));
                }
            }
        }
    },
    callGAHelper : function(cmp, event, helper) {
        helper.logGAContactsNames(cmp);
    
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

    unselectResultOther : function(cmp, event, helper) {
        var selectedItem = event.currentTarget;
        if (!$A.util.isEmpty(selectedItem) && !$A.util.isEmpty(selectedItem.dataset)) {
            var index = selectedItem.dataset.index;
            var selectedResults = cmp.get("v.selectedResultsOther");
            var presenter = selectedResults[index];
            selectedResults.splice(index, 1);
            presenter.selected = false;
            console.log(presenter);

            var originAttribute = "v." + presenter.attributeName;
            if (originAttribute == "v.filteredResults")
                originAttribute = "v.filteredResultsOther";

            var originList = cmp.get(originAttribute);
            originList.push(presenter);
            if (presenter.attributeName == 'filteredResultsOther') {
                var searchResults = cmp.get("v.searchResultsOther");
                searchResults.push(presenter);
                cmp.set("v.searchResultsOther", searchResults);
            }
            cmp.set("v.selectedResultsOther", selectedResults);
            cmp.set(originAttribute, originList);
        }

        //helper.reevaluateFieldLevelError(cmp);
    },

    selectResultOther : function(cmp, event, helper) {
        var selectedItem = event.currentTarget;
        if (!$A.util.isEmpty(selectedItem) && !$A.util.isEmpty(selectedItem.dataset)) {
            var index = selectedItem.dataset.index;
            var originAttribute = "v." + selectedItem.dataset.origin;
            var originList = cmp.get(originAttribute);
            var presenter = originList[index];
            if (presenter.attributeName == 'filteredResultsOther') {
                helper.removeFromSearchResults(cmp, presenter.presenterId);
            }
            originList.splice(index, 1);
            presenter.selected = true;
            console.log(presenter);

            var selectedResults = cmp.get("v.selectedResultsOther");
            selectedResults.push(presenter);
            cmp.set("v.selectedResultsOther", selectedResults);
            cmp.set(originAttribute, originList);

            var searchInput = document.getElementById("search-internal-contact-other");
            searchInput.value = "";
            searchInput.focus();
        }

        //helper.reevaluateFieldLevelError(cmp);
    },

    toggleMeetingGroup : function(cmp, event, helper) {
        console.log("toggleMeetingGroup is running");
        var selectedCmp = event.getSource();
        var meetingDays = cmp.get("v.meetingDays");
        var countrySubCommitteeOptionspL = cmp.get("v.countrySubCommitteeOptions");
        var isAdHoc = cmp.get("v.adhoc");
        var isRequired = cmp.get("v.requireField");
        if (!$A.util.isEmpty(selectedCmp)) {
            var index = selectedCmp.get("v.value");
            console.log(index);
            var meetingGroups = cmp.get("v.meetingGroups");
            var selectedMeetingGroups = cmp.get("v.selectedMeetingGroups");
            console.log(selectedMeetingGroups);
            var selected = meetingGroups[index].selected;
            meetingGroups[index].selected = !selected;
            cmp.set("v.meetingGroups", meetingGroups);
            
            // Update the array based on selection
        var selectedGroupId = meetingGroups[index].icmg.Name;
        if (!selected) {
            // If the meeting group was selected, add it to the array
            selectedMeetingGroups.push(selectedGroupId);
        } else {
            // If the meeting group was deselected, remove it from the array
            var indexToRemove = selectedMeetingGroups.indexOf(selectedGroupId);
            if (indexToRemove !== -1) {
                selectedMeetingGroups.splice(indexToRemove, 1);
            }
        }
        console.log(selectedMeetingGroups);
        cmp.set("v.selectedMeetingGroups", selectedMeetingGroups); // Set the updated array

            var primaryMeetingGroup = cmp.get("v.meetingRequest.IC_Meeting_Group__c");
            //var primaryDayGroup = "NOT FOUND";
            //var recalculateMeetingDays = false;
            if (selected) {
                if (meetingGroups[index].icmg.Id == primaryMeetingGroup) {
                    primaryMeetingGroup = "";
                    //primaryDayGroup = "NOT FOUND";
                }
            } else {
                if ($A.util.isEmpty(primaryMeetingGroup)) {
                    primaryMeetingGroup = meetingGroups[index].icmg.Id;
                    //primaryDayGroup = meetingGroups[index].icmg.Default_Day_Group__c;
                    //recalculateMeetingDays = true;
                }
            }

            if ($A.util.isEmpty(primaryMeetingGroup)) {
                var i;
                for (i = 0; i < meetingGroups.length; i++) {
                    if (meetingGroups[i].selected) {
                        primaryMeetingGroup = meetingGroups[i].icmg.Id;
                        //primaryDayGroup = meetingGroups[i].icmg.Default_Day_Group__c;
                        //recalculateMeetingDays = true;
                        break;
                    }
                }
            }
            cmp.set("v.meetingRequest.IC_Meeting_Group__c", primaryMeetingGroup);
            
            var today = $A.localizationService.formatDate(new Date(), "YYYY-MM-DD");
            // Check if 'Global Real Estate IC' is selected
        	if ((selectedMeetingGroups.includes('Global Real Estate IC')|| selectedMeetingGroups.includes('Global Real Estate IC - APAC')) && !isAdHoc && selectedMeetingGroups.length > 0) {
           		// Show only Monday values in meeting days
            	meetingDays.forEach(function(md) {
                	md.display = (md.icmd.Name.indexOf("Monday") !== -1 || md.icmd.Name.indexOf("Tuesday") !== -1) && md.icmd.IC_Meeting_Date__c > today;
                    console.log('Global is selected.');
            	});
        	} else if (!selectedMeetingGroups.includes('Global Real Estate IC') && !selectedMeetingGroups.includes('Global Real Estate IC - APAC') && !isAdHoc && selectedMeetingGroups.length > 0) {
    			// Show only Monday or Friday values in meeting days
    			meetingDays.forEach(function(md) {
        			md.display = (md.icmd.Name.indexOf("Monday") !== -1 || md.icmd.Name.indexOf("Tuesday") !== -1 || md.icmd.Name.indexOf("Friday") !== -1) && md.icmd.IC_Meeting_Date__c > today;
                    console.log('Global is unselected.');
    			});
			}
            
            // Check if 'Asia Real Estate IC' is selected
        	if (selectedMeetingGroups.includes('APAC Regional Real Estate IC') && !isAdHoc && selectedMeetingGroups.length > 0) {
                console.log(selectedMeetingGroups);
                console.log(isAdHoc);
                console.log(countrySubCommitteeOptionspL);
              
            	// countrySubCommitteeOptionspL.forEach(function(md) {
                // 	md.display = !md.label.includes("NA");
                //     console.log(md);
                //     //console.log('Filtered out NA');
            	// });

                countrySubCommitteeOptionspL = countrySubCommitteeOptionspL.filter(function(md) {
                    return md.label.indexOf("NA") === -1;
                });
                
                
           		isRequired = true;
            } else if (!selectedMeetingGroups.includes('Asia Real Estate IC') && !isAdHoc && selectedMeetingGroups.length > 0) {
           		isRequired = false;
        	} else if(!selectedMeetingGroups.includes('Asia Real Estate IC') && !isAdHoc && selectedMeetingGroups.length === 0) {
                isRequired = false;
         }
            console.log(isRequired);
            
            //Set the required field if Asia is selected
            cmp.set("v.requireField", isRequired);

        	// Set the updated meeting days
        	cmp.set("v.meetingDays", meetingDays);

            cmp.set("v.countrySubCommitteeOptions", countrySubCommitteeOptionspL);

            /*if (recalculateMeetingDays) {
                var icmrMeetingDay = cmp.get("v.meetingRequest.IC_Meeting_Day__c");
                meetingDays.forEach(function(md) {
                    md.display = !$A.util.isEmpty(md.icmd.Day_Group__c) && (md.icmd.Day_Group__c).indexOf(primaryDayGroup) > -1;
                    if (!md.display && !$A.util.isEmpty(icmrMeetingDay) && icmrMeetingDay == md.icmd.Id) {
                        cmp.set("v.meetingRequest.IC_Meeting_Day__c", null);
                    }
                });
                cmp.set("v.meetingDays", meetingDays);

            }*/
        }

        //helper.reevaluateFieldLevelError(cmp);
    },

    onchangeMeetingGroup : function(cmp, event, helper) {
        var value = cmp.get("v.meetingRequest.IC_Meeting_Group__c");
        console.log('value: ' + value);
        var meetingDays = cmp.get("v.meetingDays");
        var isAdHoc = cmp.get("v.adhoc");
        var selectedMeetingGroups = cmp.get("v.selectedMeetingGroups");
        console.log(selectedMeetingGroups);
        console.log('isAdHoc: ' + isAdHoc);
		if ($A.util.isEmpty(value)) {
                meetingDays.forEach(function(md) {
                    md.display = false;
                });
                cmp.set("v.meetingRequest.IC_Meeting_Day__c", null);
        } else {
            var icmrMeetingDay = cmp.get("v.meetingRequest.IC_Meeting_Day__c");
            if (isAdHoc) {
                meetingDays.forEach(function(md) {
                    md.display = md.icmd.Day_Group__c == 'Group 2';
                    if (!md.display && !$A.util.isEmpty(icmrMeetingDay) && icmrMeetingDay == md.icmd.Id) {
                        cmp.set("v.meetingRequest.IC_Meeting_Day__c", null);
                    }
                });
                console.log(meetingDays);
                cmp.set("v.meetingDays", meetingDays);
            } else {
                var today = $A.localizationService.formatDate(new Date(), "YYYY-MM-DD");
                var primaryDayGroup = "NOT FOUND";
                cmp.get("v.meetingGroups").forEach(function(mg) {
                    if (mg.icmg.Id == value) {
                        primaryDayGroup = mg.icmg.Default_Day_Group__c;
                    }
                });
                
                 
                // Check if ad hoc is false and 'Global Real Estate IC' is selected
            if (!isAdHoc && selectedMeetingGroups.includes('Global Real Estate IC')) {
                // Show only Monday values in meeting days
                meetingDays.forEach(function(md) {
                    md.display = (md.icmd.Name.indexOf("Monday") !== -1 || md.icmd.Name.indexOf("Tuesday") !== -1) && !$A.util.isEmpty(md.icmd.Day_Group__c) && (md.icmd.Day_Group__c).indexOf(primaryDayGroup) > -1 && md.icmd.IC_Meeting_Date__c > today;
                    console.log(md.icmd.Name);
                    console.log(md.display);
                	});
            	}
                
                console.log(meetingDays);
                
                meetingDays.forEach(function(md) {
                    console.log(md.icmd);
                    console.log(md.icmd.Day_Group__c);
                    console.log(md.icmd.Day_Group__c.indexOf(primaryDayGroup));
                    console.log(md.icmd.IC_Meeting_Date__c > today);
                    console.log(md.icmd.IC_Meeting_Date__c);
                    console.log(today);
                    console.log(icmrMeetingDay);
                    console.log(icmrMeetingDay == md.icmd.Id);
                    md.display = !$A.util.isEmpty(md.icmd.Day_Group__c) && (md.icmd.Day_Group__c).indexOf(primaryDayGroup) > -1 && md.icmd.IC_Meeting_Date__c > today;
					console.log(md.display);                    
                    if (!md.display && !$A.util.isEmpty(icmrMeetingDay) && icmrMeetingDay == md.icmd.Id) {
                        cmp.set("v.meetingRequest.IC_Meeting_Day__c", null);
                    }
                });
              
            }
            
            console.log(meetingDays);
        }
        cmp.set("v.meetingDays", meetingDays);
        //cmp.set("v.adhoc", false);
    },

    handlePrimaryICGroupChange: function(component, event, helper) {
        var selectedValue = event.getSource().get("v.value");
        console.log(selectedValue);
        component.set("v.isUSRealEstateICSelected", selectedValue === "US Real Estate IC");
    },

    onchangeTimeRequested : function(cmp, event, helper) {
        var value = event.getParam("value");
        if (!$A.util.isEmpty(value)) {
            var timeRequested = parseInt((value + "").replace(/\D/g,''));
            cmp.set("v.requestReasonRequired", timeRequested >= 60);
        }
    },

    
    // getGAContacts: function(component, event, helper) {
    //     var action = component.get("c.getGAContacts");
    //     console.log(action);
    //     action.setCallback(this, function(response) {
    //         var state = response.getState();
    //         if (state === "SUCCESS") {
    //             component.set("v.gaContacts", response.getReturnValue());
    //         } else {
    //             console.log("Failed with state: " + state);
    //         }
    //     });
    //     $A.enqueueAction(action);
    // },

    saveRecord : function(cmp, event, helper) {
        cmp.set("v.showSpinner", true);
        var fieldLevelError = helper.fieldLevelErrorCheck(cmp);
        if ($A.util.isEmpty(fieldLevelError)) {
            var action = cmp.get("c.saveMeetingRequest");
            console.log(cmp.get('v.recordid'));
            var currentTags = cmp.get('v.currentTags');
            var currentTagsList = [];
            var foundValue = false;
            for (let key in currentTags) {
                if (currentTags[key] != null && currentTags[key] != undefined && currentTags[key] != "") {
                    foundValue = true;
                }
            }
            console.log(currentTagsList);
            console.log(currentTagsList);
			if (currentTags == null || currentTags == undefined || !foundValue){
                cmp.set("v.showSpinner", false);
				var toastEvent = $A.get("e.force:showToast");
				toastEvent.setParams({
					"type": "error",
					"message": "Must select a GICS Type to Save record."
				});
				toastEvent.fire();
			} else {
                console.log(currentTags);
                var params = {
                    'meetingRequestJSON' : JSON.stringify(cmp.get("v.meetingRequest")),
                    'meetingGroupsJSON' : JSON.stringify(cmp.get("v.meetingGroups")),
                    'selectedResultsJSON' : JSON.stringify(cmp.get("v.selectedResults")),
                    'selectedResultsOtherJSON' : JSON.stringify(cmp.get("v.selectedResultsOther")),
                    'adhoc' : cmp.get("v.adhoc"),
                    'currentTags' : JSON.stringify(cmp.get('v.currentTags'))
                };
                action.setParam('params', params);
                action.setCallback(this, function(response) {
                    console.log("LEX_ICMeetingRequest.saveRecord");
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
                                } else if (cmp.get("v.sObjName") == "IC_Meeting_Request__c") {
                                    cmp.set("v.showSpinner", false);
                                    var navEvent = $A.get("e.force:navigateToSObject");
                                    navEvent.setParam("recordId", cmp.get("v.recordId"));
                                    navEvent.fire();
                                }
                            } else {
                                cmp.set("v.pageIsReady", false);
                                cmp.set("v.lightningOutMsg", "Your ICMR was successfully created. Please close the modal.");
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
        }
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
    },	
	processXNEvent: function(component, event,helper) {
		var eventType = event.getParams().eventType;
		if(eventType === "ButtonClick") {
            var selected = event.getParam("selectedElement");
            var checked = event.getParam("checked");
            if (checked) {
                component.set('v.currentTags', selected);
            } else {
                component.set('v.currentTags', null);
            }
		} else if (eventType === "GIGSLoaded") {
            var timer = 3;
            var interval = setInterval(function() {
                timer = timer-1;
                if(timer == 0) {  
                    console.log('GIGSLoaded');
                    component.set('v.showSpinner',false);
                    clearInterval(interval);
                }
            },1000);

        }
    }

})