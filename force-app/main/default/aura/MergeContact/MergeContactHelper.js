({
    initializeLightningDataService : function(component) {
    },
    reduceError: function(error) {
        let errorList = (error instanceof Array) ? error : [error];
        let msgs = errorList.map((err) => {
            let msg = err;
            if (err && err.body && err.body.message) {
                msg = err.body.message;
            } else if (err && err.message) {
                msg = err.message;
            }
            return msg;
        });
        return msgs.join('\n');
    },

    showToast : function(title, message, type, component, event, helper) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "type": type
        });
        toastEvent.fire();
    },

    isValidSalesforceId : function(id) {
        // Regex pattern for a valid Salesforce ID (15 or 18 characters, alphanumeric)
        var sfIdPattern = /^[a-zA-Z0-9]{15}([a-zA-Z0-9]{3})?$/;
        return sfIdPattern.test(id);
    },
    
    isPendingResult: function(result) { //RIO-113
    return typeof result === 'string' && result.includes('- Pending');
	}   

})