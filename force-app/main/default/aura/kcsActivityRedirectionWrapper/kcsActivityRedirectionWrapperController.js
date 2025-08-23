({
    doInit: function(component, event, helper) {
        var action = component.get("c.fetchActivityRecordId");        
        var recordId = component.get("v.recordId");
       
        if(recordId.startsWith("00U")){  
            action.setParams({
                param: recordId
            });
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                     component.set("v.isVisible",true);
                    var evt = response.getReturnValue();
                    if(evt.length >0){
                         component.set("v.actRecordId", evt[0].Activity_Extension__c);
                        if(evt[0].WhatId){
                            component.set("v.sourceInitiated", evt[0].WhatId);
                        }else if(evt[0].WhoId){
                            component.set("v.sourceInitiated", evt[0].WhoId);
                        }
                    }
                   ///  helper.redirectToInteraction(component,  response.getReturnValue());
                } else if (state === "ERROR") {               
                }
            });
            $A.enqueueAction(action);            
        }else{
             component.set("v.isVisible",true);
            component.set("v.actRecordId",recordId);
             component.set("v.sourceInitiated", recordId);
        }
    },
    
    
    closeModal : function(component, event, helper) {
       // window.history.back();
        var recordId = component.get("v.sourceInitiated");
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": recordId,
            "slideDevName": "detail"
        });
        navEvt.fire();       
    }, 
    // START : KS1-4116 Changes
    openVFPage : function(component, event, helper) {
        // Define the URL of the Visualforce page
        var actId = component.get("v.actRecordId");
       var url = '/apex/KCSGenerateWordVfPage?wordReport=word&Id=' + actId;
        
        // Use window.open to open the generated URL
        window.open(url, '_self');
    },

    hasUnsavedChanges : function(component, event, helper) {
        // Check if the child component has unsaved changes
        // capture the parameters from the event
        component.set("v.hasUnsavedChanges", true);

    },

    handleCloseClick : function(component, event, helper) {
        // Show confirmation modal
        // component.set("v.showConfirmModal", true);
        // Check for unsaved changes in child LWC before showing confirmation modal
        var childComponent = component.find("meetingNotesLWC");
        if (childComponent) {
            if (component.get("v.hasUnsavedChanges")) {
                // Show confirmation modal if there are unsaved changes
                component.set("v.showConfirmModal", true);
            } else {
                var recordId = component.get("v.sourceInitiated");
                var navEvt = $A.get("e.force:navigateToSObject");
                navEvt.setParams({
                    "recordId": recordId,
                    "slideDevName": "detail"
                });
                navEvt.fire();
            }
        }
    },
    handleGoBack : function(component, event, helper) {
        // Hide confirmation modal, return to main modal
        component.set("v.showConfirmModal", false);
    },
    handleCloseWithoutSaving : function(component, event, helper) {
        // Discard changes and close modal
        component.set("v.showConfirmModal", false);
    },

    handleSaveAndClose : function(component, event, helper) {
        // Save changes and close modal
        // Call child component's save method
        component.set("v.showSpinner", true);
        var childComponent = component.find("meetingNotesLWC");
        if (childComponent && typeof childComponent.handleSubmit === "function") {
            childComponent.handleSubmit();
        } else {
            console.error("Child component not found or does not have a save method.");
        }
        component.set("v.showConfirmModal", false);
    },

     // END : KS1-4116 Changes
    // KS1-4300 Changes - Start
    handleCloseModal : function(component, event, helper) {
        console.log('In close modal window aura---');
        component.set("v.showConfirmModal", false);
    	component.set("v.isVisible", false);
        
        window.history.back();
        // window.setTimeout(
        //     $A.getCallback(function() {
        //         // $A.get('e.force:refreshView').fire();
        //         $A.get("e.force:closeQuickAction").fire();
        //     }), 5000
        // );

	} // KS1-4300 Changes - End
})