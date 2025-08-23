@IsTest
public class TEST_BatchApex_TransactionLoading_Job {
    private static void setDataSetup(){
        
        //Platform 
        Account ubs = new Account(Name='UBS Wealth Management');
        ubs.RecordTypeId = getCKARecordTypeID();
        insert ubs;
        
        Account MorganStanley = new Account(Name='Morgan Stanley Wealth Management');
        MorganStanley.RecordTypeId = getCKARecordTypeID();
        insert MorganStanley;
        
        Account BAML = new Account(Name='Merrill Wealth Management and Bank of America Private Bank');
        BAML.RecordTypeId = getCKARecordTypeID();
        insert BAML;
        
        //Funds
        CT_PE__Fund__c KREST = new CT_PE__Fund__c(Name ='KKR Real Estate Select Trust');
        insert KREST;
        
        CT_PE__Fund__c KCOP = new CT_PE__Fund__c(Name ='KKR Credit Opportunities Portfolio');
        insert KCOP; 
        
        CT_PE__Fund__c globalImpactII = new CT_PE__Fund__c(Name ='Global Impact II');
        insert globalImpactII;
        
        //Contacts
        Contact FAContact1 = new Contact();        
        FAContact1.FirstName='UBS1 Test Contact First';
        FAContact1.LastName='UBS1 Test Contact Last';
        FAContact1.CT_PE__Nickname__c='UBS1 Test Class Contact';
        FAContact1.RecordTypeId = getFAContactRecordTypeID();      
        FAContact1.Portal_Email__c='UBS1IFTest@iftestthisiatest.com';
        FAContact1.AccountId =ubs.id;
        insert FAContact1;
        
        Contact FAContact2 = new Contact();        
        FAContact2.FirstName='UBS2 Test Contact First';
        FAContact2.LastName='UBS2 Test Contact Last';
        FAContact2.CT_PE__Nickname__c='UBS2 Test Class Contact';
        FAContact2.RecordTypeId = getFAContactRecordTypeID();      
        FAContact2.Portal_Email__c='UBS2IFTest@iftestthisiatest.com';
        FAContact2.AccountId =ubs.Id;
        FAContact2.Email ='UBS2IFTest@iftestthisiatest.com';
        insert FAContact2;
        
        Contact FAContact3 = new Contact();        
        FAContact3.FirstName='UBS3 Test Contact First';
        FAContact3.LastName='UBS3 Test Contact Last';
        FAContact3.CT_PE__Nickname__c='UBS3 Test Class Contact';
        FAContact3.RecordTypeId = getFAContactRecordTypeID();      
        FAContact3.Portal_Email__c='UBS3IFTest@iftestthisiatest.com';
        FAContact3.AccountId =ubs.Id;
        insert FAContact3;
        
        //Bulk Actions        
        Bulk_Action__c bulkAction1 = new Bulk_Action__c();
        bulkAction1.RecordTypeId = getTransactionLoadingRecordTypeID();
        bulkAction1.Status__c = 'Submitted';
        bulkAction1.As_of_Date__c =System.today();
        bulkAction1.Platform__c = ubs.Id;
        bulkAction1.Fund__c = KREST.Id;
        bulkAction1.Transaction_Type__c = 'Books';
        insert bulkAction1;
        
        
        Bulk_Action__c bulkAction2 = new Bulk_Action__c();
        bulkAction2.RecordTypeId = getTransactionLoadingRecordTypeID();
        bulkAction2.Status__c = 'Submitted';
        bulkAction2.As_of_Date__c =System.today();
        bulkAction2.Platform__c = MorganStanley.Id;
        bulkAction2.Fund__c = globalImpactII.Id;
        bulkAction2.Transaction_Type__c = 'Trades';
        insert bulkAction2;
        
        Bulk_Action__c bulkAction3 = new Bulk_Action__c();
        bulkAction3.RecordTypeId = getTransactionLoadingRecordTypeID();
        bulkAction3.Status__c = 'Submitted';
        bulkAction3.As_of_Date__c =System.today();
        bulkAction3.Platform__c = BAML.Id;
        bulkAction3.Fund__c = KCOP.Id;
        bulkAction3.Transaction_Type__c = 'Books';
        insert bulkAction3;
        
        
        
        //Bulk Action Trades Upload Items
        List<Bulk_Action_Books_Out_Upload_Item__c> BABOUTList = new List<Bulk_Action_Books_Out_Upload_Item__c>();
        for(Integer i = 0 ; i < 300; i++){
            Bulk_Action_Books_Out_Upload_Item__c BABOUI1 = new Bulk_Action_Books_Out_Upload_Item__c();
            BABOUI1.FA_Email__c = FAContact1.Name + '0' + i + '@test.com';
            BABOUI1.Advisor__c = FAContact1.Id;
            BABOUI1.Amount__c = 200002;
            BABOUI1.Bulk_Action__c = bulkAction1.Id;
            BABOUI1.Books_In_Running_Total__c = 10000;
            BABOUTList.add(BABOUI1);
        }
        insert BABOUTList;      
        
        Bulk_Action_Books_Out_Upload_Item__c BABOUI1 = new Bulk_Action_Books_Out_Upload_Item__c();
        BABOUI1.FA_Email__c = FAContact2.Email;
        //BABOUI1.Advisor__c = FAContact2.Id;
        BABOUI1.Amount__c = 200001;
        BABOUI1.Bulk_Action__c = bulkAction1.Id;
        BABOUI1.Books_In_Running_Total__c = 10000;
        insert BABOUI1;  
        
    
        //Bulk Action Trades Upload Items
        List<Bulk_Action_Trades_Upload_Item__c> BATUI1List = new List<Bulk_Action_Trades_Upload_Item__c>();
        for(Integer i = 0 ; i < 300; i++){
            Bulk_Action_Trades_Upload_Item__c BATUI1 = new Bulk_Action_Trades_Upload_Item__c();
            BATUI1.FA_Email__c = '';
            //BATUI1.Credit_RM__c = 'UBS2IFTest' + i + '@iftestthisiatest.com';
            BATUI1.Number_of_Commitments__c = 40;
            BATUI1.Created__c = false;
            BATUI1.Amount__c = 100000;
            BATUI1.Bulk_Action__c = bulkAction2.Id;
            BATUI1List.add(BATUI1);
        }
        insert BATUI1List;   
        
        Bulk_Action_Trades_Upload_Item__c BATUI2 = new Bulk_Action_Trades_Upload_Item__c();
        BATUI2.FA_Email__c = FAContact2.Name + '00@test.com';
        BATUI2.Credit_RM__c = FAContact2.id;
        BATUI2.Advisor__c = FAContact2.Id;
        BATUI2.Created__c = false;
        BATUI2.Number_of_Commitments__c = 80;
        BATUI2.Amount__c = 200003;
        BATUI2.Bulk_Action__c = bulkAction2.Id;
        BATUI2.Company_Platform__c = ubs.id;
        BATUI2.Fund_Product__c = KREST.id;
        BATUI2.Trade_Date__c = Date.valueOf('2023-12-12');
        BATUI2.SystemGenerated_Trade_Date__c = Date.valueOf('2023-12-12');
        BATUI2.Trade_Type__c = 'Sale';
        insert BATUI2;
        
        Bulk_Action_Trades_Upload_Item__c BATUI3 = new Bulk_Action_Trades_Upload_Item__c();
        BATUI3.FA_Email__c = '';
        BATUI3.Credit_RM__c = FAContact1.Id;
        BATUI3.Created__c = false;
        BATUI3.Advisor__c = FAContact1.Id;
        BATUI3.Number_of_Commitments__c = 120;
        BATUI3.Amount__c = 300000;
        BATUI3.Bulk_Action__c = bulkAction2.Id;
        insert BATUI3;
        
        Books_Out__c bookOutObj = new Books_Out__c(
            Advisor__c = FAContact1.Id,
            Amount__c = 1000,
            Bulk_Action__c = BATUI3.id,
            Company__c = BAML.Id,
            Date__c = System.today().addDays(-20),
            Product__c = KCOP.Id
        );
        
    }
    
    private static string getCKARecordTypeID(){
        return [SELECT Id FROM RecordType WHERE sObjectType = 'Account' AND Name = 'CKA' LIMIT 1].Id;        
    }
    
    private static string getTransactionLoadingRecordTypeID(){
        return [SELECT Id FROM RecordType WHERE sObjectType = 'Bulk_Action__c' AND Name = 'Transaction Loading' LIMIT 1].Id;        
    }
    
    private static string getFAContactRecordTypeID(){
        return [SELECT Id FROM RecordType WHERE sObjectType = 'Contact' AND Name = 'FA Contact' LIMIT 1].Id;        
    }
    
    @isTest
    public static void testJob() {
        
        setDataSetup();
        
        CT_PE__System_Batch_Job__c objSystemJob = new CT_PE__System_Batch_Job__c(
            Name = 'Bulk Action - Books Out And Trades',
            CT_PE__Active__c = true,
            CT_PE__Apex_Class__c = 'BatchApex_TransactionLoading_Job',
            CT_PE__Frequency_Minutes__c = 10
        );
        
        Test.startTest();
        
        BatchApex_TransactionLoading_Job batchJob = new BatchApex_TransactionLoading_Job();
        batchJob.setTestUserEmail('test@test.com');
        batchJob.SystemBatchJobName = 'Bulk Action - Books Out And Trades';
        Database.executeBatch(batchJob);
        
        Test.stopTest();
        
        List<Bulk_Action_Books_Out_Upload_Item__c> updatedItems = [SELECT Id,Created__c FROM Bulk_Action_Books_Out_Upload_Item__c];
        System.assertEquals(301, updatedItems.size());
    }
  /*  
    @isTest
    public static void testJob_2() {
        BatchApex_TransactionLoading_Job batch = new BatchApex_TransactionLoading_Job();
        
        Test.startTest();
        
        Database.QueryLocator queryLocator = batch.start(null);
        System.assertNotEquals(null, queryLocator);
        
        Test.stopTest();
    } */
    
    @isTest
    public static void testJob_3() {
        
        setDataSetup();
        
        CT_PE__System_Batch_Job__c objSystemJob = new CT_PE__System_Batch_Job__c(
            Name = 'Bulk Action - Books Out And Trades',
            CT_PE__Active__c = true,
            CT_PE__Apex_Class__c = 'BatchApex_TransactionLoading_Job',
            CT_PE__Frequency_Minutes__c = 10
        );
            
        Bulk_Action_Trades_Upload_Item__c BATUI3 = new Bulk_Action_Trades_Upload_Item__c();
        BATUI3.FA_Email__c = '';
        BATUI3.Credit_RM__c = '';
        BATUI3.Advisor__c = [SELECT Id FROM Contact LIMIT 1].Id;
        BATUI3.Number_of_Commitments__c = 120;
        BATUI3.Amount__c = 300000;
        BATUI3.Bulk_Action__c = [SELECT Id FROM Bulk_Action__c LIMIT 1].Id;
        BATUI3.Created__c = false;
        BATUI3.Comment__c = 'No Advisor Contact could be found please revisit the sheet or create corresponding Contact';
        BATUI3.Credit_RM__c = [SELECT Id FROM Contact LIMIT 1].Id;
        insert BATUI3;
        
        Test.startTest();
        
        BatchApex_TransactionLoading_Job batchJob = new BatchApex_TransactionLoading_Job();
        batchJob.setTestUserEmail('test@test.com');
        batchJob.SystemBatchJobName = 'Bulk Action - Books Out And Trades';
        
        Database.executeBatch(batchJob);
        
        Test.stopTest();
        
        //List<Bulk_Action_Books_Out_Upload_Item__c> updatedItems = [SELECT Id,Created__c FROM Bulk_Action_Books_Out_Upload_Item__c ];
        //System.assertEquals(301, updatedItems.size());
    }
    
   
        
}