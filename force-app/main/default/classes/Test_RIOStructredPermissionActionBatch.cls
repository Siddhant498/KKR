@IsTest
private class Test_RIOStructredPermissionActionBatch {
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
		CT_PE__Account_Vehicle__c objInvestor3 = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=objAccount.Id, IRIS_ID__c='3');
        lstOfInvestors.add(objInvestor1);
        lstOfInvestors.add(objInvestor2);
		lstOfInvestors.add(objInvestor3);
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
        
        CT_PE__Finaccount__c invesmentObj2 = new CT_PE__Finaccount__c();
        invesmentObj2.CT_PE__Account_Vehicle__c = objInvestor2.Id;
        invesmentObj2.CT_PE__Fund_Vehicle__c = newFund.Id;
        invesmentObj2.CT_PE__Account__c = objInvestor2.CT_PE__Account__c;
        lstOfInvestments.add(invesmentObj2);
        
        CT_PE__Finaccount__c invesmentObj3 = new CT_PE__Finaccount__c();
        invesmentObj3.CT_PE__Account_Vehicle__c = objInvestor3.Id;
        invesmentObj3.CT_PE__Fund_Vehicle__c = newFund.Id;
        invesmentObj3.CT_PE__Account__c = objInvestor3.CT_PE__Account__c;
        lstOfInvestments.add(invesmentObj3);
        insert lstOfInvestments;
       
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
        permissionObj.CT_PE_Fund_Vehicle__c=newFund.Id;
       // permissionObj.Internal_Permission__c = true;
     //   permissionObj.CT_PE__Status__c = 'Draft';
        permissionObj.CT_PE__Permission_Type__c= permissionType.Id;
        lstOfPEPerms.add(permissionObj);
        
        CT_PE__Permission__c permissionObj1 = new CT_PE__Permission__c();
        permissionObj1.CT_PE__Contact__c = contObj1.Id;
        permissionObj1.CT_PE__Account_Vehicle__c = objInvestor2.id;
        permissionObj1.CT_PE_Fund_Vehicle__c=newFund.Id;
      //  permissionObj1.Internal_Permission__c = true;
       // permissionObj1.CT_PE__Status__c = 'Draft';
        permissionObj1.CT_PE__Permission_Type__c= permissionType1.Id;
        lstOfPEPerms.add(permissionObj1);
        insert lstOfPEPerms;

        List<RIO_Permission_Action__c> lstOfActions = new List<RIO_Permission_Action__c>();
        RIO_Permission_Action__c action = new RIO_Permission_Action__c();
        action.Name = 'Test';
        action.Status__c = 'Submitted';
        action.Type__c = 'Permission';
        action.FundInvestorPair__c = newFund.Id+'-'+objInvestor1.id;
        action.Filter_Criteria__c = 'CT_PE__Status__c = \'Active\'';
        lstOfActions.add(action);

        RIO_Permission_Action__c action1 = new RIO_Permission_Action__c();
        action1.Name = 'Test';
        action1.Status__c = 'Submitted';
        action1.Type__c = 'Permission';
        action1.FundInvestorPair__c = newFund.Id+'-'+objInvestor2.id;
        action1.Filter_Criteria__c = 'CT_PE__Status__c = \'Active\'';
        lstOfActions.add(action1);
		
		RIO_Permission_Action__c action2 = new RIO_Permission_Action__c();
        action2.Name = 'Test';
        action2.Status__c = 'Submitted';
        action2.Type__c = 'Permission';
        action2.FundInvestorPair__c = newFund.Id+'-'+objInvestor3.id;
        action2.Filter_Criteria__c = 'CT_PE__Status__c = \'Active\'';
        lstOfActions.add(action2);
        insert lstOfActions;
		
		List<RIO_Permission_Action_Item__c> lstOfPermActions = new List<RIO_Permission_Action_Item__c>();
        RIO_Permission_Action_Item__c actionItem = new RIO_Permission_Action_Item__c();
        actionItem.RIO_Permission_Action__c = action.Id;
        actionItem.Completed__c = false;
        actionItem.Type__c = 'Delete';
        actionItem.Source_Field__c = 'CT_PE__Contact__c';
        actionItem.Source_Value__c = contObj1.Id;
        actionItem.Contact_Ids__c = contObj1.Id;
		lstOfPermActions.add(actionItem);
		
		RIO_Permission_Action_Item__c actionItem1 = new RIO_Permission_Action_Item__c();
        actionItem1.RIO_Permission_Action__c = action1.Id;
        actionItem1.Completed__c = false;
        actionItem1.Type__c = 'Delete';
        actionItem1.Source_Field__c = 'CT_PE__Contact__c';
        actionItem1.Source_Value__c = contObj1.Id;
        actionItem1.Contact_Ids__c = contObj1.Id;
		lstOfPermActions.add(actionItem1);
        insert lstOfPermActions;
    }
    @IsTest
    private static void Test_batchStartMethod() {
        Test.startTest();
        CT_PE__Fund_Vehicle__c fund = [SELECT Id, Name, PCMS_ID__c FROM CT_PE__Fund_Vehicle__c LIMIT 1];
        list<string> investorlst = New List<string>();
        for(CT_PE__Account_Vehicle__c investor:[SELECT Id,IRIS_ID__c From CT_PE__Account_Vehicle__c LIMIT 5]){
            investorlst.add(investor.id);
        }
        RIOStructredPermissionActionBatch PermBatch1 = new RIOStructredPermissionActionBatch(fund.Id,investorlst,'Insert');
    
        Database.executeBatch(PermBatch1,10);
        Test.stopTest();
    }

   @IsTest
    private static void Test_batchStartMethod1() {
        Test.startTest();
        CT_PE__Fund_Vehicle__c fund = [SELECT Id, Name, PCMS_ID__c FROM CT_PE__Fund_Vehicle__c LIMIT 1];
        list<string> investorlst = New List<string>();
        for(CT_PE__Account_Vehicle__c investor:[SELECT Id,IRIS_ID__c From CT_PE__Account_Vehicle__c LIMIT 5]){
            investorlst.add(investor.id);
        }
        RIOStructredPermissionActionBatch PermBatch1 = new RIOStructredPermissionActionBatch(fund.Id,investorlst,'Delete');
    
        Database.executeBatch(PermBatch1,10);
        Test.stopTest();
    }    
}