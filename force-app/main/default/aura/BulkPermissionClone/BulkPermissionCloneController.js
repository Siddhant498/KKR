({
    doInit: function(component, event, helper) {
        helper.initialize(component);
    },
    handleSave: function(component, event, helper) {
        component.set("v.showErrors", false);
        component.set("v.errorMessages", []);
        helper.fireProvideValueEvents(component);
    },
    handleClose: function(component, event, helper) {
        component.set("v.showErrors", false);
        component.set("v.errorMessages", []);
        helper.handleExit(component);
    },
    handleSmartEvent : function(component, event, helper) {
        var sender = event.getParam("sender");
        var receiver = event.getParam("receiver");
        var typeOfOperation = event.getParam("typeOfOperation");
        var paramMap = event.getParam("paramMap");

        if (receiver === component.get("v.name")) {
            if (typeOfOperation === "widgetValue") {
                helper.widgetValueHandler(component, sender, event.getParam("value"), paramMap);
            }
            if (typeOfOperation === "ERROR_HANDLING") {
                helper.handleError(component, event.getParam("value"));
            }
            if (typeOfOperation === "ADDITIONAL_BOTTOM_SPACE") {
                component.set("v.additionalBottomSpace", event.getParam("value"));
            }
            if (typeOfOperation === "FAILED_CMP_CREATION") {
                helper.handleError(component, sender + ' failed to initialize.');
            }
            event.stopPropagation();
        }

        if (typeOfOperation === "simulateSaveResults") {
            event.stopPropagation();
            helper.fireProvideValueEvents(component);
        }
    }
});