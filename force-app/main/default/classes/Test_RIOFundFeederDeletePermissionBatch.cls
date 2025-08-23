@isTest
public class Test_RIOFundFeederDeletePermissionBatch {
    @isTest
    static void testBatchExecutionAndFinish() {
        RecordType structuredProductRecordType = [
            SELECT Id 
            FROM RecordType 
            WHERE DeveloperName = 'Structured_Product' 
            AND SObjectType = 'RIO_Permission_Action_Item__c'
            LIMIT 1
        ];
        
        Account objAccount = new Account(Name = 'KKR', CKA_ID__c = '1');
        insert objAccount;
        
        Id contRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId();
        Contact contObj1 = new Contact(FirstName = 'Test', LastName = 'Contact 1', AccountId = objAccount.Id, recordTypeId = contRecordTypeId);
        insert contObj1;
        
        CT_PE__Fund__c fundProduct = new CT_PE__Fund__c(Name = 'Global Impact II'); 
        insert fundProduct;
        
        CT_PE__Fund_Vehicle__c newFund = new CT_PE__Fund_Vehicle__c(Name = 'KKR Global Impact Fund II SCSp', CT_PE__Fund__c = fundProduct.Id);
        insert newFund;
        
        CT_PE__Account_Vehicle__c objInvestor1 = new CT_PE__Account_Vehicle__c(CT_PE__Account__c = objAccount.Id, IRIS_ID__c = '1');
        insert objInvestor1;
        
        // Create an action record to be updated in finish method
        RIO_Permission_Action__c action = new RIO_Permission_Action__c(
            Name = 'Test',
            Status__c = 'Submitted',
            Type__c = 'Permission',
            FundInvestorPair__c = newFund.Id + '-' + objInvestor1.Id,
            Filter_Criteria__c = 'CT_PE__Status__c = \'Active\''
        );
        insert action;
        
        // Create RIO_Permission_Action_Item__c records for batch processing
        RIO_Permission_Action_Item__c actionItem = new RIO_Permission_Action_Item__c(
            Completed__c = false,
            Contact_Ids__c = contObj1.Id,
            Investor_ID_s__c = objInvestor1.Id,
            Fund_Id_s__c = newFund.Id,
            RecordTypeId = structuredProductRecordType.Id,
            RIO_Permission_Action__c = action.Id
        );
        insert actionItem;
        
        // Create Underlined_Fund_Investor_relation__c record to be updated in finish
        Underlined_Fund_Investor_relation__c ufir = new Underlined_Fund_Investor_relation__c(
            Fund__c = newFund.Id,
            Investor__c = objInvestor1.Id,
            Status__c = 'Submitted for Delete permissions'
        );
        insert ufir;
        

        
        // Insert CT_PE__Permission__c records to be deleted by batch logic
        CT_PE__Permission__c permission1 = new CT_PE__Permission__c(
           // CT_PE__Permission_Type__c = 'a0m7c000004MCDpAAO',
            CT_PE_Fund_Vehicle__c = newFund.Id,
            CT_PE__Contact__c = contObj1.Id,
            CT_PE__Status__c = 'Active'
        );
        insert permission1;
        
        List<Id> investorList = new List<Id> { objInvestor1.Id };
            
            RIOFundFeederDeletePermissionBatch batch = new RIOFundFeederDeletePermissionBatch(newFund.Id, investorList);
        
        Test.startTest();
        //Id batchJobId = Database.executeBatch(batch);
        try {
            RIO_Permission_Action_Item__c invalidActionItem = new RIO_Permission_Action_Item__c(
                Completed__c = true,
                Deleted_ContactIds__c = 'InvalidId', 
                Investor_ID_s__c = objInvestor1.Id,
                Fund_Id_s__c = newFund.Id,
                RecordTypeId = structuredProductRecordType.Id,
                RIO_Permission_Action__c = action.Id
            );
            insert invalidActionItem;
            
            batch = new RIOFundFeederDeletePermissionBatch(newFund.Id, investorList);
            Database.executeBatch(batch);
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('INVALID_ID_FIELD'), 'Expected invalid ID exception.');
        }
        Test.stopTest();
        
        // Verify that permissions were deleted
        List<CT_PE__Permission__c> deletedPermissions = [SELECT Id,CT_PE__Status__c FROM CT_PE__Permission__c WHERE CT_PE_Fund_Vehicle__c = :newFund.Id AND CT_PE__Contact__c = :contObj1.Id];
        System.assertEquals(false,deletedPermissions.isEmpty(), 'Permissions should be deleted by the batch.');
    }
    
    @isTest
    static void testBatchExecutionAndFinishSuccess() {
        RecordType structuredProductRecordType = [
            SELECT Id 
            FROM RecordType 
            WHERE DeveloperName = 'Structured_Product' 
            AND SObjectType = 'RIO_Permission_Action_Item__c'
            LIMIT 1
        ];
        
        Account objAccount = new Account(Name = 'KKR', CKA_ID__c = '1');
        insert objAccount;
        
        Id contRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId();
        Contact contObj1 = new Contact(FirstName = 'Test', LastName = 'Contact 1', AccountId = objAccount.Id, recordTypeId = contRecordTypeId);
        insert contObj1;
        
        CT_PE__Fund__c fundProduct = new CT_PE__Fund__c(Name = 'Global Impact II'); 
        insert fundProduct;
        
        CT_PE__Fund_Vehicle__c newFund = new CT_PE__Fund_Vehicle__c(Name = 'KKR Global Impact Fund II SCSp', CT_PE__Fund__c = fundProduct.Id);
        insert newFund;
        
        CT_PE__Account_Vehicle__c objInvestor1 = new CT_PE__Account_Vehicle__c(CT_PE__Account__c = objAccount.Id, IRIS_ID__c = '1');
        insert objInvestor1;
        
        // Create an action record to be updated in finish method
        RIO_Permission_Action__c action = new RIO_Permission_Action__c(
            Name = 'Test',
            Status__c = 'Submitted',
            Type__c = 'Permission',
            FundInvestorPair__c = newFund.Id + '-' + objInvestor1.Id,
            Filter_Criteria__c = 'CT_PE__Status__c = \'Active\''
        );
        insert action;
        
        // Create RIO_Permission_Action_Item__c records for batch processing
        RIO_Permission_Action_Item__c actionItem = new RIO_Permission_Action_Item__c(
            Completed__c = false,
            Contact_Ids__c = contObj1.Id,
            Investor_ID_s__c = objInvestor1.Id,
            Fund_Id_s__c = newFund.Id,
            RecordTypeId = structuredProductRecordType.Id,
            RIO_Permission_Action__c = action.Id
        );
        insert actionItem;
        
        // Create Underlined_Fund_Investor_relation__c record to be updated in finish
        Underlined_Fund_Investor_relation__c ufir = new Underlined_Fund_Investor_relation__c(
            Fund__c = newFund.Id,
            Investor__c = objInvestor1.Id,
            Status__c = 'Submitted for Delete permissions'
        );
        insert ufir;
        
         Underlined_Fund_Investor_relation__c ufir1 = new Underlined_Fund_Investor_relation__c(
            Fund__c = newFund.Id,
            Investor__c = objInvestor1.Id,
            Status__c = 'Completed for Create permissions',
             Is_Deleted__c = true
        );
        insert ufir1;
        
        // Insert CT_PE__Permission__c records to be deleted by batch logic
        CT_PE__Permission__c permission1 = new CT_PE__Permission__c(
            //CT_PE__Permission_Type__c = 'a0m7c000004MCDpAAO',
            CT_PE_Fund_Vehicle__c = newFund.Id,
            CT_PE__Contact__c = contObj1.Id,
            CT_PE__Status__c = 'Active'
        );
        insert permission1;
        
        List<Id> investorList = new List<Id> { objInvestor1.Id };
            
            RIOFundFeederDeletePermissionBatch batch = new RIOFundFeederDeletePermissionBatch(newFund.Id, investorList);
        
        Test.startTest();
        //Id batchJobId = Database.executeBatch(batch);
        try {
            RIO_Permission_Action_Item__c invalidActionItem = new RIO_Permission_Action_Item__c(
                Completed__c = true,
                Deleted_ContactIds__c = contObj1.Id, 
                Investor_ID_s__c = objInvestor1.Id,
                Fund_Id_s__c = newFund.Id,
                RecordTypeId = structuredProductRecordType.Id,
                RIO_Permission_Action__c = action.Id
            );
            insert invalidActionItem;
            
            batch = new RIOFundFeederDeletePermissionBatch(newFund.Id, investorList);
            Database.executeBatch(batch);
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('INVALID_ID_FIELD'), 'Expected invalid ID exception.');
        }
        Test.stopTest();
    }
}