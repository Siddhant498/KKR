@IsTest
public class TEST_SendJunction_Handler {
    public static testMethod void TEST_updateCampaignSentOnInsert() {
        Campaign testCampaign = new Campaign(Name='Test Campaign');
        insert testCampaign;

        et4ae5__SendDefinition__c testSendDefinition = new et4ae5__SendDefinition__c();
        insert testSendDefinition;

        et4ae5__SendJunction__c testSendJunction = new et4ae5__SendJunction__c(et4ae5__Campaign__c=testCampaign.Id, et4ae5__SendDefinition__c=testSendDefinition.Id);
        insert testSendJunction;

        testCampaign = [SELECT Id, Status, Sent__c FROM Campaign WHERE Id = :testCampaign.Id LIMIT 1];

        system.assertEquals('Campaign Sent', testCampaign.Status);
        system.assertEquals(true, testCampaign.Sent__c);
    }
}