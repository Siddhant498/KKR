({
	fetchData : function(component) {
        var action = component.get("c.getInternalAtt");
         var recordId = component.get("v.recordId");
         action.setParams({
            actId: recordId
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state === "SUCCESS"){
                var data = response.getReturnValue();
                component.set("v.data", data);
                component.set("v.columns", [
                    { label: 'Name', fieldName: 'Name', type: 'text' },
                    { label: 'Email', fieldName: 'Email', type: 'email' },
                    { label: 'Department', fieldName: 'Department' }
                ]);
            }
        });
        $A.enqueueAction(action);
    }
})