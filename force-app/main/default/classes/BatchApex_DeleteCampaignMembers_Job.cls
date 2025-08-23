@JsonAccess(serializable='always' deserializable='always')
public with sharing class BatchApex_DeleteCampaignMembers_Job extends CT_PE.BatchApex_Base_Job {
    private Id campaignId;

    public BatchApex_DeleteCampaignMembers_Job (Id cId) {
        campaignId = cId;
    }

    public override Database.QueryLocator start(Database.BatchableContext BC) {
        initialize();
        if(log == null) {
            log = new CT_PE.EventLogger('BatchApex_DeleteCampaignMembers_Job','Batch Apex');
            statistics = new BatchApex_Statistics();
            statistics.StartTime = Datetime.now();
            log.addMessage('Started job at ' + statistics.StartTime);
        }
        log.addMessage('Job Id: '+ bc.getJobId());
        log.addMessage('Campaign Ids: '+ campaignId);

        String query = 'SELECT Id, CampaignId FROM CampaignMember WHERE CampaignId = :campaignId';
        log.addMessage('Scope Query: '+ query);
        log.writeLog();
        return Database.getQueryLocator(query);
    }

    public override void execute(Database.BatchableContext info, List<SObject> scope) {
        statistics.SourceSize += scope.size();
        if(!scope.isEmpty()) {

            List<Database.DeleteResult> results = CT_UI.Common_Database.secureDelete2(scope,false);

            statistics.UpdatedRecords = 0;
            for (Database.DeleteResult sr : results) {
                if (sr.isSuccess()) {
                    statistics.UpdatedRecords++;
                } else {
                    for(Database.Error err : sr.getErrors()) {
                        log.addError('Error deleting record with Id: ' + sr.getId() + '\n' + err.getMessage(),'Warning', 'BatchApex_DeleteCampaignMembers_Job', 'execute');
                    }
                }
            }
        }
    }

    public override void finish(Database.BatchableContext BC) {
        try {
            Campaign campaignToUpdate = new Campaign(Id=campaignId, Generate_Contact_Status__c=Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_DELETING_MAILING_RECIPIENTS);

            List<Database.SaveResult> results = CT_UI.Common_Database.secureUpdate2(new List<Campaign>{campaignToUpdate},false);
            for (Database.SaveResult sr : results) {
                if (!sr.isSuccess()) {
                    for(Database.Error err : sr.getErrors()) {
                        log.addError(
                                'Error updating Campaign record with Id: ' + sr.getId() + '\n' + err.getMessage(),
                                'Warning',
                                'BatchApex_DeleteCampaignMembers_Job',
                                'execute'
                        );
                    }
                }
            }

            statistics.EndTime = Datetime.now();
        } catch (Exception e) {
            log.addError('Exception: ' + e.getMessage() + ' [ line ' + e.getLineNumber()  + ' ]\r\n', 'Alert', 'BatchApex_DeleteCampaignMembers_Job', 'finish');
        } finally {
            log.addMessage('Total CampaignMember queried : [ ' + statistics.SourceSize + ' ]');
            log.addMessage('CampaignMembers Deleted : [ ' + statistics.UpdatedRecords + ' ]');
            log.addMessage('Finished job at ' + statistics.EndTime);
            log.writeLog();
        }
    }
}