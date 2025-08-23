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

        if ($A.util.isEmpty(cmp.get("v.meetingRequest.IC_Meeting_Day__c"))) {
            errorMsgList.push('a Meeting Day');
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