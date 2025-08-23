({
    doInit : function (component, event, helper) {
        helper.deltaHelper(component);
    },
    onClick : function (component, event, helper) {
        var recId = component.get("v.recordId");
        var deltaUrl = component.get("v.deltaLink");
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": deltaUrl
        });
        urlEvent.fire();
    }
});