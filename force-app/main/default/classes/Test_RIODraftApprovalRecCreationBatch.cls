@IsTest
private class Test_RIODraftApprovalRecCreationBatch {
    @TestSetup
    private static void DataSetUp(){
        List<Account> lstOfAccounts = new List<Account>();
        Account objAccount = new Account(Name='KKR', CKA_ID__c='1');
        lstOfAccounts.add(objAccount);
        insert lstOfAccounts;
        
        List<Contact> lstOfContacts = new List<Contact>();
        Id contRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId();
        Contact contObj1 = new Contact(FirstName='Test', LastName='Contact 1', AccountId=objAccount.Id, Deleted__c=false, Archived__c=false,recordTypeId = contRecordTypeId);
        lstOfContacts.add(contObj1);
        Contact contObj2 = new Contact(FirstName='Test', LastName='Contact 2', AccountId=objAccount.Id, Deleted__c=false, Archived__c=false,recordTypeId = contRecordTypeId);
        lstOfContacts.add(contObj2);
        insert lstOfContacts;
        
        List<CT_PE__Account_Vehicle__c> lstOfInvestors = new List<CT_PE__Account_Vehicle__c>();
        CT_PE__Account_Vehicle__c objInvestor1 = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=objAccount.Id, IRIS_ID__c='1');
        CT_PE__Account_Vehicle__c objInvestor2 = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=objAccount.Id, IRIS_ID__c='2');
        lstOfInvestors.add(objInvestor1);
        lstOfInvestors.add(objInvestor2);
        insert lstOfInvestors;
       
        CT_PE__Fund__c fundProduct = new CT_PE__Fund__c(Name = 'Global Impact II'); 
        insert fundProduct;
        
        List<CT_PE__Fund_Vehicle__c> lstOfFunds = new List<CT_PE__Fund_Vehicle__c>();
        CT_PE__Fund_Vehicle__c newFund = new CT_PE__Fund_Vehicle__c(Name='KKR Global Impact Fund II SCSp',CT_PE__Fund__c=fundProduct.id);
        lstOfFunds.add(newFund);
        insert lstOfFunds;
        
        List<CT_PE__Finaccount__c> lstOfInvestments = new List<CT_PE__Finaccount__c>();
        CT_PE__Finaccount__c invesmentObj1 = new CT_PE__Finaccount__c();
        invesmentObj1.CT_PE__Account_Vehicle__c = objInvestor1.Id;
        invesmentObj1.CT_PE__Fund_Vehicle__c = newFund.Id;
        invesmentObj1.CT_PE__Account__c = objInvestor1.CT_PE__Account__c;
        lstOfInvestments.add(invesmentObj1);
        insert lstOfInvestments;
       
        List<CT_PE__Permission_Type__c> lstOfPermsType = new List<CT_PE__Permission_Type__c>();
        CT_PE__Permission_Type__c permissionType = new CT_PE__Permission_Type__c(Name='Other',Type__c='Document',Migration_Id__c='20051');
        lstOfPermsType.add(permissionType);
        CT_PE__Permission_Type__c permissionType1 = new CT_PE__Permission_Type__c(Name='Mailing',Type__c='Mailing',Migration_Id__c='2002');
        lstOfPermsType.add(permissionType1);
        insert lstOfPermsType;

        LPAC_Membership__c memberShip = new LPAC_Membership__c();
        memberShip.Name = 'Testing';
        memberShip.Contact__c =contObj1.id;
        insert memberShip;

        List<CT_PE__Permission__c> lstOfPEPerms = new List<CT_PE__Permission__c>();
        CT_PE__Permission__c permissionObj = new CT_PE__Permission__c();
        permissionObj.CT_PE__Contact__c = contObj1.Id;
        permissionObj.CT_PE__Account_Vehicle__c = objInvestor1.id;
        permissionObj.CT_PE__Investment__c = invesmentObj1.id;
        permissionObj.CT_PE_Fund_Vehicle__c=newFund.Id;
        permissionObj.Internal_Permission__c = false;
        permissionObj.CT_PE__Status__c = 'Draft';
        permissionObj.CT_PE__Permission_Type__c= permissionType.Id;
        lstOfPEPerms.add(permissionObj);
        
        CT_PE__Permission__c permissionObj1 = new CT_PE__Permission__c();
        permissionObj1.CT_PE__Contact__c = contObj1.Id;
        permissionObj1.CT_PE__Account__c=objAccount.Id;
        permissionObj1.CT_PE__Account_Vehicle__c = objInvestor1.id;
        permissionObj1.CT_PE_Fund_Vehicle__c=newFund.Id;
        permissionObj1.CT_PE__Investment__c = invesmentObj1.id;
        permissionObj1.LPAC_Membership__c = memberShip.Id;
        permissionObj1.Internal_Permission__c = false;
        permissionObj1.CT_PE__Status__c = 'Draft';
        permissionObj1.CT_PE__Permission_Type__c= permissionType1.Id;
        lstOfPEPerms.add(permissionObj1);

        CT_PE__Permission__c permissionObj2 = new CT_PE__Permission__c();
        permissionObj2.CT_PE__Contact__c = contObj1.Id;
        permissionObj2.CT_PE__Account_Vehicle__c = objInvestor1.id;
        permissionObj2.Internal_Permission__c = true;
        permissionObj2.CT_PE__Status__c = 'Draft';
        permissionObj2.CT_PE__Permission_Type__c= permissionType1.Id;
        lstOfPEPerms.add(permissionObj2);
        insert lstOfPEPerms;

    }
    @IsTest
    private static void Test_batchStartMethod() {
        Test.startTest();
        List<CT_PE__Permission__c> lstOfPermissions = new List<CT_PE__Permission__c>();
        for(CT_PE__Permission__c permissionObj:[SELECT Id,CT_PE__Contact__c,CT_PE__Status__c,CT_PE__Account_Vehicle__c,CT_PE_Fund_Vehicle__c,
        CT_PE__Permission_Type__c,Internal_Permission__c from CT_PE__Permission__c where Internal_Permission__c = false]){
            lstOfPermissions.add(permissionObj);
        }
        RIODraftApprovalRecCreationBatch approvalBatch = new RIODraftApprovalRecCreationBatch();
        Database.executeBatch(approvalBatch);
        Test.stopTest();
        System.assert(lstOfPermissions != null);
    }
    @IsTest
    private static void Test_batchStartMethod1() {
        Test.startTest();
        List<CT_PE__Permission__c> lstOfPermissions = new List<CT_PE__Permission__c>();
        for(CT_PE__Permission__c permissionObj:[SELECT Id,CT_PE__Contact__c,CT_PE__Status__c,CT_PE__Account_Vehicle__c,CT_PE_Fund_Vehicle__c,
        CT_PE__Permission_Type__c,Internal_Permission__c from CT_PE__Permission__c where Internal_Permission__c = true ]){
            lstOfPermissions.add(permissionObj);
        }
        RIODraftApprovalRecCreationBatch approvalBatch = new RIODraftApprovalRecCreationBatch();
        Database.executeBatch(approvalBatch);
        Test.stopTest();
        System.assert(lstOfPermissions != null);
    }
}