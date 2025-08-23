({
    /********************************************************************************************
    * @description : Processes results for searchinput. Fires custom events to parent component
    * ******************************************************************************************/
    processResults : function(results, returnFields, searchText, label, defaultContact, cmpEvent) {
        var regEx = null;
        if (searchText != null && searchText.length> 0) {
            regEx = new RegExp(searchText, 'gi');
        }
        
        for (var i = 0; i < results.length; i++) {
            //remove Polaris Contacts from results
            if (results[i]['Contact_Type_Desc__c'] == 'Unknown Contact') {
                results.splice(i, 1);
            }
        }

        for (var i = 0; i < results.length; i++) {
            results[i]['Field0'] = results[i][returnFields[0]].replace(regEx,'<mark>$&</mark>');

            for(var j = 1; j < returnFields.length; j++){
                var fieldValue = results[i][returnFields[j]];
                if (fieldValue) {
                    results[i]['Field1'] = (results[i]['Field1'] || '') + ' • ' + fieldValue;
                }
            }
            if (results[i]['Field1']) {
                results[i]['Field1'] = results[i]['Field1'].substring(3).replace(regEx,'<mark>$&</mark>');
            }
        }
        const lookupLabel = label;

        //fire event to parent component with additional contact details
        if(results.length == 1 && label == 'Survivor' && results[0] !== undefined) {
            cmpEvent.setParams({
                "recordId" : results[0].Id,
                "name" : results[0].Name,
                "recordLabel" : label,
                "recordTypeName" : results[0].RecordType.Name,
                "rioContact" : results[0].RIO_Contact__c,
                "isDefaultContact" : defaultContact,
                "contactType" : results[0].Contact_Type_Desc__c,
                "contactId__c" : results[0].Contact_Id__c
            });
            cmpEvent.fire();
        }
        if(results.length == 1 && lookupLabel == 'Subsumed' && results[0] !== undefined) {
            cmpEvent.setParams({
                "recordId" : results[0].Id,
                "name" : results[0].Name,
                "recordLabel" : label,
                "recordTypeName" : results[0].RecordType.Name,
                "rioContact" : results[0].RIO_Contact__c,
                "isDefaultContact" : defaultContact,
                "contactType" : results[0].Contact_Type_Desc__c,
                "contactId__c" : results[0].Contact_Id__c
            });
            cmpEvent.fire();
        }
        return results;
    },

    /********************************************************************************************
     * @description : Method that runs on select. Enqueues blur
     * ******************************************************************************************/
    onSelectItem : function(component, event) {
        var selectedId = '';
        component.set("v.selectedId", selectedId);
        var results = component.get("v.searchResult");
        for (var i = 0; i < results.length; i++) {
            if (results[i].Id == selectedId) {
                component.set("v.selectedName", results[i].Field0.replace("<mark>","").replace("</mark>",""));
                break;
            }
        }
        $A.enqueueAction(component.get("c.onBlur"));
    },


})