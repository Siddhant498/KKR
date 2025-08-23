({
    doInit : function(cmp, event, helper) {
        const action = cmp.get("c.initialize");
        const params = {
            recordId : cmp.get("v.recordId")
        };
        action.setParam("params", params);
        action.setCallback(this, function(response) {
            const state = response.getState();

            if (state === "SUCCESS") {
                const returnValue = response.getReturnValue();

                console.log("===================== RETURN VALUE");
                for (let returnKey in returnValue) {
                    console.log("---------- " + returnKey);
                    try {
                        console.log(JSON.parse(returnValue[returnKey]));
                    } catch (e) {
                        console.log(returnValue[returnKey]);
                    }
                }
                console.log("==================================");

                const icmr = JSON.parse(returnValue.icmr);
                const contactList = JSON.parse(returnValue.contactList);
                
                let pageUrl = "/apex/CT_PE__S1ActivityEdit?RecordTypeDevName=IC_Meeting"
                    + "&Deal__c=" + icmr.Project__c
                    + "&Deal__c__Name=" + icmr.Project__r.Name
                    + "&Name=" + icmr.Project__r.Name + " - IC Note"
                    + "&CT_PE__Due_Date__c=" + returnValue.dueDate
                    + "&IC__c=" + icmr.IC_Meeting_Group__r.Name
                    + "&icdealteamid=" + icmr.Presenter_Ids__c
                    + "&icmemberid=" + contactList.join(';');

				console.log(pageUrl);
                const urlEvent = $A.get("e.force:navigateToURL");
                urlEvent.setParams({
                    "url": encodeURI(pageUrl)
                });
                urlEvent.fire();
            } else {
                console.log(response.getError());
            }
        });
        $A.enqueueAction(action);
    }
});