@isTest
public with sharing class TEST_BatchApex_IER_LeadConvert {

    private static testMethod void testBatch() {
        CT_PE__System_Batch_Job__c objSystemJob = new CT_PE__System_Batch_Job__c();
        objSystemJob.Name = 'IER Lead Convert';
        objSystemJob.CT_PE__Active__c = true;
        objSystemJob.CT_PE__Apex_Class__c = 'BatchApex_IER_LeadConvert';
        objSystemJob.CT_PE__Frequency_Minutes__c = 1440;
        insert objSystemJob;

        Campaign testCampaign = new Campaign(Name='Test Campaign', Sent__c=true);
        insert testCampaign;

        Lead testLead = new Lead(Campaign__c=testCampaign.Id, LastName='Test Lead', Company='Test Company');
        insert testLead;

        Test.startTest();
        BatchApex_IER_LeadConvert batchJob = new BatchApex_IER_LeadConvert();
        batchJob.SystemBatchJobName = 'IER Lead Convert';
        Database.executeBatch(batchJob);
        Test.stopTest();
    }
}