({
	doInit : function(component, event, helper) {
		this.getAppLabel(component);
		var action = component.get("c.getAccessTokenPortalNew");
         action.setParams({
                     "staging": false
        });
		action.setCallback(this, function(response){
			var state = response.getState();
			if (component.isValid() && state === "SUCCESS") {
				var x = response.getReturnValue();
				component.set("v.accessToken", x);
				this.lookupUser(component);
			} else {
				this.throwError(response);
			}
		});
		$A.enqueueAction(action);
	},
    getAppLabel : function(component) {
		var action = component.get("c.getCurrentAppName");
		action.setCallback(this, function(response){
			var state = response.getState();
			if (state === "SUCCESS") {
                console.log('@@@@ - '+response.getReturnValue());
                component.set("v.appLabel", response.getReturnValue());                          
			}
		});
		$A.enqueueAction(action);
	},  
	lookupUser : function(component) {
		var action = component.get("c.fetchUserPortalNew");
		action.setCallback(this, function(response){
			var state = response.getState();
			if (state === "SUCCESS") {
				component.set("v.userInfo", response.getReturnValue());
				this.getResponse(component);
			}
		});
		$A.enqueueAction(action);
	},
	getResponse : function(component) {
		var action = component.get("c.getCalloutResponseContentsPortalNew");
		var params = {
			
            
             "impersonatorUserName": component.get("v.userInfo.Alias"),
            //"RequestedTime": new Date(),
            "target": component.get("v.simpleRecord.CKA_ID__c"),
            "sourcePlatform" : component.get("v.appLabel"),
            "type": "company",
            "impersonatorName": component.get("v.userInfo.Name")
		};
        console.log('params: ' +JSON.stringify(params));
		action.setParams({
			  "params": params,
            "accessToken": component.get("v.accessToken"),
            "staging": false
		});
		action.setCallback(this, function(response){
			var state = response.getState();
			if (component.isValid() && state === "SUCCESS") {
				var returnValue = response.getReturnValue();
				if (returnValue.statusCode == '200') {
					var body = JSON.parse(returnValue.body);
					window.open(body.url, '_blank');
				} else {
					this.showToast("Error", "The server responded with error code " + returnValue.statusCode + ': ' + returnValue.status, "error");
				}
				console.log('Status: ' + returnValue.status);
				console.log('Status Code: ' + returnValue.statusCode);
				console.log('Body: ' + returnValue.body);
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