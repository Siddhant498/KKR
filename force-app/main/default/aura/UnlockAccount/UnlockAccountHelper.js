({
    doInit : function(component, event, helper) {
        var action = component.get("c.getAccessToken");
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
    lookupUser : function(component) {
        var action = component.get("c.fetchUser");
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
        var action = component.get("c.getCalloutResponseContents");
        var params = {
            "Username": component.get("v.simpleRecord.Portal_Username__c")
        };
        action.setParams({
            "url": '/api/UnlockAccount',
            "params": params,
            "accessToken": component.get("v.accessToken")
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if (component.isValid() && state === "SUCCESS") {
                var returnValue = response.getReturnValue();
                if (returnValue.statusCode == '200') {
                    var returnBody = JSON.parse(returnValue.body);
                    if (returnBody.Success) {
                        this.showToast("Success", returnBody.Message, "success");
                    } else {
                        this.showToast("Error", returnBody.Message, "error");
                    }
                } else {
                    this.showToast("Error", "The server responded with error code " + returnValue.statusCode + ': ' + returnValue.status, "error");
                }
                console.log('Status: ' + returnValue.status);
                console.log('Status Code: ' + returnValue.statusCode);
                console.log('Body: ' + returnValue.body);
                console.log('Username: ' + component.get("v.simpleRecord.Portal_Username__c"));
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