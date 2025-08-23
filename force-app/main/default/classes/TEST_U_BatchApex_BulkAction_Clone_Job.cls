@IsTest
private class TEST_U_BatchApex_BulkAction_Clone_Job {

    private static testMethod void testBatch() {
        CT_PE__System_Batch_Job__c objSystemJob = new CT_PE__System_Batch_Job__c();
        objSystemJob.Name = 'Bulk Permission Job';
        objSystemJob.CT_PE__Active__c = true;
        objSystemJob.CT_PE__Apex_Class__c = 'U_BatchApex_BulkAction_Clone_Job';//
        objSystemJob.CT_PE__Frequency_Minutes__c = 5;
        insert objSystemJob;

        Account testAccount = new Account(Name='KKR');
        insert testAccount;

        CT_PE__Account_Vehicle__c testAV = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=testAccount.Id);
        insert testAV;

        Contact c1 = new Contact(LastName = 'Test Contact 1', AccountId=testAccount.Id);
        Contact c2 = new Contact(LastName = 'Test Contact 2', AccountId=testAccount.Id);
        insert new List<Contact>{c1, c2};

        CT_PE__Permission__c testPermission = new CT_PE__Permission__c(CT_PE__Contact__c=c1.Id);
        insert testPermission;

        CT_PE__Bulk_Action__c ba = new CT_PE__Bulk_Action__c(CT_PE__Status__c='Submitted', CT_PE__Type__c='Permission', CT_PE__Filter__c='(CT_PE__Contact__c=\'' + c1.Id + '\')');
        insert ba;


        CT_PE__Bulk_Action_Item__c bai1 = new CT_PE__Bulk_Action_Item__c(CT_PE__Bulk_Action__c = ba.Id, CT_PE__Type__c='clone',
                CT_PE__Source_Field__c='CT_PE__Contact__c', CT_PE__Source_Value__c=c1.Id, CT_PE__Target_Value__c=c2.Id, CT_PE__Unique_Key_Fields__c='CT_PE__Account_Vehicle__c', CT_PE__Unique_Key_Values__c=testAV.Id);
        CT_PE__Bulk_Action_Item__c bai2 = new CT_PE__Bulk_Action_Item__c(CT_PE__Bulk_Action__c = ba.Id, CT_PE__Type__c='move',
                CT_PE__Source_Field__c='CT_PE__Contact__c', CT_PE__Source_Value__c=c1.Id, CT_PE__Target_Value__c=c2.Id);
        CT_PE__Bulk_Action_Item__c bai3 = new CT_PE__Bulk_Action_Item__c(CT_PE__Bulk_Action__c = ba.Id, CT_PE__Type__c='delete',
                CT_PE__Source_Field__c='CT_PE__Contact__c', CT_PE__Source_Value__c=c1.Id, CT_PE__Target_Value__c=c2.Id);
        insert new List<CT_PE__Bulk_Action_Item__c>{bai1, bai2, bai3};


        Test.startTest();
        U_BatchApex_BulkAction_Clone_Job batchJob = new U_BatchApex_BulkAction_Clone_Job();
        batchJob.SystemBatchJobName = 'Bulk Permission Job';
        Database.executeBatch(batchJob);
        Test.stopTest();
    }
}