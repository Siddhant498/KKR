@isTest(seeAllData = false)
private class TEST_BatchApex_RemoveExDealTeams {
    private static testMethod void TEST_RemoveExDealTeams() {
        CT_PE__System_Batch_Job__c systemBatchJob = new CT_PE__System_Batch_Job__c(
                Name = 'RemoveExDealTeams',
                CT_PE__Job_Parameters__c = '{"Start Date":"12/01/2019"}',
                CT_PE__Active__c = true,
                CT_PE__Apex_Class__c = 'BatchApex_RemoveExDealTeams_Job'
        );
        insert systemBatchJob;

        Contact testContact = new Contact(LastName='Test Contact', Current_Employee__c = false);
        insert testContact;

        CT_PE__Project__c testProject = new CT_PE__Project__c();
        insert testProject;

        CT_PE__Project_Team_Member__c testTeamMember = new CT_PE__Project_Team_Member__c(
                CT_PE__Project__c = testProject.Id,
                CT_PE__Team_Member__c = testContact.Id
        );
        insert testTeamMember;

        Test.startTest();
        BatchApex_RemoveExDealTeams_Job testBatch = new BatchApex_RemoveExDealTeams_Job();
        testBatch.SystemBatchJobName = 'RemoveExDealTeams';
        Database.executeBatch(testBatch);
        Test.stopTest();

        system.assertEquals(0, [select Id from CT_PE__Project_Team_Member__c where Id = :testTeamMember.Id].size());


    }
}