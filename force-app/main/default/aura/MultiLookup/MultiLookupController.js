({
    addPill: function (component, event) {
        var lookupCMP = component.find('lookupCMP');
        var selectedId = lookupCMP.get('v.selectedId');
        var selectedName = lookupCMP.get('v.selectedName');
        var IconName = lookupCMP.get('v.IconName');
        var selectedOptionPills = component.get('v.selectedOptionPills');
        var pill = {
            label : selectedName,
            name : selectedId,
            iconName : IconName

        }
        selectedOptionPills.push(pill);
        component.set('v.selectedOptionPills', selectedOptionPills);
    },
    handleItemRemove: function (component, event) {
        var thiskeySent = Object.keys(event.getParams());
        var thisvalueSent = Object.values(event.getParams());
        console.log(thiskeySent);
        console.log(thisvalueSent);
        var selectedOptionPills = component.get('v.selectedOptionPills');

        for (let key in selectedOptionPills) {
            console.log(selectedOptionPills[key]);
            console.log(selectedOptionPills[key].name+'=='+thisvalueSent);
            if (selectedOptionPills[key].name == thisvalueSent) {
                selectedOptionPills.splice(key, 1);
            }
        }
        component.set('v.selectedOptionPills', selectedOptionPills);
    },
    handleLookupChooseEvent : function (component,event,helper) {
        var selectedOptionPills = component.get('v.selectedOptionPills');
        var pill = {
            label : event.getParam("recordLabel"),
            name : event.getParam("recordId"),
            iconName : event.getParam("recordIcon")

        }
        var FoundMatch = false
        for (let key in selectedOptionPills) {
            if (selectedOptionPills[key].name == pill.name) {
                FoundMatch = true;
            }
        }
        if (!FoundMatch) {
            selectedOptionPills.push(pill);
            component.set('v.selectedOptionPills', selectedOptionPills);
        }

    }
})