({
    processPageRef : function(cmp) {
        cmp.set("v.activeConfigName", null);
        const pageRefs = JSON.parse(JSON.stringify(cmp.get("v.pageReference.state")));
        console.log(pageRefs);

        if (!$A.util.isEmpty(pageRefs.c__namespace)) {
            cmp.set("v.packageNamespace", pageRefs.c__namespace);
        }

        cmp.set("v.recordId", pageRefs.c__recordId);
        cmp.set("v.recordName", pageRefs.c__recordName);

        const configNames = $A.util.isEmpty(cmp.get("v.configNames")) ? pageRefs.c__configNames.split(";") : cmp.get("v.configNames");
        let tabNames = [];
        if (!$A.util.isEmpty(cmp.get("v.tabNames"))) {
            tabNames = cmp.get("v.tabNames");
        } else if (!$A.util.isEmpty(pageRefs.c__tabNames)) {
            tabNames = pageRefs.c__tabNames.split(";");
        } else {
            tabNames = configNames;
        }

        let modes = [];
        if (!$A.util.isEmpty(pageRefs.c__modes)) {
            modes = pageRefs.c__modes.split(";");
            cmp.set("v.isAddMode", modes[0] == "add");
            cmp.set("v.enabledMode", modes[0]);
        }

        const tabs = [];
        for (let i = 0; i < configNames.length; i++) {
            const tempTab = {
                "configName" : configNames[i],
                "label" : tabNames[i],
                "id" : tabNames[i].toLowerCase().replace(" ", "")
            };
            if (modes.length > 0) {
                tempTab.enabledMode = modes[i];
            }
            tabs.push(tempTab);
        }
        cmp.set("v.tabs", tabs);
        cmp.set("v.selectedTabId", tabs[0].id);
        cmp.set("v.activeConfigName", tabs[0].configName);

        if (!$A.util.isEmpty(pageRefs.c__addOffsets)) {
            const addOffsets = pageRefs.c__addOffsets.split(";");
            cmp.set("v.pageOffset_add", parseInt(addOffsets[0]));
            cmp.set("v.tableOffset_add", parseInt(addOffsets[1]));
        }
        if (!$A.util.isEmpty(pageRefs.c__editOffsets)) {
            const editOffsets = pageRefs.c__editOffsets.split(";");
            cmp.set("v.pageOffset_edit", parseInt(editOffsets[0]));
            cmp.set("v.tableOffset_edit", parseInt(editOffsets[1]));
        }

        console.log({
            "pageOffset_add" : cmp.get("v.pageOffset_add"),
            "tableOffset_add" : cmp.get("v.tableOffset_add"),
            "pageOffset_edit" : cmp.get("v.pageOffset_edit"),
            "tableOffset_edit" : cmp.get("v.tableOffset_edit")
        });

        setTimeout(function() {
            cmp.set("v.isReady", true);
            const tabCmp = cmp.find("tab-container");
            if (!$A.util.isEmpty(tabCmp)) {
                tabCmp.set("v.selectedTabId", tabs[0].id);
            }
        });
    }
})