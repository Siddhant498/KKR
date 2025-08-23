({
	doInit: function(component, event, helper) {},

	scriptsLoaded: function(component, event, helper) {
		console.log('scriptsLoaded');
		//component.set("v.selectOptions",null);
		helper.setupComponentAttribute(component, event, helper);
		var xnOptionsEvent = component.getEvent("xnOptionsEvent");

		xnOptionsEvent.setParams({
			"eventType": "GIGSLoaded"
		});
		xnOptionsEvent.fire();
		console.log('jQuery' + jQuery);
	},

	getMessage : function(component, event) {
		//get method paramaters
		var params = event.getParam('arguments');
		if (params) {
			var param1 = params.childGreetingParam;
			var param2 = params.childPersonNameParam;
			alert(param1 + " " + param2);
		}
	}
})