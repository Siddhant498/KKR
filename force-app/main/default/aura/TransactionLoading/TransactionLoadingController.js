/*********************************************************************************************
 * @description       : Handler for the Contact Merge process.
 * 
 * Modifications Log
 * Date         Modified by                               Modification
 * 2024-03-05   mahesh.dobariya@consultant.kkr.com   -    Plus-1620 Added Tag Bulk Attribute to Contact and related code
 * 2024-03-12   mahesh.dobariya@consultant.kkr.com   -    Plus-1835 Added Untag bulk Atrribute
 * 2024-03-25   mahesh.dobariya@consultant.kkr.com   -    Plus-1871 Multiple Attribute groups functionality
 * 2024-04-25   mahesh.dobariya@consultant.kkr.com   -    Plus-1940 Parent and Grand Parent Group relationship
 */

({
	init: function (component) {
		var action = component.get("c.initialize");
		action.setCallback(this, function (response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var returnValue = response.getReturnValue();
				var today = new Date();
				var year = today.getFullYear();
				var month = (today.getMonth() + 1).toString().padStart(2, '0');
				var day = today.getDate().toString().padStart(2, '0');
				component.set("v.maxDate", year + "-" + month + "-" + day);
				component.set("v.hideUpload", false);
				component.set("v.bulkAction", JSON.parse(returnValue.bulkAction));
				component.set("v.lstSettings", JSON.parse(returnValue.lstSettings));
				component.set("v.lstFunds", JSON.parse(returnValue.lstFunds));
				component.set("v.asOfDate", $A.localizationService.formatDate(new Date(), "YYYY-MM-DD"));
				component.set("v.accessToken", JSON.parse(returnValue.accessToken));
               	component.set("v.tradeUpload", false);
                component.set("v.myCheck", 'Show');
                component.set("v.lstTransactionType", JSON.parse(returnValue.lstTransactionType));
                component.set("v.gpLstAttGroup",JSON.parse(returnValue.lstAttGroup));
                
			} else {
				this.throwError(response);
			}
		});
		$A.enqueueAction(action);
	},

    //Plus-1940
    handleGpGroupChange: function (component, event) {       
        var groupAtt  = component.get("v.gpSelAttGroup");
		component.set("v.showParentsAttGroup", false);
    	component.set("v.showAttGroup", false);
        component.set("v.showConAtt", false);
        component.set("v.selConAtt", '');
        const action = component.get("c.getAttributeType"); 
        if(!groupAtt){
            component.set("v.gpGroupLabel", 'Attribute Group');
            component.set("v.error", 'Please Select Attribute Group!');
            component.set("v.myCheck", 'Error');
        }else{
            action.setParam("attGroupId", groupAtt);
            action.setCallback(this, function(response) {
                const state = response.getState();
                if (state === "SUCCESS") {
                    const attributes = response.getReturnValue();
                    if(JSON.parse(attributes.lstAttGroup).length > 0 ){
                        component.set("v.gpGroupLabel", 'Parent Attribute Group');
                        component.set("v.parentsGroupLabel", 'Attribute Group');
                        component.set("v.myCheck", '');
                        component.set("v.showParentsAttGroup", true);
                        component.set("v.parentsLstAttGroup", JSON.parse(attributes.lstAttGroup));
                    }else if(JSON.parse(attributes.lstConAtt).length > 0){
                        component.set("v.gpGroupLabel", "Attribute Group");
                        component.set("v.showConAtt", true);
                        component.set("v.myCheck", '');
                        component.set("v.lstAttributes", JSON.parse(attributes.lstConAtt));
                    }else{
                        component.set("v.showConAtt", false);
                        component.set("v.parentsLstAttGroup", '');
                        component.set("v.error", 'Contact Attribute Type Not Found For Selected Attribute Group!');
                        component.set("v.myCheck", 'Error');
                    }
                } else {
                    component.set("v.error", response.getError()[0].message);
                    component.set("v.myCheck", 'Error');
                    console.error("Error fetching attributes: " , response.getError()[0].message);
                }
            });
            $A.enqueueAction(action);
        }
    },
    
    //Plus-1940
    handleParentsGroupChange: function (component, event) {      
        var groupAtt  = component.get("v.parentsSelAttGroup");
        component.set("v.showAttGroup", false);
        component.set("v.showConAtt", false);
        component.set("v.selConAtt", '');
        const action = component.get("c.getAttributeType"); 
        if(!groupAtt){
            component.set("v.gpGroupLabel", 'Parent Attribute Group');
            component.set("v.parentsGroupLabel", 'Attribute Group');
            component.set("v.error", 'Please Select Attribute Group!');
            component.set("v.myCheck", 'Error');
        }else{
            action.setParam("attGroupId", groupAtt);
            action.setCallback(this, function(response) {
                const state = response.getState();
                if (state === "SUCCESS") {
                    const attributes = response.getReturnValue();
                    if(JSON.parse(attributes.lstAttGroup).length > 0){
                        component.set("v.gpGroupLabel", 'Grand Parent Attribute Group');
                        component.set("v.parentsGroupLabel", 'Parent Attribute Group');
                        component.set("v.attGroupLabel", 'Attribute Group');
                        component.set("v.myCheck", '');
                        component.set("v.showAttGroup", true);
                        component.set("v.lstAttGroup", JSON.parse(attributes.lstAttGroup));
                	}else if(JSON.parse(attributes.lstConAtt).length > 0){
                        component.set("v.gpGroupLabel", 'Parent Attribute Group');
                        component.set("v.parentsGroupLabel", 'Attribute Group');
                        component.set("v.showConAtt", true);
                        component.set("v.myCheck", '');
                        component.set("v.lstAttributes", JSON.parse(attributes.lstConAtt));
                    }
                    else{
                        component.set("v.gpGroupLabel", 'Parent Attribute Group');
                        component.set("v.parentsGroupLabel", 'Attribute Group');
                        component.set("v.showConAtt", false);
                        component.set("v.lstAttributes", '');
                        component.set("v.error", 'Contact Attribute Type Not Found For Selected Attribute Group!');
                        component.set("v.myCheck", 'Error');
                    }
                 } else {
                    component.set("v.error", response.getError()[0].message);
                    component.set("v.myCheck", 'Error');
                    console.error("Error fetching attributes: " , response.getError()[0].message);
                }       
                        
        });
            $A.enqueueAction(action);
        }
    }, 
    
    //Plus-1940
    handleGroupChange: function (component, event) {      
        var groupAtt  = component.get("v.selAttGroup");
        component.set("v.showConAtt", false);
        component.set("v.selConAtt", '');
        const action = component.get("c.getAttributeType"); 
        if(!groupAtt){
            component.set("v.error", 'Please Select Attribute Group!');
            component.set("v.myCheck", 'Error');
        }else{
            action.setParam("attGroupId", groupAtt);
            action.setCallback(this, function(response) {
                const state = response.getState();
                if (state === "SUCCESS") {
                    const attributes = response.getReturnValue();
                    if(JSON.parse(attributes.lstConAtt).length > 0){
                        component.set("v.showConAtt", true);
                        component.set("v.conAttLabel", "Contact Attribute Type");
                        component.set("v.myCheck", '');
                        component.set("v.lstAttributes", JSON.parse(attributes.lstConAtt));
                    }else{
                        component.set("v.showConAtt", false);
                        component.set("v.lstAttributes", "");
                        component.set("v.error", 'Contact Attribute Type Not Found For Selected Attribute Group!');
                        component.set("v.myCheck", 'Error');
                   }
                }else {
                    component.set("v.error", response.getError()[0].message);
                    component.set("v.myCheck", 'Error');
                    console.error("Error fetching attributes: " , response.getError()[0].message);
                }       
                        
        });
            $A.enqueueAction(action);
        }
    },
    
     //Plus-1940
    handleConAttChange: function (component, event) {  
        var selConAtt  = component.get("v.selConAtt");
        if(!selConAtt){
            component.set("v.error", 'Please Select Contact Attribute Type!');
            component.set("v.myCheck", 'Error');
        }else{
            component.set("v.selConAtt", selConAtt);
            component.set("v.myCheck", '');
            component.set("v.hideUpload", false);
        }
    },
        
	handleUploadFinished: function (component, event) {
		// Get the list of uploaded files
		var uploadedFiles = event.getParam("files");
		var fileIds = [];
 
		// Get the file name
		uploadedFiles.forEach(file => fileIds.push(file.documentId));
		component.set("v.tradeUpload", true);
        component.set("v.hideUpload", true);
        
        //This will execute for Contact Attribute
        if( component.get("v.bulkAction.Transaction_Type__c") == 'Tag Bulk Attribute to Contact'){
            component.set("v.myCheck", 'Show');
            var action = component.get("c.createContactAttributes");
            //action.setParam("transactionType", component.get("v.bulkAction.Transaction_Type__c"));
            action.setParam("fileIds", fileIds);
            action.setParam("conAttType", component.get("v.selConAtt"));
            action.setParam("contactAttributeAction", component.get("v.attributeAction"));
            action.setCallback(this, function(response) {
                var returnValue = response.getReturnValue();
                var state = response.getState();
                if (returnValue.Error != undefined && returnValue.Error != null) {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "message": "File is not uploaded." + returnValue.Error 
                    });
                    toastEvent.fire();
                    component.set("v.myCheck", 'Error');
                    component.set("v.error", returnValue.Error);
                   
                }else{
                    //Success Message
                    var toastEvent = $A.get("e.force:showToast");
                    if(component.get("v.attributeAction") == "Tag"){
                        toastEvent.setParams({
                            "title": "Success!",
                            "message": "Contact Attributes Tagged Successfully!!"
                        });
                    }else{
                        toastEvent.setParams({
                            "title": "Success!",
                            "message": "Contact Attributes UnTagged Successfully!!"
                        });
                    }
                    toastEvent.fire();
                    var dismissActionPanel = $A.get("e.force:closeQuickAction");
                    dismissActionPanel.fire();
                    var navEvt = $A.get("e.force:navigateToSObject");
                            $A.get('e.force:refreshView').fire();
                }
                
            });
            $A.enqueueAction(action);
        }else{
            var action = component.get("c.createNewBulkAction");
            action.setParam("fileIds", fileIds);
            action.setParam("bulkActionJSON", JSON.stringify(component.get("v.bulkAction")));
            action.setParam("accessToken", component.get("v.accessToken"));
            action.setParam("asOfDateJSON", JSON.stringify(component.get("v.asOfDate")));
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    var returnValue = response.getReturnValue();
                    component.set("v.bulkAction", JSON.parse(returnValue.bulkAction));
    
                    if(JSON.parse(returnValue.bulkAction).Status__c != undefined && JSON.parse(returnValue.bulkAction).Status__c != null && JSON.parse(returnValue.bulkAction).Status__c == "Error"){
                        component.set("v.myCheck", 'Error');
                        //Error Message
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                                                "title": "Error!",
                                                "message": "File have not been uploaded. You will recieve an email once we have an update for you."
                                            });
                        toastEvent.fire();
                        
                        //Loding Bulk Action
                        if(JSON.parse(returnValue.bulkAction).Transaction_Type__c == "Trades"){
                            var navEvt = $A.get("e.force:navigateToSObject");
                            navEvt.setParams({
                                "recordId": component.get("v.bulkAction.Id"),
                                "slideDevName": "detail"
                            });
                            navEvt.fire();
                            var dismissActionPanel = $A.get("e.force:closeQuickAction");
                            dismissActionPanel.fire();
                        }
                    }
                    else{
                        
                        //Success Message
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                                                "title": "Success!",
                                                "message": "File have been uploaded successfully. You will recieve an email once we have an update for you."
                                            });
                        toastEvent.fire();
                        }
                    
                        //Loding Bulk Action
                        if(JSON.parse(returnValue.bulkAction).Transaction_Type__c == "Trades"){
                            var navEvt = $A.get("e.force:navigateToSObject");
                            navEvt.setParams({
                                "recordId": component.get("v.bulkAction.Id"),
                                "slideDevName": "detail"
                            });
                            navEvt.fire();
                            var dismissActionPanel = $A.get("e.force:closeQuickAction");
                            dismissActionPanel.fire();
                        }
                        
                } else {
                    console.log('Fileupload: ',response.getError());
                }
			});

			$A.enqueueAction(action);
        }
	},
	
	handleDateChange: function(component, event, helper) {
        var selectedDate = component.get("v.asOfDate");
        var maxDate = component.get("v.maxDate");
        
        if (selectedDate > maxDate) {
            component.set("v.selectedDate", ""); 
			component.set("v.hideUpload", true);
        }
		else{
			component.set("v.hideUpload", false);
		}
    },

	handleSubmit: function (component, event) {
		var action = component.get("c.submitFile");
        component.set("v.myCheck", 'Redirecting');
		action.setParam("bulkActionJSON", JSON.stringify(component.get("v.bulkAction")));
		action.setParam("accessToken", component.get("v.accessToken"));
		action.setCallback(this, function(response) {
			    var navEvt = $A.get("e.force:navigateToSObject");
                navEvt.setParams({
                    "recordId": component.get("v.bulkAction.Id"),
                    "slideDevName": "detail"
                });
                navEvt.fire();
        		var dismissActionPanel = $A.get("e.force:closeQuickAction");
        		dismissActionPanel.fire();
            var state = response.getState();
            
            if (state === "SUCCESS") {
                var returnValue = response.getReturnValue();
				var toastEvent = $A.get("e.force:showToast");
    			toastEvent.setParams({
       									"title": "Success!",
        								"message": "File have been uploaded successfully. You will recieve an email once we have an update for you."
    								});
    			toastEvent.fire();
                //component.set("v.bulkAction", JSON.parse(returnValue.bulkAction));
			} else {
				console.log('HandleSubmit: ',response.getError());
			}
		});

		$A.enqueueAction(action);
	}
})