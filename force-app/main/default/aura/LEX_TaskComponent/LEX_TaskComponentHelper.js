({
    getTaskList: function(component, event, offset) {
        console.log('Debug: Fetching task list...');
        event.getSource().set("v.isLoading", true);
        var action = component.get("c.getTaskList");
        action.setParams({
            dealId: component.get("v.recordId"),
            intOffset: offset
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var listTasks = response.getReturnValue();
                var currentTaskList = component.get("v.totaltasks");
                listTasks.forEach(function(taskList) {
                    try {
                        taskList["CreatedByUserName"] = taskList.CreatedBy.Name;
                    } catch (e) {
                        console.log(e);
                    }
                });
                component.set("v.totaltasks", currentTaskList.concat(listTasks));
                var continueLoading = listTasks.length >= 10;
                component.set("v.continueInfiniteLoading", continueLoading);
            }
            event.getSource().set("v.isLoading", false);
        });
        $A.enqueueAction(action);
    },
    
    
    sortData : function(component,fieldName,sortDirection){
        var data = component.get("v.totaltasks");
        var key = function(a) { return a[fieldName]; }
        var reverse = sortDirection == 'asc' ? 1: -1;
        data.sort(function(a,b){
            var a = key(a) ? key(a) : '';
            var b = key(b) ? key(b) : '';
            return reverse * ((a>b) - (b>a));
        });
        component.set("v.totaltasks",data);
    },

   

    

});