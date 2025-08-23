({
	initialize : function(component) {
		var permissionConfigs = component.get("v.permissionConfigNames");
        var configList = permissionConfigs.split(";");
        component.set("v.permissionConfigList",configList);
        component.set("v.isReady",true);
	}
})