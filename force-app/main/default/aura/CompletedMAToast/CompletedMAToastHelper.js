({
	maHelper : function(component) { 
        var recId = component.get("v.recordId");
        var action = component.get("c.findMAFees");        
        var hostname = window.location.hostname;

        action.setParams({"get_dealid":recId});
        action.setCallback(this,function(response){
            var state = response.getState();
            var result = response.getReturnValue();
            if (state === "SUCCESS"){
                console.log('Banner Visibility == ' + response.getReturnValue());
                if (response.getReturnValue() > 0){
                    component.set("v.maFlag", 1);
                    component.set("v.maLink", 'https://' + hostname + '/lightning/r/' + recId + '/related/M_A_Fees__r/view');
                    console.log('dont show ma fee banner!');
                }
                else {
                    component.set("v.maFlag", 0);
                    component.set("v.maLink", 'https://' + hostname + '/lightning/r/' + recId + '/related/M_A_Fees__r/view');
                    console.log('show ma fee banner!');
                }
            }
        });
        $A.enqueueAction(action);
    },
    
    maNoFeesHelper : function(component){
    var recId = component.get("v.recordId");
    var hostname = window.location.hostname;
    var action2 = component.get("c.noMAFeesPaid");
        action2.setParams({"get_dealid":recId});
        action2.setCallback(this,function(response){
            var state = response.getState();
            var result = response.getReturnValue();
            if (state === "SUCCESS"){
                console.log('no ma fees paid === ' + result);
                var urlEvent = $A.get("e.force:refreshView");
                urlEvent.fire();
            }
            else {
                console.log('something went wrong');
            }
        });
        $A.enqueueAction(action2);
    }
})