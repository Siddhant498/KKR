({
	processXNEvent: function(component, event,helper) {
		var eventType = event.getParams().eventType;
		if(eventType === "ButtonClick") {
            var selected = event.getParam("selectedElement");
            var checked = event.getParam("checked");
            console.log(checked);
            if (checked) {
                component.set('v.currentTags', selected);
            } else {
                component.set('v.currentTags', null);
            }
		} else if (eventType === "GIGSLoaded") {
		    console.log('GICSLoaded');
            var timer = 1;
            var interval = setInterval(function() {
                timer = timer-1;
                if(timer == 0) {  
                    console.log('GIGSLoaded');
                    component.set('v.showSpinner',false);
                    clearInterval(interval);
                }
            },1000);

        }
    },
    SaveGICS: function(component, event,helper) {
        var currentTags = component.get('v.currentTags');
        var foundValue = false;
        for (let key in currentTags) {
            if (currentTags[key] != null && currentTags[key] != undefined && currentTags[key] != "") {
                foundValue = true;
            }
        }
        if (currentTags == null || currentTags == undefined || !foundValue) {
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "type": "error",
                "message": "Must select a GICS Type to Save record."
            });
            toastEvent.fire();
        } else {
            var theTag = currentTags[0];
            var action = component.get("c.GICSSave");
            console.log(theTag);
    
                action.setParams({
                    GICSID : String(theTag),
                    thisRecordID : component.get('v.recordId')
                });
                action.setCallback(this,function(response){
                    var state = response.getState();
                    if (state === 'SUCCESS'){
                        $A.get('e.force:refreshView').fire();
                        var dismissActionPanel = $A.get("e.force:closeQuickAction");
                        dismissActionPanel.fire();
                    } else {
                         //do something
                    }
                });
                $A.enqueueAction(action);
        }
    },
    doInit: function(component, event,helper) {
        var action = component.get("c.initializeGICS");
        action.setParams({
            thisRecordID : component.get('v.recordId')
        });
        action.setCallback(this,function(response){
            var state = response.getState();
            if (state === 'SUCCESS'){
                console.log('SUCCESS');
                var returnValue = response.getReturnValue();
                var GICSID = returnValue['GICSID'];
                var GICSIDList = [];
                GICSIDList.push(GICSID);
                $A.createComponent(
					"c:GICS_Options",
					{
						"aura:id": "findableAuraId",
						"selectedOptions": GICSIDList,
						"selectedFilter": returnValue['GICSName'],
                        "entityId": component.get('v.recordId'),
                        "Industry": returnValue['Industry']
						
					},
					function(newButton, status, errorMessage){
						//Add the new button to the body array
						if (status === "SUCCESS") {
							var body = component.get("v.body");
							body.push(newButton);
							component.set("v.body", body);
						}
						else if (status === "INCOMPLETE") {
							console.log("No response from server or client is offline.")
							// Show offline error
						}
						else if (status === "ERROR") {
							console.log("Error: " + errorMessage);
							// Show error message
						}
					}
				);
            } else {
                console.log('FAILFAIL');
            }
        });
        $A.enqueueAction(action);
        component.get('v.loadingVar', false);
    },
    handleExit: function(component, event,helper) {
        $A.get('e.force:refreshView').fire();
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();
    }
})