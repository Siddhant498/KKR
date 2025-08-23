@isTest
private class RIO_PermissionUpdateBatchTest {
    
    @isTest
    static void testBatchExecution() {
        // Create test data
         List<Account> lstOfAccounts = new List<Account>();
        Account objAccount = new Account(Name='KKR', CKA_ID__c='1');
        lstOfAccounts.add(objAccount);
        insert lstOfAccounts;
        
        List<CT_PE__Fund__c> lstOfPEFunds = new List<CT_PE__Fund__c>();
        CT_PE__Fund__c objFundProduct = new CT_PE__Fund__c(Name='Test Fund Product1');
        lstOfPEFunds.add(objFundProduct);
        insert lstOfPEFunds;

        List<CT_PE__Account_Vehicle__c> objInvestorList = new List<CT_PE__Account_Vehicle__c>();
        CT_PE__Account_Vehicle__c objInvestor1 = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=objAccount.Id, IRIS_ID__c='1');
        CT_PE__Account_Vehicle__c objInvestor2 = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=objAccount.Id, IRIS_ID__c='2');
        objInvestorList.add(objInvestor1);
        objInvestorList.add(objInvestor2);
        insert objInvestorList;
        
        List<CT_PE__Fund_Vehicle__c> lstOfFvs = new List<CT_PE__Fund_Vehicle__c>();
        CT_PE__Fund_Vehicle__c newFund = new CT_PE__Fund_Vehicle__c();
        newFund.Appian_ID__c = '2137934';
        newFund.PCMS_ID__c = '1231235';
        newFund.Name = 'Test Fund 123';
        newFund.CT_PE__Short_Name__c = 'Short Name';
        newFund.Vehicle_Type__c = 'Main Vehicle';
        newFund.AKA_Name_s__c = 'Aka name';
        newFund.CPG_ID__c = '1237342';
        newFund.Commitment_Currency__c = 'USD';
        newFund.Is_Active__c = true;
        lstOfFvs.add(newFund);
     
        CT_PE__Fund_Vehicle__c newFund1 = new CT_PE__Fund_Vehicle__c();
        newFund1.Appian_ID__c = '21317934';
        newFund1.PCMS_ID__c = '12312315';
        newFund1.Name = 'Test Fund 1231';
        newFund1.CT_PE__Short_Name__c = 'Short Name';
        newFund1.Vehicle_Type__c = 'Main Vehicle';
        newFund1.AKA_Name_s__c = 'Aka name';
        newFund1.CPG_ID__c = '123734255';
        newFund1.Commitment_Currency__c = 'USD';
        newFund1.Is_Active__c = true;
        lstOfFvs.add(newFund1);
         
        CT_PE__Fund_Vehicle__c newFund2 = new CT_PE__Fund_Vehicle__c();
        newFund2.Appian_ID__c = '21379334';
        newFund2.PCMS_ID__c = '12312335';
        newFund2.Name = 'Test Fund 1234';
        newFund2.CT_PE__Short_Name__c = 'Short Name';
        newFund2.Vehicle_Type__c = 'Main Vehicle';
        newFund2.AKA_Name_s__c = 'Aka name';
        newFund2.CPG_ID__c = '12373423';
        newFund2.Commitment_Currency__c = 'USD';
        newFund2.Is_Active__c = true;
        lstOfFvs.add(newFund2);
        insert lstOfFvs;
        
        List<Contact> lstOfContacts = new List<Contact>();
        Id contRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId();
        Contact objContact = new Contact(FirstName='Test', LastName='Contact 1', AccountId=objAccount.Id, Deleted__c=false, Archived__c=false,recordTypeId = contRecordTypeId);
        lstOfContacts.add(objContact);
        Contact objContactOne = new Contact(FirstName='Test', LastName='Contact 2', AccountId=objAccount.Id, Deleted__c=false, Archived__c=false,recordTypeId = contRecordTypeId);
        lstOfContacts.add(objContactOne);
        
        Contact objContact1 = new Contact(FirstName='Test', LastName='Contact 3', AccountId=objAccount.Id, Deleted__c=false, Archived__c=false,recordTypeId = contRecordTypeId);
        lstOfContacts.add(objContact1);
        
        Contact objContact2 = new Contact(FirstName='Test', LastName='Contact 4', AccountId=objAccount.Id, Deleted__c=false, Archived__c=false,recordTypeId = contRecordTypeId);
        lstOfContacts.add(objContact2);
        insert lstOfContacts;
        
        List<CT_PE__Permission_Type__c> lstOfPermsType = new List<CT_PE__Permission_Type__c>();
        CT_PE__Permission_Type__c permissionType = new CT_PE__Permission_Type__c(Name='Other',Type__c='Document');
        lstOfPermsType.add(permissionType);
        CT_PE__Permission_Type__c permissionType1 = new CT_PE__Permission_Type__c(Name='Underlined Fund/Investor',Type__c='Structured Set');
        lstOfPermsType.add(permissionType1);
        insert lstOfPermsType;

        List<CT_PE__Permission__c> lstOfPEPerms = new List<CT_PE__Permission__c>();
        CT_PE__Permission__c permissionObj = new CT_PE__Permission__c();
        permissionObj.CT_PE__Account__c = objAccount.Id;
        permissionObj.CT_PE__Account_Vehicle__c = objInvestorList[0].id;
        permissionObj.CT_PE__Permission_Type__c = permissionType.Id;
        permissionObj.CT_PE__Alert_Status__c = 'Inactive';
        permissionObj.CT_PE__Status__c = 'Active';
        permissionObj.Alert_on_Mailing__c = false;
        permissionObj.CT_PE__Active__c= true;
        permissionObj.CT_PE__Contact__c = objContact1.Id;
        permissionObj.CT_PE_Fund_Vehicle__c=newFund2.Id;
        permissionObj.CT_PE__Investment__c = null;
        for(Integer i = 1; i <= 10; i++) {
            permissionObj.CreatedDate = Date.newInstance(2023, 1, 1); // Set the createddate in 2023
        }
        lstOfPEPerms.add(permissionObj);
        
        CT_PE__Permission__c permissionObj1 = new CT_PE__Permission__c();
        permissionObj1.CT_PE__Account__c = objAccount.Id;
        permissionObj.CT_PE__Account_Vehicle__c = objInvestor2.id;
        permissionObj1.CT_PE__Permission_Type__c = permissionType1.Id;
        permissionObj1.CT_PE__Alert_Status__c = 'Inactive';
        permissionObj1.CT_PE__Status__c = 'Active';
        permissionObj1.Alert_on_Mailing__c = false;
        permissionObj1.CT_PE__Active__c= true;
        permissionObj1.CT_PE__Contact__c = objContact1.Id;
        permissionObj1.CT_PE_Fund_Vehicle__c=newFund2.Id;
        permissionObj.CT_PE__Investment__c = null;
        for(Integer i = 1; i <= 10; i++) {
            permissionObj1.CreatedDate = Date.newInstance(2023, 1, 1); // Set the createddate in 2023
        }
        lstOfPEPerms.add(permissionObj1);
                                                                   
        CT_PE__Permission__c permissionObj2 = new CT_PE__Permission__c();
        permissionObj2.CT_PE__Account__c = objAccount.Id;
        permissionObj2.CT_PE__Permission_Type__c = permissionType1.Id;
        permissionObj2.CT_PE__Alert_Status__c = 'Inactive';
        permissionObj2.CT_PE__Status__c = 'Active';
        permissionObj2.Alert_on_Mailing__c = false;
        permissionObj2.CT_PE__Active__c= true;
        permissionObj2.CT_PE__Contact__c = objContact1.Id;
        permissionObj2.CT_PE_Fund_Vehicle__c=newFund1.Id;
        permissionObj.CT_PE__Investment__c = null;
        for(Integer i = 1; i <= 10; i++) {
            permissionObj2.CreatedDate = Date.newInstance(2023, 1, 1); // Set the createddate in 2023
        }
        lstOfPEPerms.add(permissionObj2);
        
        CT_PE__Permission__c permissionObj3 = new CT_PE__Permission__c();
        permissionObj3.CT_PE__Account__c = objAccount.Id;
        permissionObj3.CT_PE__Account_Vehicle__c = objInvestorList[0].id;
        permissionObj3.CT_PE__Permission_Type__c = permissionType.Id;
        permissionObj3.CT_PE__Alert_Status__c = 'Inactive';
        permissionObj3.CT_PE__Status__c = 'Active';
        permissionObj3.Alert_on_Mailing__c = false;
        permissionObj3.CT_PE__Active__c= true;
        permissionObj3.CT_PE__Contact__c = objContact1.Id;
        permissionObj3.CT_PE_Fund_Vehicle__c = newFund.Id;
        permissionObj.CT_PE__Investment__c = null;
        lstOfPEPerms.add(permissionObj3);
        insert lstOfPEPerms;
        
        // Create an instance of the batch class
        RIO_PermissionUpdateBatch batchClassInstance = new RIO_PermissionUpdateBatch();
        
        // Start the batch execution
        Test.startTest();
        Database.executeBatch(batchClassInstance);
        Test.stopTest();
        
      
        System.assertEquals(1, [SELECT count() FROM AsyncApexJob WHERE JobType = 'BatchApex' AND Status = 'Completed'], 'Batch job did not run successfully');
    }
}