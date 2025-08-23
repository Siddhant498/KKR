public class CampaignHandler {
    private static Set<String> setTriggerRan = new Set<String>();

    public static Boolean hasTriggerRun(String strFeature) {
        return setTriggerRan.contains(strFeature);
    }

    public static void triggerRan(String strFeature) {
        setTriggerRan.add(strFeature);
    }

    public void countFundActiveInvestor(Set<Id> setCampaignId) {
        Map<Id, Set<Id>> mapFundToCampaign = new Map<Id, Set<Id>>();
        List<AggregateResult> lstAggResult = [
                SELECT Fund__c, Campaign__c, Campaign__r.ParentId
                FROM Campaign_Fund__c
                WHERE Campaign__c IN :setCampaignId OR Campaign__r.ParentId IN :setCampaignId
                GROUP BY Fund__c, Campaign__c, Campaign__r.ParentId
        ];
        for (AggregateResult aggCampaignFund : lstAggResult) {
            Id idFund = (Id) aggCampaignFund.get('Fund__c');
            Id idCampaign = (Id) aggCampaignFund.get('Campaign__c');
            Id idParentCampaign = (Id) aggCampaignFund.get('ParentId');
            if (!mapFundToCampaign.containsKey(idFund)) {
                mapFundToCampaign.put(idFund, new Set<Id>());
            }
            mapFundToCampaign.get(idFund).add(idCampaign);
            if (idParentCampaign != null) {
                mapFundToCampaign.get(idFund).add(idParentCampaign);
            }
        }
        Map<Id, Set<Id>> mapCampaignToActiveInvestor = new Map<Id, Set<Id>>();
        lstAggResult = [
                SELECT CT_PE__Account_Vehicle__c, CT_PE__Fund_Vehicle__c
                FROM CT_PE__Finaccount__c
                WHERE Active_Investor__c = TRUE AND CT_PE__Fund_Vehicle__c IN :mapFundToCampaign.keySet()
                GROUP BY CT_PE__Account_Vehicle__c, CT_PE__Fund_Vehicle__c
        ];
        for (AggregateResult objInvestmentAgg : lstAggResult) {
            Id idInvestor = (Id) objInvestmentAgg.get('CT_PE__Account_Vehicle__c');
            Id idFund = (Id) objInvestmentAgg.get('CT_PE__Fund_Vehicle__c');
            if (mapFundToCampaign.containsKey(idFund)) {
                for (Id idCampaign : mapFundToCampaign.get(idFund)) {
                    if (!mapCampaignToActiveInvestor.containsKey(idCampaign))
                        mapCampaignToActiveInvestor.put(idCampaign, new Set<Id>());
                    mapCampaignToActiveInvestor.get(idCampaign).add(idInvestor);
                }
            }
        }
        List<Campaign> lstCampaignToUpdate = new List<Campaign>();
        for (String idCampaign : mapCampaignToActiveInvestor.keySet()) {
            lstCampaignToUpdate.add(
                    new Campaign(
                            Id = idCampaign,
                            Fund_s_Investor_Count__c = mapCampaignToActiveInvestor.get(idCampaign).size()
                    )
            );
        }
        update lstCampaignToUpdate;
    }

    public void updateStatusField(List<Campaign> lstCampaigns) {
        for (Campaign c : lstCampaigns) {
            if (c.Generate_Contact_Status__c == Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_PENDING_CST_REVIEW) {
                if (c.CST_Reviewed__c == Constants.CST_REVIEWED_DM) {
                    c.Generate_Contact_Status__c = Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_GENERATING_LEADS;
                } else if (c.CST_Reviewed__c == Constants.CST_REVIEWED_MC) {
                    c.Generate_Contact_Status__c = Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_GENERATING_CONTACTS;
                }
            }

            if (c.Sent__c) {
                c.Status = Constants.CAMPAIGN_STATUS_CAMPAIGN_SENT;
            } else if (c.Generate_Contact_Status__c == Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_COMPLETE) {
                c.Status = Constants.CAMPAIGN_STATUS_MEMBERS_ADDED;
            } else if (c.CST_Reviewed__c != null) {
                c.Status = Constants.CAMPAIGN_STATUS_CONTACTS_CONFIRMED;
            } else if (c.Generate_Contact_Status__c == Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_PENDING_CST_REVIEW) {
                if (c.mcdm_15__LinkedJourney__c == null) {
                    c.Status = Constants.CAMPAIGN_STATUS_CONTACTS_GENERATED;
                } else {
                    c.Status = Constants.CAMPAIGN_STATUS_JOURNEY_LINKED;
                }
            }
        }
    }

    public void updateGenerateContactStatusOnExclusionChange(Map<Id, Campaign> mapOld, List<Campaign> lstCampaigns) {
        for (Campaign c : lstCampaigns) {
            if (
                    mapOld != null &&
                            mapOld.get(c.Id) != null &&
                            mapOld.get(c.Id).Contact_Types_Exclude__c != c.Contact_Types_Exclude__c
            ) {
                c.Generate_Contact_Status__c = Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_CHANGED_NOT_RUN;
            }
        }
    }

    public void fireBatchJobOnGenerateContactStatusChange(Map<Id, Campaign> mapOld, List<Campaign> lstCampaigns) {
        for (Campaign c : lstCampaigns) {
            if (mapOld != null && mapOld.get(c.Id) != null) {
                Campaign oldCampaign = mapOld.get(c.Id);
                if ((String.isNotBlank(c.Generate_Contact_Status__c) && oldCampaign.Generate_Contact_Status__c != c.Generate_Contact_Status__c) || oldCampaign.CST_Reviewed__c != c.CST_Reviewed__c || oldCampaign.mcdm_15__LinkedJourney__c != c.mcdm_15__LinkedJourney__c) {
                    if (c.Generate_Contact_Status__c == Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_DELETING_CAMPAIGN_MEMBERS) {
                        Database.executeBatch(new BatchApex_DeleteCampaignMembers_Job(c.Id));
                    } else if (c.Generate_Contact_Status__c == Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_DELETING_MAILING_RECIPIENTS) {
                        Database.executeBatch(new BatchApex_DeleteMailingRecipients_Job(c.Id));
                    } else if (c.Generate_Contact_Status__c == Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_GENERATING_MAILING_RECIPIENTS) {
                        Database.executeBatch(new BatchApex_GenerateMailingRecipients_Job(c.Id));
                    } else if (c.Generate_Contact_Status__c == Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_COUNTING_MAILING_RECIPIENTS) {
                        Database.executeBatch(new BatchApex_MailingRecipientCount_Job(c.Id));
                    } else if (c.Generate_Contact_Status__c == Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_GENERATING_LEADS && c.mcdm_15__LinkedJourney__c != null) {
                        Database.executeBatch(new BatchApex_GenerateLeads_Job(c.Id));
                    } else if (c.Generate_Contact_Status__c == Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_GENERATING_CONTACTS) {
                        Database.executeBatch(new BatchApex_GenerateContacts_Job(c.Id));
                    } else if (c.Generate_Contact_Status__c == Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_COUNTING_CAMPAIGN_MEMBERS) {
                        Database.executeBatch(new BatchApex_CampaignRollup_Job(new List<Id>{c.Id}));
                    }
                }
            }
        }
    }

    private static final string ADHOCMAILING = 'Ad Hoc Mailing';

    // FECS-3699
    //Moved to Batch
    /*public void createLeadsFromMailingRecipients(Map<Id, Campaign> mapOld, List<Campaign> lstCampaigns) {
        List<Campaign> lstReleventCampaigns = new List<Campaign>();
        Set<Id> setCampaignIds = new Set<Id>();
        Set<Id> setAdHocCampaignIds = new Set<Id>();
        // On update of Campaign WHERE CST_Reviewed__c IsChanged AND CST_Reviewed__c = True AND MCDM_15__LinkedJourney__c != NULL
        for (Campaign c : lstCampaigns) {
            if (
                    c.CST_Reviewed__c &&
                            c.mcdm_15__LinkedJourney__c != null &&
                            (mapOld == null ||
                                    mapOld.get(c.Id) == null ||
                                    mapOld.get(c.Id).CST_Reviewed__c != c.CST_Reviewed__c)
                    ) {
                lstReleventCampaigns.add(c);
                setCampaignIds.add(c.Id);
                if (c.Doc_Type_2__c == ADHOCMAILING || c.Batch_ID__c == null) {
                    setAdHocCampaignIds.add(c.Id);
                }
            }
        }

        if (lstReleventCampaigns.size() > 0) {
            List<Lead> lstLeadsToInsert = new List<Lead>();
            Map<String, List<Mailing_Recipient__c>> mapKey_MailingRecipient = new Map<String, List<Mailing_Recipient__c>>();
            Map<String, List<Lead>> mapKey_LeadsToInsert = new Map<String, List<Lead>>();

            for (Mailing_Recipient__c mr : [
                    SELECT
                            Id,
                            Campaign__c,
                            Contact__c,
                            Contact__r.FirstName,
                            Contact__r.LastName,
                            Contact__r.Email,
                            Contact__r.Account.Name,
                            Fund__c,
                            Investor__c,
                            Campaign_Fund__c,
                            Campaign__r.Contact_Details__c,
                            Campaign__r.Conference_Call_Details__c,
                            Campaign__r.Explanation_Description__c,
                            Campaign__r.Description,
                            Campaign_Investor__c
                    FROM Mailing_Recipient__c
                    WHERE Campaign__c IN :setCampaignIds
            ]) {
                if (mapKey_MailingRecipient.get(mr.Campaign__c + '|' + mr.Contact__c + '|' + mr.Fund__c) == null) {
                    mapKey_MailingRecipient.put(
                            mr.Campaign__c +
                                    '|' +
                                    mr.Contact__c +
                                    '|' +
                                    mr.Fund__c,
                            new List<Mailing_Recipient__c>()
                    );
                }
                mapKey_MailingRecipient.get(mr.Campaign__c + '|' + mr.Contact__c + '|' + mr.Fund__c).add(mr);
            }

            List<CampaignMember> lstCampaignMembersToInsert = new List<CampaignMember>();
            List<LeadHelper> lstLeadHelpers = new List<LeadHelper>();
            Set<String> setAddedEntityIds = new Set<String>();
            for (String key : mapKey_MailingRecipient.keySet()) {
                Id campaignId = key.split('\\|')[0];
                if (!setAdHocCampaignIds.contains(campaignId)) {
                    // If not Ad-hoc
                    List<Mailing_Recipient__c> lstMailingRecipients = mapKey_MailingRecipient.get(key);

                    for (Mailing_Recipient__c mr : lstMailingRecipients) {
                        Lead l = new Lead(
                                RIO_Contact__c = mr.Contact__c,
                                FirstName = mr.Contact__r.FirstName,
                                LastName = mr.Contact__r.LastName,
                                Company = mr.Contact__r.Account.Name,
                                Email = mr.Contact__r.Email,
                                Contact_Details_DM__c = mr.Campaign__r.Contact_Details__c,
                                Conference_Call_Details_DM__c = mr.Campaign__r.Conference_Call_Details__c,
                                Explanation_Description_DM__c = mr.Campaign__r.Explanation_Description__c,
                                Description = mr.Campaign__r.Description,
                                Mailing_Recipient__c = mr.Id,
                                Fund__c = mr.Fund__c,
                                Investor__c = mr.Investor__c,
                                Campaign_Fund__c = mr.Campaign_Fund__c,
                                Campaign_Investor__c = mr.Campaign_Investor__c
                        );
                        lstLeadHelpers.add(new LeadHelper(l, mr));
                        if (mapKey_LeadsToInsert.get(key) == null) {
                            mapKey_LeadsToInsert.put(key, new List<Lead>());
                        }
                        mapKey_LeadsToInsert.get(key).add(l);
                    }
                } else {
                    List<Mailing_Recipient__c> lstMailingRecipients = mapKey_MailingRecipient.get(key);
                    system.debug('lstMailingRecipients (Ad-hoc): ' + lstMailingRecipients);
                    for (Mailing_Recipient__c mr : lstMailingRecipients) {
                        if (!setAddedEntityIds.contains(campaignId + '|' + mr.Contact__c)) {
                            CampaignMember newCampaignMember = new CampaignMember(
                                    CampaignId = campaignId,
                                    ContactId = mr.Contact__c,
                                    Fund__c = mr.Fund__c,
                                    Investor__c = mr.Investor__c,
                                    Company__c = mr.Contact__r.AccountId,
                                    Status = 'Sent',
                                    Mailing_Recipient__c = mr.Id,
                                    Campaign_Fund__c = mr.Campaign_Fund__c,
                                    Campaign_Investor__c = mr.Campaign_Investor__c
                            );
                            lstCampaignMembersToInsert.add(newCampaignMember);
                            setAddedEntityIds.add(campaignId + '|' + mr.Contact__c);
                        }
                    }
                }
            }

            if (lstLeadHelpers.size() > 0) {
                for (List<Lead> lstLeads : mapKey_LeadsToInsert.values()) {
                    lstLeadsToInsert.addAll(lstLeads);
                }

                if (lstLeadsToInsert.size() > 0) {
                    system.debug('lstLeadsToInsert: ' + lstLeadsToInsert);
                    insert lstLeadsToInsert;
                }

                List<Mailing_Recipient__c> lstMailingRecipientsToUpdate = new List<Mailing_Recipient__c>();
                for (LeadHelper lh : lstLeadHelpers) {
                    lh.updateMailingRecipientLeadId();
                    lstMailingRecipientsToUpdate.add(lh.mailingRecipient);
                }

                update lstMailingRecipientsToUpdate;

                for (LeadHelper lh : lstLeadHelpers) {
                    CampaignMember newCampaignMember = new CampaignMember(
                            CampaignId = lh.mailingRecipient.Campaign__c,
                            Status = 'Sent',
                            Fund__c = lh.mailingRecipient.Fund__c,
                            Investor__c = lh.mailingRecipient.Investor__c,
                            Mailing_Recipient__c = lh.mailingRecipient.Id,
                            Campaign_Fund__c = lh.mailingRecipient.Campaign_Fund__c,
                            Campaign_Investor__c = lh.mailingRecipient.Campaign_Investor__c
                    );
                    if (lh.lead != null) {
                        newCampaignMember.LeadId = lh.lead.Id;
                        lstCampaignMembersToInsert.add(newCampaignMember);
                    } else if (
                            !setAddedEntityIds.contains(
                                    lh.mailingRecipient.Campaign__c +
                                            '|' +
                                            lh.mailingRecipient.Contact__c
                            )
                            ) {
                        newCampaignMember.ContactId = lh.mailingRecipient.Contact__c;
                        lstCampaignMembersToInsert.add(newCampaignMember);
                        setAddedEntityIds.add(lh.mailingRecipient.Campaign__c + '|' + lh.mailingRecipient.Contact__c);
                    }
                }
            }

            if (lstCampaignMembersToInsert.size() > 0) {
                insert lstCampaignMembersToInsert;
            }
        }
    }

    private class LeadHelper {
        private Lead lead { get; set; }
        private Mailing_Recipient__c mailingRecipient { get; set; }

        private LeadHelper(Lead l, Mailing_Recipient__c mr) {
            lead = l;
            mailingRecipient = mr;
        }

        private void updateMailingRecipientLeadId() {
            if (lead != null)
                mailingRecipient.Lead__c = lead.Id;
        }
    }*/
}