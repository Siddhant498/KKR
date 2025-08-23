({
    /******************************************************************
     * @description save button function
     * @param component
     * @param event
     * @param helper
     *****************************************************************/
    saveMergeContact  : function(component, event, helper) {
        var lookupTO = component.find('lookupTO');
        var lookupFROM = component.find('lookupFROM');
        var fromID = lookupFROM.get('v.selectedId');
        var toID = lookupTO.get('v.selectedId');
        var toName = lookupTO.get('v.selectedName');
        var selectedOptionPills = component.get('v.selectedOptionPills');
        var app = component.get('v.appName');
        var subsumedContactId__c = component.get('v.fromContact_Id__c');
        var survivorContactId__c = component.get('v.toContact_Id__c');
        var MergeContactsList = [];
        component.set("v.isLoading", true);
        for (let key in selectedOptionPills) {
            var Contact_Merge_Request__c = {
                "Approval_Status__c" : "Approve",
                "Requestor__c" : component.get('v.userContactID'),
                "Survivor_Contact__c" : toID,
                "Survivor_Contact_ID__c" : survivorContactId__c,
                "Survivor_Salesforce_Id__c" : toID,
                "Subsumed_Contact__c" : fromID,
                "Subsumed_Contact_ID__c" : subsumedContactId__c,
                "Subsumed_Salesforce_Id__c" : fromID,
                "Originating_App__c" : app
            }
            MergeContactsList.push(Contact_Merge_Request__c);
        }

        console.log(MergeContactsList);
        var action = component.get('c.mergeContacts');
        action.setParams({
            'thisContactMergeList' : MergeContactsList
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            var results = response.getReturnValue();
            console.log('test results &&',results);
            
            if(state === 'SUCCESS' && helper.isValidSalesforceId(results)) { // Check if an Id, consider revising
                helper.showToast("Success!", "The records have been successfully merged.", "success");
                var dismissActionPanel = $A.get("e.force:closeQuickAction");
                dismissActionPanel.fire();

                $A.get("e.force:navigateToSObject").setParams({recordId: results}).fire();
            } else if(state === 'SUCCESS' && helper.isPendingResult(results)){//RIO-113
                helper.showToast("Success!", "Contact Merge request sent for review to Client Services.", "success");
                var dismissActionPanel = $A.get("e.force:closeQuickAction");
                dismissActionPanel.fire();
                
                var winnerId = results.replace('- Pending', '');
                $A.get("e.force:navigateToSObject").setParams({recordId: winnerId}).fire();
            }
            else if (state === 'SUCCESS') {
                console.error('Merge Failed!', results);
                helper.showToast("Merge Failed!", results, "error");
            } else {
                console.log(response.getError());
                var errorMsg = helper.reduceError(response.getError());
                console.error('Merge Failed!', errorMsg);
                helper.showToast("Merge Failed!", errorMsg, "error");
            }
            component.set("v.isLoading", false);
        });
        $A.enqueueAction(action);
    },

    /*********************************************************************
     * @description Event handling function for contacts selected. Performs validation
     * @param component
     * @param event
     * @param helper
     *********************************************************************/
    handleContactDetailsEvent: function(component, event, helper) {

        let rt = event.getParam("recordTypeName");
        let rio = event.getParam("rioContact");
        let Id = event.getParam("recordId");
        let label = event.getParam("recordLabel");
        let defaultContact = event.getParam("defaultContact");
        let ct = event.getParam("contactType");
        let contactIdC = event.getParam("contactId__c");

        if(label == 'Subsumed') {
            component.set("v.fromRioContact", rio);
            component.set("v.fromContactRT", rt);
            component.set("v.recordId", Id)
            component.set("v.fromContactType", ct);
            component.set("v.fromContact_Id__c", contactIdC);
        } else if(label == 'Survivor') {
            component.set("v.toId", Id);
            component.set("v.toRioContact", rio);
            component.set("v.toContactRT", rt);
            component.set("v.toContactType", ct);
            component.set("v.toContact_Id__c", contactIdC);
        }


        /*********************************************************************
         * allow submission based on criteria, default submission is disabled.
         * allow submission if the app is CPGC+ && both contacts aren't rio or null;
         * allow submission if the app is RIO && both contacts aren't null;
         * display error if the app is CPGC+ && subsumed is RIO;
         * *******************************************************************/

        /****************** BEGIN RIO VALIDATION *****************************/
        if(
            component.get("v.appName") === 'RIO' &&
            (component.get("v.toId") !== component.get("v.recordId")) &&
            (component.get("v.toId") !== null && component.get("v.recordId") !== null)
        ) {
            component.set("v.submitDisabled", false);
        }

        /****************** BEGIN KCS VALIDATION *****************************/
        if(
            component.get("v.appName") === 'KCS' &&
            (component.get("v.toId") !== component.get("v.recordId")) &&
            (component.get("v.toId") !== null && component.get("v.recordId") !== null)
        ) {
            component.set("v.submitDisabled", false);
        }

        /****************** BEGIN CPGC VALIDATION ***************************/
        //wrapper validation to check if subsumed is RIO
        if(
            component.get("v.fromRioContact") === true &&
            component.get("v.appName") === 'CPGC+'
        ) {
            component.set("v.submitDisabled", true);
            helper.showToast("Contact Merge Unavailable.", "RIO Contacts cannot be selected as the Subsumed Contact.", "error");
        } else {
            if(
                component.get("v.appName") === 'CPGC+' &&
                (component.get("v.toId") !== null && component.get("v.recordId") !== null) &&
                (component.get("v.toId") !== component.get("v.recordId"))
            ) {
                component.set("v.submitDisabled", false);
            }

            //send merge request email request if app = CPGC+ && both contacts are RIO.
            if(
                (component.get("v.fromRioContact") === true && component.get("v.toRioContact") === true) &&
                (component.get("v.toId") !== component.get("v.recordId")) &&
                component.get("v.appName") === 'CPGC+'
            ) {
                component.set("v.submitDisabled", true);
                var action4 = component.get("c.sendMergeRequestEmail");
                action4.setParams({
                    'subsumedId': component.get("v.recordId"),
                    'survivorId': component.get("v.toId")
                });

                action4.setCallback(this, function (response) {

                    var state = response.getState();
                    var results = response.getReturnValue();

                    if(state === 'SUCCESS') {
                        var successMsg = "RIO Contacts cannot be merged. An email has been sent to Client Services and CPG Central Support.";
                        helper.showToast("Contact Merge Unavailable", successMsg, "success");
                    } else {
                        var errorMsg = response.getReturnValue();
                        helper.showToast("An error occurred. Please contact your System Administrator", errorMsg, "error");
                    }

                });
                $A.enqueueAction(action4);

            }
        }

    },

    /*******************************************************************
     * @description Event handling function - nulls Subsumed values removal click
     * @param component
     * @param event
     * @param helper
     ******************************************************************/
    handleRemovedSelectionEvent : function(component, event, helper) {
        component.set("v.submitDisabled", true);
        let lookupLabel = event.getParam("name");
        if(lookupLabel === 'Subsumed') {
            component.set("v.fromContact_Id__c", null);
            component.set("v.fromRioContact", null);
        }
    },

    /*******************************************************************
     * @description Event handling function - on close button click
     * @param component
     * @param event
     * @param helper
     *******************************************************************/
    handleClose  : function(component, event, helper) {
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();
    },

    /*******************************************************************
     * @description navigation to survivor
     * @param component
     * @param event
     * @param helper
     ******************************************************************/
    handleNavSurvivor : function(component, event, helper) {
        var toId = component.get("v.toId");
        var pageRef = {
            type: "standard__recordPage",
            attributes: {
                "objectApiName": "Contact",
                "actionName": "view",
                "recordId": toId,
            },
        }
        var navService = component.find("navService");
        event.preventDefault();
        //navService.navigate(pageRef);
        window.open('/' + toId, "_blank");
    },

    /*******************************************************************
     * @description navigation to subsumed
     * @param component
     * @param event
     * @param helper
     *******************************************************************/
    handleNavSubsumed : function(component, event, helper) {
        var Id = component.get("v.recordId");
        var pageRef = {
            type: "standard__recordPage",
            attributes: {
                "objectApiName": "Contact",
                "actionName": "view",
                "recordId": Id,
            }
        }
        var navService = component.find("navService");
        event.preventDefault();
        window.open('/' + Id, "_blank");
        //navService.navigate(pageRef);
    },

    /******************************************************************
     * @description initialization
     * @param component
     * @param event
     * @param helper
     *******************************************************************/
    doInit : function(component, event, helper) {
        var action = component.get("c.getContactDetails");
        action.setParams({
            'ContactID' : component.get("v.recordId")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();

            if(state === "SUCCESS") {
                var returnValue = response.getReturnValue();
                console.log(returnValue);
                var selectedOptionPills = [];
                var pill = {
                    label : returnValue.Name,
                    name : returnValue.Id,
                    iconName : 'standard:contact'

                }
                selectedOptionPills.push(pill);
                component.set('v.selectedOptionPills', selectedOptionPills);
                console.log(selectedOptionPills);

            } else {
                console.log(response.getError());
            }
        });
        $A.enqueueAction(action);

        var action2 = component.get("c.getUserContact");
        action2.setParams({
            'UserID' : $A.get("$SObjectType.CurrentUser.Id")
        });

        console.log($A.get("$SObjectType.CurrentUser.Id"));

        action2.setCallback(this, function(response) {
            var state = response.getState();

            if(state === "SUCCESS") {
                var returnValue = response.getReturnValue();
                component.set('v.userContactID', returnValue.Id);
            } else {
                console.log(response.getError());
            }
        });
        $A.enqueueAction(action2);

        var action3 = component.get("c.getAppName");
        action3.setCallback(this, function(response) {

            var state = response.getState();
            if(state === "SUCCESS") {
                var returnValue = response.getReturnValue();
                console.log('appname:', returnValue);

                /**
                * Filters for search components -
                * CKA Accounts only. Internal contacts disallowed for CPGC+.
                * Only RIO contacts for RIO.
                **/
                if(returnValue === 'CPGC+') {
                    component.set("v.filters", "RecordType.DeveloperName != 'Internal_Contact' AND Account.RecordType.Name = 'CKA'")
                } else if (returnValue === 'RIO') {
                    // FECS-9136 Removed: component.set("v.filters", "Account.RecordType.Name = 'CKA' AND RIO_Contact__c != FALSE");
                    component.set("v.filters", "(Account.RecordType.Name = 'CKA' OR RecordType.DeveloperName = 'Internal_Contact') AND RIO_Contact__c = TRUE");
                } else if (returnValue === 'KCS'){
                    component.set("v.filters", "RecordType.DeveloperName != 'Internal_Contact' AND Account.RecordType.Name = 'CKA'");
                } else {
                    var errorMsg = "Access restricted for this app.";
                    console.log(errorMsg);
                    helper.showToast("Merge Failed!", errorMsg, "error");
                }
                component.set("v.appName", returnValue);

            } else {
                console.log(response.getError());
                var errorMsg = helper.reduceError(response.getError());
                console.error('Merge Failed!', errorMsg);
                helper.showToast("Merge Failed!", errorMsg, "error");
            }
        });
        $A.enqueueAction(action3);
    }
})