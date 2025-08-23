public class TimesheetLineItem_Handler {
    
    /**
     * Updates cumulative hours on Deal records when timesheet line items are created/updated
     * This method identifies which Deal (Project) records need updates based on changed timesheet entries
     * @param mapOld Map of old timesheet line item records (before update)
     * @param lstTimesheetLineItems List of new/updated timesheet line item records
     */
    public void updateCumulativeHours(Map<Id, CT_PE__Timesheet_Line_Item__c> mapOld, List<CT_PE__Timesheet_Line_Item__c> lstTimesheetLineItems) {
        // Track which Deals and Timesheets are affected by these changes
        Set<Id> setDealIds = new Set<Id>();
        Set<Id> setTimesheetIds = new Set<Id>();
        for (CT_PE__Timesheet_Line_Item__c timesheetLineItem : lstTimesheetLineItems) {
            setTimesheetIds.add(timesheetLineItem.CT_PE__Timesheet__c);
            // If the Deal (Project) association changed, we need to update both the old and new Deal
            if (mapOld != null && mapOld.get(timesheetLineItem.Id) != null && mapOld.get(timesheetLineItem.Id).CT_PE__Related_Project__c != timesheetLineItem.CT_PE__Related_Project__c) {
                setDealIds.add(mapOld.get(timesheetLineItem.Id).CT_PE__Related_Project__c);
            }
            setDealIds.add(timesheetLineItem.CT_PE__Related_Project__c);
        }

        // Check if these timesheets belong to the "REE Staffing Tracker" timesheet type
        // If they do, we'll skip the cumulative hours update process
        Set<String> setTimesheetTypeNames = new Set<String>();
        if (setTimesheetIds.size() > 0) {
            for (CT_PE__Timesheet__c timesheet : [SELECT Id, CT_PE__Timesheet_Period__c, CT_PE__Timesheet_Period__r.CT_PE__Timesheet_Type__c, CT_PE__Timesheet_Period__r.CT_PE__Timesheet_Type__r.Name FROM CT_PE__Timesheet__c where Id in :setTimesheetIds]) {
                setTimesheetTypeNames.add(timesheet.CT_PE__Timesheet_Period__r.CT_PE__Timesheet_Type__r.Name);
            }
        }

        system.debug('setTimesheetTypeNames: ' + setTimesheetTypeNames);

        // Only process cumulative hours for non-REE Staffing Tracker timesheets
        if (!setTimesheetTypeNames.contains('REE Staffing Tracker')) {
            List<Id> lstDealIds = new List<Id>();
            lstDealIds.addAll(setDealIds);
            // Update the cumulative hours on all affected Deal records
            updateCumulativeHoursFromDeals(lstDealIds);
        }
    }

    /**
     * Updates two cumulative hour fields on Deal (Project) records:
     * 1. Cumulative_Hours_Batch__c - Hours logged for the current week
     * 2. Prior_Upcoming_Weeks_Hours__c - Total hours logged across all time periods
     * 
     * @param lstDealIds List of Deal (Project) Ids that need to be updated
     */
    public void updateCumulativeHoursFromDeals(List<Id> lstDealIds) {
        // Query for hours logged in the current week, grouped by Deal
        AggregateResult[] cumulativeResults = [SELECT CT_PE__Related_Project__c, SUM(CT_PE__Units__c) FROM CT_PE__Timesheet_Line_Item__c
        where CT_PE__Related_Project__c in :lstDealIds and CT_PE__Timesheet_Period_Start__c = THIS_WEEK group by CT_PE__Related_Project__c];
        
        // Query for all hours ever logged, grouped by Deal
        AggregateResult[] actualResults = [SELECT CT_PE__Related_Project__c, SUM(CT_PE__Units__c) FROM CT_PE__Timesheet_Line_Item__c
            where CT_PE__Related_Project__c in :lstDealIds group by CT_PE__Related_Project__c];

        // Maps to store the aggregated hours
        Map<Id, Decimal> mapDeal_CumulativeHours = new Map<Id, Decimal>(); // Current week hours
        Map<Id, Decimal> mapDeal_ActualHours = new Map<Id, Decimal>();     // All-time hours

        // Populate current week hours map
        for (AggregateResult ar : cumulativeResults) {
            mapDeal_CumulativeHours.put((String)ar.get('CT_PE__Related_Project__c'), (Decimal)ar.get('expr0'));
        }

        // Populate all-time hours map
        for (AggregateResult ar : actualResults) {
            mapDeal_ActualHours.put((String)ar.get('CT_PE__Related_Project__c'), (Decimal)ar.get('expr0'));
        }

        // Create Deal (Project) records to update with the new hour totals
        List<CT_PE__Project__c> lstDealsToUpdate = new List<CT_PE__Project__c>();
        for (Id dealId : lstDealIds) {
            lstDealsToUpdate.add(new CT_PE__Project__c(
                Id=dealId, 
                Cumulative_Hours_Batch__c=mapDeal_CumulativeHours.get(dealId),  // Current week hours
                Prior_Upcoming_Weeks_Hours__c=mapDeal_ActualHours.get(dealId)   // All-time hours
            ));
        }

        // Update the Deal records with the new hour totals
        update lstDealsToUpdate;
    }
}