/**
 * @author          : Anand Vijayakumar (Investorflow)
 * @createdDate     : 12-29-2022
 * @lastModified    : 01-17-2023
 * @testClass       : TEST_BatchApex_CampaignMembersToLeads
 * @description     : Queries and creates leads/campaign members for all Contacts associated to a campaign.
 *                    Deletes all Contacts associated to the campaign. Assigns a default Account if null.
 *                    Utilizes runNextInSequence to queue amongst FE jobs, FE logging.
 **/

global with sharing class BatchApex_CampaignMembersToLeads_Job extends CT_PE.BatchApex_Base_Job {
    global List<Id> lstCampaignMemberIds;

    global BatchApex_CampaignMembersToLeads_Job(List<Id> campaignMembers) {
        if (campaignMembers != null) {
            lstCampaignMemberIds = campaignMembers;
        }
    }

    global override Database.QueryLocator start(Database.BatchableContext BC) {
        initialize();
        if(log == null) {
            log = new CT_PE.EventLogger('BatchApex_CampaignMembersToLeads_Job', 'Batch Apex');
            statistics = new BatchApex_Statistics();
            statistics.StartTime = Datetime.now();
            log.addMessage('Started job at ' + statistics.StartTime);
        }
        log.addMessage('Job Id: '+ bc.getJobId());
        log.addMessage('CampaignMember Ids: '+ lstCampaignMemberIds);

        Set<Id> leadIds = new Set<Id>();

        return Database.getQueryLocator([
            SELECT 
                Id, 
                CampaignId,
                Campaign_Investor__c,
                ContactId, 
                Contact.AccountId,
                Email,
                FirstName, 
            	Investor__c,
                LastName,
                Mailing_Recipient__c
            FROM CampaignMember 
            WHERE Id 
            IN :lstCampaignMemberIds 
            AND ContactId != null
        ]);
    }

    global override void execute(Database.BatchableContext info, List<SObject> scope) {
        statistics.SourceSize += scope.size();
        Account defaultCompany = [SELECT Id, Name FROM Account WHERE Name = 'Company Not Assigned' LIMIT 1];

        List<CampaignMember> campaignMembers = (List<CampaignMember>) scope;
        List<Lead> leadsToInsert = new List<Lead>();
        
        for(CampaignMember member : campaignMembers) {
            String accountId = member.Contact.AccountId != null ? member.Contact.AccountId : defaultCompany.Id;
            Lead leadToInsert = new Lead(
                Company = accountId,
                FirstName = member.FirstName,
                LastName = member.LastName,
                Email = member.Email,
                Campaign__c = member.CampaignId,
                Mailing_Recipient__c = member.Mailing_Recipient__c,
            	Investor__c = member.Investor__c,
            	Campaign_Investor__c = member.Campaign_Investor__c
            );
            leadsToInsert.add(leadToInsert);
        }
        if(!leadsToInsert.isEmpty()) {
            Database.insert(leadsToInsert, false);
        }

        //leads can only be associated with campaigns as CampaignMembers
        List<CampaignMember> leadsToCampaignMember = new List<CampaignMember>();
        for(Lead lead : leadsToInsert) {
            CampaignMember leadCampaignMember = new CampaignMember(
                Company__c = lead.Company,
                LeadId = lead.Id,
                CampaignId = lead.Campaign__c,
                Mailing_Recipient__c = lead.Mailing_Recipient__c,
            	Investor__c = lead.Investor__c,
            	Campaign_Investor__c = lead.Campaign_Investor__c
            );
            leadsToCampaignMember.add(leadCampaignMember);
        }

        List<Database.SaveResult> results = Database.insert(leadsToCampaignMember, false);
        List<Database.DeleteResult> deleteResults = Database.delete(scope, false);
		
        statistics.UpdatedRecords = 0;
        for (Database.SaveResult sr : results) {
            if (sr.isSuccess()) {
                statistics.UpdatedRecords++;
            } else {
                for(Database.Error err : sr.getErrors()) {
                    log.addError(
                            'Error inserting record with Id: ' + sr.getId() + '\n' + err.getMessage(),
                            'Warning',
                            'BatchApex_CampaignMembersToLeads_Job',
                            'execute'
                    );
                }
            }
        }
        for (Database.DeleteResult dr : deleteResults) {
            if (dr.isSuccess()) {
                statistics.UpdatedRecords++;
            } else {
                for(Database.Error err : dr.getErrors()) {
                    log.addError(
                        'Error deleting record with Id: ' + dr.getId() + '\n' + err.getMessage(),
                        'Warning',
                        'BatchApex_CampaignMembersToLeads_Job',
                        'execute'
                    );
                }
            }
        }
    }

    global override void finish(Database.BatchableContext BC) {
        try {
            statistics.EndTime = Datetime.now();
        } catch (Exception e) {
            log.addError('Exception: ' + e.getMessage() + ' [ line ' + e.getLineNumber()  + ' ]\r\n', 'Alert', 'BatchApex_CampaignMembersToLeads_Job', 'finish');
        } finally {
            log.addMessage('Total Permissions queried : [ ' + statistics.SourceSize + ' ]');
            log.addMessage('CampaignMembers deleted, leads created : [ ' + statistics.UpdatedRecords + ' ]');
            log.addMessage('Finished job at ' + statistics.EndTime);
            log.writeLog();
            runNextInSequence();
        }
    }
}