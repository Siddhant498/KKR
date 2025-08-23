@isTest(SeeAllData = false)
// forced commit
private class TEST_BatchApex_AggregateData_Job2 {

    private static String baseJSON = '{"Name": "accountByRegion"}';
    private static String customJSON =
            '{"Name": "accountByRegion",'+
                    '"Custom Divisions": ['+
                    '{"CT_PE__Region__c": ['+
                    '"Europe"'+
                    ']}'+
                    ']}';

    @testSetup
    private static void setupData(){
        List<Account> accounts = new List<Account>();
        accounts.add(new Account(
                Name = 'Paper Products Inc',
                CT_PE__Region__c = 'Europe'
        ));

        accounts.add(new Account(
                Name = 'Travco Scissor Manufacturing Inc',
                CT_PE__Region__c = 'Europe'
        ));

        accounts.add(new Account(
                Name = 'Molten Core Stone Inc',
                CT_PE__Region__c = 'North America'
        ));

        insert accounts;

        //3 jobs, for each of the job prarm configurations
        //because of test limitations, the system doesn't use the batch size 1
        List<CT_PE__System_Batch_Job__c> jobs = new List<CT_PE__System_Batch_Job__c>();
        jobs.add(new CT_PE__System_Batch_Job__c(
                Name = 'Test Agg Batch Basic',
                CT_PE__Active__c = true,
                CT_PE__Apex_Class__c = 'BatchApex_AggregateData_Job',
                CT_PE__Batch_Iterator_Type__c = 'Iterable',
                CT_PE__Job_Parameters__c = 'accountByRegion'
        ));
        jobs.add(new CT_PE__System_Batch_Job__c(
                Name = 'Test Agg Batch Advanced',
                CT_PE__Active__c = true,
                CT_PE__Apex_Class__c = 'BatchApex_AggregateData_Job',
                CT_PE__Batch_Iterator_Type__c = 'Iterable',
                CT_PE__Job_Parameters__c = baseJSON
        ));
        jobs.add(new CT_PE__System_Batch_Job__c(
                Name = 'Test Agg Batch Advanced and Custom',
                CT_PE__Active__c = true,
                CT_PE__Apex_Class__c = 'BatchApex_AggregateData_Job',
                CT_PE__Batch_Iterator_Type__c = 'Iterable',
                CT_PE__Job_Parameters__c = customJSON
        ));

        insert jobs;

        //we want to test without a strict set of fields so we're cheating by writing data in odd places
        CT_PE__Batch_Aggregate__c fieldConfig = new CT_PE__Batch_Aggregate__c(
                Name = 'accountByRegion',
                CT_PE__Aggregate_Class_Type__c = 'Snapshot',
                CT_PE__Filter_Field__c = 'COUNT(ID) recordCount; CT_PE__Region__c',
                CT_PE__Source_Group_Fields__c = 'CT_PE__Region__c',
                CT_PE__Source_Object__c = 'Account',
                CT_PE__Target_Field__c = 'NumberOfEmployees; CT_PE__Region__c',
                CT_PE__Target_Object__c = 'Account'
        );
        insert fieldConfig;
    }

    @isTest static void test_BasicConfigUse(){
        CT_PE__System_Batch_Job__c job =
        [select id,Name, CT_PE__Scope_Size__c from CT_PE__System_Batch_Job__c
        where Name = 'Test Agg Batch Basic' limit 1];
        system.debug(job);

        Test.startTest();
        CT_PE.BatchApex_Base_Job_Iterable objBatchProcessor =
                (CT_PE.BatchApex_Base_Job_Iterable) JSON.deserialize('{"SystemBatchJobName":"' + job.Name + '"}', BatchApex_AggregateData_Job2.class);

        String batchId;
        if(job.CT_PE__Scope_Size__c != null )
            batchId = Database.executeBatch(objBatchProcessor, integer.valueOf(job.CT_PE__Scope_Size__c));
        else
            batchId = Database.executeBatch(objBatchProcessor);
        Test.stopTest();

        List<Account> requeryAccounts = [select id, Name, NumberOfEmployees, CT_PE__Region__c from Account];
        system.debug(requeryAccounts);
        system.assertEquals(3, requeryAccounts.size());
    }

    @isTest static void test_AdvConfigUse() {

        CT_PE__System_Batch_Job__c job =
        [select id,Name, CT_PE__Scope_Size__c from CT_PE__System_Batch_Job__c
        where Name = 'Test Agg Batch Advanced' limit 1];
        system.debug(job);

        Test.startTest();
        CT_PE.BatchApex_Base_Job_Iterable objBatchProcessor =
                (CT_PE.BatchApex_Base_Job_Iterable) JSON.deserialize('{"SystemBatchJobName":"' + job.Name + '"}', BatchApex_AggregateData_Job2.class);

        String batchId;
        if(job.CT_PE__Scope_Size__c != null )
            batchId = Database.executeBatch(objBatchProcessor, integer.valueOf(job.CT_PE__Scope_Size__c));
        else
                batchId = Database.executeBatch(objBatchProcessor);
        Test.stopTest();

        List<Account> requeryAccounts = [select id, Name, NumberOfEmployees, CT_PE__Region__c from Account];
        system.debug(requeryAccounts);
        system.assertEquals(3, requeryAccounts.size());
    }

    @isTest static void test_AdvConfigAndCustomDivisionUse() {

        CT_PE__System_Batch_Job__c job =
        [select id,Name, CT_PE__Scope_Size__c from CT_PE__System_Batch_Job__c
        where Name = 'Test Agg Batch Advanced And Custom' limit 1];
        system.debug(job);

        Test.startTest();
        CT_PE.BatchApex_Base_Job_Iterable objBatchProcessor =
                (CT_PE.BatchApex_Base_Job_Iterable) JSON.deserialize('{"SystemBatchJobName":"' + job.Name + '"}', BatchApex_AggregateData_Job2.class);

        String batchId;
        if(job.CT_PE__Scope_Size__c != null )
            batchId = Database.executeBatch(objBatchProcessor, integer.valueOf(job.CT_PE__Scope_Size__c));
        else
                batchId = Database.executeBatch(objBatchProcessor);
        Test.stopTest();


        List<Account> requeryAccounts = [select id, Name, NumberOfEmployees, CT_PE__Region__c from Account];
        system.debug(requeryAccounts);
        system.assertEquals(3, requeryAccounts.size());
    }
}