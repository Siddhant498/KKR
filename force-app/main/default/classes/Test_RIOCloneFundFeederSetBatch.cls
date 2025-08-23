@isTest
private class Test_RIOCloneFundFeederSetBatch {
    @TestSetup
    public static void DataSetUp(){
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
        
        CT_PE__Fund__c fundProduct = new CT_PE__Fund__c(Name = 'Global Impact II',Structured_Product__c = true); 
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
        
        Underlined_Fund_Investor_relation__c fundInvestor = new Underlined_Fund_Investor_relation__c();
        fundInvestor.Fund__c =newFund.Id;
        fundInvestor.Investor__c = objInvestor1.Id;
        fundInvestor.Status__c = 'Completed for Create permissions';
        insert fundInvestor;
        
        List<CT_PE__Permission_Type__c> lstOfPermsType = new List<CT_PE__Permission_Type__c>();
        CT_PE__Permission_Type__c permissionType = new CT_PE__Permission_Type__c(Name='Other',Type__c='Document',Migration_Id__c='2001');
        lstOfPermsType.add(permissionType);
        CT_PE__Permission_Type__c permissionType1 = new CT_PE__Permission_Type__c(Name='Mailing',Type__c='Mailing',Migration_Id__c='2002');
        lstOfPermsType.add(permissionType1);
        insert lstOfPermsType;

        List<CT_PE__Permission__c> lstOfPEPerms = new List<CT_PE__Permission__c>();
        CT_PE__Permission__c permissionObj = new CT_PE__Permission__c();
        permissionObj.CT_PE__Contact__c = contObj1.Id;
        permissionObj.CT_PE__Account_Vehicle__c = objInvestor1.id;
        permissionObj.CT_PE__Investment__c = invesmentObj1.id;
        permissionObj.CT_PE_Fund_Vehicle__c=newFund.Id;
      //  permissionObj.Internal_Permission__c = false;
      //  permissionObj.CT_PE__Status__c = 'Draft';
        permissionObj.CT_PE__Permission_Type__c= permissionType.Id;
        lstOfPEPerms.add(permissionObj);
        
        CT_PE__Permission__c permissionObj1 = new CT_PE__Permission__c();
        permissionObj1.CT_PE__Contact__c = contObj1.Id;
        permissionObj1.CT_PE__Account_Vehicle__c = objInvestor2.id;
        permissionObj1.CT_PE_Fund_Vehicle__c=newFund.Id;
  //      permissionObj1.Internal_Permission__c = false;
      //  permissionObj1.CT_PE__Status__c = 'Draft';
        permissionObj1.CT_PE__Permission_Type__c= permissionType1.Id;
        lstOfPEPerms.add(permissionObj1);

        CT_PE__Permission__c permissionObj2 = new CT_PE__Permission__c();
        permissionObj2.CT_PE__Contact__c = contObj1.Id;
        permissionObj2.CT_PE__Account_Vehicle__c = objInvestor1.id;
       // permissionObj2.Internal_Permission__c = true;
     //   permissionObj2.CT_PE__Status__c = 'Draft';
        permissionObj2.CT_PE__Permission_Type__c= permissionType1.Id;
        lstOfPEPerms.add(permissionObj2);
        insert lstOfPEPerms;
        
        List<RIO_Permission_Action__c> lstOfActions = new List<RIO_Permission_Action__c>();
        RIO_Permission_Action__c action = new RIO_Permission_Action__c();
        action.Name = 'Test';
        action.Status__c = 'Submitted';
        action.Type__c = 'Permission';
        action.FundInvestorPair__c = newFund.Id+'-'+objInvestor1.id;
        action.Filter_Criteria__c = 'CT_PE__Status__c = \'Active\'';
        //lstOfActions.add(action);

        RIO_Permission_Action__c action1 = new RIO_Permission_Action__c();
        action1.Name = 'Test';
        action1.Status__c = 'Submitted';
        action1.Type__c = 'Permission';
        action1.FundInvestorPair__c = newFund.Id+'-'+objInvestor2.id;
        action1.Filter_Criteria__c = 'CT_PE__Status__c = \'Active\'';
        lstOfActions.add(action1);
        
        RIO_Permission_Action__c action2 = new RIO_Permission_Action__c();
        action2.Name = 'RIO Permission Action for structured Product';
        action2.Status__c = 'Completed';
        action2.Type__c = 'Permission';
        action2.FundInvestorPair__c = newFund.Id+'-'+objInvestor2.id;
        action2.Filter_Criteria__c = 'CT_PE__Status__c = \'Active\'';
        lstOfActions.add(action2);//testing
        
        insert lstOfActions;
        
        Id structureRecTypeId = Schema.SObjectType.RIO_Permission_Action_Item__c.getRecordTypeInfosByName().get('Structured Product').getRecordTypeId();
        List<RIO_Permission_Action_Item__c> lstOfPermActions = new List<RIO_Permission_Action_Item__c>();
        RIO_Permission_Action_Item__c actionItem = new RIO_Permission_Action_Item__c();
        actionItem.RIO_Permission_Action__c = action1.Id;
        actionItem.Completed__c = true;
        actionItem.Type__c = 'Delete';
        actionItem.Source_Field__c = 'CT_PE__Contact__c';
        actionItem.Source_Value__c = contObj1.Id;
        actionItem.Contact_Ids__c = contObj1.Id;
        actionItem.Fund_Id_s__c = newFund.Id;
        actionItem.RecordTypeId = structureRecTypeId;
        lstOfPermActions.add(actionItem);
        
        RIO_Permission_Action_Item__c actionItem1 = new RIO_Permission_Action_Item__c();
        actionItem1.RIO_Permission_Action__c = action1.Id;
        actionItem1.Completed__c = true;
        actionItem1.Type__c = 'Delete';
        actionItem1.Source_Field__c = 'CT_PE__Contact__c';
        actionItem1.Source_Value__c = contObj1.Id;
        actionItem1.Contact_Ids__c = contObj1.Id;
        actionItem1.RecordTypeId = structureRecTypeId;
        lstOfPermActions.add(actionItem1);
        insert lstOfPermActions;

    }
    @IsTest
    private static void Test_batchStartMethod() {
        Test.startTest();
        List<CT_PE__Permission__c> lstOfPermissions = new List<CT_PE__Permission__c>();
        for(CT_PE__Permission__c permissionObj:[SELECT Id,CT_PE__Contact__c,CT_PE__Status__c,CT_PE__Account_Vehicle__c,CT_PE_Fund_Vehicle__c,
        CT_PE__Permission_Type__c from CT_PE__Permission__c]){
            lstOfPermissions.add(permissionObj);
        }
        RIOCloneFundFeederSetBatch PermBatch = new RIOCloneFundFeederSetBatch();
        Database.executeBatch(PermBatch);
        Test.stopTest();
          
    }
        
}