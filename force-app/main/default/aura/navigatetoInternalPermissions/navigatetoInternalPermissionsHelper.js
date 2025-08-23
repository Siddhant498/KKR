({
	getTabMTDDetails : function(component, event){    
        var hlpr = this;    
        var action = component.get("c.getMetadataDetails");  
        action.setParams({  
            "objName": component.get("v.objectName")
        });      
        action.setCallback(this,function(response){
            var state = response.getState();
            if(state=='SUCCESS'){  
                var result = response.getReturnValue();
                var tbValue = (result[0].Permission_Tab_Full_Labels__c).split(';');  //Edit Permissions;Add Permissions
                var subHeaders = result[0].Permission_Permission_Configurations__c; //	Role;Set
                var conHdrVal = result[0].Permission_Context_Header_Label_Fields__c; //	Name;Contact_Id__c
                var contxtFldVals = result[0].Context_Header_Fields__c; //Contact Company;Investor Companies
                var headerVals = subHeaders.split(';');
                component.set("v.tbName", tbValue);
                component.set("v.headerVal", headerVals);
                component.set("v.contextHdr", conHdrVal);
                component.set("v.contextHdrFlds", contxtFldVals);
                component.set("v.isChild",true);
               // hlpr.getHeaderMTDDetails(component);
            }
        });
        $A.enqueueAction(action);
    },

    getHeaderMTDDetails : function(component, event){
        var action = component.get("c.getPermConfigMDTDetails");
        action.setParams({  
            "headerNames": component.get("v.headerVal")
        });      
        action.setCallback(this,function(response){  
            var state = response.getState();
            if(state=='SUCCESS'){  
                var resultVal = response.getReturnValue();        
                component.set("v.headerDetails", resultVal);
            }  
        });  
        $A.enqueueAction(action);
    }
})