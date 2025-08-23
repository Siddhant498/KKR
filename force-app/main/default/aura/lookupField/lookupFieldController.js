({

    /******************************************************************
     * @description initialization
     * @param component
     * @param event
     * @param helper
     *******************************************************************/
    doInit : function(component,event,helper){
        var selectedId = component.get("v.selectedId");
        let label = component.get("v.label");
        if(label == 'Merge Away Contact') {
            component.set("v.defaultContact", selectedId);
        }
        let defaultContact = component.get("v.defaultContact");
        let lookupContactDetailsEvent = component.getEvent("lookupContactDetails");
        var action = component.get("c.getObjectDetails");
        action.setParams({'ObjectName' : component.get("v.objectAPIName")});
        action.setCallback(this, function(response) {
            var details = response.getReturnValue();
            component.set("v.IconName", details.iconName);
            component.set("v.objectLabel", details.label);
            component.set("v.objectLabelPlural", details.pluralLabel);
            if (selectedId == null || selectedId.trim().length <= 0) {
                component.set("v.isLoading", false);
            }
        });
        $A.enqueueAction(action);

        var returnFields =  component.get("v.returnFields"),
            queryFields =  component.get("v.queryFields");

        if (returnFields == null || returnFields.length <= 0) {
            component.set("v.returnFields", ['Name']);
        }

        if (queryFields == null || queryFields.length <= 0) {
            component.set("v.queryFields", ['Name']);
        }

        //help for cancelling the create new record
        //find the latest accessed record for the user
        if (component.get("v.showAddNew")) {
            var action = component.get("c.GetRecentRecords");
            action.setParams({
                'ObjectName' : component.get("v.objectAPIName"),
                'ReturnFields' :  null,
                'MaxResults' : 1
            });
            action.setCallback(this, function(response) {
                var results = response.getReturnValue();
                if (results != null && results.length > 0) {
                    component.lastRecordId = results[0].Id;
                }
            });
            $A.enqueueAction(action);
        }
        if (selectedId != null && selectedId.trim().length > 0) {
            var action = component.get("c.GetRecord"),
                returnFields = component.get("v.returnFields");
                console.log(component.get("v.returnFields"));
            action.setParams({'ObjectName' : component.get("v.objectAPIName"),
                'ReturnFields': returnFields,
                'Id': component.get("v.selectedId")});
            action.setCallback(this, function(response) {
                var results = response.getReturnValue();
                console.log(results);
                if(results.length !== 0 ) {
                    results = helper.processResults(results, returnFields, "", label, defaultContact, lookupContactDetailsEvent);
                    
                    if (results.length > 0) {
                        if(typeof results[0] !== 'undefined') {
                            component.set("v.selectedName", results[0].Field0);
                        }
                    } else {
                        component.set("v.selectedId", null );
                        component.set("v.errorMessage", 'Invalid record.' );
                        component.set("v.showError", true);
                    }
                    component.set("v.isLoading", false);
                }
            });
            $A.enqueueAction(action);
        }
    },
    // initRecord : function(component,event,helper){
    //     var firstTime = component.get("v.firstTime");
    //     if (firstTime) {       
    //         var action = component.get("c.GetRecord"),
    //             returnFields = component.get("v.returnFields");
    //         action.setParams({'ObjectName' : component.get("v.objectAPIName"),
    //             'ReturnFields': returnFields,
    //             'Id': component.get("v.selectedId")});
    //             console.log('Hello3');
    //         action.setCallback(this, function(response) {
    //             console.log('Hello4');
    //             var results = response.getReturnValue();
    //             results = helper.processResults(results, returnFields);
    //             component.set("v.selectedName", results[0].Field0);
    //             component.set("v.isLoading", false);
    //         });
    //         $A.enqueueAction(action); 
    //         component.set("v.firstTime", false);     
    //     }
    // },

    onFocus : function(component,event,helper){
        component.set("v.selectedId", null);
        var inputBox = component.find("lookup-input-box"),
            searchText = component.get("v.searchText") || '';

        $A.util.addClass(inputBox, 'slds-is-open');
        $A.util.removeClass(inputBox, 'slds-is-close');

        if (component.get("v.showRecent") && searchText.trim() == '') {
            component.set("v.isSearching", true);
            var action = component.get("c.GetRecentRecords"),
                returnFields = component.get("v.returnFields");

            action.setParams({
                'ObjectName' : component.get("v.objectAPIName"),
                'ReturnFields' :  returnFields,
                'MaxResults' : component.get("v.maxResults")
            });
            action.setCallback(this, function(response) {
                var results = response.getReturnValue();
                if (results != null) {
                    component.set("v.statusMessage", results.length > 0 ? null : 'No recent records.' );
                    component.set("v.searchResult",
                        helper.processResults(results, returnFields));
                } else {
                    component.set("v.statusMessage", "Search Error!" );
                }
                component.set("v.isSearching", false);
            });
            $A.enqueueAction(action);
        }
    },

    onBlur : function(component,event,helper){
            var inputBox = component.find("lookup-input-box");
            $A.util.addClass(inputBox, 'slds-is-close');
            $A.util.removeClass(inputBox, 'slds-is-open');

            $A.util.removeClass(component.find("lookup-input-box"),'slds-has-focus');
            component.set("v.firstRun", false);
    },

    onKeyUp : function(component, event, helper) {
        var searchText = component.get('v.searchText');
        //do not repeat the search if nothing changed
        if (component.lastSearchText !== searchText) {
            component.lastSearchText = searchText;
        } else {
            return;
        }

        let label = component.get("v.label");
        let dc = component.get("v.defaultContact");
        let lookupContactDetailsEvent = component.getEvent("lookupContactDetails");

        if (searchText == null || searchText.trim().length < 3) {
            component.set("v.searchResult", []);
            component.set("v.statusMessage", null);
            return;
        }
        component.set("v.isSearching", true);
        var action = component.get("c.SearchRecords"),
            returnFields = component.get("v.returnFields");

        action.setParams({
            'ObjectName' : component.get("v.objectAPIName"),
            'ReturnFields' :  returnFields,
            'QueryFields' :  component.get("v.queryFields"),
            'SearchText': searchText,
            'SortColumn' : component.get("v.sortColumn"),
            'SortOrder' : component.get("v.sortOrder"),
            'MaxResults' : component.get("v.maxResults"),
            'Filter' : component.get("v.filter")
        });
        action.setCallback(this, function(response) {
            var results = response.getReturnValue();
            if (results != null) {
                component.set("v.statusMessage", results.length > 0 ? null : 'No records found.' );
                component.set("v.searchResult",
                    helper.processResults(results, returnFields, searchText, label, dc, lookupContactDetailsEvent));
            } else {
                component.set("v.statusMessage", 'Search Error!' );
            }
            component.set("v.isSearching", false);
        });
        $A.enqueueAction(action);
    },

    onSelectItem : function(component, event, helper) {
        let defaultContact = component.get("v.defaultContact");
        var selectedId = event.currentTarget.dataset.id;
        if(selectedId != defaultContact) {
            component.set("v.selectedId", selectedId);
        }
        var results = component.get("v.searchResult");
        var resultName = '';
        for (var i = 0; i < results.length; i++) {
            if (results[i].Id == selectedId) {
                resultName = results[i].Field0.replace("<mark>","").replace("</mark>","");
                resultName = resultName.replace('<mark>','');
                resultName = resultName.replace('</mark>','');
                component.set("v.selectedName", resultName);

                break;
            }
        }

        let label = component.get("v.label");
        if (selectedId != null && selectedId.trim().length > 0) {
            let lookupContactDetailsEvent = component.getEvent("lookupContactDetails");
            var action = component.get("c.GetRecord"),
                returnFields = component.get("v.returnFields");
            action.setParams({'ObjectName' : component.get("v.objectAPIName"),
                'ReturnFields': returnFields,
                'Id': selectedId});
            action.setCallback(this, function(response) {
                var results = response.getReturnValue();
                results = helper.processResults(results, returnFields, "", label, defaultContact, lookupContactDetailsEvent);
                component.set("v.selectedName", resultName);
                component.set("v.isLoading", false);
            });
            $A.enqueueAction(action);
        }

        $A.enqueueAction(component.get("c.onBlur"));
        var multiLookup = component.get('v.multiLookup');
        if (multiLookup) {
            var chooseEvent = component.getEvent("lookupChoose");
            chooseEvent.setParams({
                "recordId" : selectedId,
                "recordLabel" : resultName,
                "recordIcon" : component.get('v.IconName')
            });
            console.log('multilookup selectedid: ' +selectedId);
            console.log(component.set('v.selectedName'));
            console.log(component.get('v.IconName'));
            chooseEvent.fire();
            component.set("v.selectedId", null);
            component.set('v.searchText', null);
        }

    },

    //event upon removal of selection
    removeSelectedOption : function(component, event, helper) {
        component.set("v.selectedId", null);
        let selectionRemovedEvent = component.getEvent("lookupSelectionRemoved")
        let label = component.get("v.label");
        selectionRemovedEvent.setParams({
            "name" : label
        });
        selectionRemovedEvent.fire();
    },

    createNewRecord : function(component, event, helper) {
        var createRecordEvent = $A.get("e.force:createRecord"),
            objectName = component.get("v.objectAPIName"),
            returnFields = component.get("v.returnFields");
        createRecordEvent.setParams({
            "entityApiName": objectName,
            "navigationLocation" : "LOOKUP",
            "panelOnDestroyCallback": function(event) {
                let action = component.get("c.GetRecentRecords");
                action.setParams({'ObjectName' : objectName,
                    'MaxResults' : 1,
                    'ReturnFields': returnFields});
                action.setCallback(this, function(response) {
                    var records = response.getReturnValue();
                    if (records != null && records.length > 0) {
                        if (records[0].Id != component.lastRecordId) {
                            component.set("v.selectedId", records[0].Id);
                            component.set("v.selectedName", records[0][returnFields[0]]);
                            component.lastRecordId = records[0].Id;
                        }
                    }
                });
                $A.enqueueAction(action);
            }
        });
        createRecordEvent.fire();
    }

})