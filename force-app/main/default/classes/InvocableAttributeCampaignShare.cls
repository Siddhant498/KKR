/****************************************************************
* @Author Anand Vijayakumar (anand.vijayakumar@investorflow.com)
* @date 2023-03-06
* @group Invocable apex
* @description Shares Campaigns to RM or Hybrid on Contact when an attribute is created.
****************************************************************/
public without sharing class InvocableAttributeCampaignShare {

    @InvocableMethod
    (Label='Share Campaign by attribute'
            Description='Shares a campaign with RM or Hybrid based on Contact Attribute')
    public static List<ActionResponse> campaignShare (List<ActionRequest> requests) {

        Integer transactionSize = Limits.getDmlRows();
        List<ActionResponse> responses = new List<ActionResponse>();

        Campaign campaign = [SELECT Id, Related_Attribute__c FROM Campaign WHERE Related_Attribute__c = :requests[0].flowRecord.Contact_Attribute_Type__c LIMIT 1];
        List<Id> userIds = requests[0].userIdsForShare;
        List<CampaignShare> campaignShares  = new List<CampaignShare>();

        //Default values set to bypass RIO validation rules
        campaign.Template_Type__c = 'CPGC Default Template';
        campaign.Document_Type_3__c = 'CPGC Default';
        Integer quarter = Date.today().month();
        if(quarter <= 3) {
            campaign.Quarter__c = 'Q1';
        } else if(quarter <= 6) {
            campaign.Quarter__c = 'Q2';
        } else if (quarter <= 9) {
            campaign.Quarter__c = 'Q3';
        } else {
            campaign.Quarter__c = 'Q4';
        }
        campaign.Year__c = String.valueOf((Integer)System.today().year());
        update campaign;

        //Create share records
        if(campaign.Id != null) {
            for(Id userId : userIds) {
                CampaignShare campaignShare  = new CampaignShare(
                        UserOrGroupId = userId,
                        CampaignAccessLevel = 'Edit',
                        CampaignId = campaign.Id
                );
                //'manual' is the default value for sharing objects.
                //jobShare.RowCause = Schema.Job__Share.RowCause.Manual;
                campaignShares.add(campaignShare);
            }
        }

        /**
        * Insert the sharing records and capture the save results.
        **/
        List<Database.SaveResult> results = Database.insert(campaignShares,false);

        // Process save results.
        for(Database.SaveResult sr : results) {
            if(!sr.isSuccess()) {
                for(Database.Error err : sr.getErrors()) {
                    System.debug('The following error has occurred.');
                    System.debug(err.getStatusCode() + ': ' + err.getMessage());
                    System.debug('Fields that affected this error: ' + err.getFields());
                }
            }
        }
        //match flow interview size
        while(responses.size() < transactionSize) {
            ActionResponse response = new ActionResponse();
            responses.add(response);
        }
        system.debug(responses.size());
        return responses;
    }

    //wrapper return class for invocable
    public class ActionResponse {

        @InvocableVariable
        public List<String> messages;
    }

    //wrapper input class for invocable
    public class ActionRequest {

        @InvocableVariable
        public Contact_Attribute__c flowRecord;

        @InvocableVariable
        public List<Id> userIdsForShare;
    }
}