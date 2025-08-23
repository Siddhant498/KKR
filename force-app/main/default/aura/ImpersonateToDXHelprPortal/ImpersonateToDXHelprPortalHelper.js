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
                console.log(response.getReturnValue());
                component.set("v.userInfo", response.getReturnValue());
                this.checkRIOContact(component);
                
            }
        });
        $A.enqueueAction(action);
    },
    
    checkRIOContact : function(component) {
        var rioContact = component.get("v.simpleRecord.RIO_Contact__c");
        var appLabel = component.get("v.appLabel");
        this.getResponse(component);
        
        /*if(rioContact == true && appLabel == 'CPGC'){
            this.showToast("Error", "Impersonation not available", "error");
        }else{
            this.getResponse(component);
        }*/
        
    },
    getResponse : function(component) {
        var action = component.get("c.getCalloutResponseContentsPortalNew");
        var params = {
             "impersonatorUserName": component.get("v.userInfo.Alias"),
            //"RequestedTime": new Date(),
            "target": component.get("v.simpleRecord.Contact_Id__c"),
            "sourcePlatform" : component.get("v.appLabel"),
            "type": "contact",
            "impersonatorName": component.get("v.userInfo.Name")
        };
        action.setParams({
           // "url": '',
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
                console.log('***********'+component.get("v.userInfo"));
         			console.log(component.get("v.userInfo.Name"));
                console.log('execURL:*************11 ' + returnValue.execURL);
                console.log('Status: ' + returnValue.status);
                console.log('Status Code: ' + returnValue.statusCode);
                console.log('Body: ' + returnValue.body);
                console.log('Body: ' + returnValue.body.url);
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