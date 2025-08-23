({
	doInit : function(component, event, helper) {
        component.set("v.a_subject_Str",component.get("v.subject"));
        var startDateTime = component.get("v.dates.start"); // Assuming this is in ISO string format
		component.set("v.a_dates_Str", JSON.stringify(startDateTime));
        var endDateTime = component.get("v.dates.end"); // Assuming this is in ISO string format
		component.set("v.a_dates_Str_End", JSON.stringify(endDateTime));
        component.set("v.a_people_Str",JSON.stringify(component.get("v.people")));
    	let messageBody = component.get("v.messageBody");
        if (messageBody) {
            let messageBodyStr = messageBody;
            const phraseToRemoveFrom = "________________________________________________________________________________";
            let indexOfPhrase = messageBodyStr.indexOf(phraseToRemoveFrom);
            if (indexOfPhrase !== -1) {
                messageBodyStr = messageBodyStr.substring(0, indexOfPhrase);
            }
            messageBodyStr = messageBodyStr.replace(/[\n_]+$/, '');
            component.set("v.a_messageBody_Str", messageBodyStr);
        } else {
            // Handle the case where messageBody is undefined or null
            component.set("v.a_messageBody_Str", '');
        }
	},
    
     handlePassRecordId: function(component, event, helper) {
        var recId = event.getParam('recordId');
        console.log('Received record ID from child LWC: ' + recId);
         component.set("v.recordId", recId);
         component.set("v.isCreate", false);
    }
})