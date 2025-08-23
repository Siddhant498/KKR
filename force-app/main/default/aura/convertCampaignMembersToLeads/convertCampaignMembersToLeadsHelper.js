({
	doInit : function(component, event, helper) {
		var action = component.get("c.fireBatchJobCampaignMembersToLeads");
		action.setParams({
            "campId": component.get("v.recordId")
        });
		action.setCallback(this, function(response){
			var state = response.getState();
			if (component.isValid() && state === "SUCCESS") {
				var x = response.getReturnValue();
                this.showToast("Success", "This is a large volume of records to process. Check back later for the conversion to finish.", "success");
			} else {
				this.throwError(response);
			}
			$A.get("e.force:closeQuickAction").fire();
		});
		$A.enqueueAction(action);
	},
	showToast : function(title, message, type) {
		var toastEvent = $A.get("e.force:showToast");
		toastEvent.setParams({
			"title": title,
			"message": message,
			"type": type
		});
		toastEvent.fire();
	},
	throwError : function(response) {
		var errors = response.getError();
		var message = 'Unknown error'; // Default error message
		// Retrieve the error message sent by the server
		if (errors && Array.isArray(errors) && errors.length > 0) {
			if (errors[0].message != null) {
				message = errors[0].message;
			} else if (errors[0].pageErrors != null) {
				message = errors[0].pageErrors[0].message;
			}
		}
		// Display the message
		console.error(errors);
		this.showToast("Error", message, "error");
	}
})