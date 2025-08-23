public without sharing class EngagementDealController {
    @AuraEnabled(cacheable=true)
    public static List<Engagement_Deal__c> getEngagementDeals(String engagementId) {
        List<Engagement_Deal__c> engagementDeals = [SELECT Id, Deal__c, NGT_Deal__c, Markets_Hub_Deal__c FROM Engagement_Deal__c WHERE Engagement__c = :engagementId];
        
        if (!engagementDeals.isEmpty()) {
            Map<Id, CT_PE__Project__c> dealMap = new Map<Id, CT_PE__Project__c>();
            Map<Id, CT_PE_Project_c__x> ngtDealMap = new Map<Id, CT_PE_Project_c__x>();
            Map<Id, Markets_Hub_Deals__x> marketsHubDealMap = new Map<Id, Markets_Hub_Deals__x>();
            
            for (Engagement_Deal__c ed : engagementDeals) {
                if (ed.Deal__c != null) {
                    dealMap.put(ed.Deal__c, null);
                }
                if (ed.NGT_Deal__c != null) {
                    ngtDealMap.put(ed.NGT_Deal__c, null);
                }
                if (ed.Markets_Hub_Deal__c != null) {
                    marketsHubDealMap.put(ed.Markets_Hub_Deal__c, null);
                }
            }
            
            if (!dealMap.isEmpty()) {
                dealMap = new Map<Id, CT_PE__Project__c>([SELECT Id, Name, CT_PE__Status__c, SAP_Deal_Code__c, Deal_Team_Short__c FROM CT_PE__Project__c WHERE Id IN :dealMap.keySet()]);
            }
            if (!ngtDealMap.isEmpty()) {
                ngtDealMap = new Map<Id, CT_PE_Project_c__x>([SELECT Id, Name__c, CT_PE_Status_c__c, CT_PE_Related_Team_Members_c__c FROM CT_PE_Project_c__x WHERE Id IN :ngtDealMap.keySet()]);
            }
            if (!marketsHubDealMap.isEmpty()) {
                marketsHubDealMap = new Map<Id, Markets_Hub_Deals__x>([SELECT Id, Name__c, StageName__c, Deal_Code_c__c, Deal_Team_c__c FROM Markets_Hub_Deals__x WHERE Id IN :marketsHubDealMap.keySet()]);
            }
            
            for (Engagement_Deal__c ed : engagementDeals) {
                if (ed.Deal__c != null && dealMap.containsKey(ed.Deal__c)) {
                    ed.Deal__r = dealMap.get(ed.Deal__c);
                }
                if (ed.NGT_Deal__c != null && ngtDealMap.containsKey(ed.NGT_Deal__c)) {
                    ed.NGT_Deal__r = ngtDealMap.get(ed.NGT_Deal__c);
                }
                if (ed.Markets_Hub_Deal__c != null && marketsHubDealMap.containsKey(ed.Markets_Hub_Deal__c)) {
                    ed.Markets_Hub_Deal__r = marketsHubDealMap.get(ed.Markets_Hub_Deal__c);
                }
            }
        }
        System.debug(engagementDeals);
        return engagementDeals;
    }
}