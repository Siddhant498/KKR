public without sharing class DealOffice_Trigger_Handler {
    EntitlementMapping_Helper emHelper;
    public void reprocessDealSharingRules(List<Deal_Office__c> doList) {
        Set<Id> dealIdSet = new Set<Id>();
        for (Deal_Office__c dealOffice : doList) {
            dealIdSet.add(dealOffice.Deal__c);
        }
        dealIdSet.remove(null);
        emHelper = new EntitlementMapping_Helper();
        List<CT_PE__Project__c> dealList = emHelper.getDealListByIds(dealIdSet);

        new Deal_Trigger_Handler().updateSharingRule(dealList);
    }

    public void reprocessDealSharingRules(List<Deal_Office__c> oldList, List<Deal_Office__c> newList) {
        Set<Id> dealIdSet = new Set<Id>();
        for (Integer i = 0; i < oldList.size(); i++) {
            if (oldList[i].Deal__c != newList[i].Deal__c || oldList[i].Office__c != newList[i].Office__c) {
                dealIdSet.add(oldList[i].Deal__c);
                dealIdSet.add(newList[i].Deal__c);
            }
        }
        dealIdSet.remove(null);

        emHelper = new EntitlementMapping_Helper();
        List<CT_PE__Project__c> dealList = emHelper.getDealListByIds(dealIdSet);

        new Deal_Trigger_Handler().updateSharingRule(dealList);
    }

    /**
     * @description Method to trigger logic to update to Deal Country / Grouping
     * @author Sachet Khanal (Cloud Theory) | 08/19/2021
     * @param lstNew List of Deal Office records
     * @param mapOld Map of Deal Office records with old values (for update)
     **/
    public void updateDealCountry(List<Deal_Office__c> lstNew, Map<Id, Deal_Office__c> mapOld) {
        Map<Id, CT_PE__Project__c> mapDealToUpdate = new Map<Id, CT_PE__Project__c>();
        for (Deal_Office__c objNew : lstNew) {
            Deal_Office__c objOld = mapOld?.get(objNew.Id);
            if (objOld == null || objNew.Office__c != objOld.Office__c || objNew.Deal__c != objOld.Deal__c) {
                CT_PE__Project__c objDeal = new CT_PE__Project__c(Id = objNew.Deal__c);
                objDeal.HQ_Country_Lookup__c = null; // This should trigger logic in Deal Trigger to update Country/Grouping
                mapDealToUpdate.put(objDeal.Id, objDeal);
                if (objOld != null && objNew.Deal__c != objOld.Deal__c) {
                    objDeal = new CT_PE__Project__c(Id = objOld.Deal__c);
                    objDeal.HQ_Country_Lookup__c = null;
                    mapDealToUpdate.put(objDeal.Id, objDeal);
                }
            }
        }
        if (!mapDealToUpdate.isEmpty()) {
            update mapDealToUpdate.values();
        }
    }
}