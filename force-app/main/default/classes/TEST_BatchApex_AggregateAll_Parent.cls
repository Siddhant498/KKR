@isTest(seeAllData = false)
private class TEST_BatchApex_AggregateAll_Parent {

    @testsetup
    static void setup(){
        List<RecordType> rtypes =  [Select Name, Id, DeveloperName
        From RecordType
        where sObjectType='Contact' and DeveloperName='Internal_Contact'];
        List<RecordType> rtypesEx =  [Select Name, Id, DeveloperName
        From RecordType
        where sObjectType='Contact' and DeveloperName='External_Contact'];
        List<RecordType> rtypesMeet =  [Select Name, Id, DeveloperName
        From RecordType
        where sObjectType='CT_PE__Activity__c' and DeveloperName='Meeting'];

        CT_PE__System_Batch_Job__c objSystemJob = new CT_PE__System_Batch_Job__c();
        objSystemJob.Name = 'Activity FUN';
        objSystemJob.CT_PE__Active__c = true;
        objSystemJob.CT_PE__Apex_Class__c = 'BatchApex_Activity_Note_Followup_Job';
        objSystemJob.CT_PE__Frequency_Minutes__c = 5;
        objSystemJob.CT_PE__Job_Parameters__c = 'Select Id, Note_Followup_Sent__c, End_Date_Time__c From Activity__c where Note_Followup_Sent__c = false AND End_Date_Time__c <> null';
        insert objSystemJob;

        Id idRecType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('CKA').getRecordTypeId();
        Account objAccount = new Account(Name = 'Test Account', RecordTypeId = idRecType);
        insert objAccount;

        CT_PE__User_Setting__c  objUS = new CT_PE__User_Setting__c ();
        objUS.CT_PE__Activity_Note_Followup_Email_Delay__c = 1;
        insert objUS;

        Contact objContact = new Contact(LastName='test-Contact',recordtypeid = rtypes[0].Id,CT_PE__Send_Activity_Note_Followup__c=true,AccountId=objAccount.Id, Email='test@gmail.com');
        insert objContact;

        Contact objContact1 = new Contact(LastName='test-Contact2',recordtypeid = rtypesEx[0].Id,CT_PE__Send_Activity_Note_Followup__c=true,AccountId=objAccount.Id, Email='test1@gmail.com');
        insert objContact1;

        CT_PE__Activity__c  objActivity =new CT_PE__Activity__c();
        objActivity.Name = 'Test-Activity-1';
        objActivity.CT_PE__End_Date_Time__c = Datetime.now().addMinutes(-1);
        objActivity.CT_PE__Note_Followup_Sent__c = false;
        objActivity.recordtypeid = rtypesMeet[0].Id;
        insert objActivity;

        Contact delegate = new Contact(AccountId=objAccount.Id, RecordTypeId=rtypes.get(0).Id, LastName='Test Delegate', CT_PE__Send_Activity_Note_Followup__c=true, Email='test@test.com');
        insert delegate;

        Contact projectManager = new Contact(AccountId=objAccount.Id, RecordTypeId=rtypes.get(0).Id, LastName='Test PM', CT_PE__Delegated_Employee__c=delegate.Id, CT_PE__Send_Activity_Note_Followup__c=true, Email='test@test.com');
        insert projectManager;

        CT_PE__Fund__c objFund = new CT_PE__Fund__c();
        objFund.Name = 'TestFund-01';
        objFund.CT_PE__Project_Manager__c = delegate.Id;
        insert objFund;

        CT_PE__Activity_Link__c objActLink = new CT_PE__Activity_Link__c();
        objActLink.CT_PE__Activity__c = objActivity.Id;
        objActLink.CT_PE__Employee__c = objContact.Id;
        objActLink.CT_PE__Contact__c = objContact1.Id;
        objActLink.CT_PE__Fund__c= objFund.Id;
        objActLink.CT_PE__Account__c=objAccount.Id;

        insert objActLink;
    }
    
    @IsTest
    static void test_BatchApex_AggregateAll_Parent() {
        List<RecordType> lstRT_Account = [  Select Name, Id, DeveloperName
        From RecordType
        where sObjectType='Account' and DeveloperName Like '%Affiliated%' limit 1];

        Account objAccount = new Account();
        objAccount.Name = 'Batch Account';
        objAccount.RecordTypeId = lstRT_Account[0].Id;
        insert objAccount;

        CT_PE__Commitment__c objCommitment = new CT_PE__Commitment__c();
        objCommitment.CT_PE__Affiliated_Party__c = objAccount.Id;
        objCommitment.CT_PE__Current_Commitment_Amount__c = 10;
        objCommitment.CT_PE__Account__c = objAccount.Id;
        objCommitment.CT_PE__Type__c = 'Add On';
        insert objCommitment;

        CT_PE__Commitment__c objCommitment1 = new CT_PE__Commitment__c();
        objCommitment1.CT_PE__Affiliated_Party__c = objAccount.Id;
        objCommitment1.CT_PE__Current_Commitment_Amount__c = 20;
        objCommitment1.CT_PE__Account__c = objAccount.Id;
        insert objCommitment1;

        List<CT_PE__Batch_Aggregate__c> baList = new List<CT_PE__Batch_Aggregate__c>();
        baList.add(new CT_PE__Batch_Aggregate__c(
                Name = 'Account_Total_Influenced',
                CT_PE__Target_Field__c = 'Description',
                CT_PE__Source_Object__c = 'CT_PE__Commitment__c',
                CT_PE__Filter_Criteria__c = 'CT_PE__Type__c = \'Add On\'',
                CT_PE__Last_Query_Date__c = DateTime.now() - 1,
                CT_PE__Target_Object__c = 'Account',
                CT_PE__Rollup_Type__c = 'SUM',
                CT_PE__Relationship_Field__c = 'CT_PE__Affiliated_Party__c',
                CT_PE__Filter_Field__c = 'CT_PE__Current_Commitment_Amount__c'
        ));

        insert baList;

        List<CT_PE__System_Batch_Job__c> sbjList = new List<CT_PE__System_Batch_Job__c>();
        sbjList.add(new CT_PE__System_Batch_Job__c(
                Name = 'Aggregate - Account - Total Influenced',
                CT_PE__Apex_Class__c = 'BatchApex_AggregateAll_Parent',
                CT_PE__Job_Parameters__c = 'Account_Total_Influenced',
                CT_PE__Frequency_Minutes__c = 100,
                CT_PE__Active__c = true
        ));
        insert sbjList;

        Test.startTest();
        BatchApex_AggregateAll_Parent objAggregateChangedJob = new BatchApex_AggregateAll_Parent();
        objAggregateChangedJob.SystemBatchJobName = 'Aggregate - Account - Total Influenced';
        Database.executeBatch(objAggregateChangedJob);

        Test.stopTest();
        Account updatedAccount = [SELECT Description, Website FROM Account Where Id =: objAccount.id];
        System.assertEquals('10.00', updatedAccount.Description);
    }

    @IsTest
    static void test_BatchApex_AggregateAll_Parent_Settings() {
        List<RecordType> lstRT_Account = [  Select Name, Id, DeveloperName
        From RecordType
        where sObjectType='Account' and DeveloperName Like '%Affiliated%' limit 1];

        Account objAccount = new Account();
        objAccount.Name = 'Batch Account';
        objAccount.RecordTypeId = lstRT_Account[0].Id;
        insert objAccount;

        CT_PE__Commitment__c objCommitment = new CT_PE__Commitment__c();
        objCommitment.CT_PE__Affiliated_Party__c = objAccount.Id;
        objCommitment.CT_PE__Current_Commitment_Amount__c = 10;
        objCommitment.CT_PE__Account__c = objAccount.Id;
        objCommitment.CT_PE__Type__c = 'Add On';
        insert objCommitment;

        CT_PE__Commitment__c objCommitment1 = new CT_PE__Commitment__c();
        objCommitment1.CT_PE__Affiliated_Party__c = objAccount.Id;
        objCommitment1.CT_PE__Current_Commitment_Amount__c = 20;
        objCommitment1.CT_PE__Account__c = objAccount.Id;
        insert objCommitment1;

        List<CT_PE__Batch_Aggregate__c> baList = new List<CT_PE__Batch_Aggregate__c>();
        baList.add(new CT_PE__Batch_Aggregate__c(
                Name = 'Account_Total_Influenced1',
                CT_PE__Target_Field__c = 'Description',
                CT_PE__Source_Object__c = 'CT_PE__Commitment__c',
                CT_PE__Filter_Criteria__c = 'CT_PE__Type__c = \'Add On\'',
                CT_PE__Last_Query_Date__c = DateTime.now() - 1,
                CT_PE__Target_Object__c = 'Account',
                CT_PE__Rollup_Type__c = 'SUM',
                CT_PE__Relationship_Field__c = 'CT_PE__Affiliated_Party__c',
                CT_PE__Filter_Field__c = 'CT_PE__Current_Commitment_Amount__c',
                CT_PE__Source_Query_Group__c = 'testGroup'
        ));
        baList.add(new CT_PE__Batch_Aggregate__c(
                Name = 'Account_Total_Influenced2',
                CT_PE__Target_Field__c = 'Description',
                CT_PE__Source_Object__c = 'CT_PE__Commitment__c',
                CT_PE__Filter_Criteria__c = 'CT_PE__Type__c = \'Add On\'',
                CT_PE__Last_Query_Date__c = DateTime.now() - 1,
                CT_PE__Target_Object__c = 'Account',
                CT_PE__Rollup_Type__c = 'SUM',
                CT_PE__Relationship_Field__c = 'CT_PE__Affiliated_Party__c',
                CT_PE__Filter_Field__c = 'CT_PE__Current_Commitment_Amount__c',
                CT_PE__Source_Query_Group__c = 'testGroup'
        ));

        insert baList;

        List<CT_PE__System_Batch_Job__c> sbjList = new List<CT_PE__System_Batch_Job__c>();
        sbjList.add(new CT_PE__System_Batch_Job__c(
                Name = 'Aggregate - Account - Total Influenced 2',
                CT_PE__Apex_Class__c = 'BatchApex_AggregateAll_Parent',
                CT_PE__Job_Parameters__c = 'testGroup',
                CT_PE__Frequency_Minutes__c = 100,
                CT_PE__Active__c = true
        ));
        insert sbjList;

        Test.startTest();
        BatchApex_AggregateAll_Parent objAggregateChangedJob = new BatchApex_AggregateAll_Parent();
        objAggregateChangedJob.SystemBatchJobName = 'Aggregate - Account - Total Influenced 2';
        Database.executeBatch(objAggregateChangedJob);

        Test.stopTest();
        Account updatedAccount = [SELECT Description, Website FROM Account Where Id =: objAccount.id];
        System.assertEquals('10.00', updatedAccount.Description);
    }
}