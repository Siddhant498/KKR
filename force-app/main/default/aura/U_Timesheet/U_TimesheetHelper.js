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
        component.set("v.contact", JSON.parse(returnValue.contact));
        component.set("v.lstContacts", JSON.parse(returnValue.lstContacts));
        component.set("v.lstMdContacts", JSON.parse(returnValue.lstMdContacts));
        component.set("v.timesheetType", JSON.parse(returnValue.timesheetType));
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
        component.set("v.timesheetLabel", returnValue.timesheetLabel);
        component.set("v.unitLabel", returnValue.unitLabel);
        component.set(
          "v.lineItems",
          JSON.parse(returnValue.timesheetLineItems)
        );
        component.set("v.relatedNames", JSON.parse(returnValue.relatedNames));
        component.set("v.relatedList", JSON.parse(returnValue.relatedList));
        component.set("v.unitPicklist", JSON.parse(returnValue.unitPicklist));
        component.set("v.columnLabels", JSON.parse(returnValue.columnLabels));
        component.set("v.columnNames", JSON.parse(returnValue.columnNames));
        component.set(
          "v.staffingPicklist",
          JSON.parse(returnValue.staffingPicklist)
        );
        component.set("v.nullMds", JSON.parse(returnValue.nullMds));
        component.set(
          "v.isSubmitted",
          JSON.parse(returnValue.timesheet).CT_PE__Submitted__c
        );
        component.set("v.isAdmin", returnValue.isAdmin);
        component.set(
          "v.hasPreviousTimesheets",
          returnValue.hasPreviousTimesheets
        );
        this.updateTotal(component);
        this.showHideCopyButton(component);
        this.checkCanSubmit(component);
      } else {
        this.throwError(response);
      }
    });
    $A.enqueueAction(action);
  },
  changeContact: function (component) {
    var action = component.get("c.initializeWithContact");
    var spinner = component.find("loadingSpinner");
    action.setParams({
      contactId: component.get("v.contact").Id
    });
    action.setCallback(this, function (response) {
      var state = response.getState();
      $A.util.toggleClass(spinner, "slds-hide");
      if (state === "SUCCESS") {
        var returnValue = response.getReturnValue();
        component.set("v.contact", JSON.parse(returnValue.contact));
        component.set("v.lstContacts", JSON.parse(returnValue.lstContacts));
        component.set("v.timesheetType", JSON.parse(returnValue.timesheetType));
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
        component.set("v.relatedNames", JSON.parse(returnValue.relatedNames));
        component.set("v.relatedList", JSON.parse(returnValue.relatedList));
        component.set(
          "v.isSubmitted",
          JSON.parse(returnValue.timesheet).CT_PE__Submitted__c
        );
        component.set(
          "v.hasPreviousTimesheets",
          returnValue.hasPreviousTimesheets
        );
        this.updateTotal(component);
        this.showHideCopyButton(component);
      } else {
        this.throwError(response);
      }
    });
    $A.util.toggleClass(spinner, "slds-hide");
    $A.enqueueAction(action);
  },
  changePeriod: function (component, event) {
    var action = component.get("c.changePeriod");
    var spinner = component.find("loadingSpinner");
    action.setParams({
      timesheetPeriodId: event.getSource().get("v.value"),
      internalContactId: component.get("v.contact").Id,
      columnNames: component.get("v.columnNames")
    });
    action.setCallback(this, function (response) {
      var state = response.getState();
      if (state === "SUCCESS") {
        var returnValue = response.getReturnValue();
        component.set(
          "v.timesheetPeriod",
          JSON.parse(returnValue.timesheetPeriod)
        );
        component.set("v.timesheet", JSON.parse(returnValue.timesheet));
        component.set(
          "v.lineItems",
          JSON.parse(returnValue.timesheetLineItems)
        );
        component.set(
          "v.isSubmitted",
          JSON.parse(returnValue.timesheet).CT_PE__Submitted__c
        );
        component.set(
          "v.hasPreviousTimesheets",
          returnValue.hasPreviousTimesheets
        );
        this.updateTotal(component);
        this.checkCanSubmit(component);
      }
      $A.util.toggleClass(spinner, "slds-hide");
      this.showHideCopyButton(component);
    });
    $A.util.toggleClass(spinner, "slds-hide");
    $A.enqueueAction(action);
  },
  onChangeProject: function (component, event) {
    var action = component.get("c.saveAndQueryLineItems");
    var spinner = component.find("loadingSpinner");
    action.setParams({
      timesheetListItemJSON: JSON.stringify(component.get("v.lineItems")),
      timesheetTypeJSON: JSON.stringify(component.get("v.timesheetType")),
      index: event.getSource().get("v.label"),
      timesheetId: component.get("v.timesheet").Id,
      columnNames: component.get("v.columnNames")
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
      $A.util.toggleClass(spinner, "slds-hide");
      this.showHideCopyButton(component);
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
        this.updateTotal(component);
      }
      $A.util.toggleClass(spinner, "slds-hide");
      this.showHideCopyButton(component);
    });
    $A.util.toggleClass(spinner, "slds-hide");

    $A.enqueueAction(action);
  },
  copyFromPrevious: function (component) {
    var action = component.get("c.copyFromPreviousWeek");
    var spinner = component.find("loadingSpinner");
    action.setParams({
      timesheetPeriodId: component.get("v.timesheetPeriodId"),
      internalContactId: component.get("v.contact").Id,
      columnNames: component.get("v.columnNames"),
      timesheetTypeId: component.get("v.timesheetType").Id
    });
    action.setCallback(this, function (response) {
      var state = response.getState();
      if (state === "SUCCESS") {
        var returnValue = response.getReturnValue();
        component.set(
          "v.lineItems",
          JSON.parse(returnValue.timesheetLineItems)
        );
        this.updateTotal(component);
      }
      $A.util.toggleClass(spinner, "slds-hide");
      this.showHideCopyButton(component);
    });
    $A.util.toggleClass(spinner, "slds-hide");

    $A.enqueueAction(action);
  },
  saveClick: function (component, event) {
    // Disable buttons
    component.set("v.disableSave", true);

    // Check total
    var lineItems = component.get("v.lineItems");
    var total = 0;
    for (var i = 0; i < lineItems.length; i++) {
      total += parseInt(lineItems[i].timesheetLineItem.CT_PE__Units__c) || 0;
    }

    var action = component.get("c.save");
    var spinner = component.find("loadingSpinner");
    var timesheet = component.get("v.timesheet");
    var isConfirmChecked = component.find("confirmCheckbox").get("v.checked");
    var isComplete = true;
    timesheet.CT_PE__Confirmed__c = isConfirmChecked;

    if (
      component.get("v.timesheetType").CT_PE__Show_Confirmation__c &&
      component.get("v.timesheetType").CT_PE__Require_Complete_Draft__c
    ) {
      var total = 0;
      for (var i = 0; i < lineItems.length; i++) {
        total += parseInt(lineItems[i].timesheetLineItem.CT_PE__Units__c) || 0;
      }
      if (total != 100) {
        isComplete = false;
      }
    }

    if (isComplete) {
      action.setParams({
        timesheetListItemJSON: JSON.stringify(component.get("v.lineItems")),
        timesheetJSON: JSON.stringify(timesheet),
        timesheetTypeJSON: JSON.stringify(component.get("v.timesheetType")),
        nullMds: component.get("v.nullMds"),
        submit: false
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
    } else {
      component.set("v.disableSave", false);
      var toastEvent = $A.get("e.force:showToast");
      toastEvent.setParams({
        title: "Error",
        message:
          "The " +
          component.get("v.timesheetLabel") +
          " total must equal 100 before saving.",
        type: "error"
      });
      toastEvent.fire();
    }
  },
  submitClick: function (component) {
    // Check total
    var lineItems = component.get("v.lineItems");
    var total = 0;
    for (var i = 0; i < lineItems.length; i++) {
      total += parseInt(lineItems[i].timesheetLineItem.CT_PE__Units__c) || 0;
    }
    console.log("total: " + total);
    if (total != 100) {
      var toastEvent = $A.get("e.force:showToast");
      toastEvent.setParams({
        title: "Error",
        message:
          "The " +
          component.get("v.timesheetLabel") +
          " total must equal 100 before submitting.",
        type: "error"
      });
      toastEvent.fire();
    } else {
      // Disable buttons
      component.set("v.disableSave", true);

      var timesheet = component.get("v.timesheet");
      var isConfirmChecked = component.find("confirmCheckbox").get("v.checked");
      timesheet.CT_PE__Confirmed__c = isConfirmChecked;
      if (isConfirmChecked) {
        var action = component.get("c.save");
        var spinner = component.find("loadingSpinner");
        action.setParams({
          timesheetListItemJSON: JSON.stringify(component.get("v.lineItems")),
          timesheetJSON: JSON.stringify(timesheet),
          timesheetTypeJSON: JSON.stringify(component.get("v.timesheetType")),
          nullMds: component.get("v.nullMds"),
          submit: true
        });
        action.setCallback(this, function (response) {
          var state = response.getState();
          if (state === "SUCCESS") {
            console.log("state: " + state);
            var returnValue = response.getReturnValue();
            component.set("v.isSubmitted", true);
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
              title: "Success!",
              message:
                "The " +
                component.get("v.timesheetLabel") +
                " has been submitted successfully.",
              type: "success"
            });
            toastEvent.fire();
          } else {
            this.throwError(response);
          }
          $A.util.toggleClass(spinner, "slds-hide");
        });
        $A.util.toggleClass(spinner, "slds-hide");
        component.set("v.disableSave", false);
        $A.enqueueAction(action);
      } else {
        component.set("v.disableSave", false);
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
          title: "Error",
          message: "Confirm button must be checked to submit.",
          type: "error"
        });
        toastEvent.fire();
      }
    }
  },
  unsubmitClick: function (component) {
    var action = component.get("c.unsubmit");
    action.setParams({
      timesheetId: component.get("v.timesheet").Id
    });
    action.setCallback(this, function (response) {
      var state = response.getState();
      if (state === "SUCCESS") {
        component.set("v.isSubmitted", false);
      } else {
        this.throwError(response);
      }
    });
    $A.enqueueAction(action);
  },
  updateTotal: function (component) {
    var timesheetType = component.get("v.timesheetType");
    if (timesheetType.CT_PE__Show_Total__c) {
      var lineItems = component.get("v.lineItems");
      var redText = component.find("redText");
      var total = 0;
      for (var i = 0; i < lineItems.length; i++) {
        total += parseInt(lineItems[i].timesheetLineItem.CT_PE__Units__c) || 0;
      }
      component.set("v.total", total);

      if (total != 100) {
        $A.util.removeClass(redText, "slds-hide");
      } else {
        $A.util.addClass(redText, "slds-hide");
      }
    }
  },
  checkCanSubmit: function (component) {
    var timesheetType = component.get("v.timesheetType");
    var timesheetPeriod = component.get("v.timesheetPeriod");
    var canSubmit = true;
    var end = new Date(timesheetPeriod.CT_PE__End__c);
    console.log(timesheetPeriod);
    console.log(end);
    if (timesheetType.CT_PE__Submit_Days_From_End__c != null) {
      end.setDate(end.getDate() + timesheetType.CT_PE__Submit_Days_From_End__c);
      if (new Date() < end) canSubmit = false;
    }
    component.set("v.canSubmit", canSubmit);
  },
  showHideCopyButton: function (component) {
    var lineItems = component.get("v.lineItems");
    var hasPrevious = component.get("v.hasPreviousTimesheets");
    var copyFromLastWeekButton = component.find("copylastweek");
    var copyFromLastWeekButton2 = component.find("copylastweek2");
    var timesheetType = component.get("v.timesheetType");
    if (timesheetType.Copy_From_Location__c != 'Next to Save') {
      if (lineItems.length <= 1 && hasPrevious) {
        $A.util.removeClass(copyFromLastWeekButton, "slds-hide");
      } else if (!$A.util.hasClass(copyFromLastWeekButton, "slds-hide")) {
        $A.util.addClass(copyFromLastWeekButton, "slds-hide");
      }
    } else {
        if (lineItems.length <= 1 && hasPrevious) {
          $A.util.removeClass(copyFromLastWeekButton2, "slds-hide");
        } else if (!$A.util.hasClass(copyFromLastWeekButton2, "slds-hide")) {
          $A.util.addClass(copyFromLastWeekButton2, "slds-hide");
        }
      }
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
  }
});