({
    render : function(cmp, helper) {
        var returnVal = this.superRender();
        return returnVal; 
    },
    rerender : function(cmp, helper) {
        this.superRerender();
        $A.get('e.force:refreshView').fire();
    }    
})