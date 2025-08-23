({
    helperMethod : function() {

    },

    isValidBase64: function(str) {
        try {
            return btoa(atob(str)) === str;
        } catch (e) {
            return false;
        }
    },

    refreshChrome: function(component) {
        var refreshEvent = $A.get("e.force:refreshView");
        if (refreshEvent) {
            refreshEvent.fire();
        } else {
            console.warn("force:refreshView event not available.");
        }
    }
})