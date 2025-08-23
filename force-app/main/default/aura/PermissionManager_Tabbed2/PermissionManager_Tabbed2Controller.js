({
    doInit : function(cmp, event, helper) {
        console.log("PermissionManager_Tabbed.doInit()");
        helper.processPageRef(cmp);
    },

    onselectTabset : function(cmp, event, helper) {
        cmp.set("v.activeConfigName", null);
        const tabCmp = event.getSource();
        const oldTabId = cmp.get("v.selectedTabId");
        const newTabId = tabCmp.get("v.selectedTabId");

        let hasChanges = false;
        if (!$A.util.isEmpty(cmp.find("permission-table"))) {
            const pmsTable = cmp.find("permission-table");
            const keyObjects = $A.util.isEmpty(pmsTable.length) ? pmsTable.get("v.keyObjects") : pmsTable[0].get("v.keyObjects");
            for (let k = 0; k < keyObjects.length; k++) {
                for (let r = 0; r < keyObjects[k].rows.length; r++) {
                    if (keyObjects[k].rows[r].changed) {
                        hasChanges = true;
                        break;
                    }
                }
                if (hasChanges) { break; }
            }
        }

        if (!hasChanges || confirm("All unsaved changes will be lost. Do you want to proceed?")) {
            const tabs = cmp.get("v.tabs");
            for (let i = 0; i < tabs.length; i++) {
                if (newTabId == tabs[i].id) {
                    cmp.set("v.activeConfigName", tabs[i].configName);
                    cmp.set("v.selectedTabId", tabs[i].id);
                    cmp.set("v.enabledMode", tabs[i].enabledMode);
                    break;
                }
            }
            cmp.set("v.isAddMode", cmp.get("v.enabledMode") == "add");
        } else {
            tabCmp.set("v.selectedTabId", oldTabId);
        }
    },

    toggleAddMode : function(cmp, event, helper) {
        let hasChanges = false;
        if (!$A.util.isEmpty(cmp.find("permission-table"))) {
            const pmsTable = cmp.find("permission-table");
            const keyObjects = $A.util.isEmpty(pmsTable.length) ? pmsTable.get("v.keyObjects") : pmsTable[0].get("v.keyObjects");
            for (let k = 0; k < keyObjects.length; k++) {
                for (let r = 0; r < keyObjects[k].rows.length; r++) {
                    if (keyObjects[k].rows[r].changed) {
                        hasChanges = true;
                        break;
                    }
                }
                if (hasChanges) { break; }
            }
        }

        if(!hasChanges || confirm("All unsaved changes will be lost. Do you want to proceed?")) {
            const isAddMode = !cmp.get("v.isAddMode");
            cmp.set("v.isAddMode", isAddMode);
        }
    },

    resetPageState: function(cmp, event, helper) {
        const oldPageState = event.getParam("oldValue");
        const newPageState = event.getParam("value");

        if (!$A.util.isEmpty(oldPageState) && !$A.util.isEmpty(newPageState)) {
            console.log("PermissionManager_Tabbed.resetPageState()");
            cmp.set("v.isReady", false);
            cmp.set("v.isAddMode", false);

            helper.processPageRef(cmp);
        }
    }
})