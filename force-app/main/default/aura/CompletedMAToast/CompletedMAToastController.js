({
    doInit : function (component, event, helper) {
        helper.maHelper(component);
    },
    onClick : function (component, event, helper) {
        var recId = component.get("v.recordId");
        var hostname = window.location.hostname;
        var maUrl = 'https://' + hostname + '/lightning/r/' + recId + '/related/M_A_Fees__r/view'
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": maUrl
        });
        urlEvent.fire();
    },
    onClick2 : function (component, event, helper) {
      	helper.maNoFeesHelper(component);
    }
});