({
  doInitHelper : function(component, helper) {
    this.callServerFunction(component, 'getCustomSmartButtonGroupName', {}).then(result => {
      if ($A.util.isEmpty(result)) {
        helper.handleShowNotice(component, "error", "Could not locate Activity Edit Metadat for User, Profile, or Global Defaults")
      } else {
        component.set("v.isLoaded", true);
        const NAMESPACE = "CT_PE__";
          $A.createComponent(
            "CT_PE:Activity_New_Interaction_Override", {
              "buttonName": result,
              "pageReference": {
                state: {
                  "recordTypeId": ""
                }
              },
              "sObjectName": NAMESPACE + "Activity__c"
            },
            function (activityEditComponent) {
              let body = component.get("v.body");
              body.push(activityEditComponent);
              component.set("v.body", body);
            }
          );
      }
    }).catch(e => {
      switch (e) {
        case "NO_OVERRIDE":
          console.error("Could not locate SmartButtonGroup Override from Acivity Edit Metadata");
          helper.handleShowNotice(component, "error", "Could not locate SmartButtonGroup Override from Acivity Edit Metadata")
          break;
        case "NO_SETTINGS":
          console.error("Could not locate Application Configuration Custom Settings for User, Profile, or Global Defaults");
          helper.handleShowNotice(component, "error", "Could not locate Application Configuration Custom Settings for User, Profile, or Global Defaults")
          break;
        case "NO_AE_SETTINGS":
          console.error("Could not locate Activity Edit Metadata for User, Profile, or Global Defaults");
          helper.handleShowNotice(component, "error", "Could not locate Activity Edit Metadata for User, Profile, or Global Defaults")
          break;
        case "UNKNOWN":
          console.error("An unknown error has occurred");
          helper.handleShowNotice(component, "error", "An unknown error has occurred")
          break;
        default:
          console.error("An unknown error has occurred");
          helper.handleShowNotice(component, "error", "An unknown error has occurred")
          break;
      }
    });
  },

  callServerFunction: function(component, actionName, parameters){
    var p = new Promise(
      $A.getCallback(
        function(resolve, reject){
          var serverAction = component.get("c."+actionName);
          serverAction.setParams(parameters);
          serverAction.setCallback(this, function(result){
            console.info("callback for "+actionName);
            if(result.getState() === "SUCCESS"){
              resolve(result.getReturnValue());
            } else if (result.getState() === "ERROR"){
              console.error("error:",result.getError());
              reject(result.getError());
            }
          });
          $A.enqueueAction(serverAction);
        }
      )
    );
    return p;
  },

  handleShowNotice : function(component, variant, message) {
    component.find('notifLib').showNotice({
      "variant": variant,
      "header": "Interaction Error",
      "message":message
    });
  }
})