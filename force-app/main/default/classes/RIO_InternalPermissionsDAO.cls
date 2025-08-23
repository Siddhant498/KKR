/*
* @File Name : RIO_InternalPermissionsDAO.cls 
* @Description : This class contains all the essential DAO logic
* @Author :Boonguzhali Patchayappan
*/
public with sharing class RIO_InternalPermissionsDAO implements RIO_InternalPermissionsDAOInterface{
    public static User getUserDetailsData() {
        return [SELECT ID, NAME , Profile.Name from user where ID =:UserInfo.getUserId() LIMIT 1 ];
    }

    public static List<PermissionSetAssignment> getPermissionSetAssigmentDetails() {
        
        List<PermissionSetAssignment> permSetAssgn = [SELECT Id,Assignee.Name,PermissionSet.Name, PermissionSet.Label FROM PermissionSetAssignment 
                                                    WHERE AssigneeId =: UserInfo.getUserId()];
        return permSetAssgn;
    }
    
    public static List<Manage_Permission_Tab__mdt> getMetadataDetails(String objName){
        
        List<Manage_Permission_Tab__mdt> objectTabDetails = [SELECT Id, MasterLabel, Permission_Tab_Full_Labels__c, Permission_Context_Header_Label_Fields__c,
                                                             Permission_Permission_Configurations__c, Permission_Default_Tab__c, Context_Header_Fields__c, Active__c,Tab_API_Names__c,Permission_Tab_Icons__c
                                                             FROM Manage_Permission_Tab__mdt
                                                             WHERE MasterLabel =: objName and Active__c = true];
        
        System.debug('objectTabDetails--'+objectTabDetails);
        return objectTabDetails;
    }
    
    public static List<Permission_Sub_Tabs__mdt> getPermissionSubTypes(String[] mainTab, String roleName) {
         System.debug('getPermissionSubTypes--'+mainTab);
        List<Permission_Sub_Tabs__mdt> objectTabDetails = [
            SELECT Id, MasterLabel, Tab_Widgets__c, IsSelect__c, IsDelete__c, Active__c//,Object__c
            , Read_Only__c, Read_Only_Profile__c, Read_Only_Permission_Set__c
            FROM Permission_Sub_Tabs__mdt
        // WHERE MasterLabel = :mainTab and Active__c = true
        WHERE DeveloperName IN :mainTab and Active__c = true
       // WHERE MasterLabel IN (:mainTab) and Active__c = true and Object__c = :objName
        ];
        
        return objectTabDetails;
    }
    
    public static List<Permission_Tab_Configuration__mdt> getPermConfigMDTDetails(List<String> widget) {
        Map<String, Permission_Tab_Configuration__mdt> ptcMap = new Map<String, Permission_Tab_Configuration__mdt>();
        List<Permission_Tab_Configuration__mdt> permConfigDetails = [SELECT Id, MasterLabel, Headers__c, Sub_Tab__c,Order__c,
                                                                     Related_Object_Dynamic_List__c, Investment_Toggle_Needed__c, Investment_Toggle__c, Toggle_Button_Labels__c, 
                                                                     Permission_Main_Header__c, Permission_Selections__c,Permission_Type__c, Active__c  
                                                                     FROM Permission_Tab_Configuration__mdt
                                                                     WHERE MasterLabel IN: widget and Active__c = true ORDER BY Order__c ASC ];
        
        return permConfigDetails;
    }
    
    public static List<Permission_Sub_Tabs__mdt> getPermissionSubTabs(String mainTab) {
        List<Permission_Sub_Tabs__mdt> objectTabDetails = [SELECT Id, Tab_Widgets__c, IsSelect__c, Active__c
                                                           FROM Permission_Sub_Tabs__mdt
                                                           WHERE DeveloperName =: mainTab and Active__c = true];
        return objectTabDetails;
    }
    
    public static List<Permission_Tab_Configuration__mdt> getPermissionTabConfig(list<string> masterlabels, String roleName) {
        List<Permission_Tab_Configuration__mdt> permConfigDetails = [SELECT Id, 
                                                                     Related_Object_Dynamic_List__c, Active__c  
                                                                     FROM Permission_Tab_Configuration__mdt
                                                                     WHERE MasterLabel IN: masterlabels and Sub_Tab__c =: roleName and Active__c    = true];
        return permConfigDetails;
    }
    
    public static list<CT_PE__Permission_Type__c> getPermissionTypes(String[] names, String[] types){
        List<CT_PE__Permission_Type__c> permissionTypes = new List<CT_PE__Permission_Type__c>();
        try {
            permissionTypes = [SELECT Id, Name, CT_PE__Default_Alert__c, Type__c 
                               FROM CT_PE__Permission_Type__c 
                               WHERE Type__c IN :types AND Name IN :names];
        } catch (Exception ex) {
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsDAO',ex,'Error_Log','RIO','Method Name-getPermissionTypes','DAO');
            KKL.log('RIO_InternalPermissionsDAO',ex,'Error_Log','RIO','Method Name-getPermissionTypes','DAO');
        }
        return permissionTypes;
    }
    
    public static List<CT_PE__Permission__c> lstInvestors (Id ContactID, List<Id> fundIds, List<Id> invIds, List<String> permCategories){
        List<CT_PE__Permission__c> lstInvestors = [SELECT Id, CT_PE_Fund_Vehicle__c, CT_PE_Fund_Vehicle__r.Name, CT_PE__Account_Vehicle__r.Name, 
                                                   CT_PE__Account_Vehicle__c, CT_PE__Permission_Type__r.Name, Alert_on_Mailing__c, CT_PE__Permission_Type__r.Type__c 
                                                   FROM CT_PE__Permission__c 
                                                   WHERE CT_PE__Contact__c =: ContactID AND CT_PE__Status__c ='Active' 
                                                   and CT_PE__Permission_Type__r.Type__c =: 'Role' 
                                                   AND (CT_PE_Fund_Vehicle__c in: fundIds AND CT_PE__Account_Vehicle__c in: invIds)];
        return lstInvestors;                                            
    }
    
    public static List<CT_PE__Permission__c> lstFunds (Id ContactID, List<Id> fundIds, List<Id> invIds, List<String> permCategories){
        List<CT_PE__Permission__c> lstFunds = [SELECT Id, CT_PE_Fund_Vehicle__c, CT_PE_Fund_Vehicle__r.Name, CT_PE__Account_Vehicle__r.Name, 
                                               CT_PE__Account_Vehicle__c, CT_PE__Permission_Type__r.Name, Alert_on_Mailing__c, CT_PE__Permission_Type__r.Type__c 
                                               FROM CT_PE__Permission__c 
                                               WHERE CT_PE__Contact__c =: ContactID AND CT_PE__Status__c ='Active' 
                                               and CT_PE__Permission_Type__r.Type__c =: 'Set' 
                                               AND (CT_PE_Fund_Vehicle__c in: fundIds OR CT_PE__Account_Vehicle__c in: invIds)];
        return lstFunds;                                            
    }
    
    public static Contact getContactFromContactId (Id contactID){
        Contact contRecord = [SELECT AccountId FROM Contact WHERE ID =: contactID];
        return contRecord;
    }
    
    public static CT_PE__Account_Vehicle__c getInvestorFromInvestorId (Id investorId){
        CT_PE__Account_Vehicle__c investorRecord = [SELECT CT_PE__Account__c FROM CT_PE__Account_Vehicle__c WHERE ID =: investorId];
        return investorRecord;
    }

    public static Account getCompanyFromCompanyId (Id companyId){
        Account companyRecord = [SELECT id , name, CKA_ID__c FROM Account WHERE ID =: companyId];
        return companyRecord;
    }
    
    public static Dynamic_Query__mdt getDynamicQueryMdtForWidget (string masterLabel){
        Dynamic_Query__mdt dyInv = new Dynamic_Query__mdt();
        try{
            list<Dynamic_Query__mdt> dyInvList = [SELECT Id,MasterLabel,Child_Object__c,Child_Query_Available__c,Child_Query_Field__c,Child_Query_Filter__c,
                                                  Field__c,Filter__c,   Object__c,Order_By__c,Query_Limit__c,Whole_Search__c,Delete_Tab_Filters__c,Filter_Field_Label__c,
                                                  Filter_Label_API_Mapping__c,
                                                  Filter_Field_API_Name__c,
                                                  Popup_Table_Columns__c, Max_Investors_Limit__c,
                                                  Delete_Permissions_Category_Mapping__c, Show_Search_Button__c, Search_Button_Label__c,Search_Popup_Config__c, Active__c, // Added By Priya
                                                  Search_Popup_Config2__c,Show_Search_Button2__c,Search_Button_Label2__c
                                                  FROM Dynamic_Query__mdt
                                                  WHERE MasterLabel =: masterLabel and Active__c = true];
            if(!dyInvList.isEmpty()){
                dyInv = dyInvList[0];
            }
            return dyInv;
        }catch(exception ex){
            System.debug(''+ex.getMessage());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsDAO',ex,'Error_Log','RIO','Method Name-getDynamicQueryMdtForWidget','DAO');
            return null;
        }
    }
    
    public static List<CT_PE__Finaccount__c> getInvestmentDetails(Dynamic_Query__mdt dyInv, Id contactID){
        set<string> InvmntIds = new set<string>();
        List<CT_PE__Finaccount__c> investmentList = new List<CT_PE__Finaccount__c> ();
        try{
            if(dyInv.Field__c != null && dyInv.Object__c != null){
                if(dyInv.Child_Query_Available__c){
                    string permissionQuery = 'SELECT ' + dyInv.Child_Query_Field__c + ' FROM CT_PE__Permission__c ';
                    permissionQuery += ' WHERE CT_PE__Contact__c =: ContactID';
                    if(!String.isBlank(dyInv.Child_Query_Filter__c)) {
                        permissionQuery += ' AND ' + dyInv.Child_Query_Filter__c;
                    }  
                    for(CT_PE__Permission__c perm : Database.query(permissionQuery)){    
                        InvmntIds.add(''+perm.get(dyInv.Child_Query_Field__c));
                    }
                }
                
                String InvmntQue = 'SELECT ' + dyInv.Field__c;
                
                InvmntQue += ' FROM ' + dyInv.Object__c;
                if(dyInv.Child_Query_Available__c){
                    InvmntQue += ' WHERE  Id IN: InvmntIds'; 
                }
                else{
                    if(!String.isBlank(dyInv.Filter__c)) {
                        InvmntQue += ' WHERE ' + dyInv.Filter__c;   
                    } 
                }        
                if(!String.isBlank(dyInv.Order_By__c)) {
                    InvmntQue += ' ORDER BY ' + dyInv.Order_By__c;   
                }
                System.debug('InvmntQue--'+InvmntQue);
                //  List<CT_PE__Finaccount__c> investmentList = Database.query(InvmntQue);
                investmentList = Database.query(InvmntQue);
            }
        }   catch(exception ex){
            System.debug(''+ex.getMessage());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsDAO',ex,'Error_Log','RIO','Method Name-getInvestmentDetails','DAO');
        } 
        return investmentList;
    }
    
   /* public static List<CT_PE__Account_Vehicle__c> getInvestorList(Dynamic_Query__mdt dyInv, Id contactID, string mainTab, Contact contRecord ){
        set<string> InvIds = new set<string>();
        List<CT_PE__Account_Vehicle__c> investorList = new  List<CT_PE__Account_Vehicle__c>();
        try{
            if(dyInv.Field__c != null && dyInv.Object__c != null){
                if(dyInv.Child_Query_Available__c){
                    string permissionQuery = 'SELECT ' + dyInv.Child_Query_Field__c + ' FROM CT_PE__Permission__c ';
                    //  permissionQuery += ' WHERE CT_PE__Contact__c =: contactID AND CT_PE__Account__c=: accountId ';
                    permissionQuery += ' WHERE CT_PE__Contact__c =: contactID';
                    if(mainTab == 'Delete Permissions') {
                        if(!String.isBlank(dyInv.Delete_Tab_Filters__c)) {
                            permissionQuery += ' AND ' + dyInv.Delete_Tab_Filters__c;
                        }
                    }
                    else {
                        if(!String.isBlank(dyInv.Child_Query_Filter__c)) {
                            permissionQuery += ' AND ' + dyInv.Child_Query_Filter__c;
                        }
                    }         
                    system.debug('permissionQuery--' + permissionQuery);
                    for(CT_PE__Permission__c perm : Database.query(permissionQuery)){    
                        InvIds.add(''+perm.get(dyInv.Child_Query_Field__c));
                    }
                }
                
                
                string InvQue = 'SELECT ' + dyInv.Field__c;
                
                InvQue += ' FROM ' + dyInv.Object__c;
                if(dyInv.Child_Query_Available__c){
                    InvQue += ' WHERE  Id IN: InvIds'; 
                }
                else{
                    if(!String.isBlank(dyInv.Filter__c)) {
                        InvQue += ' WHERE ' + dyInv.Filter__c + '= \'' + contRecord.AccountId + '\'';   
                    } 
                }        
                if(!String.isBlank(dyInv.Order_By__c)) {
                    InvQue += ' ORDER BY ' + dyInv.Order_By__c;   
                }
                System.debug('InvQue@@@'+InvQue);
                // List<CT_PE__Account_Vehicle__c> investorList = Database.query(InvQue);
                investorList = Database.query(InvQue);
            }         
        } catch(exception ex){
            System.debug(''+ex.getMessage());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsDAO',ex,'Error_Log','RIO','Method Name-getInvestorList','DAO');
        }
        return investorList;
        
    }*/
    
    public static List<SObject> getRelatedRecordsList(Dynamic_Query__mdt dyInv, Id recordId, string mainTab, SObject sobjRecord ){
        Set<String> recordIds = new Set<String>();
        List<SObject> relatedRecordsList = new  List<SObject>();
        String permissionQuery = '';
      //  try{
            if(dyInv.Field__c != null && dyInv.Object__c != null){
                Schema.SObjectType record = recordId.getsobjecttype();
               String objectType = string.valueof(record);
                if(dyInv.Child_Query_Available__c){
                    permissionQuery = 'SELECT ' + dyInv.Child_Query_Field__c + ' FROM CT_PE__Permission__c ';
                    //  permissionQuery += ' WHERE CT_PE__Contact__c =: contactID AND CT_PE__Account__c=: accountId ';
                    if (objectType == 'Contact') {
                        permissionQuery += ' WHERE CT_PE__Contact__c =: recordId';
                    } else if (objectType == 'CT_PE__Account_Vehicle__c') {
                        permissionQuery += ' WHERE CT_PE__Account_Vehicle__c =: recordId';
                    } else if (objectType == 'Account'){
                        permissionQuery += ' WHERE CT_PE__Account__c =: recordId';
                    }
                    System.debug(permissionQuery + '***mainTab247***'+mainTab);
                    if(mainTab == 'Delete_Permissions_Investor' || mainTab == 'Delete_Permissions_Contact' || mainTab == 'Delete Permissions') {
                        if(!String.isBlank(dyInv.Delete_Tab_Filters__c)) {
                            permissionQuery += ' AND ' + dyInv.Delete_Tab_Filters__c;
                        }
                        System.debug(dyInv.Delete_Tab_Filters__c + '***Delete_Tab_Filters__c');
                    } else {
                        if(!String.isBlank(dyInv.Child_Query_Filter__c)) {
                            permissionQuery += ' AND ' + dyInv.Child_Query_Filter__c;
                        }
                        System.debug(dyInv.Child_Query_Filter__c + '***Child_Query_Filter__c');
                    }       
                    system.debug('permissionQuery--' + permissionQuery);
                    for(CT_PE__Permission__c perm : Database.query(permissionQuery)){    
                        recordIds.add(''+perm.get(dyInv.Child_Query_Field__c));
                    }
                }
                
                string InvQue = 'SELECT ' + dyInv.Field__c;
                
                InvQue += ' FROM ' + dyInv.Object__c;
                if(dyInv.Child_Query_Available__c){
                    InvQue += ' WHERE  Id IN: recordIds'; 
                }
                else{
                    if(!String.isBlank(dyInv.Filter__c)) {
                        if (objectType == 'CT_PE__Account_Vehicle__c') {
                            InvQue += ' WHERE ' + dyInv.Filter__c;// + '= \'' + sobjRecord.get('AccountId') + '\'';
                        } else if (objectType == 'Contact') {
                            InvQue += ' WHERE ' + dyInv.Filter__c + '= \'' + sobjRecord.get('CT_PE__Account__c') + '\'';
                        } else if (objectType == 'Account') {
                            InvQue += ' WHERE CT_PE__Account__c =: recordId AND ' + dyInv.Filter__c;
                        }
                    } 
                }        
                if(!String.isBlank(dyInv.Order_By__c)) {
                    InvQue += ' ORDER BY ' + dyInv.Order_By__c;   
                }
                System.debug('InvQue@@@'+InvQue);
                // List<CT_PE__Account_Vehicle__c> investorList = Database.query(InvQue);
                relatedRecordsList = Database.query(InvQue);
            }         
       /* } catch(exception ex){
            System.debug(''+ex.getMessage());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsDAO',ex,'Error_Log','RIO','Method Name-getRelatedRecordsList','DAO');
        }*/
        return relatedRecordsList;
        
    }
    
    public static List<CT_PE__Fund_Vehicle__c> getFundList(Dynamic_Query__mdt dyFund, Id contactID, string mainTab, Contact contRecord ){
        set<string> fundIds = new set<string>();
        set<Id> filteredfundIds = new set<Id>();
        List<CT_PE__Fund_Vehicle__c> fundList = new List<CT_PE__Fund_Vehicle__c>();
        try{
            if(dyFund.Field__c != null && dyFund.Object__c != null){
                if(dyFund.Child_Query_Available__c){
                    string permissionQuery = 'SELECT ' + dyFund.Child_Query_Field__c + ' FROM CT_PE__Permission__c ';
                    // permissionQuery += ' WHERE CT_PE_Fund_Vehicle__c IN: fundIds ';
                    permissionQuery += ' WHERE CT_PE__Contact__c =: ContactID';
                    if(mainTab == 'Delete Permissions') {
                        if(!String.isBlank(dyFund.Delete_Tab_Filters__c)) {
                            permissionQuery += ' AND ' + dyFund.Delete_Tab_Filters__c;
                        }
                    }
                    else {
                        if(!String.isBlank(dyFund.Child_Query_Filter__c)) {
                            permissionQuery += ' AND ' + dyFund.Child_Query_Filter__c;
                        }
                    }
                    for(CT_PE__Permission__c perm : Database.query(permissionQuery)){
                        filteredfundIds.add(''+perm.get(dyFund.Child_Query_Field__c));
                    }  
                }
                
                String fundQue = 'SELECT ' + dyFund.Field__c;
                fundQue += ' FROM ' + dyFund.Object__c;
                if(dyFund.Child_Query_Available__c){
                    fundQue += ' WHERE Id IN: filteredfundIds';   
                }
                else{
                    if(!String.isBlank(dyFund.Filter__c)) {
                        fundQue += ' WHERE ' + dyFund.Filter__c + '= \'' + contRecord.AccountId + '\')';   
                    }
                }
                if(!String.isBlank(dyFund.Order_By__c)) {
                    fundQue += ' ORDER BY ' + dyFund.Order_By__c;   
                }
                System.debug('fundQue--'+fundQue);
                //  List<CT_PE__Fund_Vehicle__c> fundList = Database.query(fundQue);
                fundList = Database.query(fundQue);
            }
        } catch(exception ex){
            System.debug(''+ex.getMessage());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsDAO',ex,'Error_Log','RIO','Method Name-getFundList','DAO');
        }
        return fundList;
    }
    
   /* public static Contact getContactDetails(Dynamic_Query__mdt dyCon,Id ContactID){
        Contact conRec = new Contact ();
        try{
            if(dyCon.Field__c != null && dyCon.Object__c != null){
                String conQue = 'SELECT ' + dyCon.Field__c + ' FROM ' + dyCon.Object__c + ' WHERE Id = \'' + ContactID + '\'';
                if(!String.isBlank(dyCon.Filter__c)) {
                    conQue += ' AND ' + dyCon.Filter__c;
                }
                //   Contact conRec = Database.query(conQue);
                conRec = Database.query(conQue);
            }
        } catch(exception ex){
            System.debug(''+ex.getMessage());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsDAO',ex,'Error_Log','RIO','Method Name-getContactDetails','DAO');
        }
        return conRec;
    }*/
    
    public static SObject getObjectDetails(Dynamic_Query__mdt dyCon,Id recordId){
        SObject record = null;
        try{
            String recordQuery = '';
            System.debug('dyCon :: ' + dyCon);
            System.debug('recordId :: ' + recordId);
            if(dyCon.Field__c != null && dyCon.Object__c != null){
                if(dyCon.MasterLabel.contains('Company')){
                     recordQuery  = 'SELECT ' + dyCon.Field__c + ' FROM ' + dyCon.Object__c + ' WHERE ' + dyCon.Filter__c;
                } else{
                     recordQuery  = 'SELECT ' + dyCon.Field__c + ' FROM ' + dyCon.Object__c + ' WHERE Id = \'' + recordId + '\'';
                }                
                if(!String.isBlank(dyCon.Filter__c) && !dyCon.MasterLabel.contains('Company')) {
                    recordQuery  += ' AND ' + dyCon.Filter__c;
                }
                //   Contact conRec = Database.query(conQue);
                system.debug('dynamicName7 ' +recordQuery);
                record = Database.query(recordQuery );
            }
        } catch(exception ex){
            System.debug(''+ex.getMessage()+ex.getLineNumber());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsDAO',ex,'Error_Log','RIO','Method Name-getContactDetails','DAO');
        }
        return record;
}
    
public static List<SObject> getObjectDetailsForCompany(Dynamic_Query__mdt dyCon,Id recordId){
    List<SObject> records = null;
    try{
        String recordQuery = '';
        System.debug('dyCon :: ' + dyCon);
        System.debug('recordId :: ' + recordId);
        if(dyCon.Field__c != null && dyCon.Object__c != null){
           
            recordQuery  = 'SELECT ' + dyCon.Field__c + ' FROM ' + dyCon.Object__c + ' WHERE '+' CT_PE__Account__c =\''+ recordId+'\'' +' AND '+ dyCon.Filter__c;
            //   Contact conRec = Database.query(conQue);
            system.debug('dynamicName7 ' +recordQuery);
            records = Database.query(recordQuery );

            if(records.isEmpty()){
                recordQuery  = 'SELECT ' + 'Id, Name, CKA_Id__c ' + ' FROM ' + 'Account' + ' WHERE '+' Id =\''+ recordId+'\'' ;
                //   Contact conRec = Database.query(conQue);
                system.debug('dynamicName7 ' +recordQuery);
                records = Database.query(recordQuery );
            }
        }
    } catch(exception ex){
        System.debug(''+ex.getMessage()+ex.getLineNumber());
        KKRLogger KKL=New KKRLogger();
        KKL.log('RIO_InternalPermissionsDAO',ex,'Error_Log','RIO','Method Name-getContactDetails','DAO');
    }
    return records;
}
    
    /* public static Dynamic_Query__mdt getDynamicQueryMdtForDynamicName (String dynamicName){
Dynamic_Query__mdt dyCon = [SELECT Id, MasterLabel, Field__c, Filter__c, Object__c,
Filter_Field_Label__c,
Filter_Label_API_Mapping__c,
Filter_Field_API_Name__c,
Popup_Table_Columns__c,
Query_Limit__c
FROM Dynamic_Query__mdt
WHERE MasterLabel =: dynamicName];
return dyCon;
}*/
    
    
    public static boolean insertRioPermActionItemList(list<RIO_Permission_Action_Item__c> rioPermActionItemList){
        insert rioPermActionItemList;
        return true;
    }
    
    public static list<Permission_Tab_Configuration__mdt> getRolePermissionCustomMetadata (String tabName){
        list<Permission_Tab_Configuration__mdt> customMetadata = new list<Permission_Tab_Configuration__mdt>();
        customMetadata = [select Id,
                          Columns_Long__c,
                          Headers__c,
                          Active__c,
                          Sub_Tab__c,
                          Is_Fund__c,
                          Filter_Based_on_Primary_Object__c,
                          Header_Angle__c,
                          Permission_Type_Filter__c,
                          Permission_Name__c,
                          Permission_Selections__c,Permission_Sub_Header__c,Permission_Main_Header__c,
                          Permission_Filter_Long__c,
                          Permission_Type__c,
                          Check_Active_Status__c
                          from Permission_Tab_Configuration__mdt
                          where Label =: tabName and Active__c=true];
        return customMetadata;
    }
    
    public static List<CT_PE__Permission__c> getpermissionList(list<Permission_Tab_Configuration__mdt> customMetadata,string contactId){
        List<CT_PE__Permission__c> permsList = new List<CT_PE__Permission__c>();
        try{
            if(!customMetadata.isEmpty()){
                string Fields =  customMetadata[0].Columns_Long__c.replace(';',',');
                string permQuery = 'SELECT '+ Fields + ' From CT_PE__Permission__c WHERE ';
                if(customMetadata[0].Permission_Filter_Long__c != null){
                    permQuery += customMetadata[0].Permission_Filter_Long__c;
                }
                System.debug('@@82024 Permission_Filter_Long__c --' + customMetadata[0].Permission_Filter_Long__c); 
                if(customMetadata[0].Permission_Type_Filter__c != null){
                    permQuery += ' AND ' + customMetadata[0].Permission_Type_Filter__c;
                }
                System.debug('@@82024 Permission_Type_Filter__c ***' + customMetadata[0].Permission_Type_Filter__c); 
                if(customMetadata[0].Permission_Name__c != null){
                    permQuery += 'AND ' + customMetadata[0].Permission_Name__c;
                }
                //  System.debug('Permission_Name__c ***' + customMetadata[0].Permission_Name__c);  
                permQuery += 'Order By CT_PE_Fund_Vehicle__r.Name, CT_PE__Account_Vehicle__r.Name,CT_PE__Contact__r.Name';
                System.debug('@@82024 permQuery***' + permQuery);    
                permsList = Database.query(permQuery);
            }
        }catch(exception ex){
            System.debug(''+ex.getMessage());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsDAO',ex,'Error_Log','RIO','Method Name-getpermissionList','DAO');
        }
        return permsList;
    }
    
    
    // The following methods have been added by Priya.
    public static List<RIO_Permission_Action__c> GetAllRIOPermissionActionsByStatus(String status, String actionType) {
        String InternalPermissions_RecordType = Schema.getGlobalDescribe().get('RIO_Permission_Action__c').getDescribe().getRecordTypeInfosByDeveloperName().get('Internal_Permissions').getRecordTypeId(); 
        return [select Id from RIO_Permission_Action__c where Status__c=:status and Type__c =:actionType and recordTypeId =: InternalPermissions_RecordType];
    }
    
    public static void DeletePermissions(List<CT_PE__Permission__c> lstPermissionsToDelete) {
        try{
            Database.DeleteResult[] drList = Database.delete(lstPermissionsToDelete, false);
            for(Integer index = 0, size = drList.size(); index < size; index++) {
                if(!drList[index].isSuccess()) {
                    for(Database.Error err : drList[index].getErrors()) {                    
                        System.debug(err.getStatusCode() + ': ' + err.getMessage());
                        System.debug('The following error : ' + err.getFields());
                    }
                }
            }
        }catch(exception ex){
            System.debug(''+ex.getMessage());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsDAO',ex,'Error_Log','RIO','Method Name-DeletePermissions','DAO');
        }
    }

    public static Map<Id, CT_PE__Permission__c> getExistingPermDetails(Set<Id> permIds){
        Map<Id, CT_PE__Permission__c> existingPermMap;
        try {
            existingPermMap = new Map<Id, CT_PE__Permission__c>([Select Id, CT_PE__Status__c from CT_PE__Permission__c where Id in: permIds]);
        } catch (Exception ex) {
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsDAO',ex,'Error_Log','RIO','Method Name-getExistingPermDetails','DAO');
        }
        return existingPermMap;
    }
    
    public static void UpdateRioBulkActionItems(List<RIO_Permission_Action_Item__c> lstBulkActionItemsRelatedToDelete) {
        try{
            Database.SaveResult[] drList = Database.Update(lstBulkActionItemsRelatedToDelete, false);
            for(Integer index = 0, size = drList.size(); index < size; index++) {
                if(!drList[index].isSuccess()) {
                    for(Database.Error err : drList[index].getErrors()) {                    
                        System.debug(err.getStatusCode() + ': ' + err.getMessage());
                        System.debug('The following error : ' + err.getFields());
                    }
                }
            }}catch(exception ex){
                System.debug(''+ex.getMessage());
                KKRLogger KKL=New KKRLogger();
                KKL.log('RIO_InternalPermissionsDAO',ex,'Error_Log','RIO','Method Name-UpdateRioBulkActionItems','DAO');
            }
    }
    
    /*public static void DeleteRioBulkActionItems(List<RIO_Permission_Action_Item__c> lstBulkActionItemsRelatedToDelete) {
try{
Database.DeleteResult[] drList = Database.delete(lstBulkActionItemsRelatedToDelete, false);
for(Integer index = 0, size = drList.size(); index < size; index++) {
if(!drList[index].isSuccess()) {
for(Database.Error err : drList[index].getErrors()) {                    
System.debug(err.getStatusCode() + ': ' + err.getMessage());
System.debug('The following error : ' + err.getFields());
}
}
}}catch(exception ex){
System.debug(''+ex.getMessage());
KKRLogger KKL=New KKRLogger();
KKL.log('RIO_InternalPermissionsDAO',ex,'Error_Log','RIO','Method Name-DeleteRioBulkActionItems','DAO');
}
}*/
    
    public static void UpdateRIOBulkActions(List<RIO_Permission_Action__c> lstBulkActions) {
        try{
            Database.SaveResult[] srList = Database.Update(lstBulkActions, false);
            for(Integer index = 0, size = srList.size(); index < size; index++) {
                if(!srList[index].isSuccess()) {
                    for(Database.Error err : srList[index].getErrors()) {                    
                        System.debug(err.getStatusCode() + ': ' + err.getMessage());
                        System.debug('The following error : ' + err.getFields());
                    }
                }
            }} catch(exception ex){
                System.debug(''+ex.getMessage());
                KKRLogger KKL=New KKRLogger();
                KKL.log('RIO_InternalPermissionsDAO',ex,'Error_Log','RIO','Method Name-UpdateRIOBulkActions','DAO');
            }
    }
    
    public static List<CT_PE__Permission__c> GetPEPermissions(List<String> lstPermissionFields, string  strFilter) {
        Map<Id, List<CT_PE__Permission__c>> mapContact_Permissions = new Map<Id, List<CT_PE__Permission__c>>();
        String strPermissionQuery = 'select ' + String.join(lstPermissionFields, ', ') + ', CT_PE__Permission_Type__r.Name from CT_PE__Permission__c where ' + strFilter;
        System.debug('strPermissionQuery -- ' + strPermissionQuery);
        return Database.query(strPermissionQuery);
    }
    
    public static Set<Id> UpdatePermissionsByRIOBulkActionActionItems(List<CT_PE__Permission__c> lstPermissionsToDelete , List<RIO_Permission_Action_Item__c> lstBulkActionItemsRelatedToDelete ) {
        
        Map<Id, RIO_Permission_Action_Item__c> mapBulkActionItemToUpdate = new Map<Id, RIO_Permission_Action_Item__c>();
        Integer i=0;
        Set<Id> setBulkActionsWithErrors = new Set<Id>();
        try{
            if(lstPermissionsToDelete.size() > 0) {
                // #1 DML Operation here...
                
                System.debug('RIO #6 :: lstPermissionsToDelete size :: '+ lstPermissionsToDelete.size());
                System.debug('RIO #6 :: lstBulkActionItemsRelatedToDelete size :: '+ lstBulkActionItemsRelatedToDelete.size());
                
                for (Database.SaveResult sr : Database.update(lstPermissionsToDelete, false)) {
                    if(lstBulkActionItemsRelatedToDelete.size() > i) {
                        System.debug('RIO #6 :: ' + i) ;
                        RIO_Permission_Action_Item__c rai = lstBulkActionItemsRelatedToDelete[i];
                        if (mapBulkActionItemToUpdate.get(rai.Id) != null) {
                            rai = mapBulkActionItemToUpdate.get(rai.Id);
                        }
                        
                        if (!sr.isSuccess()) {
                            CT_PE__Permission__c pms = lstPermissionsToDelete[i];
                            List<String> messages = new List<String>();
                            Boolean onlyDuplicates = true;
                            for (Database.Error e : sr.getErrors()) {
                                if (e.getMessage() != null && !e.getMessage().containsIgnoreCase('duplicate')) 
                                {
                                    messages.add('[' + pms.get(' '+'CT_PE__Permission_Type__c') + ' - '
                                                 + String.valueOf(CT_UI.Common_SObject.getSObjectFieldValue(pms, ' '+' CT_PE__Permission_Type__r.Name'))
                                                 + '] ' + e.getFields() + ' ' + e.getMessage());
                                    onlyDuplicates = false;
                                }
                            }
                            if (!onlyDuplicates) {
                                rai.Errors__c = String.join(messages, '.\n');
                                setBulkActionsWithErrors.add(rai.RIO_Permission_Action__c);
                            }
                        } else {
                            rai.Completed__c = true;
                        }
                        mapBulkActionItemToUpdate.put(rai.Id, rai);
                        // lstBulkActionItemsRelatedToDelete.size();
                        i++;
                    }
                    
                }
                // #6 Priya Added this method for update :: #6
                UpdateRioBulkActionItems(lstBulkActionItemsRelatedToDelete);
                //DeletePermissions(lstPermissionsToDelete);
            }
        }
        catch(exception ex){
            System.debug(''+ex.getMessage());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsDAO',ex,'Error_Log','RIO','Method Name-UpdatePermissionsByRIOBulkActionActionItems','DAO');
        }
        return setBulkActionsWithErrors;
    }
    
    public static list<CT_PE__Permission_Type__c> getPermissionTypeOnName(List<String> types){
        List<CT_PE__Permission_Type__c> permissionTypes = new List<CT_PE__Permission_Type__c>();
        try {
            permissionTypes = [Select Id, Name, Type__c from CT_PE__Permission_Type__c where Type__c in :types];
        } catch (Exception ex) {
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsDAO',ex,'Error_Log','RIO','Method Name-getPermissionTypeOnName','DAO');
        }
        return permissionTypes;
    }
    
    public static list<CT_PE__Finaccount__c> getInvstrsFromInvstmt(Set<Id> investorIds){
        List<CT_PE__Finaccount__c> invtrDtls = new List<CT_PE__Finaccount__c>();
        try {
            invtrDtls = [SELECT ID, CT_PE__Fund_Vehicle__c, 
                         CT_PE__Account_Vehicle__c 
                         FROM CT_PE__Finaccount__c 
                         where CT_PE__Account_Vehicle__c IN: investorIds];
        } catch (Exception ex) {
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsDAO',ex,'Error_Log','RIO','Method Name-getInvstrsFromInvstmt','DAO');
        }
        return invtrDtls;
    }
    
     /*public static list<CT_PE__Permission__c> getPermissionsOnType(Set<Id> setInvIds, Id conId, List<Id> setPermTypeId){
        List<CT_PE__Permission__c> permDtls = new List<CT_PE__Permission__c>();
        try {
            permDtls = [SELECT ID, CT_PE_Fund_Vehicle__c, CT_PE__Contact__c,
                         CT_PE__Account_Vehicle__c , CT_PE__Permission_Type__c
                         FROM CT_PE__Permission__c 
                         where CT_PE__Account_Vehicle__c IN: setInvIds
                         and CT_PE__Contact__c =: conId 
                         and CT_PE__Permission_Type__c in: setPermTypeId];
        } catch (Exception ex) {
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsDAO',ex,'Error_Log','RIO','Method Name-getPermissionsOnType','DAO');
        }
        return permDtls;
    }*/

    //stared Added by Hyma 1/16/2024
    public static list<CT_PE__Permission__c> getPermissionsOnTypes(Set<Id> setInvIds, list<string> conList, List<Id> setPermTypeId){
        List<CT_PE__Permission__c> permDtls = new List<CT_PE__Permission__c>();
        try {
            permDtls = [SELECT ID, CT_PE_Fund_Vehicle__c, CT_PE__Contact__c,
                         CT_PE__Account_Vehicle__c , CT_PE__Permission_Type__c, CT_PE__Status__c
                         FROM CT_PE__Permission__c 
                         where CT_PE__Account_Vehicle__c IN: setInvIds
                         and CT_PE__Contact__c IN: conList 
                         and CT_PE__Permission_Type__c in: setPermTypeId];
        } catch (Exception ex) {
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsDAO',ex,'Error_Log','RIO','Method Name-getPermissionsOnType','DAO');
        }
        return permDtls;
    }   
    //ended Added by Hyma 1/16/2024
    
    public static String upsertPermissions(List<CT_PE__Permission__c> lstToUpsert){  
       system.debug('Hyma@@@@2'+lstToUpsert);
        list<PermissionSetAssignment> PermissionSetAssignmentList = [SELECT Id, PermissionSet.Name, AssigneeId, Assignee.Name 
                                                                        FROM PermissionSetAssignment
                                                                        WHERE AssigneeId =: userInfo.getUserId() AND
                                                                              PermissionSet.Name  = 'Permission_Active_Approvals' ];
        list<string> lstToUpdateIds = new list<string>();
       for(CT_PE__Permission__c perm : lstToUpsert){
            system.debug(perm);
            if(perm.Id != null){
                lstToUpdateIds.add(perm.Id);
            }
        }
        Map<Id, CT_PE__Permission__c> permissionMap = new Map<Id, CT_PE__Permission__c>([select Id,CT_PE__Status__c from CT_PE__Permission__c where Id IN: lstToUpdateIds]);
       try {
            list<CT_PE__Permission__c> lstToUpdate = new list<CT_PE__Permission__c>();
            list<CT_PE__Permission__c> lstToInsert = new list<CT_PE__Permission__c>();
            for(CT_PE__Permission__c perm : lstToUpsert){
                system.debug(perm);
                if(perm.Id != null){
                   
                    system.debug('Hyma@@@@3Insideupdate');
                    if((permissionMap.get(perm.Id).CT_PE__Status__c != 'Draft' && PermissionSetAssignmentList.isEmpty()) 
                       || (!PermissionSetAssignmentList.isEmpty()) || (UserInfo.getProfileId() == System.Label.System_Admin_Profile_Id))
                    {
                        perm.Internal_Permission__c = true;
                    	perm.Created_Source__c = 'Internal Permission';
                    lstToUpdate.add(perm);
                    }
                
                    
                }
                else{
                    perm.Created_Source__c = 'Internal Permission';
                    perm.Internal_Permission__c = true;
                    lstToInsert.add(perm);
                   system.debug('Hyma@@@@4Insideupdate');
                }
            }
            Database.Update(lstToUpdate);
            Database.Insert(lstToInsert);
            //update lstToUpdate;
           // insert lstToInsert;
           //upsert lstToUpsert;
           return 'ok';
      }
        catch (Exception e) {
            string errors = e.getMessage().split(',')[1];
            string errorMessage = errors;
            system.debug('RIO****errorMessage'+errorMessage);
            system.debug('RIO****'+e.getMessage().split(',')[1]);
            return errorMessage;
        }
    }
    
    public static List<String> getInvestorsWithFunds(List<String> invIds){
        List<String> invtrIds = new List<String>();
        try {
            for(CT_PE__Finaccount__c invstmt : [SELECT ID, CT_PE__Fund_Vehicle__c, 
                         CT_PE__Account_Vehicle__c 
                         FROM CT_PE__Finaccount__c 
                         where CT_PE__Account_Vehicle__c IN: invIds]) {
                
                invtrIds.add(invstmt.CT_PE__Account_Vehicle__c);
                         
            }
        } catch (Exception ex) {
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsDAO',ex,'Error_Log','RIO','Method Name-getInvestorsWithFunds','DAO');
        }
        return invtrIds;
    }
    
}