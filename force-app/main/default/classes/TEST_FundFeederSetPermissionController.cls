@isTest(SeeAllData=false)
public class TEST_FundFeederSetPermissionController {
    
    @TestSetup
    static void setupData() {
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
        
        CT_PE__Fund_Vehicle__c newFund = new CT_PE__Fund_Vehicle__c(Name='KKR Global Impact Fund II SCSp',CT_PE__Fund__c=fundProduct.id);
        insert newFund;
        
        List<CT_PE__Finaccount__c> lstOfInvestments = new List<CT_PE__Finaccount__c>();
        CT_PE__Finaccount__c invesmentObj1 = new CT_PE__Finaccount__c();
        invesmentObj1.CT_PE__Account_Vehicle__c = objInvestor1.Id;
        invesmentObj1.CT_PE__Fund_Vehicle__c = newFund.Id;
        invesmentObj1.CT_PE__Account__c = objInvestor1.CT_PE__Account__c;
        lstOfInvestments.add(invesmentObj1);
        insert lstOfInvestments;
       
        List<CT_PE__Permission_Type__c> lstOfPermsType = new List<CT_PE__Permission_Type__c>();
        CT_PE__Permission_Type__c permissionType = new CT_PE__Permission_Type__c(Name='Other',Type__c='Document',Migration_Id__c='2001');
        lstOfPermsType.add(permissionType);
        CT_PE__Permission_Type__c permissionType1 = new CT_PE__Permission_Type__c(Name='Underlined Fund/Investor',Type__c='Structured Set',Migration_Id__c='2002');
        lstOfPermsType.add(permissionType1);
        insert lstOfPermsType;

        List<CT_PE__Permission__c> lstOfPEPerms = new List<CT_PE__Permission__c>();
        CT_PE__Permission__c permissionObj = new CT_PE__Permission__c();
        permissionObj.CT_PE__Contact__c = contObj1.Id;
        permissionObj.CT_PE__Account_Vehicle__c = objInvestor1.id;
     //   permissionObj.Internal_Permission__c = true;
      //  permissionObj.CT_PE__Status__c = 'Draft';
        permissionObj.CT_PE__Permission_Type__c= permissionType.Id;
        lstOfPEPerms.add(permissionObj);
        
        CT_PE__Permission__c permissionObj1 = new CT_PE__Permission__c();
        permissionObj1.CT_PE__Contact__c = contObj1.Id;
        permissionObj1.CT_PE__Account_Vehicle__c = objInvestor2.id;
     //   permissionObj1.Internal_Permission__c = true;
      //  permissionObj1.CT_PE__Status__c = 'Draft';
        permissionObj1.CT_PE__Permission_Type__c= permissionType1.Id;
        lstOfPEPerms.add(permissionObj1);
                                                                   
        CT_PE__Permission__c permissionObj2 = new CT_PE__Permission__c();
        permissionObj2.CT_PE_Fund_Vehicle__c=newFund.Id;
        permissionObj2.CT_PE__Contact__c = contObj1.Id;
    //    permissionObj2.Internal_Permission__c = true;
        permissionObj2.CT_PE__Permission_Type__c= permissionType.Id;
     //   permissionObj2.CT_PE__Status__c = 'Draft';
        lstOfPEPerms.add(permissionObj2);
        
        CT_PE__Permission__c permissionObj3= new CT_PE__Permission__c();
        permissionObj3.CT_PE__Contact__c = contObj1.Id;
        permissionObj3.CT_PE_Fund_Vehicle__c=newFund.Id;
        permissionObj3.CT_PE__Account_Vehicle__c = objInvestor1.id;
        permissionObj3.CT_PE__Permission_Type__c= permissionType.Id;
      //  permissionObj3.CT_PE__Status__c = 'Draft';
   //     permissionObj3.Internal_Permission__c = false;
        //lstOfPEPerms.add(permissionObj3);
        insert lstOfPEPerms;
    }
    
    @IsTest
    public static void testGetFundDetails() {
        Test.startTest();
        CT_PE__Fund_Vehicle__c objFund = [SELECT Id, Name, PCMS_ID__c FROM CT_PE__Fund_Vehicle__c LIMIT 1];
        FundFeederSetPermissionController.getFundDetails(objFund.Id);
        Test.stopTest();
    }
    
    @IsTest
    public static void testGetInvestorDetails() {
        Test.startTest();
        CT_PE__Fund_Vehicle__c objFund = [SELECT Id, Name, PCMS_ID__c FROM CT_PE__Fund_Vehicle__c Limit 1];
        FundFeederSetPermissionController.getInvestorDetails(objFund.Id);
        Test.stopTest();
    }
    @IsTest
    private static void Test_buildPermissionDataDefaultcase() {
        Test.startTest();
        CT_PE__Fund_Vehicle__c fund = [SELECT Id, Name, PCMS_ID__c FROM CT_PE__Fund_Vehicle__c LIMIT 1];
        list<string> investorlst = New List<string>();
        for(CT_PE__Account_Vehicle__c investor:[SELECT Id From CT_PE__Account_Vehicle__c ]){
            investorlst.add(investor.id);
        }
        FundFeederSetPermissionController.getFundDetails(fund.Id);
     	FundFeederSetPermissionController.getInvestorDetails(fund.Id);
    	FundFeederSetPermissionController.buildPermissionData(fund.Id, investorlst);
        Test.stopTest();
      
    }
    @IsTest   
    private static void Test_buildPermissionDatanofundcase() {
        Test.startTest();
        CT_PE__Fund_Vehicle__c fund = [SELECT Id, Name, PCMS_ID__c FROM CT_PE__Fund_Vehicle__c LIMIT 1];
        list<string> investorlst = New List<string>();
        for(CT_PE__Account_Vehicle__c investor:[SELECT Id From CT_PE__Account_Vehicle__c ]){
            investorlst.add(investor.id);
        }
        FundFeederSetPermissionController.getFundDetails(fund.Id);
     	FundFeederSetPermissionController.getInvestorDetails(fund.Id);
    	FundFeederSetPermissionController.buildPermissionData(fund.Id, investorlst);
        Test.stopTest();
    }  
    public static testMethod void Test_buildPermissionDataNoContact() {
        Account companyA = new Account(Name='KKR');
        insert companyA;
        
        CT_PE__Account_Vehicle__c investor = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=companyA.Id);
        insert investor;
        list<string> investorlst = New List<string>();
        investorlst.add(investor.id);
        CT_PE__Fund__c fundProduct = new CT_PE__Fund__c(Name = 'Global Impact II'); 
        insert fundProduct;
        CT_PE__Fund_Vehicle__c fund = new CT_PE__Fund_Vehicle__c(Name='KKR Global Impact Fund II SCSp',CT_PE__Fund__c=fundProduct.id);
        insert fund;
        CT_PE__Permission_Type__c permissionType = new CT_PE__Permission_Type__c(Name='Underlined Fund/Investor',Type__c='Document');
        insert permissionType;
        CT_PE__Permission__c Permission = new CT_PE__Permission__c(CT_PE_Fund_Vehicle__c = fund.Id,
                                                                      CT_PE__Account__c = companyA.Id,CT_PE__Account_Vehicle__c = investor.id,
                                                                      CT_PE__Fund__c = fundProduct.id,CT_PE__Permission_Type__c = permissionType.Id);
        insert Permission;
       Test.startTest();
       FundFeederSetPermissionController.getFundDetails(fund.Id);
       FundFeederSetPermissionController.getInvestorDetails(fund.Id);
       FundFeederSetPermissionController.buildPermissionData(fund.Id, investorlst);
       FundFeederSetPermissionController.buildPermissionData(fund.Id,null);
       Test.stopTest();
        
    }
    
    @IsTest
    public static void testDeletePermissionData() {
        CT_PE__Fund_Vehicle__c objFund = [SELECT Id FROM CT_PE__Fund_Vehicle__c LIMIT 1];
        List<String> investorIds = new List<String>();
        for (CT_PE__Account_Vehicle__c inv : [SELECT Id FROM CT_PE__Account_Vehicle__c]) {
            investorIds.add(inv.Id);
        }

        Test.startTest();
        FundFeederSetPermissionController.deletePermissionData(objFund.Id, investorIds);
        FundFeederSetPermissionController.deletePermissionData(null, investorIds); // Null FundId
        FundFeederSetPermissionController.deletePermissionData(objFund.Id, new List<String>()); // Empty List
        Test.stopTest();
    }
    
    @IsTest
    public static void testCheckUFIRecExistWithinvestorList() {
        CT_PE__Fund_Vehicle__c objFund = [SELECT Id FROM CT_PE__Fund_Vehicle__c LIMIT 1];
        List<Id> investorIds = new List<Id>();
        for (CT_PE__Account_Vehicle__c inv : [SELECT Id FROM CT_PE__Account_Vehicle__c]) {
            investorIds.add(inv.Id);
        }

        Test.startTest();
        Map<Id, String> result = FundFeederSetPermissionController.checkUFIRecExistWithinvestorList(objFund.Id, investorIds);
        Test.stopTest();
        
        System.assertNotEquals(0, result.size(), 'There should be investors without completed permissions');
    }
}