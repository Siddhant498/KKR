({
    init : function (component) {
        var flow = component.find("flowData");
        flow.startFlow("Screen_Flow_Create_Platform_REE");
    },
    handleStatusChange : function (component, event) {
        if(event.getParam("status") === "FINISHED") {
            var outputVariables = event.getParam("outputVariables");
            var outputVar;
            for(var i = 0; i < outputVariables.length; i++) {
                outputVar = outputVariables[i];
                if(outputVar.name === "recordCreated") {
                    console.log('Output Variable is' === outputVar.value);
                    var urlEvent = $A.get("e.force:navigateToSObject");
                    urlEvent.setParams({
                        "recordId": outputVar.value,
                        "isredirect": "true"
                    });
                    $A.get("e.force:closeQuickAction").fire();
                    urlEvent.fire();
                }
            }
            }
    }
})