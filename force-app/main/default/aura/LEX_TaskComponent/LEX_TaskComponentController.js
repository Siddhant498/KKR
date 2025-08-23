({
    doInit: function(component, event, helper) {
        console.log('Debug: Initializing component...');
        //console.log(Button_Value__c);
        var actions = [
            { label: "Open details", name: "open_details" },
            { label: "Edit", name: "edit" },
            { label: "Delete", name: "delete" }
        ];
       
        component.set("v.myColumns", [
            {
                label: "Name",
                fieldName: "Name",
                type: "text",
                wrapText: true
            },
            {
                label: "Category",
                fieldName: "Category__c",
                type: "text",
                initialwidth: 135,
                wrapText: true,
                cellAttributes: {alignment: "center"}
            },
            {
                label: "Task Status",
                fieldName: "Task_Status__c",
                type: "text",
                initialwidth: 135,
                wrapText: true,
                cellAttributes: {alignment: "center"}
            },
            {
                label: "Date of Task Completion",
                fieldName: "Date_of_Task_Completion__c",
                type: "date",
                wrapText: true,
                cellAttributes: {alignment: "center"}
            },
            {
                label: "Assigned To",
                fieldName: "Assigned_To__c",
                type: "text",
                initialwidth: 135,
                wrapText: true,
                cellAttributes: {alignment: "center"}
            
            },
            {
            type: "button", label: 'Start', initialWidth: 135, typeAttributes: {
            label: { fieldName: 'Button_Value__c' },
            name: 'Start',
            title: 'Initiate',
            value: 'Initiate',
            disabled: false,
            iconPosition: 'left',
            iconName:'utility:preview',
            variant:'Brand'
            }
            }
        ]);
        helper.getTaskList(component, event, 0);
    },
    
    loadMoreNotes: function(component, event, helper) {
        var l = component.get("v.totaltasks").length;
        helper.getDealNotes(component, event, l);
    },
    
    openNewNoteModal: function(component) {
        component.set("v.newNoteModalOpen", true);
    },
    
    closeModal: function(component) {
        component.set("v.newNoteModalOpen", false);
        component.set("v.editNoteModalOpen", false);
        component.set("v.deleteNoteModalOpen", false);
    },
    
    closeModalAndReload: function(component, event, helper) {
        component.set("v.continueInfiniteLoading", false);
        component.set("v.totaltasks", []);
        helper.getTaskList(component, event, 0);
    },
    
    handleRowAction: function(component, event, helper) {
        var action = event.getParam("action");
        var row = event.getParam("row");
        console.log("test");
        component.set("v.currentTaskId", row["Id"]);
        
        switch (action.name) {
            case "Start":
                component.set('v.ismodalClicked', true);
                var cmpTarget = component.find('Modalbox');
                var cmpBack = component.find('Modalbackdrop');
                $A.util.addClass(cmpTarget, 'slds-fade-in-open');
                $A.util.addClass(cmpBack, 'slds-backdrop--open');
                break;
            case "open_details":
                var sObjectEvent = $A.get("e.force:navigateToSObject");
                sObjectEvent.setParams({
                    recordId: row["Id"]
                });
                sObjectEvent.fire();
                break;
        }
    },
    
    closeModal:function(component,event,helper){
        component.set('v.ismodalClicked', false);
        var cmpTarget = component.find('Modalbox');
        var cmpBack = component.find('Modalbackdrop');
        $A.util.removeClass(cmpBack,'slds-backdrop--open');
        $A.util.removeClass(cmpTarget, 'slds-fade-in-open');
        component.set("v.continueInfiniteLoading", false);
        component.set("v.totaltasks", []);
        helper.getTaskList(component, event, 0);
    },
});s