({
	RECHelper : function(component) { 
        var recId = component.get("v.recordId");
        var action = component.get("c.findJPBStatus");        
        var hostname = window.location.hostname;

        action.setParams({"get_dealid":recId});
        action.setCallback(this,function(response){
            var state = response.getState();
            var result = response.getReturnValue();
            if (state === "SUCCESS"){
                console.log('Banner Visibility == ' + response.getReturnValue());
                if (response.getReturnValue() != null){
                    component.set("v.JPBFlag", result);
                    console.log('show jpb banner!');
                }
                else {
                    component.set("v.JPBFlag", null);
                    console.log('dont show jpb banner!');
                }
            }
        });
        $A.enqueueAction(action);
    }
})