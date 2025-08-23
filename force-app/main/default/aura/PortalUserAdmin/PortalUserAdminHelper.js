({
    init : function(component) {
        var action = component.get("c.getAccessToken");
        action.setCallback(this, function(response){
            var state = response.getState();
            if (component.isValid() && state === "SUCCESS") {
                component.set("v.accessToken", response.getReturnValue());
                component.set("v.optionOptions", ["Welcome Email", "Reset Password", "MFA Reset"]);
                component.set("v.mailboxOptions", ["CSMailbox"]);
                component.set("v.selectedMailbox", "CSMailbox");
            } else {
                this.throwError(response);
            }
        });
        $A.enqueueAction(action);
    },
    getResponse : function(component) {
        var action = component.get("c.getCalloutResponseContents");
        var option = component.get("v.selectedOption");
        var welcomeEmail = "false";
        if (option == "Welcome Email") {
            welcomeEmail = "true";
        }

        var params = {};

        var paramURL = '/api/ResetPassword';
        if (option == "MFA Reset") {
            paramURL = '/api/ResetOktaMFA';
            params["ContactId"] = parseInt(component.get("v.simpleRecord.Contact_Id__c"));
        } else {
            params["ContactId"] = component.get("v.simpleRecord.Contact_Id__c");
            params["Mailbox"] = component.get("v.selectedMailbox");
            params["WelcomeEmail"] = welcomeEmail;
        }
 console.log('paramURL: ' + paramURL);
         console.log('params: ' + params);
         console.log('component.get("v.accessToken"): ' + component.get("v.accessToken"));
        action.setParams({
            "url": paramURL,
            "params": params,
            "accessToken": component.get("v.accessToken")
        });
        // ResetPassword
        action.setCallback(this, function(response){
            var state = response.getState();
            if (component.isValid() && state === "SUCCESS") {
                var returnValue = response.getReturnValue();
                console.log('ExecURL: ' + returnValue.execURL);
                console.log('Status: ' + returnValue.status);
                console.log('Status Code: ' + returnValue.statusCode);
                console.log('Body: ' + returnValue.body);
                var body = JSON.parse(returnValue.body);
                if (returnValue.statusCode != '200') {
                    this.showToast("Error", "The server responded with error code " + returnValue.statusCode + ': ' + returnValue.status, "error");
                } else if (body.Success == false) {
                    this.showToast("Error", body.Message, "error");
                } else {
                    this.showToast("Success", "The callout was a success.", "success");
                }

                $A.get("e.force:closeQuickAction").fire();
            } else {
                this.throwError(response);
            }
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