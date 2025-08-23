public with sharing class KCSExternalObjController {
    @AuraEnabled(cacheable=true)
    public static List<OrderWrapper> getRelatedContacts(Id parentId) {
	String CompanyId;
    Account accountRecord = [select Company_Id__c  from Account WHERE Id =:parentId LIMIT 1];
    if (accountRecord != null) {
        CompanyId = accountRecord.Company_Id__c;
    }

    if (String.isBlank(CompanyId)) {
            // Handle the scenario where CompanyId is blank
            throw new AuraHandledException('Company Id is blank.');
    }
    
    
    List<Markets_Hub_Order__x> orders =  KCSObjectManager.records([
            SELECT 
                tranche__r.Deal__r.ID,
                tranche__r.Deal__r.Name__c,
                tranche__r.Deal__r.StageName__c, 
                tranche__r.Deal__r.CloseDate__c, 
                tranche__r.Deal__r.Agency_Principal_c__c,
                tranche__r.Deal__r.Product_c__c,
                KCS_Status__c, 
                KCS_low__c, 
                KCS_High__c, 
                KCS_Final__c,
                KCS_Order_USD__c,
                tranche__r.KCS_Tranche_Product__c,
                tranche__r.Deal__r.KCS_Record_Type__r.KCS_RecordType_Name__c
            FROM Markets_Hub_Order__x 
            WHERE Investor__r.KCS_Cpg_ID__c	 = :CompanyId 
        ]);
        if (orders.isEmpty()) {
            // Handle the scenario where no records are found
            throw new AuraHandledException('No records found.');
        }
    
        List<OrderWrapper> orderWrappers = new List<OrderWrapper>();
        for (Markets_Hub_Order__x order : orders) {
            orderWrappers.add(new OrderWrapper(order));
        }
        return orderWrappers;
    }

    public class OrderWrapper {
        @AuraEnabled public String dealName;
        @AuraEnabled public String dealStatus;
        @AuraEnabled public Date closedDate;
        @AuraEnabled public String orderStatus;
        @AuraEnabled public Decimal indicationForCoInvest;
        @AuraEnabled public Decimal finalAllocation;
        @AuraEnabled public Decimal indicationForDCMandSCM;
        @AuraEnabled public String tranche;
        @AuraEnabled public String recordTypeNameOfRecord;
        @AuraEnabled public String product;
        @AuraEnabled public String agencyPrincipal;
        @AuraEnabled public Id oppId;

        public OrderWrapper(Markets_Hub_Order__x order) {
            this.dealName = order.tranche__r.Deal__r.Name__c;
            this.dealStatus = order.tranche__r.Deal__r.StageName__c;
            this.closedDate = order.tranche__r.Deal__r.CloseDate__c;
            this.orderStatus = order.KCS_Status__c;
            this.indicationForCoInvest = 
                (order.KCS_low__c != null || order.KCS_High__c != null) ? 
                (order.KCS_low__c != null && order.KCS_High__c != null ? 
                (order.KCS_low__c + order.KCS_High__c) / 2 : 
                (order.KCS_low__c != null ? order.KCS_low__c : order.KCS_High__c)) : null;
            this.finalAllocation = order.KCS_Final__c;
            this.indicationForDCMandSCM = order.KCS_Order_USD__c;
            this.tranche = order.tranche__r.KCS_Tranche_Product__c;
            this.recordTypeNameOfRecord = order.tranche__r.Deal__r.KCS_Record_Type__r.KCS_RecordType_Name__c;
            this.product = order.tranche__r.Deal__r.Product_c__c;
            this.agencyPrincipal = order.tranche__r.Deal__r.Agency_Principal_c__c;
            this.oppId = order.tranche__r.Deal__r.ID;
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<KCS_DatatableColConfigExtObj__mdt> getColumnConfigs() {
        return [SELECT MasterLabel, Column_Configuration__c FROM KCS_DatatableColConfigExtObj__mdt];
    }

    
}