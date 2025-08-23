/**
 * Created by duytran on 9/20/18.
 */

public without sharing class DealGrouping_Trigger_Handler {
    EntitlementMapping_Helper emHelper;

    public void generateDealSharingRule(List<Deal_Grouping__c> oldList, List<Deal_Grouping__c> newList) {
        emHelper = new EntitlementMapping_Helper();
        Set<Id> dealIds = new Set<Id>();
        for (Deal_Grouping__c dg : newList) {
            dealIds.add(dg.Deal__c);
        }

        if (oldList != null && !oldList.isEmpty()) {
            for (Deal_Grouping__c dg : oldList) {
                dealIds.add(dg.Deal__c);
            }
        }

        Map<Id, Set<Id>> expectedDealShareMap = new Map<Id, Set<Id>>();
        Set<Id> businessGroupings = new Set<Id>();
        Set<Id> geographicGroupings = new Set<Id>();
        for (CT_PE__Project__c deal : [
            SELECT Id, High_Security__c, Confi_Locked__c, Ultrasecure__c, Confidential_Deal__c,
            (SELECT Id, Deal__c, Grouping__c, Grouping__r.Type__c, Grouping__r.Public_Group_Id__c FROM Deal_Groupings__r)
            FROM CT_PE__Project__c WHERE Id IN :dealIds
        ]) {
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

        generateGroupingShares(expectedDealShareMap, businessGroupings, geographicGroupings);
    }

    public void generateGroupingShares(Map<Id,Set<Id>> expectedDealShareMap, Set<Id> businessGroupings, Set<Id> geographicGroupings) {
        Set<String> sharingReasons = new Set<String>();
        sharingReasons.add(Schema.CT_PE__Project__Share.RowCause.Grouping_Entitlement__c);
        sharingReasons.add(Schema.CT_PE__Project__Share.RowCause.Grouping_Business__c);
        sharingReasons.add(Schema.CT_PE__Project__Share.RowCause.Grouping_Geographic__c);

        List<CT_PE__Project__Share> deleteDealShares = new List<CT_PE__Project__Share>();
        for (CT_PE__Project__Share dealShare : [
                SELECT Id, ParentId, UserOrGroupId, RowCause FROM CT_PE__Project__Share
                WHERE RowCause IN :sharingReasons
                AND ParentId IN :expectedDealShareMap.keySet()
        ]) {
            if (expectedDealShareMap.get(dealShare.ParentId) == null) {
                deleteDealShares.add(dealShare);
                System.debug('Delete sharing: ' + dealShare);
            } else {
                if (expectedDealShareMap.get(dealShare.ParentId).contains(dealShare.UserOrGroupId)) {
                    expectedDealShareMap.get(dealShare.ParentId).remove(dealShare.UserOrGroupId);
                } else {
                    deleteDealShares.add(dealShare);
                    System.debug('Delete sharing: ' + dealShare);
                }
            }
        }
        System.debug('Delete Grouping Share size: ' + deleteDealShares.size());

        List<CT_PE__Project__Share> newDealShares = new List<CT_PE__Project__Share>();
        for (Id dealId : expectedDealShareMap.keySet()) {
            for (Id groupId : expectedDealShareMap.get(dealId)) {
                if (String.isNotBlank(groupId)) {
                    CT_PE__Project__Share dealShare = new CT_PE__Project__Share();
                    dealShare.AccessLevel = 'Edit';
                    dealShare.ParentId = dealId;
                    dealShare.UserOrGroupId = groupId;
                    if (businessGroupings.contains(groupId)) {
                        dealShare.RowCause = Schema.CT_PE__Project__Share.RowCause.Grouping_Business__c;
                    } else if (geographicGroupings.contains(groupId)) {
                        dealShare.RowCause = Schema.CT_PE__Project__Share.RowCause.Grouping_Geographic__c;
                    } else {
                        dealShare.RowCause = Schema.CT_PE__Project__Share.RowCause.Grouping_Entitlement__c;
                    }
                    newDealShares.add(dealShare);

                    System.debug('New Grouping Share: ' + dealShare);
                }
            }
        }

        if (!deleteDealShares.isEmpty()) Database.delete(deleteDealShares, false);
        if (!newDealShares.isEmpty()) insert newDealShares;
    }

    public void deleteDealSharingRule_AfterDelete(List<Deal_Grouping__c> dgList) {
        Set<String> whereClauseSet = new Set<String>();
        Set<Id> groupingIds = new Set<Id>();
        Map<Id,Set<Id>> dealGroupIdMap = new Map<Id,Set<Id>>();
        for (Deal_Grouping__c dg : dgList) {
            if (dg.Grouping__c != null && dg.Deal__c != null) {
                if (dealGroupIdMap.get(dg.Deal__c) == null) dealGroupIdMap.put(dg.Deal__c, new Set<Id>());
                dealGroupIdMap.get(dg.Deal__c).add(dg.Grouping__c);
                groupingIds.add(dg.Grouping__c);
            }
        }
        Map<Id,Grouping__c> groupingMap = new Map<Id,Grouping__c>([
            SELECT Id, Name, Public_Group_Id__c FROM Grouping__c WHERE Id IN :groupingIds
        ]);

        Map<Id, Set<Id>> deleteSharingMap_Note = new Map<Id, Set<Id>>();

        String query = 'SELECT Id FROM CT_PE__Project__Share';
        String whereClause = '';
        for (Id dealId : dealGroupIdMap.keySet()) {
            if (dealGroupIdMap.get(dealId) != null && !dealGroupIdMap.get(dealId).isEmpty()) {
                whereClause += '(ParentId = \'' + dealId + '\' AND UserOrGroupId IN (';
                for (Id groupingId : dealGroupIdMap.get(dealId)) {
                    whereClause += '\'' + groupingMap.get(groupingId).Public_Group_Id__c + '\',';

                    // generate delete sharing map for notes
                    if (deleteSharingMap_Note.get(dealId) == null) deleteSharingMap_Note.put(dealId, new Set<Id>());
                    deleteSharingMap_Note.get(dealId).add(groupingMap.get(groupingId).Public_Group_Id__c);
                }
                whereClause = whereClause.removeEnd(',') + ')) OR ';
            }
        }
        whereClause = whereClause.removeEnd('OR ');

        if (String.isNotBlank(whereClause)) {
            query += ' WHERE ' + whereClause;

            System.debug(query);

            List<CT_PE__Project__Share> dealShares = (List<CT_PE__Project__Share>)Database.query(query);
            System.debug('Delete Grouping Share size (After Delete): ' + dealShares.size());

            Database.delete(dealShares, false);
        }
    }
}