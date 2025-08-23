/**
 * Created by duytran on 5/25/22.
 */

({
    handleChanges : function(cmp, event, helper) {
        const changesCount = event.getParam("changesCount");
        const unsaved = cmp.find("unsaved");
        if (!$A.util.isEmpty(unsaved)) {
            unsaved.setUnsavedChanges(changesCount > 0, {label : 'Attributes Manager'});
        }
    },

    handleSave : function(cmp, event, helper) {
        cmp.find("attrManager").openSaveConfirmationModal();
    },

    handleDiscard : function(cmp, event, helper) {
        const unsaved = cmp.find("unsaved");
        if (!$A.util.isEmpty(unsaved)) {
            unsaved.setUnsavedChanges(false);
        }
    },
})