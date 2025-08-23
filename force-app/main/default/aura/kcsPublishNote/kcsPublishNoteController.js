({
    doInit: function(component, event, helper) {
        
        var recordId = component.get("v.recordId");
         helper.fetchData(component); 
    },
    
    handleRowSelection: function(component, event, helper) {
        var selectedRows = event.getParam('selectedRows');
        var selectedEmailIds =[];// component.get("v.selectedEmailId");
        for (var i = 0; i < selectedRows.length; i++) {
            selectedEmailIds.push(selectedRows[i].Email);
            console.log('selectedEmailId:'+selectedEmailIds);
        }
        if(selectedEmailIds.length === 0){
            component.set("v.isButtonDisable", true);
        }else{
            component.set("v.isButtonDisable", false);
        }
        component.set("v.selectedEmailId", selectedEmailIds);
    },
    
    handlePublish: function(component, event, helper) {
        var selectedEmailId1 = component.get("v.selectedEmailId");
        component.set("v.selectedEmailId", selectedEmailId1);
        component.set("v.showSpinner", true);
        var recordId = component.get("v.recordId");
        var action = component.get("c.publishNotes");
        console.log('EmailId1:'+selectedEmailId1);
        action.setParams({
            recipientList: selectedEmailId1,
            recordId:recordId
            
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log('RecordID:'+response.getReturnValue());
                component.set("v.isPublished", response.getReturnValue());
                component.set("v.showSpinner", false);
                component.set("v.isSuccess", true);
            } else if (state === "ERROR") { 
                component.set("v.showSpinner", false);
                component.set("v.isSuccess", false);
            }
        });
        $A.enqueueAction(action); 
    },
    
    redirectToRecord: function(component, event, helper) {
        // Get the recordId or any other necessary data
        var recordId = component.get("v.recordId");
        
        // Redirect to the record page
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": recordId,
            "slideDevName": "detail"
        });
        navEvt.fire();
    }
        
})