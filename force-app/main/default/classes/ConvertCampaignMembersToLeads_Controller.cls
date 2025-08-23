/**
 * @author          : Anand Vijayakumar (Investorflow)
 * @createdDate     : 12-29-2022
 * @lastModified    : 01-17-2023
 * @testClass       : TEST_ConvertCampaignMembersToLeads
 * @description     : controller for the Aura component ConverCampaignMembersToLeads
 **/

public with sharing class ConvertCampaignMembersToLeads_Controller {
    @AuraEnabled
    public static String fireBatchJobCampaignMembersToLeads(Id campId) {
        
        String result = 'No Campaign Members to convert.';
        if(campId != null){
            List<CampaignMember> members = new List<CampaignMember>([
                SELECT 
                    Id 
                FROM CampaignMember
                WHERE CampaignId =: campId
            ]);
            List<Id> campaignMemberIds = new List<Id>();
            for(CampaignMember cm : members) {
                campaignMemberIds.add(cm.Id);
            }
            if(members.size() > 0) {
                Database.executeBatch(new BatchApex_CampaignMembersToLeads_Job(campaignMemberIds));
                result = 'Success';
            }
            return result;
        } else {
            return result;
        }
    }
}