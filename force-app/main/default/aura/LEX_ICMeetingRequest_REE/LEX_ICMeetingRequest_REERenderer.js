({
	// afterRender : function(component, helper, event){
	// 	console.log('afterRender');
	// 	console.log(component.get('v.currentTags'));
    //     $A.createComponent(
    //         "c:GICS_Options",
    //         {
	// 			"aura:id": "findableAuraId",
	// 			"selectedOptions": component.get('v.currentTags'),
	// 			"selectedFilter": component.get('v.currentFilterValue')
				
    //         },
    //         function(newButton, status, errorMessage){
    //             //Add the new button to the body array
    //             if (status === "SUCCESS") {
    //                 var body = component.get("v.body");
    //                 body.push(newButton);
    //                 component.set("v.body", body);
    //             }
    //             else if (status === "INCOMPLETE") {
    //                 console.log("No response from server or client is offline.")
    //                 // Show offline error
    //             }
    //             else if (status === "ERROR") {
    //                 console.log("Error: " + errorMessage);
    //                 // Show error message
    //             }
    //         }
    //     );
	// 	return this.superAfterRender();
	// }, 
	rerender : function(component, helper){
		console.log('Rerender works');
		var pageIsReady = component.get('v.pageIsReady');
		var curentTags = component.get('v.currentTags');
		var GICSRendered = component.get('v.GICSRendered');
		var updatedTags = [];
		for (let key in curentTags) {
			updatedTags.push(curentTags[key]);
		}
		if (pageIsReady) {
			if (!GICSRendered) {
				component.set('v.GICSRendered', true);
				console.log(updatedTags);
				console.log(component.get('v.currentFilterValue'));
				$A.createComponent(
					"c:GICS_Options",
					{
						"aura:id": "findableAuraId",
						"selectedOptions": updatedTags,
						"selectedFilter": component.get('v.currentFilterValue'),
						"entityId": component.get('v.recordId'),
						"Industry": component.get('v.Industry')
						
					},
					function(newButton, status, errorMessage){
						//Add the new button to the body array
						if (status === "SUCCESS") {
							var body = component.get("v.body");
							body.push(newButton);
							component.set("v.body", body);
						}
						else if (status === "INCOMPLETE") {
							console.log("No response from server or client is offline.")
							// Show offline error
						}
						else if (status === "ERROR") {
							console.log("Error: " + errorMessage);
							// Show error message
						}
					}
				);
			}

		}
	   return this.superRerender();
	},
})