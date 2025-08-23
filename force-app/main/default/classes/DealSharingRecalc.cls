global class DealSharingRecalc implements Database.Batchable<sObject>{
    private static final String FEATURE_SHARINGRECALC_DEAL = 'SharingRecalc.Deal';
    private static final String FEATURE_SHARINGRECALC_NOTEICNOTE = 'SharingRecalc.NoteICNote';

    Deal_Trigger_Handler dtHandler;
    DealGrouping_Trigger_Handler dgtHandler;
    EntitlementMapping_Helper emHelper;

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([
            SELECT Id, Name, CT_PE__Status__c, Industry_Team__c, Primary_Office__c, BU__c, Re__c, HQ_Country__c,
                High_Security__c, Ultrasecure__c, Confi_Locked__c, Confidential_Deal__c,
            (SELECT Id, Deal__c, Grouping__c, Grouping__r.Type__c, Grouping__r.Public_Group_Id__c FROM Deal_Groupings__r)
            FROM CT_PE__Project__c
        ]);
    }

    global void execute(Database.BatchableContext BC, List<sObject> scope) {
        if (emHelper == null) emHelper = new EntitlementMapping_Helper();
        if (dtHandler == null) dtHandler = new Deal_Trigger_Handler();
        if (dgtHandler == null) dgtHandler = new DealGrouping_Trigger_Handler();

        // Recalculate Entitlement
        if (CT_UI.Common_Feature.isEnabled(FEATURE_SHARINGRECALC_DEAL)) {
            dtHandler.updateSharingRule((List<CT_PE__Project__c>) scope);
        }

        Map<Id, Set<Id>> expectedDealShareMap = new Map<Id, Set<Id>>();
        Set<Id> businessGroupings = new Set<Id>();
        Set<Id> geographicGroupings = new Set<Id>();

        Map<String,Set<Id>> dealIdsMap = new Map<String,Set<Id>>();
        dealIdsMap.put('normal', new Set<Id>());
        dealIdsMap.put('ultrasecure', new Set<Id>());
        /*dealIdsMap.put(EntitlementMapping_Helper.REGION_ASIA, new Set<Id>());
        dealIdsMap.put(EntitlementMapping_Helper.REGION_AMERICAS, new Set<Id>());
        dealIdsMap.put(EntitlementMapping_Helper.REGION_EMEA, new Set<Id>());
        dealIdsMap.put('all', new Set<Id>());*/
        for (CT_PE__Project__c deal : (List<CT_PE__Project__c>)scope) {
            // Ultrasecure Flag
            if (deal.Ultrasecure__c) {
                dealIdsMap.get('ultrasecure').add(deal.Id);

                // Deal region flags
                /*String region = emHelper.getOfficeRegion(deal.Primary_Office__c);
                if (String.isNotBlank(region)) {
                    dealIdsMap.get(region).add(deal.Id);
                }*/
            } else {
                dealIdsMap.get('normal').add(deal.Id);
            }

            // all ids
            //dealIdsMap.get('all').add(deal.Id);

            // Set up deal grouping expected sharing
            for (Deal_Grouping__c g : deal.Deal_Groupings__r) {
                if (expectedDealShareMap.get(deal.Id) == null) expectedDealShareMap.put(deal.Id, new Set<Id>());

                if (g.Grouping__r.Type__c == EntitlementMapping_Helper.GEOGRAPHIC) {
                    if (emHelper.hasAccess_SecurityFlag(EntitlementMapping_Helper.GEOGRAPHIC, deal)) {
                        expectedDealShareMap.get(deal.Id).add(g.Grouping__r.Public_Group_Id__c);
                        geographicGroupings.add(g.Grouping__r.Public_Group_Id__c);
                    }
                } else if (g.Grouping__r.Type__c == EntitlementMapping_Helper.BUSINESS) {
                    if (emHelper.hasAccess_SecurityFlag(EntitlementMapping_Helper.BUSINESS, deal)) {
                        expectedDealShareMap.get(deal.Id).add(g.Grouping__r.Public_Group_Id__c);
                        businessGroupings.add(g.Grouping__r.Public_Group_Id__c);
                    }
                }
            }
        }
        // Recalculate grouping sharing
        if (CT_UI.Common_Feature.isEnabled(FEATURE_SHARINGRECALC_DEAL)) {
            dgtHandler.generateGroupingShares(expectedDealShareMap, businessGroupings, geographicGroupings);
        }

        // Recalculate sharings for Note and IC Note
        if (CT_UI.Common_Feature.isEnabled(FEATURE_SHARINGRECALC_NOTEICNOTE)) {
            Deal_Trigger_Handler.processNoteAndICNoteSharings(dealIdsMap.get('normal'), dealIdsMap.get('ultrasecure'));
            //Deal_Trigger_Handler.processNoteAndICNoteSharings(dealIdsMap);
        }
    }

    global void finish(Database.BatchableContext BC) {
        System.debug('FINISH Deal Sharing Recalculation');
    }
}