/**
 * Created by duytran on 2/15/19.
 */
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
    // New method to handle meeting group logic
    handleMeetingGroupLogic: function(cmp, selectedMeetingGroups, initialMeetingDays, today, isRequired) {
        console.log("In the HELPER")
        //Check to see if this is being launched as new or Edit, if true, than this is edit.
        if (selectedMeetingGroups.length > 0) {
            var containsGlobal = false; // Flag to check if "Global" is present

            for (var i = 0; i < selectedMeetingGroups.length; i++) {
                console.log(selectedMeetingGroups[i]);
                if (selectedMeetingGroups[i] === 'Global Real Estate IC' || selectedMeetingGroups[i] ===  'Global Real Estate IC - APAC') {                    
                    containsGlobal = true;
                    break; // Exit the loop if "Global" is found
                }
            }

            // Check if 'Global Real Estate IC' is selected
            if (containsGlobal) {
                // Show only Monday  and Tueday values in meeting days
                initialMeetingDays.forEach(function(md) {
                    md.display = (md.icmd.Name.indexOf("Monday") !== -1 || md.icmd.Name.indexOf("Tuesday") !== -1) && md.icmd.IC_Meeting_Date__c > today;
                    console.log('Global is selected.');
                });
            } else if (!containsGlobal) {
                // Show only Monday or Tuesday or Friday values in meeting days
                initialMeetingDays.forEach(function(md) {
                    md.display = (md.icmd.Name.indexOf("Monday") !== -1 || md.icmd.Name.indexOf("Tuesday") !== -1 || md.icmd.Name.indexOf("Friday") !== -1) && md.icmd.IC_Meeting_Date__c > today;
                    console.log('Global is unselected.');
                });
            }

            // Check if 'Asia Real Estate IC' is selected
            if (selectedMeetingGroups.includes('APAC Regional Real Estate IC')) {
                isRequired = true;
            } else if (!selectedMeetingGroups.includes('APAC Regional Real Estate IC')) {
                isRequired = false;
            }
            console.log(isRequired);

            //Set the required field if Asia is selected
            cmp.set("v.requireField", isRequired);

            cmp.set("v.selectedMeetingGroups", selectedMeetingGroups); // Set the updated array
        }
    },
    
    // Helper function to log GA contacts names
    logGAContactsNames: function(cmp) {
        console.log("IN THE HELPER ON LAUNCH");
        var gaCheckbox = cmp.get("v.gaCheckbox");
        var gaContacts = cmp.get("v.gaContacts");
        var gaString = "";
        var gaContactsLength = gaContacts.length;
        console.log(gaCheckbox);
        console.log(gaContacts);
        console.log(gaContactsLength);
        
        if(gaCheckbox){
            for (var i = 0; i < gaContacts.length; i++) {
            console.log(gaContacts[i].Name);
                gaString += gaContacts[i].Name;
                if (i < gaContacts.length - 1) {
                    gaString += ", ";
                }
        	}
			console.log(gaString);            
        } else if(!gaCheckbox){
            gaString = "";
            var gaContactsLength = 0;
        }
        
        //Set the value of the field External_Attendee_Names_Titles__c
        cmp.set("v.meetingRequest.External_Attendee_Names_Titles__c", gaString);
        cmp.set("v.meetingRequest.Number_of_External_Attendees__c", gaContactsLength);
        cmp.set("v.meetingRequest.Include_GA_Colleagues__c", gaCheckbox);
        
        
        
        /*
         * If the checkbox is checked TRUE, RUN for loop, add name plus comma to the array. When its the end just add name no comma
         * If the checkbox is checked FALSE, empty out the fields
         *
         * 
        */
        
    },
    
    searchInternalContactsActionOther : function(cmp, searchValue) {
        console.log(searchValue);
        if (!$A.util.isEmpty(searchValue)) {
            cmp.set("v.showSpinner", true);
            var selectedResults = cmp.get("v.selectedResultsOther");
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
                    cmp.set("v.filteredResultsOther", JSON.parse(returnValue.searchResults));
                    cmp.set("v.searchResultsOther", JSON.parse(returnValue.searchResults));
                    cmp.set("v.searchResultMsgOther", returnValue.searchResultMsg);
                    cmp.set("v.searchResultCssClassOther", returnValue.searchResultCssClass);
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
        var errorMsgNumberList = [];
        var meetingGroups = cmp.get("v.meetingGroups");
        var selectedResults = cmp.get("v.selectedResults");
        

        var noMeetingGroupSelected = true;
        meetingGroups.forEach(function(mg) {
            if (mg.selected) {
                noMeetingGroupSelected = false;
            }
        });
        if (noMeetingGroupSelected) {
            errorMsgList.push('at least one IC group');
        }

        if ($A.util.isEmpty(cmp.get("v.meetingRequest.IC_Meeting_Group__c"))) {
            errorMsgList.push('a primary IC group');
        }

        if ($A.util.isEmpty(cmp.get("v.meetingRequest.Equity_Check_Size__c"))) {
            errorMsgNumberList.push('Equity Check Size');
            console.log(errorMsgNumberList);        
        }

        if ($A.util.isEmpty(cmp.get("v.meetingRequest.Requested_DD_Budget__c"))) {
            errorMsgNumberList.push('Requested DD Budget');
            console.log(errorMsgNumberList);        
        }


        if ($A.util.isEmpty(cmp.get("v.meetingRequest.IC_Meeting_Day__c"))) {
            errorMsgList.push('a Meeting Day');
        }

        if (selectedResults.length <= 0) {
            errorMsgList.push('at least one presenter');
        }

        if (errorMsgList.length <= 0 && errorMsgNumberList.length <= 0) {
            return null;
        }

        var errorMsg = 'Please select ';
        var i = 0;
        if (errorMsgList.length > 0) {
            if (errorMsgList.length > 1) {
                for (i = 0; i < errorMsgList.length - 1; i++) {
                    errorMsg += errorMsgList[i] + ', ';
                }
                errorMsg += ' and ';
            }
            errorMsg += errorMsgList[i] + '.';
        } else {
            errorMsg = ''; // If errorMsgList is empty, set errorMsg to empty string
        }

        var errorMsgNumber = 'Please add ';
        var x = 0;
        if (errorMsgNumberList.length > 0) {
            if (errorMsgNumberList.length > 1) {
                for (x = 0; x < errorMsgNumberList.length - 1; x++) {
                    errorMsgNumber += errorMsgNumberList[x] + ', ';
                }
                errorMsgNumber += ' and ';
            }
            errorMsgNumber += errorMsgNumberList[x] + '.';
        } else {
            errorMsgNumber = ''; // If errorMsgNumberList is empty, set errorMsgNumber to empty string
        }

        errorMsg = errorMsg + ' ' + errorMsgNumber;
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