({
	init: function (component, event, helper) {
		helper.init(component);
	},
	onChangeProject: function (component, event, helper) {
		helper.setUnsaved(component, true);
		helper.onChangeProject(component, event);
	},
	deleteRow: function (component, event, helper) {
		helper.deleteRow(component, event);
	},
	saveClick: function (component, event, helper) {
		helper.saveClick(component, event);
	},
	handleSave: function (component, event, helper) {
		//helper.setUnsaved(component, true);
		helper.saveClick(component, event);
	},
	generateReport: function (component, event, helper) {
		helper.generateReport(component, event);
	},
	copyFromPreviousButton: function (component, event, helper) {
		helper.copyFromPrevious(component, event);
		helper.setUnsaved(component, true);
	}
});