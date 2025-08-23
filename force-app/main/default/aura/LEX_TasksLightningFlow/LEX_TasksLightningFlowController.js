({
    doInit: function(component, event, helper){
        var inputVariables = [{name: "taskId", type: "String", value: component.get('v.taskId')}];
        const flow = component.find("flowData");
        flow.startFlow("Screen_Flow_Task_Pre_IC", inputVariables);
    }
});