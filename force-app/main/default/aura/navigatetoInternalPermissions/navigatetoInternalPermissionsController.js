({
    navigateToInternalPermissionsCmp : function(component, event, helper) {
        var myPageRef = component.get("v.pageReference");
        var contactId = myPageRef.state.c__recordId;
        var objectName = myPageRef.state.c__object;
        component.set('v.recordId', contactId);
        component.set('v.objectName', objectName);
        if(objectName == 'Contact'){
             component.set('v.MainTabName', 'Edit_Add_Permissions_Contact');
        }
        else if(objectName == 'Investor'){
             component.set('v.MainTabName', 'Edit_Add_Permissions_Investor');
        }
       
        helper.getTabMTDDetails(component);
        
    }
})