({    
    invoke : function(component, event, helper) {
    var record = component.get("v.recordId");
	window.location.replace('/lightning/r/Opportunity/'+record+'/view');
}})