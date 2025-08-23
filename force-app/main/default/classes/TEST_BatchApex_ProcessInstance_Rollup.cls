@IsTest
private class TEST_BatchApex_ProcessInstance_Rollup {

    private static testMethod void TEST_BatchJob() {
        CT_PE__System_Batch_Job__c objSystemJob = new CT_PE__System_Batch_Job__c();
        objSystemJob.Name = 'Process Instance Rollup';
        objSystemJob.CT_PE__Active__c = true;
        objSystemJob.CT_PE__Apex_Class__c = 'BatchApex_ProcessInstance_Rollup';
        objSystemJob.CT_PE__Frequency_Minutes__c = 5;
        insert objSystemJob;

        Deal_Document__c dd = new Deal_Document__c(Type__c = 'Bid Request');
        insert dd;

        Approval.ProcessSubmitRequest req1 = new Approval.ProcessSubmitRequest();
        req1.setComments('Submitting request for approval.');
        req1.setObjectId(dd.Id);
        req1.setSubmitterId(UserInfo.getUserId());
        req1.setProcessDefinitionNameOrId('Deal_Document_Approval_Process_DL');
        req1.setSkipEntryCriteria(true);


        Approval.ProcessResult result = Approval.process(req1);
        List<Id> newWorkItemIds = result.getNewWorkitemIds();

        Approval.ProcessWorkitemRequest req2 =
                new Approval.ProcessWorkitemRequest();
        req2.setComments('Approving request.');
        req2.setAction('Approve');
        req2.setNextApproverIds(new Id[] {UserInfo.getUserId()});
        req2.setWorkitemId(newWorkItemIds.get(0));

        // Submit the request for approval
        Approval.ProcessResult result2 =  Approval.process(req2);
        System.assert(result2.isSuccess(), 'Result Status:'+result2.isSuccess());



        system.debug([select Id, OriginalActor.FirstName, OriginalActor.LastName, OriginalActor.Name, StepStatus, ProcessInstanceId FROM ProcessInstanceStep WHERE ActorId != null ORDER BY CreatedDate DESC]);

        Test.startTest();
        BatchApex_ProcessInstance_Rollup batchJob = new BatchApex_ProcessInstance_Rollup();
        batchJob.SystemBatchJobName = 'Process Instance Rollup';
        Database.executeBatch(batchJob);
        Test.stopTest();
    }
}