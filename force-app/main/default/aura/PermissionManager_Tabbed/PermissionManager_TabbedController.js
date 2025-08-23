({
	doInit : function(component, event, helper) {
        helper.initialize(component);
	},
    handleChange : function (component, event, helper) {
        var selected = component.get("v.selectedTab");
        
        var tabIds = ["pTab1","pTab2","pTab3"];
        var permissionComponents = ["permissionTab1","permissionTab2","permissionTab3"];
        var needsConfirmation = true;
        if(component.get("v.confirmationCancelled") == true){
            needsConfirmation = false;
            component.set("v.confirmationCancelled",false);
        }
        if(!$A.util.isEmpty(selected)
            && !$A.util.isEmpty(event.getParam("oldValue"))
            && needsConfirmation
            && confirm("Unsaved changes will be lost. Are you sure you want to continue?")
        ) {
            component.set("v.confirmationCancelled",false);
            tabIds.forEach(function (tabId, index) {
                if (tabId != selected) {
                    if (!$A.util.isEmpty(component.find(permissionComponents[index]))) {
                        component.find(permissionComponents[index]).destroy();
                    }
                    $A.util.removeClass(component.find(tabId+'LI'),'slds-active');
                    $A.util.removeClass(component.find(tabId+'LI'),'slds-is-active');

                    $A.util.addClass(component.find(tabId+'Default'),'slds-hide');
                    $A.util.removeClass(component.find(tabId+'Default'),'slds-show');
                } else {
                    $A.util.addClass(component.find(tabId+'LI'),'slds-active');
                    $A.util.addClass(component.find(tabId+'LI'),'slds-is-active');

                    $A.util.removeClass(component.find(tabId+'Default'),'slds-hide');
                    $A.util.addClass(component.find(tabId+'Default'),'slds-show');
                    
                    console.log("*************************** setTimeout on matching tabId");
                    setTimeout(function(){
                        $A.createComponent(
                            "CT_PE:ManagePermission",
                            {
                                "recordId": component.get("v.pageReference.state.c__recordId"),
                                "recordName": component.get("v.pageReference.state.c__recordName"),
                                "permissionConfigName": component.get("v.permissionConfigList")[index],
                                "componentName": "permissionTab" + index,
                                "pageHeaderOffset": -56 
                            },
                            function (newComponent, status, errorMessage) {
                                if (status === "SUCCESS") {
                                    let defaultTabId = component.get("v.selectedTab")+"Default";
                                    console.log("Default Tab Id: " + defaultTabId);
                                    if (!$A.util.isEmpty(component.find(defaultTabId))) {
                                        component.find(defaultTabId).set("v.body", newComponent);
                                    } else {
                                        console.log(defaultTabId + " NOT FOUND");
                                    }
                                } else if (status === "INCOMPLETE") {
                                    console.log("No response from server - check your network or Salesforce Trust");
                                } else if (status === "ERROR") {
                                    console.log("Error building new permission manager: " + errorMessage);
                                }
                            }
                        );
                    });
                }
            })
        } else if(
            !$A.util.isEmpty(selected)
            && !$A.util.isEmpty(event.getParam("oldValue"))
            && event.getParam("oldValue") != component.get("v.selectedTab")
            && needsConfirmation
        ){
            //This will work - however the change will land us in the previous IF.
            component.set("v.confirmationCancelled",true);
            //$A.util.removeClass(cmp.find(component.get("v.selectedTab")),'slds-has-focus');
            component.set("v.selectedTab",event.getParam("oldValue"));
        }
    },
    resetPageState: function(cmp, event, helper){
        var oldPageState = event.getParam("oldValue");
        var newPageState = event.getParam("value");

        if (!$A.util.isEmpty(oldPageState) && !$A.util.isEmpty(newPageState)) {
            cmp.set("v.recordId", '');
            cmp.set("v.recordName", '');
            cmp.set("v.permissionConfigNames", '');
            cmp.set("v.permissionConfigList", []);
            cmp.set("v.isReady",false);
            cmp.set("v.selectedTab",'');

            helper.initialize(cmp);
        }
    },
    selectTab: function (component,event,helper) {
        var selectedTab = event.target.getAttribute("id");
        component.set("v.selectedTab",selectedTab);
    }
})