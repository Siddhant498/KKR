({
    openModal: function(component, event, helper) {
        component.set("v.isOpen", true);
    },

    closeModal: function(component, event, helper) {
        component.set("v.isOpen", false);
        
        // Navigate back to the page from where it was triggered
        var pageRef = component.get("v.addressData");
        var navService = component.find("navService");
        navService.navigate(JSON.parse(pageRef), true);
        // Clear the cache
        component.set("v.addressData", null);
        // refresh the chrome tab
        helper.refreshChrome(component);

    },

    doInit : function(component, event, helper) {
        var pageRef = component.get("v.pageReference");
        var state = pageRef.state;
        var base64Context = state.inContextOfRef;

        if (base64Context.startsWith("1.")) {
            base64Context = base64Context.substring(2);
        }

        if (helper.isValidBase64(base64Context)) {
            var addressData = JSON.parse(window.atob(base64Context));
            console.log(addressData);
            component.set('v.addressData', JSON.stringify(addressData));
        } else {
            console.error("Invalid Base64 string: " + base64Context);
            component.set('v.addressData', null);
        }
    }
})