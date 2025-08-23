({
	init: function(cmp, evt, helper) {
        var myPageRef = cmp.get("v.pageReference");
        cmp.set("v.loadMoreCount",myPageRef.state.c__loadMoreCount );
        cmp.set("v.upcomingLimitViewAll",myPageRef.state.c__upcomingActivitiesCount );
        cmp.set("v.pastLimitViewAll",myPageRef.state.c__pastActivitiesCount );
        cmp.set("v.upcomingOrderViewAll",myPageRef.state.c__upcomingActivitiesOrder );
        cmp.set("v.pastOrderViewAll",myPageRef.state.c__pastActivitiesOrder);
        cmp.set("v.fieldSet",myPageRef.state.c__recordConfigurationPage );
        cmp.set("v.objectname",myPageRef.state.c__objectApiName );
        cmp.set("v.recordId",myPageRef.state.c__recordId );
        cmp.set("v.recordNameViewAll",myPageRef.state.c__recordName );
        cmp.set("v.isUpcomingViewAll",myPageRef.state.c__isUpcoming );
    }
})