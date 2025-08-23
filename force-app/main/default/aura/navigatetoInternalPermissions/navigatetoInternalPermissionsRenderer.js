({
	// Your renderer method overrides go here
	rerender : function(component, helper) {
      this.superRerender();
        component.set("v.isChild", false);
      let recordId = component.get("v.pageReference").state.c__recordId;
      
      component.set("v.recordId", recordId);
        let objectName = component.get("v.pageReference").state.c__object;
        
        component.set('v.objectName', objectName);
        component.set("v.isChild", true);
    }
})