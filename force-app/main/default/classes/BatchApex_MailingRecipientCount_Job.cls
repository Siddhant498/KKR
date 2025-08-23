@JsonAccess(serializable='always' deserializable='always')
public with sharing class BatchApex_MailingRecipientCount_Job extends CT_PE.BatchApex_Base_Job implements Callable {
    private Id campaignId;
    private List<Campaign_Fund__c> lstCampaignFundsToUpdate = new List<Campaign_Fund__c>();
    private List<Campaign_Permission_Type__c> lstCampaignPermissionTypesToUpdate = new List<Campaign_Permission_Type__c>();
    private List<Campaign_Investor__c> lstCampaignInvestorsToUpdate = new List<Campaign_Investor__c>();
    private List<Campaign> lstCampaignsToUpdate = new List<Campaign>();

    public BatchApex_MailingRecipientCount_Job () {}

    public BatchApex_MailingRecipientCount_Job (Id cId) {
        campaignId = cId;
    }

    public override Database.QueryLocator start(Database.BatchableContext BC) {
        lstCampaignFundsToUpdate = new List<Campaign_Fund__c>();
        lstCampaignPermissionTypesToUpdate = new List<Campaign_Permission_Type__c>();
        lstCampaignInvestorsToUpdate = new List<Campaign_Investor__c>();
        lstCampaignsToUpdate = new List<Campaign>();

        String campaignQuery = 'select Id from Campaign where Id = :campaignId';
        return Database.getQueryLocator(campaignQuery);
    }

    public override void execute(Database.BatchableContext info, List<SObject> scope) {
        List<Campaign> lstCampaigns = (List<Campaign>)scope;
        Set<Id> setFundIds = new Set<Id>();
        Set<Id> setInvestorIds = new Set<Id>();
        Set<Id> setPermissionTypeIds = new Set<Id>();
        List<Campaign_Fund__c> lstCampaignFunds = new List<Campaign_Fund__c>();
        List<Campaign_Investor__c> lstCampaignInvestors = new List<Campaign_Investor__c>();
        List<Campaign_Permission_Type__c> lstCampaignPermissionTypes = new List<Campaign_Permission_Type__c>();
        for (Campaign_Fund__c cFund : [
                SELECT Id, Fund__c, Campaign__c
                FROM Campaign_Fund__c
                WHERE Campaign__c = :campaignId
        ]) {
            lstCampaignFunds.add(cFund);
            setFundIds.add(cFund.Fund__c);
        }
        for (Campaign_Investor__c cInvestor : [
                SELECT Id, Investor__c, Campaign__c
                FROM Campaign_Investor__c
                WHERE Campaign__c = :campaignId
        ]) {
            lstCampaignInvestors.add(cInvestor);
            setInvestorIds.add(cInvestor.Investor__c);
        }
        for (Campaign_Permission_Type__c cPermissionType : [
                SELECT Id, Permission_Type__c, Campaign__c
                FROM Campaign_Permission_Type__c
                WHERE Campaign__c = :campaignId
        ]) {
            lstCampaignPermissionTypes.add(cPermissionType);
            setPermissionTypeIds.add(cPermissionType.Permission_Type__c);
        }

        Map<String, Decimal> mapCampaignFundContactCount = new Map<String, Decimal> ();
        Map<String, Decimal> mapCampaignInvestorContactCount = new Map<String, Decimal> ();
        Map<String, Decimal> mapCampaignPermTypeContactCount = new Map<String, Decimal> ();
        List<AggregateResult> lstCampaignFundContactAgg = [
                SELECT COUNT(Contact__c), Campaign__c, Fund__c
                FROM Mailing_Recipient__c
                WHERE Campaign__c = :campaignId AND Fund__c IN :setFundIds
                GROUP BY Campaign__c, Fund__c
        ];
        for(AggregateResult ar : lstCampaignFundContactAgg) {
            // Update campaign contact count for Fund
            updateContactCount(
                    mapCampaignFundContactCount,
                    (String) ar.get('Campaign__c') +
                            '|' +
                            (String) ar.get('Fund__c'),
                    (Decimal) ar.get('expr0')
            );
        }
        List<AggregateResult> lstCampaignInvestorContactAgg = [
                SELECT COUNT(Contact__c), Campaign__c, Investor__c
                FROM Mailing_Recipient__c
                WHERE
                        Campaign__c = :campaignId
                        AND Investor__c IN :setInvestorIds
                GROUP BY Campaign__c, Investor__c
        ];
        for(AggregateResult ar : lstCampaignInvestorContactAgg) {
            // Update campaign contact count for Investor
            updateContactCount(
                    mapCampaignInvestorContactCount,
                    (String) ar.get('Campaign__c') +
                            '|' +
                            (String) ar.get('Investor__c'),
                    (Decimal) ar.get('expr0')
            );
        }
        List<AggregateResult> lstCampaignPermissionTypeContactAgg = [
                SELECT COUNT(Contact__c), Campaign__c, Permission_Type__c
                FROM Mailing_Recipient__c
                WHERE
                        Campaign__c = :campaignId
                       //AND Permission_Type__c IN :setPermissionTypeIds //RIO-227
                GROUP BY Campaign__c, Permission_Type__c
        ];
        
        //RIO-227
        list<string> permissionTypeNames = new list<string>();
        for(AggregateResult ar : lstCampaignPermissionTypeContactAgg) {
            String key = (String) ar.get('Campaign__c') +'|' +(String) ar.get('Permission_Type__c');
            // Update campaign contact count for Permission Type
            updateContactCount(
                    mapCampaignPermTypeContactCount,
                    key,
                    (Decimal) ar.get('expr0')
            );
            permissionTypeNames.add((String) ar.get('Permission_Type__c'));
        }
        
        list<Implicit_Permission__c> implicitPermissions = [Select id, 
                  		Parent_Permission_Type__r.Name, 
                  		Inherited_Permission_Type__r.Name 
                  		from Implicit_Permission__c 
                  		where Parent_Permission_Type__r.Type__c='Set' 
                       // and Inherited_Permission_Type__c IN: permissionTypeNames
                        and Parent_Permission_Type__c IN: permissionTypeNames
                  		order by Parent_Permission_Type__r.Name];
       	for(Implicit_Permission__c impPerm : implicitPermissions){
            String key = campaignId + '|' + impPerm.Inherited_Permission_Type__c;
            if(mapCampaignPermTypeContactCount.containskey(campaignId + '|' + impPerm.Parent_Permission_Type__c)){
                updateContactCount(
                        mapCampaignPermTypeContactCount,
                        key,
                        mapCampaignPermTypeContactCount.get(campaignId + '|' + impPerm.Parent_Permission_Type__c)
                );
            }
        }

        for (Campaign_Fund__c cFund : lstCampaignFunds) {
            String key = campaignId + '|' + cFund.Fund__c;
            if(mapCampaignFundContactCount.containsKey(key)) {
                lstCampaignFundsToUpdate.add(
                        new Campaign_Fund__c(Id = cFund.Id, of_Contacts__c = mapCampaignFundContactCount.get(key))
                );
            }
        }
        for (Campaign_Investor__c cInvestor : lstCampaignInvestors) {
            String key = campaignId + '|' + cInvestor.Investor__c;
            if(mapCampaignInvestorContactCount.containsKey(key)) {
                lstCampaignInvestorsToUpdate.add(
                        new Campaign_Investor__c(
                                Id = cInvestor.Id,
                                of_Contacts__c = mapCampaignInvestorContactCount.get(key)
                        )
                );
            }
        }
        for (Campaign_Permission_Type__c cPermissionType : lstCampaignPermissionTypes) {
            String key = campaignId + '|' + cPermissionType.Permission_Type__c;
            if(mapCampaignPermTypeContactCount.containsKey(key)) {
                lstCampaignPermissionTypesToUpdate.add(
                        new Campaign_Permission_Type__c(
                                Id = cPermissionType.Id,
                                of_Contacts__c = mapCampaignPermTypeContactCount.get(key)
                        )
                );
            }
        }
    }

    public override void finish(Database.BatchableContext BC) {
        List<SObject> lstToUpdate = new List<SObject>();
        lstToUpdate.addAll(lstCampaignFundsToUpdate);
        lstToUpdate.addAll(lstCampaignInvestorsToUpdate);
        lstToUpdate.addAll(lstCampaignPermissionTypesToUpdate);
        lstToUpdate.addAll(lstCampaignsToUpdate);
        Database.executeBatch(
                new BatchApex_SObjectDML_Job(
                        'update',
                        lstToUpdate,
                        new BatchApex_SObjectDML_Job.FinishCall(
                                BatchApex_MailingRecipientCount_Job.class.getName(),
                                'fireCampaignRollupJob',
                                new Map<String, Object>{ 'lstCampaignId' => new List<Id>{campaignId} }
                        )
                )
        );
    }

    private void fireCampaignRollupJob(List<Id> lstCampaignId) {
        Database.update(lstCampaignsToUpdate, false);
        List<Campaign> lstCampaignsToUpdate = new List<Campaign>();
        for (Id campaignId : lstCampaignId) {
            lstCampaignsToUpdate.add(
                    new Campaign(Id = campaignId, Generate_Contact_Status__c=Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_PENDING_CST_REVIEW)
            );
        }
        Database.update(lstCampaignsToUpdate, false);
        //Database.executeBatch(new BatchApex_CampaignRollup_Job(lstCampaignIds), 2000);
    }

    // Callable method
    public Object call(String methodName, Map<String, Object> params) {
        switch on methodName {
            when 'fireCampaignRollupJob' {
                fireCampaignRollupJob((List<Id>) params.get('lstCampaignId'));
                return null;
            }
            when else {
                return null;
            }
        }
    }

    private static void updateContactCount(Map<String, Decimal> contactCountMap, String key, Decimal contactCount) {
        if(!contactCountMap.containsKey(key)) {
            contactCountMap.put(key, 0);
        }
        contactCountMap.put(key, contactCountMap.get(key) + contactCount);
    }
}