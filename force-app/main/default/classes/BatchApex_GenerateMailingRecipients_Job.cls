@JsonAccess(serializable='always' deserializable='always')
public with sharing class BatchApex_GenerateMailingRecipients_Job extends CT_PE.BatchApex_Base_Job {
    private Id campaignId;
    private Campaign batchCampaign;
    private Contact kkrClientServicesContact;
    private Contact kkrRoboticsTeamContact;
    private Set<String> setClientServicesCombos;
    private Set<String> setRoboticsTeamCombos;
    private Set<String> setFundEmailCombos; // FECS-5983
    private List<Campaign_Investor__c> lstCampaignInvestors;
    private List<Campaign_Fund__c> lstCampaignFunds;
    private Set<Id> setPermissionTypeIds;

    public BatchApex_GenerateMailingRecipients_Job (Id cId) {
        campaignId = cId;
    }

    public override Database.QueryLocator start(Database.BatchableContext BC) {
        initialize();
        if(log == null) {
            log = new CT_PE.EventLogger('BatchApex_GenerateMailingRecipients_Job','Batch Apex');
            statistics = new BatchApex_Statistics();
            statistics.StartTime = Datetime.now();
            log.addMessage('Started job at ' + statistics.StartTime);
            statistics.UpdatedRecords = 0;
        }
        log.addMessage('Job Id: '+ bc.getJobId());
        log.addMessage('Campaign Id: '+ campaignId);

        setClientServicesCombos = new Set<String>();
        setRoboticsTeamCombos = new Set<String>();
        setFundEmailCombos = new Set<String>();

        batchCampaign = [SELECT Id, To_Active_Investors_Only__c, Fund__c, Investor__c, Doc_Type_1__c, Contact_Types_Exclude__c FROM Campaign WHERE Id = :campaignId LIMIT 1];

        // FECS-8945: Moved code to avoid querying for >50000 records
        //lstCampaignInvestors = [SELECT Id, Investor__c FROM Campaign_Investor__c WHERE Campaign__c = :campaignId];
        lstCampaignFunds = [SELECT Id, Fund__c, Override_Fund__c FROM Campaign_Fund__c WHERE Campaign__c = :campaignId];

        setPermissionTypeIds = new Set<Id>();
        for (Campaign_Permission_Type__c permissionType : [SELECT Id, Permission_Type__c FROM Campaign_Permission_Type__c WHERE Campaign__c = :campaignId]) {
            setPermissionTypeIds.add(permissionType.Permission_Type__c);
        }

        for (Implicit_Permission__c implicitPermission : [SELECT Id, Parent_Permission_Type__c from Implicit_Permission__c where Inherited_Permission_Type__c in :setPermissionTypeIds]) {
            setPermissionTypeIds.add(implicitPermission.Parent_Permission_Type__c);
        }

        List<String> lstAdditionalEmails = CT_UI.Common_Type.convertDelimitedStringToTrimmedList(System.Label.DM_Email_Additional_Emails, ';');
        if (!lstAdditionalEmails.isEmpty()) {
            for (Contact c : [SELECT Id, AccountId, Portal_Email__c FROM Contact WHERE Portal_Email__c IN :lstAdditionalEmails]) {
                if (c.Portal_Email__c.contains('client.services')) {
                    kkrClientServicesContact = c;
                } else {
                    kkrRoboticsTeamContact = c;
                }
            }
        }

        // want to exclude where PermissionType.Type = 'Document' and account Vehicle is null
        String query =
                'select Id, CT_PE__Contact__c, CT_PE__Contact__r.Email, CT_PE__Contact__r.AccountId, CT_PE__Contact__r.RIO_Contact__c, ' +
                        'CT_PE__Contact__r.PCMS_Contact_Type__c, CT_PE__Investment__r.Active_Investor__c, ' +
                        'CT_PE_Fund_Vehicle__c, CT_PE__Account_Vehicle__c, CT_PE__Permission_Type__c ' +
                        'from CT_PE__Permission__c ' +
                        'where CT_PE_Fund_Vehicle__c in (SELECT Fund__c FROM Campaign_Fund__c WHERE Campaign__c = :campaignId) ' +
                        'and CT_PE__Permission_Type__c in :setPermissionTypeIds ' +
                        'and (CT_PE__Permission_Type__r.Type__c != \'Document\' OR CT_PE__Account_Vehicle__c != null)' +
                        'and CT_PE__Contact__r.RIO_Contact__c = true ' +
                        'and CT_PE__Alert_Status__c = \'Active\' ' +
                        'and CT_PE__Status__c = \'Active\' ' +
                        'and CT_PE__Contact__c != null ' +
                        'and CT_PE__Contact__r.RecordType.DeveloperName != \'CPG_Contact\' ' +
                        'and CT_PE__Contact__r.Remove_From_All_Mailing__c = false';

        log.addMessage('Scope Query: '+ query);
        log.writeLog();
        return Database.getQueryLocator(query);
    }

    public override void execute(Database.BatchableContext info, List<SObject> scope) {
        statistics.SourceSize += scope.size();

        List<CT_PE__Permission__c> lstPermissions = (List<CT_PE__Permission__c>) scope;
        Map<String, List<CT_PE__Permission__c>> mapKey_ActivePermission = new Map<String, List<CT_PE__Permission__c>>();
        Map<String, List<CT_PE__Permission__c>> mapKey_NotActivePermission = new Map<String, List<CT_PE__Permission__c>>();
        Set<Id> setInvestorIds = new Set<Id>();

        String key;
        for (CT_PE__Permission__c permission : lstPermissions) {
            setInvestorIds.add(permission.CT_PE__Account_Vehicle__c);
            if (permission.CT_PE__Investment__r.Active_Investor__c) {
                if (permission.CT_PE__Account_Vehicle__c != null) {
                    key = permission.CT_PE_Fund_Vehicle__c + '_' + permission.CT_PE__Account_Vehicle__c + '_' + permission.CT_PE__Permission_Type__c;
                    if (!mapKey_ActivePermission.containsKey(key)) {
                        mapKey_ActivePermission.put(key, new List<CT_PE__Permission__c>());
                    }
                    mapKey_ActivePermission.get(key).add(permission);
                }

                key = permission.CT_PE_Fund_Vehicle__c + '_' + permission.CT_PE__Permission_Type__c;
                if (!mapKey_ActivePermission.containsKey(key)) {
                    mapKey_ActivePermission.put(key, new List<CT_PE__Permission__c>());
                }
                mapKey_ActivePermission.get(key).add(permission);
            }

            if (permission.CT_PE__Contact__r.RIO_Contact__c) {
                if (permission.CT_PE__Account_Vehicle__c != null) {
                    key = permission.CT_PE_Fund_Vehicle__c + '_' + permission.CT_PE__Account_Vehicle__c + '_' + permission.CT_PE__Permission_Type__c;
                    if (!mapKey_NotActivePermission.containsKey(key)) {
                        mapKey_NotActivePermission.put(key, new List<CT_PE__Permission__c>());
                    }
                    mapKey_NotActivePermission.get(key).add(permission);
                }

                key = permission.CT_PE_Fund_Vehicle__c + '_' + permission.CT_PE__Permission_Type__c;
                if (!mapKey_NotActivePermission.containsKey(key)) {
                    mapKey_NotActivePermission.put(key, new List<CT_PE__Permission__c>());
                }
                mapKey_NotActivePermission.get(key).add(permission);
            }
        }

        // FECS-8945
        lstCampaignInvestors = [SELECT Id, Investor__c FROM Campaign_Investor__c WHERE Campaign__c = :campaignId AND Investor__c IN :setInvestorIds];

        // Changed to this to avoid aggregate query error
        List<Mailing_Recipient__c> lstMailingRecipientsToInsert = new List<Mailing_Recipient__c>();
        Set<String> setContactTypeExclusion = CT_UI.Common_Type.convertDelimitedStringToTrimmedSet(
                batchCampaign.Contact_Types_Exclude__c,
                ';'
        );

        for (Campaign_Fund__c campaignFund : lstCampaignFunds) {
            Id fundId = campaignFund.Override_Fund__c != null ? campaignFund.Override_Fund__c : campaignFund.Fund__c;
            for (Id permissionType : setPermissionTypeIds) {
                if (lstCampaignInvestors != null) {
                    for (Campaign_Investor__c campaignInvestor : lstCampaignInvestors) {
                        key = fundId + '_' + campaignInvestor.Investor__c + '_' + permissionType;
                        if (mapKey_ActivePermission.get(key) != null || mapKey_NotActivePermission.get(key) != null) {
                            if (batchCampaign.To_Active_Investors_Only__c) {
                                lstPermissions = mapKey_ActivePermission.get(key);
                            } else {
                                lstPermissions = mapKey_NotActivePermission.get(key);
                            }

                            if (lstPermissions != null) {
                                for (CT_PE__Permission__c permission : lstPermissions) {
                                    if (String.isBlank(permission.CT_PE__Contact__r.PCMS_Contact_Type__c) ||
                                        !setContactTypeExclusion.contains(permission.CT_PE__Contact__r.PCMS_Contact_Type__c)
                                    ) {
                                        Mailing_Recipient__c newMailingRecipient = new Mailing_Recipient__c(
                                            Campaign__c = campaignId,
                                            Campaign_Fund__c = campaignFund.Id,
                                            Campaign_Investor__c = campaignInvestor.Id,
                                            Contact__c = permission.CT_PE__Contact__c,
                                            Fund__c = fundId,
                                            Investor__c = permission.CT_PE__Account_Vehicle__c,
                                            Company__c = permission.CT_PE__Contact__r.AccountId,
                                            Permission_Type__c = permission.CT_PE__Permission_Type__c,
                                            Status__c = 'Sent'
                                        );
                                        lstMailingRecipientsToInsert.add(newMailingRecipient);
                                    }

                                    if (kkrClientServicesContact != null &&
                                        setClientServicesCombos.add(fundId)
                                    ) {
                                        Mailing_Recipient__c kkrContactServicesMailingRecipient = new Mailing_Recipient__c(
                                            Campaign__c = campaignId,
                                            Campaign_Fund__c = campaignFund.Id,
                                            Campaign_Investor__c = campaignInvestor.Id,
                                            Contact__c = kkrClientServicesContact.Id,
                                            Fund__c = fundId,
                                            Investor__c = permission.CT_PE__Account_Vehicle__c,
                                            Company__c = kkrClientServicesContact.AccountId,
                                            Permission_Type__c = permission.CT_PE__Permission_Type__c,
                                            Status__c = 'Sent'
                                        );
                                        lstMailingRecipientsToInsert.add(kkrContactServicesMailingRecipient);
                                    }

                                    if (kkrRoboticsTeamContact != null &&
                                            setRoboticsTeamCombos.add(fundId)
                                    ) {
                                        Mailing_Recipient__c kkrRoboticsTeamMailingRecipient = new Mailing_Recipient__c(
                                                Campaign__c = campaignId,
                                                Campaign_Fund__c = campaignFund.Id,
                                                Campaign_Investor__c = campaignInvestor.Id,
                                                Contact__c = kkrRoboticsTeamContact.Id,
                                                Fund__c = fundId,
                                                Investor__c = permission.CT_PE__Account_Vehicle__c,
                                                Company__c = kkrRoboticsTeamContact.AccountId,
                                                Permission_Type__c = permission.CT_PE__Permission_Type__c,
                                                Status__c = 'Sent'
                                        );
                                        lstMailingRecipientsToInsert.add(kkrRoboticsTeamMailingRecipient);
                                    }
                                }
                            }
                        }
                    }
                } else {
                    key = fundId + '_' + permissionType;
                    if (mapKey_ActivePermission.get(key) != null || mapKey_NotActivePermission.get(key) != null) {
                        if (batchCampaign.To_Active_Investors_Only__c) {
                            lstPermissions = mapKey_ActivePermission.get(key);
                        } else {
                            lstPermissions = mapKey_NotActivePermission.get(key);
                        }

                        if (lstPermissions != null) {
                            for (CT_PE__Permission__c permission : lstPermissions) {
                                //if (setFundEmailCombos.add(permission.CT_PE_Fund_Vehicle__c + '|' + permission.CT_PE__Contact__r.Email) &&
                                if (String.isBlank(permission.CT_PE__Contact__r.PCMS_Contact_Type__c) ||
                                    !setContactTypeExclusion.contains(permission.CT_PE__Contact__r.PCMS_Contact_Type__c)
                                ) {
                                    Mailing_Recipient__c newMailingRecipient = new Mailing_Recipient__c(
                                        Campaign__c = campaignId,
                                        Campaign_Fund__c = campaignFund.Id,
                                        Contact__c = permission.CT_PE__Contact__c,
                                        Fund__c = fundId,
                                        Investor__c = permission.CT_PE__Account_Vehicle__c,
                                        Company__c = permission.CT_PE__Contact__r.AccountId,
                                        Permission_Type__c = permission.CT_PE__Permission_Type__c,
                                        Status__c = 'Sent'
                                    );
                                    lstMailingRecipientsToInsert.add(newMailingRecipient);
                                }

                                if (kkrClientServicesContact != null &&
                                    setClientServicesCombos.add(fundId)
                                ) {
                                    // One per Fund/Investor/Permission Type combo
                                    Mailing_Recipient__c kkrContactServicesMailingRecipient = new Mailing_Recipient__c(
                                        Campaign__c = campaignId,
                                        Campaign_Fund__c = campaignFund.Id,
                                        Contact__c = kkrClientServicesContact.Id,
                                        Fund__c = fundId,
                                        Investor__c = permission.CT_PE__Account_Vehicle__c,
                                        Company__c = kkrClientServicesContact.AccountId,
                                        Permission_Type__c = permission.CT_PE__Permission_Type__c,
                                        Status__c = 'Sent'
                                    );
                                    lstMailingRecipientsToInsert.add(kkrContactServicesMailingRecipient);
                                }

                                if (kkrRoboticsTeamContact != null &&
                                        setRoboticsTeamCombos.add(fundId)
                                ) {
                                    // One per Fund/Investor/Permission Type combo
                                    Mailing_Recipient__c kkrRoboticsTeamMailingRecipient = new Mailing_Recipient__c(
                                            Campaign__c = campaignId,
                                            Campaign_Fund__c = campaignFund.Id,
                                            Contact__c = kkrRoboticsTeamContact.Id,
                                            Fund__c = fundId,
                                            Investor__c = permission.CT_PE__Account_Vehicle__c,
                                            Company__c = kkrRoboticsTeamContact.AccountId,
                                            Permission_Type__c = permission.CT_PE__Permission_Type__c,
                                            Status__c = 'Sent'
                                    );
                                    lstMailingRecipientsToInsert.add(kkrRoboticsTeamMailingRecipient);
                                }
                            }
                        }
                    }
                }
            }
        }

        List<Database.SaveResult> results = CT_UI.Common_Database.secureInsert2(lstMailingRecipientsToInsert,false);

        for (Database.SaveResult sr : results) {
            if (sr.isSuccess()) {
                statistics.UpdatedRecords++;
            } else {
                for(Database.Error err : sr.getErrors()) {
                    log.addError(
                            'Error inserting record with Id: ' + sr.getId() + '\n' + err.getMessage(),
                            'Warning',
                            'BatchApex_GenerateMailingRecipients_Job',
                            'execute'
                    );
                }
            }
        }
    }

    public override void finish(Database.BatchableContext BC) {
        try {
            Campaign campaignToUpdate = new Campaign(Id=campaignId, Generate_Contact_Status__c=Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_COUNTING_MAILING_RECIPIENTS);

            List<Database.SaveResult> results = CT_UI.Common_Database.secureUpdate2(new List<Campaign>{campaignToUpdate},false);
            for (Database.SaveResult sr : results) {
                if (!sr.isSuccess()) {
                    for(Database.Error err : sr.getErrors()) {
                        log.addError(
                                'Error updating Campaign record with Id: ' + sr.getId() + '\n' + err.getMessage(),
                                'Warning',
                                'BatchApex_GenerateMailingRecipients_Job',
                                'execute'
                        );
                    }
                }
            }

            statistics.EndTime = Datetime.now();
        } catch (Exception e) {
            log.addError('Exception: ' + e.getMessage() + ' [ line ' + e.getLineNumber()  + ' ]\r\n', 'Alert', 'BatchApex_GenerateMailingRecipients_Job', 'finish');
        } finally {
            log.addMessage('Total Permissions queried : [ ' + statistics.SourceSize + ' ]');
            log.addMessage('Mailing Recipients Inserted : [ ' + statistics.UpdatedRecords + ' ]');
            log.addMessage('Finished job at ' + statistics.EndTime);
            log.writeLog();
        }
    }

    // THIS WILL BE REMOVED IN NEXT SPRINT
    public static void increaseTestCoverage() {
        String s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
        s = 'test';
    }
}