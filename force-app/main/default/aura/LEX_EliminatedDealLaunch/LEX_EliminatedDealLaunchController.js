({
    init: function(component, event, helper) {
        var action = component.get("c.getDealStatus");
        action.setParams({ recordId: component.get("v.recordId") });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var status = response.getReturnValue();
                console.log("Dead Deal Status === " + status);
                if (status === "Dead") {
                    component.set("v.buttonLabel", "View Eliminated Deal Details");
                }
            } else {
                console.error("Error retrieving deal status:", response.getError());
            }
        });

        $A.enqueueAction(action);
    },

    openModal: function(component, event, helper) {
        component.set("v.isOpen", true);
        var flow = component.find("flowData");
        var inputVariables = [
            {
                name: "recordId",
                type: "String",
                value: component.get("v.recordId")
            }
        ];
        flow.startFlow("Screen_Flow_Deal_Eliminated_Deal", inputVariables);
    },

    closeModal: function(component, event, helper) {
        component.set("v.isOpen", false);
    }
});