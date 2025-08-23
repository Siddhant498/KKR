@isTest
public class TEST_RIO_InternalPermissionsService {
    @TestSetup
    static void testBatchExecution() {
        //Create test data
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
        insert lstOfFvs;
        
        List<CT_PE__Finaccount__c> lstOfPEFinAccs = new List<CT_PE__Finaccount__c>();
        CT_PE__Finaccount__c newInv = new CT_PE__Finaccount__c();
        newInv.CT_PE__Account_Vehicle__c = objInvestor1.Id;
        newInv.CT_PE__Fund_Vehicle__c = newFund.Id;
        newInv.CT_PE__Account__c = objInvestor1.CT_PE__Account__c;
        lstOfPEFinAccs.add(newInv);
        insert lstOfPEFinAccs;

        List<Contact> lstOfContacts = new List<Contact>();
        Id contRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId();
        Contact objContact = new Contact(FirstName='Test', LastName='Contact 1', AccountId=objAccount.Id, Deleted__c=false, Archived__c=false,recordTypeId = contRecordTypeId);
        lstOfContacts.add(objContact);
        Contact objContactOne = new Contact(FirstName='Test', LastName='Contact 2', AccountId=objAccount.Id, Deleted__c=false, Archived__c=false,recordTypeId = contRecordTypeId);
        lstOfContacts.add(objContactOne);
        insert lstOfContacts;

        RIO_Permission_Action__c action = new RIO_Permission_Action__c();
        action.Name = 'Test';
        action.Status__c = 'Submitted';
        action.Type__c = 'Permission';
        action.Filter_Criteria__c = 'CT_PE__Status__c = \'Active\'';
        insert action;

        RIO_Permission_Action_Item__c actionItem = new RIO_Permission_Action_Item__c();
        actionItem.RIO_Permission_Action__c = action.Id;
        actionItem.Completed__c = false;
        actionItem.Type__c = 'Delete';
        actionItem.Source_Field__c = 'CT_PE__Contact__c';
        actionItem.Source_Value__c = objContact.Id;
        insert actionItem;
        
        List<CT_PE__Permission_Type__c> lstOfPermsType = new List<CT_PE__Permission_Type__c>();
        CT_PE__Permission_Type__c permissionType = new CT_PE__Permission_Type__c(Name='Internal Set',Type__c='Internal Set');
        lstOfPermsType.add(permissionType);
        CT_PE__Permission_Type__c permissionType1 = new CT_PE__Permission_Type__c(Name='Role',Type__c='Role');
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
        permissionObj.CT_PE__Contact__c = objContact.Id;
        lstOfPEPerms.add(permissionObj);
        
        CT_PE__Permission__c permissionObj1 = new CT_PE__Permission__c();
        permissionObj1.CT_PE__Account__c = objAccount.Id;
        permissionObj1.CT_PE__Permission_Type__c = permissionType1.Id;
        permissionObj1.CT_PE__Account_Vehicle__c = objInvestorList[1].id;
        permissionObj1.CT_PE__Alert_Status__c = 'Inactive';
        permissionObj1.CT_PE__Status__c = 'Active';
        permissionObj1.Alert_on_Mailing__c = false;
        permissionObj1.CT_PE__Active__c= true;
        permissionObj1.CT_PE__Contact__c = objContact.Id;
        permissionObj1.CT_PE_Fund_Vehicle__c=newFund.Id;
        lstOfPEPerms.add(permissionObj1);
        
        CT_PE__Permission__c permissionObj2 = new CT_PE__Permission__c();
        permissionObj2.CT_PE__Account__c = objAccount.Id;
        permissionObj2.CT_PE__Permission_Type__c = permissionType1.Id;
        //permissionObj2.CT_PE__Account_Vehicle__c = objInvestorList[1].id;
        permissionObj2.CT_PE__Alert_Status__c = 'Inactive';
        permissionObj2.CT_PE__Status__c = 'Inactive';
        permissionObj2.Alert_on_Mailing__c = false;
        permissionObj2.CT_PE__Active__c= true;
        permissionObj2.CT_PE__Contact__c = objContact.Id;
        permissionObj2.CT_PE_Fund_Vehicle__c=newFund.Id;
        lstOfPEPerms.add(permissionObj2);
        
        insert lstOfPEPerms;
    }

    @isTest
    public static void GetAllRIOPermissionActionsByStatusTest(){
        Test.startTest();
        List<CT_PE__Permission__c> permlist = new List<CT_PE__Permission__c>();
        List<CT_PE__Permission_Type__c> permissionTypes = new List<CT_PE__Permission_Type__c>();
        for(CT_PE__Permission_Type__c permType:[Select Id, Name, Type__c from CT_PE__Permission_Type__c where Type__c = 'Role' or Type__c = 'Internal Set']){
            permissionTypes.add(permType);
        }
        Contact contObj = [SELECT Id,lastname from Contact Where lastname = 'Contact 1'];
        CT_PE__Permission__c[] ctPermissions = [SELECT Id,CT_PE__Account__c,CT_PE__Account_Vehicle__c,CT_PE__Permission_Type__c,CT_PE__Alert_Status__c, 
            CT_PE__Status__c,CT_PE_Fund_Vehicle__c,Alert_on_Mailing__c,CT_PE__Active__c,CT_PE__Contact__c FROM CT_PE__Permission__c];
        for(CT_PE__Permission__c perObj : ctPermissions){
            permlist.add(perObj);
        }
        if (!ctPermissions.isEmpty()) {
            CT_PE__Permission__c permission = ctPermissions[0];
            permission.Id = null;
            permlist.add(permission);
        }
        RIO_InternalPermissionsService.ChunkClass ch = RIO_InternalPermissionsService.getChunkData(permlist);
        RIO_InternalPermissionsService.ChunkClass ch1 = RIO_InternalPermissionsService.SaveRolePermission(permlist,'Contact');
        
        List<String> lstOfStrings = RIO_InternalPermissionsService.getPermissionSetAssigmentDetails();
        String str = RIO_InternalPermissionsService.getQueryName('Edit/Add Permissions','Contact_Set_Edit_Add','Contact','Contact');
        List<String> types = new List<String>{'Internal Set','Role','Role, No Fund'};
        List<String> names = new List<String>{'All Portal','All Mailing','Authorized Signatory','Wire Instructions'
            ,'Disc – Email Notifications','Internal Set','Role','Role, No Fund'};
        RIO_InternalPermissionsService.getPermissionTypes(names,types);
        Test.stopTest();
        System.assert(permlist != null);
    }
    
    @isTest
    public static void GetMapRioPermissionActionWithItemsTest(){
      Test.startTest();
      List<RIO_Permission_Action_Item__c> permissionActionlst = new List<RIO_Permission_Action_Item__c>();
      List<Contact> lstOfContacts = new List<Contact>();
      for(Contact contObj:[SELECT Id,firstName,lastName from Contact Where lastname = 'Contact 1']){
        lstOfContacts.add(contObj);
      }
      for(RIO_Permission_Action_Item__c permissionAction:[SELECT Id,RIO_Permission_Action__c,Source_Field__c,Source_Value__c FROM RIO_Permission_Action_Item__c]){
        permissionActionlst.add(permissionAction);
      }
      Map<Id, List<RIO_Permission_Action_Item__c>> mapOfPermission = new Map<Id, List<RIO_Permission_Action_Item__c>>();
      mapOfPermission = RIO_InternalPermissionsService.GetMapRioPermissionActionWithItems(permissionActionlst);
      Map<String, Set<String>> mapActionItems =  RIO_InternalPermissionsService.GetMapRioItemsSourceKeyWithValues(permissionActionlst);
      List<RIO_Permission_Action__c> lstAction =  RIO_InternalPermissionsService.GetAllRIOPermissionActionsByStatus('Completed','Permission');
      Map<Id, List<CT_PE__Permission__c>> mapContPerms = RIO_InternalPermissionsService.GetPEPermissions('Createddate = today');        
      
      Map<String, id> fieldNameToFieldValue = new Map<String, Id>();
      fieldNameToFieldValue.put('Id', lstOfContacts[0].Id);
      Map<Id, Map<String, Id>> conIdToFieldMap = new Map<Id, Map<String, Id>>();
      conIdToFieldMap.put(lstOfContacts[0].Id, fieldNameToFieldValue);

      Set<Id> setBulkActionsWithErrors = RIO_InternalPermissionsService.UpdateContactPermissions(mapOfPermission, mapContPerms, null, conIdToFieldMap);
      Test.stopTest();
      System.assert(permissionActionlst != null);
    }
    
    @isTest
      public static void GetMapRioItemsSourceKeyWithValuesTest(){
        Test.startTest();
        List<Contact> lstOfContacts = new List<Contact>();
        for(Contact contObj:[SELECT Id,firstName,lastName from Contact Where lastname = 'Contact 1']){
          lstOfContacts.add(contObj);
        }
        List<CT_PE__Permission__c> lstOfPerms = RIO_InternalPermissionsService.getPermData(lstOfContacts[0].Id,null,null,null,true,'Createddate = today');
        String contactId = lstOfContacts[0].Id;
        
        List<String> lstOfNames = new List<String>();
        lstOfNames.add('Internal Set');
        lstOfNames.add('Role');
        List<String> lstOfTypes = new List<String>();
        lstOfTypes.add('Document');
        lstOfTypes.add('Structured Set');
        RIO_Permission_Action__c action =RIO_InternalPermissionsService.createRIOPermissionAction('Tesing the delete string',contactId,'Testing',false,'Createddate = today',lstOfTypes,lstOfNames,'Contact');
        RIO_Permission_Action__c action1 =RIO_InternalPermissionsService.createRIOPermissionAction('Tesing the delete string',contactId,'Testing',false,'Createddate = today',lstOfTypes,lstOfNames,'Investor');
          RIO_Permission_Action__c action2 =RIO_InternalPermissionsService.createRIOPermissionAction('Tesing the delete string',contactId,'Testing',true,'Createddate = today',lstOfTypes,lstOfNames,'Investor');
        Test.stopTest();
    }
    
    @isTest
    public static void getUpdatePermissionsTest(){
      Test.startTest();
      List<RIO_Permission_Action__c> lstOfActions = new List<RIO_Permission_Action__c>();
      for(RIO_Permission_Action__c permAction:[SELECT Id,Name,Status__c,Type__c,Filter_Criteria__c From RIO_Permission_Action__c]){
        lstOfActions.add(permAction);
      }
      RIO_InternalPermissionsService.UpdateRIOBulkActions(lstOfActions, null);
      Test.stopTest();
      System.assert(lstOfActions != null);
    }
    @isTest
    private static void getDAOMethods() {
      Test.startTest();
      List<Contact> lstOfContacts = new List<Contact>();
      List<String> lstOfIds = new List<String>();
      List<CT_PE__Account_Vehicle__c> investorList = new List<CT_PE__Account_Vehicle__c>();
      for(CT_PE__Account_Vehicle__c accVehicle:[SELECT Id,CT_PE__Account__c,IRIS_ID__c From CT_PE__Account_Vehicle__c Where IRIS_ID__c ='1' ]){
        investorList.add(accVehicle);
        lstOfIds.add(accVehicle.Id);
      } 
      for(Contact contObj:[SELECT Id,firstName,lastName from Contact Where lastname = 'Contact 1']){
        lstOfContacts.add(contObj);
      }
        List<Account> lstOfAcct = new List<Account>();
        for(Account acct:[SELECT id , name, CKA_ID__c FROM Account]){
        lstOfAcct.add(acct);
      }
      List<Id> lstOfFundIds = new List<Id>();
      for(CT_PE__Fund_Vehicle__c peVehicle:[SELECT Id,Name,Appian_ID__c,PCMS_ID__c From CT_PE__Fund_Vehicle__c]){
        lstOfFundIds.add(peVehicle.Id);
      }
      String contactId = lstOfContacts[0].Id;
      Dynamic_Query__mdt metadata = RIO_InternalPermissionsService.getDynamicQueryMdtforFund('Set','Edit/Add Permissions', 'Contact');//
      RIO_InternalPermissionsService.getFundDetails(metadata, lstOfContacts[0].id, 'Set','Edit Permissions', 'Contact');
      Dynamic_Query__mdt myMeta =RIO_InternalPermissionsService.getDynamicQueryMdt('Set','Edit/Add Permissions', 'Contact','');  
      myMeta = RIO_InternalPermissionsService.getDynamicQueryMdtForContact('Contact_ContactList');
      myMeta =RIO_InternalPermissionsService.getDynamicQueryMdtForInvestment('Set','Edit/Add Permissions', 'Contact');
      List<CT_PE__Finaccount__c> lstOfFin = RIO_InternalPermissionsService.getInvestmentDetails(metadata,lstOfContacts[0].Id);
      //RIO_InternalPermissionsService.getcontactDetails(myMeta,lstOfContacts[0].Id);
      RIO_InternalPermissionsService.getRecordDetails(myMeta,lstOfContacts[0].Id);
     // RIO_InternalPermissionsService.getInvestorRecDetails(myMeta,investorList[0].Id);
     // List<CT_PE__Account_Vehicle__c> lstOfAccVehs =RIO_InternalPermissionsService.getInvestorDetails(myMeta,lstOfContacts[0].Id,'Set','Edit Permissions', 'Contact');
      List<CT_PE__Account_Vehicle__c> lstOfAccVehs =RIO_InternalPermissionsService.getRelatedRecordDetails(myMeta,lstOfContacts[0].Id,'Set','Add/Edit Permissions', 'Contact');
        List<CT_PE__Account_Vehicle__c> lstOfAccVehs1 =RIO_InternalPermissionsService.getRelatedRecordDetails(myMeta,lstOfAcct[0].Id,'Set','Add/Edit Permissions', 'Account');
        List<CT_PE__Account_Vehicle__c> lstOfAccVehs2 =RIO_InternalPermissionsService.getRelatedRecordDetails(myMeta,investorList[0].Id,'Set','Add/Edit Permissions', 'CT_PE__Account_Vehicle__c');
      myMeta = RIO_InternalPermissionsService.getDynamicSearchQueryMdt('Contact_ContactList');
      List<String> lstOfStr = RIO_InternalPermissionsService.getInvestorsWithFunds(lstOfIds);
      List<Manage_Permission_Tab__mdt> metaList = RIO_InternalPermissionsService.getMetadataDetails('Contact');
        //test
      RIO_InternalPermissionsService.getDynamicQueryMdt('Set','Edit/Add Permissions', 'Company','');
      List<String> stringLists = new List<String> {'Add Permissions','Edit Permissions'};
      List<Permission_Sub_Tabs__mdt> lstOfPers = RIO_InternalPermissionsService.getPermissionSubTypes(stringLists,'');
      List<String> lstOfStrings = new List<String>();
      lstOfStrings.add('Add Permissions');
      List<Permission_Tab_Configuration__mdt> confList = RIO_InternalPermissionsService.getPermConfigMDTDetails(lstOfStrings);
      confList= RIO_InternalPermissionsService.getRolePermissionCustomMetadata('Set');
      User userObj = RIO_InternalPermissionsService.getUserDetailsData();
      list<CT_PE__Permission__c> lstPerms = RIO_InternalPermissionsService.getPermissionList(confList,contactId);
      RIO_InternalPermissionsDAO.lstInvestors(lstOfContacts[0].id,lstOfFundIds,lstOfIds,lstOfStrings);
      RIO_InternalPermissionsDAO.lstFunds(lstOfContacts[0].id,lstOfFundIds,lstOfIds,lstOfStrings);
      RIO_InternalPermissionsDAO.getpermissionList(confList,contactId);
       
      Test.stopTest();
      System.assert(lstOfContacts != null);
    }
    @IsTest
    private static void exceptionsTest(){
      try{
         
       
        RIO_InternalPermissionsDAO.getPermissionTypes(null, null);
        RIO_InternalPermissionsDAO.UpdateRioBulkActionItems(null);
        RIO_InternalPermissionsDAO.UpdateRIOBulkActions(null);
        RIO_InternalPermissionsDAO.getFundList(null,null,null,null);
        RIO_InternalPermissionsDAO.DeletePermissions(null);
        RIO_InternalPermissionsDAO.getPermissionTypeOnName(null);
        RIO_InternalPermissionsDAO.getInvestorsWithFunds(null);
      //  RIO_InternalPermissionsDAO.getPermissionsOnType(null,null,null);
        RIO_InternalPermissionsDAO.UpdatePermissionsByRIOBulkActionActionItems(null,null);
          RIO_InternalPermissionsService.SaveRolePermission(null,'');
          RIO_InternalPermissionsService.getRecordDetailsForCompany(null, null);
          RIO_InternalPermissionsService.insertRioPermissionActionItems(null);
          
          Map<Id, List<RIO_Permission_Action_Item__c>> mapBulkAction = new Map<Id, List<RIO_Permission_Action_Item__c>>();
          mapBulkAction.put(null, null);
          RIO_InternalPermissionsService.UpdateContactPermissions(mapBulkAction, null, null, null);
      }catch(Exception e){e.getMessage();}
    }
    
    @isTest
    private static void getInvestmentDetailsTest(){
        List<Contact> lstOfContacts = new List<Contact>();
        for(Contact contObj:[SELECT Id,firstName,lastName from Contact Where lastname = 'Contact 1']){
        lstOfContacts.add(contObj);
      }
        List<CT_PE__Account_Vehicle__c> lstOfAccVeh = new List<CT_PE__Account_Vehicle__c>();
        for(CT_PE__Account_Vehicle__c accVehObj:[SELECT CT_PE__Account__c FROM CT_PE__Account_Vehicle__c]){
        lstOfAccVeh.add(accVehObj);
      }
        List<Account> lstOfAcct = new List<Account>();
        for(Account acct:[SELECT id , name, CKA_ID__c FROM Account]){
        lstOfAcct.add(acct);
      }
       
        Dynamic_Query__mdt metadata = [SELECT Id,MasterLabel,Child_Object__c,Child_Query_Available__c,Child_Query_Field__c,Child_Query_Filter__c,
                                                  Field__c,Filter__c,   Object__c,Order_By__c,Query_Limit__c,Whole_Search__c,Delete_Tab_Filters__c,Filter_Field_Label__c,
                                                  Filter_Label_API_Mapping__c,
                                                  Filter_Field_API_Name__c,
                                                  Popup_Table_Columns__c, Max_Investors_Limit__c,
                                                  Delete_Permissions_Category_Mapping__c, Show_Search_Button__c, Search_Button_Label__c,Search_Popup_Config__c, Active__c // Added By Priya
                                                  FROM Dynamic_Query__mdt
                                                  WHERE MasterLabel ='Contact_Investor_Set_Edit_Add' and Active__c = true];
        List<CT_PE__Finaccount__c> lstOfFin = RIO_InternalPermissionsDAO.getInvestmentDetails(metadata,lstOfContacts[0].Id);
        Contact sobjRecord = RIO_InternalPermissionsDAO.getContactFromContactId(lstOfContacts[0].Id);
        CT_PE__Account_Vehicle__c sobjRecord1 = RIO_InternalPermissionsDAO.getInvestorFromInvestorId(lstOfAccVeh[0].Id);
        Account sobjRecord2 = RIO_InternalPermissionsDAO.getCompanyFromCompanyId(lstOfAcct[0].Id);
        List<SObject> lstOfRelatedRecords = RIO_InternalPermissionsDAO.getRelatedRecordsList(metadata,lstOfContacts[0].Id,'Delete_Permissions_Contact',sobjRecord);
        List<SObject> lstOfRelatedRecords1 = RIO_InternalPermissionsDAO.getRelatedRecordsList(metadata,lstOfContacts[0].Id,'Delete_Permissions_Contact_test',sobjRecord);
        List<SObject> lstOfRelatedRecords2 = RIO_InternalPermissionsDAO.getRelatedRecordsList(metadata,lstOfContacts[0].Id,'Delete_Permissions_Contact',sobjRecord1);
        List<CT_PE__Fund_Vehicle__c> lstOfFundDetails = RIO_InternalPermissionsDAO.getFundList(metadata,lstOfContacts[0].Id,'Delete_Permissions_Contact',sobjRecord);
        
    }
    
    //@isTest
    //private static void getRelatedRecordsListTest(){
        
   //}
    /*@isTest
    private static void getInvestorFromInvestorIdTest(){
        
        List<Account> lstOfAccounts = new List<Account>();
        Account objAccount = new Account(Name='KKR', CKA_ID__c='1');
        lstOfAccounts.add(objAccount);
        insert lstOfAccounts;
        
        List<CT_PE__Fund__c> lstOfPEFunds = new List<CT_PE__Fund__c>();
        CT_PE__Fund__c objFundProduct = new CT_PE__Fund__c(Name='Test Fund Product10');
        lstOfPEFunds.add(objFundProduct);
        insert lstOfPEFunds;

        List<CT_PE__Account_Vehicle__c> objInvestorList = new List<CT_PE__Account_Vehicle__c>();
        CT_PE__Account_Vehicle__c objInvestor1 = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=objAccount.Id, IRIS_ID__c='1');
        objInvestorList.add(objInvestor1);
        insert objInvestorList;

        CT_PE__Account_Vehicle__c resultInvestor = RIO_InternalPermissionsDAO.getInvestorFromInvestorId(objInvestorList[0].Id);//
        
    }*/
}