@isTest(seeAllData = false)
public class TEST_BatchApex_Replica {
    @testSetup static void setup() {
        String jobParam = '{"Source Object":"CT_PE__Finaccount__c", "Target Object":"Investment_History__c", "Field Map":{"Id":"History_Id__c", "Name":"Old_Value__c", "Name":"New_Value__c", "CreatedDate":"Edit_Date__c", "CreatedById":"Edited_By__c", "Name":"Field_Event__c"}}';
        CT_PE__System_Batch_Job__c thisBatch = new CT_PE__System_Batch_Job__c(
                Name = 'Investment History Replica Job',
                CurrencyIsoCode = 'USD',
                CT_PE__Active__c = true,
                CT_PE__Apex_Class__c = 'BatchApex_Replica_Job',
                CT_PE__Frequency_Minutes__c = 15.0,
                CT_PE__Job_Parameters__c = jobParam);
            insert thisBatch;

        Account acc = new Account(Name='Test Account');
        insert acc;

        CT_PE__Account_Vehicle__c accountVehicle = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=acc.Id);
        insert accountVehicle;

        CT_PE__Finaccount__c investment = new CT_PE__Finaccount__c(CT_PE__Account__c=acc.Id, CT_PE__Account_Vehicle__c=accountVehicle.Id);
        insert investment;
    }

    @isTest
    static void batchApex() {
        Test.startTest();
        BatchApex_Replica_Job replicaJob = new BatchApex_Replica_Job();
        replicaJob.SystemBatchJobName = 'Investment History Replica Job';
        database.executebatch(replicaJob, 200);
        Test.stopTest();


    }
}