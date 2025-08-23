({
invoke : function(component, event, helper) {
var redirectToNewRecord = $A.get( "e.force:navigateToSObject" );

redirectToNewRecord.setParams({
"recordId": component.get( "v.contactdocumentId" ),
"slideDevName": "detail"
});
redirectToNewRecord.fire();
}
})