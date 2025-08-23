({
    closeModal : function(component, event, helper) {
        var recId = component.get("v.recordId");
        if(recId === undefined){
            window.history.back();
        }else{
            $A.get("e.force:closeQuickAction").fire();
        }
    },

    hasUnsavedChanges : function(component, event, helper) {
        // Check if the child component has unsaved changes
        // capture the parameters from the event
        component.set("v.hasUnsavedChanges", true);

    },

    handleCloseClick : function(component, event, helper) {
        // Check for unsaved changes in child LWC before showing confirmation modal
        var childComponent = component.find("meetingNotesLWC");
        if (childComponent ) {
            if (component.get("v.hasUnsavedChanges")) {
                // Show confirmation modal if there are unsaved changes
                component.set("v.showConfirmModal", true);
            } else {
                // No changes, close immediately
                var recId = component.get("v.recordId");
                if(recId === undefined){
                    window.history.back();
                }else{
                    $A.get("e.force:closeQuickAction").fire();
                }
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
        var recId = component.get("v.recordId");
        if(recId === undefined){
            window.history.back();
        }else{
            $A.get("e.force:closeQuickAction").fire();
        }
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
    }
})