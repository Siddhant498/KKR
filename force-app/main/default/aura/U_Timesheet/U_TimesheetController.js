({
  init: function (component, event, helper) {
    helper.init(component);
  },
  onchangeTimesheetPeriod: function (component, event, helper) {
    if (
      !helper.hasUnsaved(component) ||
      confirm(
        "Your timesheet has unsaved changes. Do you want to continue? All unsaved changes will be lost."
      )
    ) {
      helper.setUnsaved(component, false);
      helper.changePeriod(component, event);
    } else {
      component.set("v.contact.Id", event.getParam("oldValue"));
    }
  },
  onChangeProject: function (component, event, helper) {
    helper.setUnsaved(component, true);
    helper.onChangeProject(component, event);
  },
  deleteRow: function (component, event, helper) {
    helper.deleteRow(component, event);
  },
  onChangeUnit: function (component, event, helper) {
    helper.setUnsaved(component, true);
    helper.updateTotal(component);
  },
  copyFromPreviousButton: function (component, event, helper) {
    helper.copyFromPrevious(component, event);
    helper.setUnsaved(component, true);
  },
  onChangeContact: function (component, event, helper) {
    if (
      !helper.hasUnsaved(component) ||
      confirm(
        "Your timesheet has unsaved changes. Do you want to continue? All unsaved changes will be lost."
      )
    ) {
      helper.setUnsaved(component, false);
      helper.changeContact(component);
    } else {
      component.set("v.contact.Id", event.getParam("oldValue"));
    }
  },
  saveClick: function (component, event, helper) {
    helper.saveClick(component, event);
  },
  submitClick: function (component, event, helper) {
    helper.submitClick(component);
  },
  unsubmitClick: function (component, event, helper) {
    helper.unsubmitClick(component);
    helper.saveClick(component, event);
  },
  handleSave: function (component, event, helper) {
    //helper.setUnsaved(component, true);
    helper.saveClick(component, event);
  }
});