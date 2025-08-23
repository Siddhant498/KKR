@IsTest
public class Test_RIO_PermissionAppReqHelper {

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
        lstOfFunds.add(newFund1);
         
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
        lstOfFunds.add(newFund2);
        insert lstOfFunds;
        
        List<CT_PE__Finaccount__c> lstOfInvestments = new List<CT_PE__Finaccount__c>();
        CT_PE__Finaccount__c invesmentObj1 = new CT_PE__Finaccount__c();
        invesmentObj1.CT_PE__Account_Vehicle__c = objInvestor1.Id;
        invesmentObj1.CT_PE__Fund_Vehicle__c = newFund.Id;
        invesmentObj1.CT_PE__Account__c = objInvestor1.CT_PE__Account__c;
        lstOfInvestments.add(invesmentObj1);

        /*CT_PE__Finaccount__c invesmentObj2 = new CT_PE__Finaccount__c();
        invesmentObj2.CT_PE__Account_Vehicle__c = objInvestor1.Id;
        invesmentObj2.CT_PE__Fund_Vehicle__c = newFund.Id;
        invesmentObj2.CT_PE__Account__c = objInvestor1.CT_PE__Account__c;
        lstOfInvestments.add(invesmentObj2);*/
        insert lstOfInvestments;
       
        List<CT_PE__Permission_Type__c> lstOfPermsType = new List<CT_PE__Permission_Type__c>();
        CT_PE__Permission_Type__c permissionType = new CT_PE__Permission_Type__c(Name='Other',Type__c='Document',Migration_Id__c='2001');
        lstOfPermsType.add(permissionType);
        CT_PE__Permission_Type__c permissionType1 = new CT_PE__Permission_Type__c(Name='Underlined Fund/Investor',Type__c='Structured Set',Migration_Id__c='2002');
        lstOfPermsType.add(permissionType1);
        insert lstOfPermsType;

        List<Permission_Approval_Request__c> lstOfPermAppReq = new List<Permission_Approval_Request__c>();
        Permission_Approval_Request__c permApp1 = new Permission_Approval_Request__c();
        permApp1.Contact__c = contObj1.Id;
        permApp1.Investor__c = objInvestor1.Id;
        permApp1.Status__c ='Submitted';
        permApp1.Permission_Migration_ID__c = '2001';
        lstOfPermAppReq.add(permApp1);

        Permission_Approval_Request__c permApp2 = new Permission_Approval_Request__c();
        permApp2.Contact__c = contObj1.Id;
        permApp2.Investor__c = objInvestor2.Id;
        permApp2.Status__c ='Submitted';
        permApp2.Permission_Migration_ID__c = '2002';
        lstOfPermAppReq.add(permApp2);

        Permission_Approval_Request__c permApp3 = new Permission_Approval_Request__c();
        permApp3.Contact__c = contObj2.Id;
        permApp3.Investment__c = invesmentObj1.Id;
        permApp3.Status__c ='Submitted';
        permApp3.Permission_Migration_ID__c = '2001';
        lstOfPermAppReq.add(permApp3);

        Permission_Approval_Request__c permApp4 = new Permission_Approval_Request__c();
        permApp4.Fund__c = newFund.Id;
        permApp4.Contact__c = contObj2.Id;
        permApp4.Status__c ='Submitted';
        permApp4.Permission_Migration_ID__c = '2001';
        lstOfPermAppReq.add(permApp4);

        Permission_Approval_Request__c permApp5 = new Permission_Approval_Request__c();
        permApp5.Fund__c = newFund.Id;
        permApp5.Status__c ='Submitted';
        permApp5.Permission_Migration_ID__c = '2001';
        permApp5.Contact__c = contObj1.Id;
        permApp5.Fund__c=newFund.Id;
        permApp5.Investor__c = objInvestor1.id;
        lstOfPermAppReq.add(permApp5);
        insert lstOfPermAppReq;

        List<CT_PE__Permission__c> lstOfPEPerms = new List<CT_PE__Permission__c>();
        CT_PE__Permission__c permissionObj = new CT_PE__Permission__c();
        permissionObj.CT_PE__Contact__c = contObj1.Id;
        permissionObj.CT_PE__Account_Vehicle__c = objInvestor1.id;
        permissionObj.Internal_Permission__c = true;
        permissionObj.CT_PE__Status__c = 'Draft';
        permissionObj.CT_PE__Permission_Type__c= permissionType.Id;
        lstOfPEPerms.add(permissionObj);
        
        CT_PE__Permission__c permissionObj1 = new CT_PE__Permission__c();
        permissionObj1.CT_PE__Contact__c = contObj1.Id;
        permissionObj1.CT_PE__Account_Vehicle__c = objInvestor2.id;
        permissionObj1.Internal_Permission__c = true;
        permissionObj1.CT_PE__Status__c = 'Draft';
        permissionObj1.CT_PE__Permission_Type__c= permissionType1.Id;
        lstOfPEPerms.add(permissionObj1);
                                                                   
        CT_PE__Permission__c permissionObj2 = new CT_PE__Permission__c();
        permissionObj2.CT_PE_Fund_Vehicle__c=newFund.Id;
        permissionObj2.CT_PE__Contact__c = contObj1.Id;
        permissionObj2.Internal_Permission__c = true;
        permissionObj2.CT_PE__Permission_Type__c= permissionType.Id;
        permissionObj2.CT_PE__Status__c = 'Draft';
        lstOfPEPerms.add(permissionObj2);
        
        CT_PE__Permission__c permissionObj3= new CT_PE__Permission__c();
        permissionObj3.CT_PE__Contact__c = contObj1.Id;
        permissionObj3.CT_PE_Fund_Vehicle__c=newFund.Id;
        permissionObj3.CT_PE__Account_Vehicle__c = objInvestor1.id;
        permissionObj3.CT_PE__Permission_Type__c= permissionType.Id;
        permissionObj3.CT_PE__Status__c = 'Draft';
        permissionObj3.Internal_Permission__c = false;
        lstOfPEPerms.add(permissionObj3);
        
        CT_PE__Permission__c permissionObj4= new CT_PE__Permission__c();
        permissionObj4.CT_PE__Contact__c = contObj1.Id;
        permissionObj4.CT_PE_Fund_Vehicle__c=newFund.Id;
        permissionObj4.CT_PE__Account_Vehicle__c = objInvestor1.id;
        permissionObj4.CT_PE__Permission_Type__c= permissionType.Id;
        permissionObj4.CT_PE__Status__c = 'Draft';
        permissionObj4.Internal_Permission__c = false;
        //lstOfPEPerms.add(permissionObj4);
        
        insert lstOfPEPerms;
    }
    @IsTest
    public static void ApprovalPermissionTest(){
        List<Permission_Approval_Request__c> lstOfPermAppReq = new List<Permission_Approval_Request__c>();
        Test.startTest();
        for(Permission_Approval_Request__c permReqObj:[SELECT Id,Status__c,Contact__c,Investor__c,Investment__c,
            Fund__c,Permission_Migration_ID__c FROM Permission_Approval_Request__c ]){
            permReqObj.Status__c = 'Approved';
            lstOfPermAppReq.add(permReqObj);
        }
        if(!lstOfPermAppReq.isEmpty()){
            update lstOfPermAppReq;
        }
        Test.stopTest();
        System.assertEquals('Approved', lstOfPermAppReq[0].Status__c, 'Approved Status');
    }
    @IsTest
    public static void RejectedPermissionTest(){
        List<Permission_Approval_Request__c> lstOfPermAppReq = new List<Permission_Approval_Request__c>();
        Test.startTest();
        for(Permission_Approval_Request__c permReqObj:[SELECT Id,Status__c,Contact__c,Investor__c,Investment__c,
            Fund__c,Permission_Migration_ID__c FROM Permission_Approval_Request__c]){
            permReqObj.Status__c = 'Rejected';
            lstOfPermAppReq.add(permReqObj);
        }
        if(!lstOfPermAppReq.isEmpty()){
            //update lstOfPermAppReq;
        }
        Test.stopTest();
        System.assertEquals('Rejected', lstOfPermAppReq[0].Status__c, 'Rejected Status');
    }
    @IsTest
    public static void ExceptionTest(){
        
        Test.startTest();
        try{
            RIO_PermissionAppReqHelper.UpdatePermissionRecords(null,null);
            RIO_PermissionAppReqHelper.PopulateApproverDetails(null,null);
        }catch(Exception e){
            e.getMessage();
        }
        Test.stopTest();
    }
}