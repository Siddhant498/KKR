({
    initialize: function (component) {
        let helper = this;
        component.set("v.smartWidgetAuraId", "smart-widget_" + Date.now());
        let action = component.get("c.getSettings");
        action.setParams({
            idRecord: component.get("v.recordId")
        });
        action.setCallback(this, (response) => {
            let state = response.getState();
            let result = response.getReturnValue();
            if (state === 'SUCCESS' && result.isSuccess) {
                component.set("v.customSetting", result.values["customSetting"]);
                component.set("v.smartWidgetNames", result.values["smartWidgetNames"]);
                component.set("v.record", result.values["record"]);
            } else {
                helper.handleError(component, (result && !result.isSuccess) ? result.errors : response.getError());
            }
        });
        $A.enqueueAction(action);
    },
    save: function (component, value) {
        let helper = this;
        let action = component.get("c.clonePermissions");
        action.setParams({
            idRecord: component.get("v.recordId"),
            lstTargetId: value
        });
        action.setCallback(this, (response) => {
            let state = response.getState();
            let result = response.getReturnValue();
            if (state === 'SUCCESS' && result.isSuccess) {
                helper.handleExit(component);
                let customSetting = component.get("v.customSetting");
                if (customSetting.Name === 'Investor Permission Clone') {
                    $A.get("e.force:navigateToSObject").setParams({recordId: result.values.bulkActionId}).fire();
                }
            } else {
                helper.handleError(component, (result && !result.isSuccess) ? result.errors : response.getError());
            }
        });
        $A.enqueueAction(action);
    },
    widgetValueHandler: function (component, smartWidgetName, value, paramMap) {
        const missingWidgetValueMap = component.get("v.missingWidgetValueMap");
        if (missingWidgetValueMap && missingWidgetValueMap[smartWidgetName]) {
            missingWidgetValueMap[smartWidgetName] = false;
            component.set("v.missingWidgetValueMap", missingWidgetValueMap);

            let allValueCollected = true;
            for (let key in missingWidgetValueMap) {
                if (!$A.util.isEmpty(key) && missingWidgetValueMap[key]) {
                    allValueCollected = false;
                }
            }
            if (allValueCollected) {
                this.save(component, value);
            }
        }
    },
    fireProvideValueEvents: function (component) {
        this.initializeMissingWidgetValueMap(component);
        const swNames = component.get("v.smartWidgetNames");

        if ($A.util.isEmpty(swNames)) return;

        for (let swName of swNames) {
            const smartEvent = $A.get("e.CT_UI:SmartEvent");
            smartEvent.setParams({
                "typeOfOperation": "provideValue",
                "sender": component.get("v.name"),
                "receiver": swName
            });
            console.log("sender: " + component.get("v.name") + " | receiver: " + swName);
            smartEvent.fire();
        }
    },
    initializeMissingWidgetValueMap: function (component) {
        const missingWidgetValueMap = {};
        const swNames = component.get("v.smartWidgetNames");

        if ($A.util.isEmpty(swNames)) return;

        for (let swName of swNames) {
            if (!$A.util.isEmpty(swName) && !$A.util.isEmpty(swName.trim())) {
                missingWidgetValueMap[swName.trim()] = true;
            }
        }
        component.set("v.missingWidgetValueMap", missingWidgetValueMap);
        component.set("v.autoCompleteMap", {});
    },
    handleExit: function (component) {
        $A.get('e.force:refreshView').fire();
        $A.get("e.force:closeQuickAction").fire();
    },
    handleError: function (component, errors) {
        console.error(errors);
        let errorList = (errors instanceof Array) ? errors : [errors];
        let msgs = errorList.map((err) => {
            let msg = err;
            if (err && err.body && err.body.message) {
                msg = err.body.message;
            } else if (err && err.message) {
                msg = err.message;
            }
            return msg;
        });
        component.set("v.errorMessages", msgs);
        component.set("v.showErrors", true);
    },

});