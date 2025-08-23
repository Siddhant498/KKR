public class SendJunction_Handler {
    private static final String CAMPAIGN_STATUS_SENT = 'Campaign Sent';
    public void updateCampaignSentOnInsert(List<et4ae5__SendJunction__c> lstSendJunctions) {
        List<Campaign> lstCampaignsToUpdate = new List<Campaign>();
        for (et4ae5__SendJunction__c sendJunction : lstSendJunctions) {
            if (sendJunction.et4ae5__Campaign__c != null) {
                lstCampaignsToUpdate.add(new Campaign(Id=sendJunction.et4ae5__Campaign__c, Status=CAMPAIGN_STATUS_SENT, Sent__c=true));
            }
        }

        if (!lstCampaignsToUpdate.isEmpty()) {
            update lstCampaignsToUpdate;
        }
    }
}