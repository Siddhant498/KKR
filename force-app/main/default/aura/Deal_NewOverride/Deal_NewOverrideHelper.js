({
    doInit : function(component,event) {
        debugger;
        var action = component.get("c.determineAllowNewDealsFromTab");

        action.setCallback(this, function(response){
            debugger;
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set('v.allowNewDealsFromTab', response.getReturnValue());
                if(component.get("v.allowNewDealsFromTab") == true){
                    debugger;
                    component.find("navService").navigate({
                        type: "standard__objectPage",
                        attributes: {
                            objectApiName: 'CT_PE__Project__c',
                            actionName: 'new'
                        },
                        state: {
                            nooverride: '1'
                        }
                    },true);//Replace deal page in navigation history, so back button works correctly

                    // Deprecate
                    // var urlEvent = $A.get("e.force:navigateToURL");
                    // urlEvent.setParams({
                    //     "url": "/a0q/e?nooverride=1"
                    // });
                    //
                    // urlEvent.fire();
                }
            }

            var action2 = component.get("c.setDealMessage");
            action2.setCallback(this, function (response) {
                component.set('v.messageOverride', response.getReturnValue());
            });

            $A.enqueueAction(action2);
        });
        //We are CACHING the permissions call for speed. If a user needs access, have them re-log or clear their cache
        action.setStorable();

        $A.enqueueAction(action);
    }
})