({
	doInit : function(cmp, event, helper) {
		const action = cmp.get("c.initialize");
		const params = {
			recordId : cmp.get("v.recordId"),
            sobject : cmp.get("v.objName")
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

				const data = JSON.parse(returnValue.data);
				const contactList = JSON.parse(returnValue.contactList);
                const capstoneList = JSON.parse(returnValue.capstoneList);

				let pageUrl = "/apex/CT_PE__S1ActivityEdit?RecordTypeDevName=Partner+Meeting+Note"
					+ "&Deal_PMR__c=" + data.Deal__c
					+ "&Deal_PMR__c__Name=" + data.Deal__r.Name
                	+ "&Partner_Meeting_Group__c=" + data.Partner_Meeting_Group__r.Name
					+ "&Name=" + data.Deal__r.Name + " - Partner Meeting Note"
					+ "&CT_PE__Due_Date__c=" + returnValue.dueDate
					+ "&icdealteamid=" + data.Presenter_Ids__c
					+ "&pmmemberid=" + contactList.join(';')
                	+ "&capstonememberid=" + capstoneList.join(';');
                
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