({
	init: function (component) {
		var action = component.get("c.initialize");
		action.setCallback(this, function (response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var returnValue = response.getReturnValue();
				console.log(
					"returnValue.timesheetPicklist: " +
					JSON.parse(returnValue.timesheetPicklist)
				);
				console.log(JSON.parse(returnValue.lstIntensity));
				component.set("v.lstContacts", JSON.parse(returnValue.lstContacts));
				component.set("v.lstDeals", JSON.parse(returnValue.lstDeals));
				component.set("v.lstIntensity", JSON.parse(returnValue.lstIntensity));
				component.set("v.lstRank", JSON.parse(returnValue.lstRank));
				component.set("v.generateReportURL", JSON.parse(returnValue.generateReportURL));
				component.set(
					"v.timesheetPeriod",
					JSON.parse(returnValue.timesheetPeriod)
				);
				component.set(
					"v.timesheetPeriodId",
					JSON.parse(returnValue.timesheetPeriodId)
				);
				component.set(
					"v.timesheetPicklist",
					JSON.parse(returnValue.timesheetPicklist)
				);
				component.set("v.timesheet", JSON.parse(returnValue.timesheet));
				component.set(
					"v.lineItems",
					JSON.parse(returnValue.timesheetLineItems)
				);
				component.set(
					"v.hasPreviousTimesheets",
					returnValue.hasPreviousTimesheets
				);
				this.showHideCopyButton(component);
			} else {
				this.throwError(response);
			}
		});
		$A.enqueueAction(action);
	},
	onChangeProject: function (component, event) {
		var action = component.get("c.saveAndQueryLineItems");
		var spinner = component.find("loadingSpinner");
		action.setParams({
			timesheetListItemJSON: JSON.stringify(component.get("v.lineItems")),
			timesheetId: component.get("v.timesheet").Id
		});
		action.setCallback(this, function (response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var returnValue = response.getReturnValue();
				component.set(
					"v.lineItems",
					JSON.parse(returnValue.timesheetLineItems)
				);
			} else {
				this.throwError(response);
			}
			this.showHideCopyButton(component);
			$A.util.toggleClass(spinner, "slds-hide");
		});
		$A.util.toggleClass(spinner, "slds-hide");
		$A.enqueueAction(action);
	},
	deleteRow: function (component, event) {
		var action = component.get("c.deleteLineItem");
		var spinner = component.find("loadingSpinner");
		action.setParams({
			timesheetListItemJSON: JSON.stringify(component.get("v.lineItems")),
			row: event.target.id.substring("7")
		});
		action.setCallback(this, function (response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var returnValue = response.getReturnValue();
				component.set(
					"v.lineItems",
					JSON.parse(returnValue.timesheetLineItems)
				);
			}
			this.showHideCopyButton(component);
			$A.util.toggleClass(spinner, "slds-hide");
		});
		$A.util.toggleClass(spinner, "slds-hide");

		$A.enqueueAction(action);
	},
	copyFromPrevious: function (component) {
		var action = component.get("c.copyFromPreviousWeek");
		var spinner = component.find("loadingSpinner");
		action.setParams({
			timesheetListItemJSON: JSON.stringify(component.get("v.lineItems")),
			timesheetPeriodId: component.get("v.timesheetPeriodId"),
			lstDealsJSON: JSON.stringify(component.get("v.lstDeals"))
		});
		action.setCallback(this, function (response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var returnValue = response.getReturnValue();
				component.set(
					"v.lineItems",
					JSON.parse(returnValue.timesheetLineItems)
				);
			}
			this.showHideCopyButton(component);
			$A.util.toggleClass(spinner, "slds-hide");
		});
		$A.util.toggleClass(spinner, "slds-hide");

		$A.enqueueAction(action);
	},
	showHideCopyButton: function (component) {
		var lineItems = component.get("v.lineItems");
		var hasPrevious = component.get("v.hasPreviousTimesheets");
		var copyFromLastWeekButton = component.find("copylastweek");
		if (lineItems.length <= 1 && hasPrevious) {
			$A.util.removeClass(copyFromLastWeekButton, "slds-hide");
		} else if (!$A.util.hasClass(copyFromLastWeekButton, "slds-hide")) {
			$A.util.addClass(copyFromLastWeekButton, "slds-hide");
		}
	},
	saveClick: function (component, event) {
		// Disable buttons
		component.set("v.disableSave", true);

		// Check total
		var action = component.get("c.save");
		var spinner = component.find("loadingSpinner");
		var timesheet = component.get("v.timesheet");

		action.setParams({
			timesheetListItemJSON: JSON.stringify(component.get("v.lineItems")),
			timesheetJSON: JSON.stringify(timesheet)
		});
		action.setCallback(this, function (response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var returnValue = response.getReturnValue();
				component.set(
					"v.lineItems",
					JSON.parse(returnValue.timesheetLineItems)
				);
				var toastEvent = $A.get("e.force:showToast");
				toastEvent.setParams({
					title: "Success!",
					message: "The record has been saved successfully.",
					type: "success"
				});
				toastEvent.fire();
				this.setUnsaved(component, false);
			} else {
				this.throwError(response);
				this.setUnsaved(component, true);
			}
			$A.util.toggleClass(spinner, "slds-hide");
			component.set("v.disableSave", false);
		});
		$A.util.toggleClass(spinner, "slds-hide");
		$A.enqueueAction(action);

	},
	throwError: function (response) {
		var errors = response.getError();
		var message = "Unknown error"; // Default error message
		// Retrieve the error message sent by the server
		if (errors && Array.isArray(errors) && errors.length > 0) {
			if (errors[0].message != null) {
				message = errors[0].message;
			} else if (errors[0].pageErrors != null) {
				message = errors[0].pageErrors[0].message;
			}
		}
		// Display the message
		console.error(message);
		var toastEvent = $A.get("e.force:showToast");
		toastEvent.setParams({
			title: "Error",
			message: message,
			type: "error"
		});
		toastEvent.fire();
	},
	setUnsaved: function (component, hasUnsavedChanges) {
		var unsaved = component.find("unsaved");
		unsaved.setUnsavedChanges(hasUnsavedChanges);
		component.set("v.hasUnsavedChanges", hasUnsavedChanges);
	},
	hasUnsaved: function (component) {
		return component.get("v.hasUnsavedChanges");
	},
	generateReport : function (component, event) {
		window.open(component.get("v.generateReportURL"), "_blank");
		/*var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({
			"url": component.get("v.generateReportURL")
		});
		urlEvent.fire();*/
	}
});