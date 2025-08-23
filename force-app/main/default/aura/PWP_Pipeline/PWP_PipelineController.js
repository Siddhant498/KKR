({
    doInit : function(cmp, event, helper) {
        var pageRef = cmp.get("v.pageReference");
        console.log(pageRef.state.c__parentId);
        cmp.set("v.parentId", pageRef.state.c__parentId);
        cmp.set("v.isReady", true);
    }
})