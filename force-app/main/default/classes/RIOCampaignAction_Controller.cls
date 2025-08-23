public class RIOCampaignAction_Controller implements Callable {

    @AuraEnabled
    public static void fireBatch(Id campaignId) {
        List<Campaign> lstCampaigns = [
            SELECT Id, Doc_Type_2__c, Disable_Member_Generation__c, Generate_Contact_Status__c
            FROM Campaign
            WHERE (Id = :campaignId OR ParentId = :campaignId) AND Disable_Member_Generation__c = FALSE
        ];

        if (lstCampaigns.isEmpty()) {
            throw new AuraHandledException('Contacts will not be generated for when Disable Member Generation is True');
        } else {
            List<Campaign> lstCampaignsToUpdate = new List<Campaign>();
            for (Campaign c : lstCampaigns) {
                system.debug('Generate_Contact_Status__c: ' + c.Generate_Contact_Status__c);
                if (String.isNotBlank(c.Generate_Contact_Status__c) && c.Generate_Contact_Status__c != 'Complete' && c.Generate_Contact_Status__c != 'Not Run' && c.Generate_Contact_Status__c != 'Changed - Not Run' && c.Generate_Contact_Status__c != Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_PENDING_CST_REVIEW) {
                    throw new AuraHandledException('Contact Generation in Progress: ' + c.Generate_Contact_Status__c);
                } else {
                    lstCampaignsToUpdate.add(
                            new Campaign(
                                    Id = c.Id,
                                    Generate_Contact_Status__c = Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_DELETING_CAMPAIGN_MEMBERS
                            )
                    );
                }
            }

            if (lstCampaignsToUpdate.size() > 0) {
                update lstCampaignsToUpdate;
            }
        }
    }

    @AuraEnabled
    public static Campaign createCampaignFromFundGroup(Id idFundGroup) {
        Fund_Group__c objFundGroup = getFundGroupWithFundGroupings(idFundGroup);
        if (objFundGroup.Fund_Groupings__r.isEmpty()) {
            throw new AuraHandledException('At least one Fund Grouping record is required.');
        }
        // Create Campaign record with field values to Ad-Hoc Campaign
        return createFundGroupCampaign(
                new Campaign(
                        Template_Type__c = 'Ad Hoc'
                ),
                objFundGroup,
                true
        );
    }

    @AuraEnabled
    public static Campaign createAdHocCampaign(Id idFundGroup) {
        Fund_Group__c objFundGroup = getFundGroupWithFundGroupings(idFundGroup);
        if (objFundGroup.Fund_Groupings__r.isEmpty()) {
            throw new AuraHandledException('At least one Fund Grouping record is required.');
        }
        // Create Campaign record with field values to Ad-Hoc Campaign
        return createFundGroupCampaign(new Campaign(Template_Type__c = 'General (Ext)'), objFundGroup);
    }

    @AuraEnabled
    public static Campaign createReportingCampaign(Id idFundGroup) {
        Fund_Group__c objFundGroup = getFundGroupWithFundGroupings(idFundGroup);
        if (objFundGroup.Fund_Groupings__r.isEmpty()) {
            throw new AuraHandledException('At least one Fund Grouping record is required.');
        }
        // Create Campaign record with field values to Fund Group Reporting Campaign
        return createFundGroupCampaign(
            new Campaign(
                Batch_ID__c = 'FG',
                Document_Type_3__c = 'Quarterly Valuations',
                Template_Type__c = 'Quarterly Valuations (Ext)'
            ),
            objFundGroup
        );
    }


    private static Campaign createFundGroupCampaign(Campaign objCampaign, Fund_Group__c objFundGroup) {
        return createFundGroupCampaign(objCampaign, objFundGroup, false);
    }

    private static Campaign createFundGroupCampaign(Campaign objCampaign, Fund_Group__c objFundGroup, Boolean addActiveInvestors) {
        objCampaign.Name =
                Datetime.now().format('yyyy/MM/dd') +
                        ' - ' +
                        objFundGroup.Name.left(50) + // Abbreviate Fund Group Name if longer than 50 characters
                        ' Parent Campaign';
        objCampaign.To_Active_Investors_Only__c = true;
        objCampaign.RIO_Campaign_Job_Fired__c = true;
        objCampaign.RIO_Campaign_Delete_Fired__c = true;
        insert objCampaign;

        // Create Campaign Permission Type records
        List<Campaign_Permission_Type__c> lstCampaignPermissionType = new List<Campaign_Permission_Type__c>();
        for (CT_PE__Permission_Type__c objPermissionType : [
                SELECT Id
                FROM CT_PE__Permission_Type__c
                WHERE Name = 'Reporting'
        ]) {
            lstCampaignPermissionType.add(
                    new Campaign_Permission_Type__c(
                            Permission_Type__c = objPermissionType.Id,
                            Campaign__c = objCampaign.Id,
                            Parent_Campaign__c = objCampaign.Id
                    )
            );
        }
        insert lstCampaignPermissionType;

        List<SObject> lstSObjectToInsert = new List<SObject>();

        Set<Id> setFundId = new Set<Id>();
        // Create Campaign Fund records
        for (Fund_Grouping__c objFundGrouping : objFundGroup.Fund_Groupings__r) {
            if (!setFundId.contains(objFundGrouping.Fund__c)) {
                lstSObjectToInsert.add(
                        new Campaign_Fund__c(Campaign__c = objCampaign.Id, Fund__c = objFundGrouping.Fund__c)
                );
                setFundId.add(objFundGrouping.Fund__c);
            }
        }

        // Create Campaign Investor records
        Set<Id> setInvestorIdAdded = new Set<Id>();
        for (CT_PE__Finaccount__c objInvestment : [
                SELECT Id, CT_PE__Account_Vehicle__c
                FROM CT_PE__Finaccount__c
                WHERE Active_Investor__c = TRUE AND CT_PE__Fund_Vehicle__c IN :setFundId
        ]) {
            if (!setInvestorIdAdded.contains(objInvestment.CT_PE__Account_Vehicle__c)) {
                lstSObjectToInsert.add(
                        new Campaign_Investor__c(
                                Campaign__c = objCampaign.Id,
                                Investor__c = objInvestment.CT_PE__Account_Vehicle__c
                        )
                );
                setInvestorIdAdded.add(objInvestment.CT_PE__Account_Vehicle__c);
            }
        }

        if (addActiveInvestors) {
            Integer numInvestors = Campaign_Add_Active_Investors_Controller.addActiveInvestors(objCampaign.Id);
            system.debug('Added Investors: ' + numInvestors);
        }

        // Fire batch job to insert Campaign Fund & Campaign Investor records
        Database.executeBatch(
                new BatchApex_SObjectDML_Job(
                        'insert',
                        lstSObjectToInsert,
                        new BatchApex_SObjectDML_Job.FinishCall(
                                RIOCampaignAction_Controller.class.getName(),
                                'submitForGenerateContact',
                                new Map<String, Object>{ 'idCampaign' => objCampaign.Id }
                        )
                )
        );
        return objCampaign;
    }

    private static Fund_Group__c getFundGroupWithFundGroupings(Id idFundGroup) {
        return [SELECT Id, Name, (SELECT Fund__c FROM Fund_Groupings__r) FROM Fund_Group__c WHERE Id = :idFundGroup];
    }

    private static void submitForGenerateContact(Id idCampaign) {
        update new Campaign(Id = idCampaign);//, Contact_Status__c = 'Submitted');
    }

    public Object call(String methodName, Map<String, Object> params) {
        switch on methodName {
            when 'submitForGenerateContact' {
                submitForGenerateContact((Id) params.get('idCampaign'));
                return null;
            }
            when else {
                throw new RIOCampaignAction_Controller_Exception('Method not implemented');
            }
        }
    }

    public class RIOCampaignAction_Controller_Exception extends Exception {
    }
}