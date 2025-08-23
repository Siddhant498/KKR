global with sharing class BatchApex_CampaignRollup_Job extends CT_PE.BatchApex_Base_Job {
    global Id campaignId;
    global List<Campaign> lstCampaignsToUpdate;

    global BatchApex_CampaignRollup_Job(List<Id> lstCampaigns) {
        for (Id cId : lstCampaigns) {
            campaignId = cId;
        }
    }
    global override Database.QueryLocator start(Database.BatchableContext BC) {
        lstCampaignsToUpdate = new List<Campaign>();
        String status = Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_COUNTING_CAMPAIGN_MEMBERS;
        String query = 'select Id from Campaign where Generate_Contact_Status__c = :status';
        if (campaignId != null) {
            query += ' and Id = :campaignId';
        }

        return Database.getQueryLocator(query);
    }
    global override void execute(Database.BatchableContext info, List<SObject> scope) {
        List<Campaign> lstCampaigns = (List<Campaign>)scope;

        Map<Id, Set<String>> mapCampaignId_PermissionType = new Map<Id, Set<String>>();
        Map<Id, Set<String>> mapCampaignId_Fund = new Map<Id, Set<String>>();
        Map<Id, Set<String>> mapCampaignId_Product = new Map<Id, Set<String>>();
        for (Campaign_Permission_Type__c permissionType : [select Id, Parent_Campaign__c, Permission_Type__r.Name from Campaign_Permission_Type__c where Campaign__c = :campaignId and Permission_Type__c != null order by Permission_Type__r.Name]) {
            if (mapCampaignId_PermissionType.get(permissionType.Parent_Campaign__c) == null)
                mapCampaignId_PermissionType.put(permissionType.Parent_Campaign__c, new Set<String>());
            mapCampaignId_PermissionType.get(permissionType.Parent_Campaign__c).add(permissionType.Permission_Type__r.Name);
        }
        for (Campaign_Fund__c campaignFund : [select Id, Parent_Campaign__c, Fund__r.Name from Campaign_Fund__c where Campaign__c = :campaignId and Fund__c != null order by Fund__r.Name]) {
            if (mapCampaignId_Fund.get(campaignFund.Parent_Campaign__c) == null)
                mapCampaignId_Fund.put(campaignFund.Parent_Campaign__c, new Set<String>());
            mapCampaignId_Fund.get(campaignFund.Parent_Campaign__c).add(campaignFund.Fund__r.Name);
        }
        for (Campaign_Product__c campaignProduct : [select Id, Parent_Campaign__c, Product__r.Name from Campaign_Product__c where Campaign__c = :campaignId and Product__c != null order by Product__r.Name]) {
            if (mapCampaignId_Product.get(campaignProduct.Parent_Campaign__c) == null)
                mapCampaignId_Product.put(campaignProduct.Parent_Campaign__c, new Set<String>());
            mapCampaignId_Product.get(campaignProduct.Parent_Campaign__c).add(campaignProduct.Product__r.Name);
        }


        for (Campaign c : lstCampaigns) {
            if (mapCampaignId_PermissionType.get(c.Id) == null) {
                c.Permission_Type_List__c = null;
            } else {
                List<String> lstPermissionTypes = new List<String>(mapCampaignId_PermissionType.get(c.Id));
                c.Permission_Type_List__c = String.join(lstPermissionTypes, ', ');
            }
            if (mapCampaignId_Fund.get(c.Id) == null) {
                c.Fund_List__c = null;
            } else {
                List<String> lstFunds = new List<String>(mapCampaignId_Fund.get(c.Id));
                c.Fund_List__c = String.join(lstFunds, ', ');
            }
            if (mapCampaignId_Product.get(c.Id) == null) {
                c.Product_List__c = null;
            } else {
                List<String> lstProducts = new List<String>(mapCampaignId_Product.get(c.Id));
                c.Product_List__c = String.join(lstProducts, ', ');
            }
        }

        update lstCampaigns;
    }
    global override void finish(Database.BatchableContext BC) {
        List<Campaign> lstCampaignsToUpdate = new List<Campaign>();
        lstCampaignsToUpdate.add(
                new Campaign(Id = campaignId, Generate_Contact_Status__c=Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_COMPLETE)
        );
        Database.update(lstCampaignsToUpdate, false);
    }
}