@isTest
public class Test_BulkSendHandler {
    static testmethod void Test_updateBulksendjobCampaign(){
       
        Campaign campaignRec = new Campaign();
		campaignRec.Name = 'Test Campiagn';
		insert campaignRec;
		Campaign campaignRecOne = new Campaign();
		campaignRecOne.Name = 'Campiagn';
		insert campaignRecOne;
		
		mcdm_15__Bulk_Send_Job__c bulkSendJobRec = new mcdm_15__Bulk_Send_Job__c();
		bulkSendJobRec.mcdm_15__Campaign__c = campaignRec.Id;
		
		mcdm_15__Bulk_Send_Job__c bulkSendJobRecOne = new mcdm_15__Bulk_Send_Job__c();
		bulkSendJobRecOne.mcdm_15__Campaign__c = campaignRec.Id;
		insert bulkSendJobRecOne;
		
		Test.startTest();
		insert bulkSendJobRec;
		bulkSendJobRecOne.mcdm_15__Campaign__c = campaignRecOne.Id;
		update bulkSendJobRecOne;
		Test.stopTest();
        
    }

}