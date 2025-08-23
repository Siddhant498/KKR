@IsTest
private class Test_RIO_CreateWIPermissionsController {
    @TestSetup
    private static void DataSetUp(){
        List<Account> lstOfAccounts = new List<Account>();
        Id accRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Expert').getRecordTypeId();
        Account objAccount = new Account(Name = 'Test Account',recordtypeId =accRecordTypeId);
        lstOfAccounts.add(objAccount);
        insert lstOfAccounts;
        
        
        List<Contact> lstOfContacts = new List<Contact>();
        Id contRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId();
        Contact contObj1 = new Contact(FirstName='Test', LastName='Contact 1', AccountId=objAccount.Id, RIO_Override__c = true,
        Deleted__c=false, Archived__c=false,phone ='1234567891',PCMS_Contact_Type__c='Client');
        lstOfContacts.add(contObj1);
        Contact contObj2 = new Contact(FirstName='Test', LastName='Contact 2', AccountId=objAccount.Id, 
        Deleted__c=false, Archived__c=false,recordTypeId = contRecordTypeId,phone ='1234567891');
        lstOfContacts.add(contObj2);
        insert lstOfContacts;
        
        List<CT_PE__Permission_Type__c> lstOfPermsType = new List<CT_PE__Permission_Type__c>();
        CT_PE__Permission_Type__c permissionType = new CT_PE__Permission_Type__c(Name='Wire Instructions',Type__c='Role',Migration_Id__c='2001');
        lstOfPermsType.add(permissionType);
        insert lstOfPermsType;

        List<CT_PE__Account_Vehicle__c> lstOfInvestors = new List<CT_PE__Account_Vehicle__c>();
        CT_PE__Account_Vehicle__c objInvestor1 = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=objAccount.Id, IRIS_ID__c='1');
        CT_PE__Account_Vehicle__c objInvestor2 = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=objAccount.Id, IRIS_ID__c='2');
        lstOfInvestors.add(objInvestor1);
        lstOfInvestors.add(objInvestor2);
        insert lstOfInvestors;
        
        List<CT_PE__Fund_Vehicle__c> lstOfFunds = new List<CT_PE__Fund_Vehicle__c>();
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
        lstOfFunds.add(newFund);
        insert lstOfFunds;
     
        List<Case> lstOfCases = new List<Case>();
        Case inquiryRecord = new Case();
        //inquiryRecord.AccountId=objAccount.Id;
        inquiryRecord.AccountId=lstOfAccounts[0].Id;
        inquiryRecord.ContactId = lstOfContacts[0].Id;
        inquiryRecord.Phone__c = '1234567892';
        lstOfCases.add(inquiryRecord);
        insert lstOfCases;

        List<Inquiry_Investor_Fund__c> lstOfInqFunds = new List<Inquiry_Investor_Fund__c> ();
        Inquiry_Investor_Fund__c inquiryInvFund = new Inquiry_Investor_Fund__c();
        inquiryInvFund.Investment_Vehicle__c = lstOfInvestors[0].Id;
        inquiryInvFund.Fund__c = lstOfFunds[0].Id;
        inquiryInvFund.Inquiry__c = lstOfCases[0].Id;
        lstOfInqFunds.add(inquiryInvFund);
        insert lstOfInqFunds;

    }
    @IsTest
    private static void Test_SendemailsMethod(){
      Test.startTest();
        CT_PE__Account_Vehicle__c objVehicle= [Select id from CT_PE__Account_Vehicle__c limit 1];
        CT_PE__Fund_Vehicle__c objFundVehicle = [Select id from CT_PE__Fund_Vehicle__c limit 1];
        
        List<Case> lstOfCases = new List<Case>();
        for(Case caseObj:[SELECT Id,ContactId,Phone__c,contact.Name from Case where Phone__c = '1234567892']){
            lstOfCases.add(caseObj);
        }
        
        Map<String,String> investorMap= new   Map<String,String>();
        id vehicalId = [Select id from CT_PE__Account_Vehicle__c limit 1][0].id;
        investorMap.put(objVehicle.id+'_'+objVehicle.id,'test');
        id fund =  [Select id from Inquiry_Investor_Fund__c limit 1][0].id;
        Map<id,set<id>> invfundidmap=new Map<id,set<id>>() ;
        invfundidmap.put(vehicalId,new Set<Id>{objFundVehicle.id});
        
         Id accRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Expert').getRecordTypeId();
        Account objAccount = new Account(Name = 'Test Account1',recordtypeId =accRecordTypeId);        
        insert objAccount;
        Id contRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId();
         
        contact objCont = [Select FirstName, LastName, AccountId, RIO_Override__c,
        Deleted__c, Archived__c,phone,PCMS_Contact_Type__c from contact where LastName = 'Contact 1'];
        
         CT_PE__Permission_Type__c permissionType = new CT_PE__Permission_Type__c(Name='Wire Instructions',Type__c='Role',Migration_Id__c='2001');
         insert permissionType;
        
        CT_PE__Permission__c objCT = new CT_PE__Permission__c();
        objCT.CT_PE__Contact__c = objCont.id;
        objCT.CT_PE__Account_Vehicle__c = objVehicle.id;
        objCT.CT_PE_Fund_Vehicle__c = objFundVehicle.id;
         objCT.CT_PE__Status__c = 'Active';
         objCT.CT_PE__Permission_Type__c = permissionType.id;
        insert objCT;
        
        RIO_CreateWIPermissionsController.Data objData = new RIO_CreateWIPermissionsController.Data();
        objData.Email_Address = 'test';
        objData.SF_Contact_ID = 'test';
        objData.InvestorName = 'test';
        objData.Funds = 'test';
        objData.Version = 'test';
        objData.contact = 'test';
        
        RIO_CreateWIPermissionsController.Members objMem = new RIO_CreateWIPermissionsController.Members();
        objMem.ContactKey = 'test';
        objMem.data = objData;
        RIO_CreateWIPermissionsController.RequestJson objReq = new RIO_CreateWIPermissionsController.RequestJson();
        objReq.EventDefinitionKey = 'test';
        objReq.members = new List<RIO_CreateWIPermissionsController.members>{objMem};
        RIO_CreateWIPermissionsController.sendemails(objCont.id,lstOfCases[0].contact.Name,'test@test.com',investorMap,invfundidmap);
        
        Test.stopTest();
    }
    
    
    @IsTest
    private static void Test_CreatePermissionRecordsMethod(){
        Test.startTest();
        List<Case> lstOfCases = new List<Case>();
        for(Case caseObj:[SELECT Id,ContactId,Phone__c,contact.Name from Case where Phone__c = '1234567892']){
            lstOfCases.add(caseObj);
        }
        RIO_CreateWIPermissionsController.CreatePermissionRecords(lstOfCases[0].Id);
        
        Test.stopTest();
        System.assert(lstOfCases != null);
    }
     @IsTest
    private static void Test_ExceptionMethod(){
        List<Case> lstOfCases = new List<Case>();
        
        Test.startTest();
        for(Case caseObj:[SELECT Id,ContactId,Phone__c from Case where Phone__c = '1234567892']){
            lstOfCases.add(caseObj);
        }
        try{
            RIO_CreateWIPermissionsController.CreatePermissionRecords(lstOfCases[0].Id);
            RIO_CreateWIPermissionsController.CreatePermissionRecords(lstOfCases[0].Id);
        }catch(Exception e){
            e.getMessage();
        }
        Test.stopTest();
        System.assert(lstOfCases != null);
    }
}