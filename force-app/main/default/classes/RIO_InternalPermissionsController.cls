/*
* @File Name : RIO_InternalPermissionsController.cls
* @Description :
* @Author :
*/
public with sharing class RIO_InternalPermissionsController {
    @AuraEnabled(Cacheable=true)
    
    public static User getUserDetailsData() {

        return RIO_InternalPermissionsService.getUserDetailsData();
    }

    @AuraEnabled(Cacheable=true)
    public static string getCustomLabelData() {

        return System.Label.Page_Size_Internal_Permissions;
    }
    
    @AuraEnabled(Cacheable = true)
    public static List<String> getPermissionSetAssigmentDetails() {
            
        return RIO_InternalPermissionsService.getPermissionSetAssigmentDetails();
    }
    
    @AuraEnabled(Cacheable=true)
    public static List<Manage_Permission_Tab__mdt> getMetadataDetails(String objName) {
        
         return RIO_InternalPermissionsService.getMetadataDetails(objName);
    }
    
    
    @AuraEnabled(Cacheable=true)
    public static TabWrapper getPermissionSubTypes(String[] mainTab, String roleName) {
        TabWrapper wrapper = new TabWrapper();
        try{
        List<Permission_Sub_Tabs__mdt> objectTabDetails = RIO_InternalPermissionsService.getPermissionSubTypes(mainTab, roleName);
        
        List<TabWrapper> tabWrappers = new List<TabWrapper>();
        List<String> masterlabels = new List<String>();
        Boolean deleteTab;
        Boolean isSelect;
        
        Boolean IsReadOnly;
        String ReadOnlyProfile;
        String ReadOnlyPermissionSet;
            
        for (Permission_Sub_Tabs__mdt SubTab : objectTabDetails) {
            masterlabels = SubTab.Tab_Widgets__c.split(';');
            deleteTab = SubTab.IsDelete__c;
            isSelect = SubTab.IsSelect__c;
            IsReadOnly = SubTab.Read_Only__c;
            ReadOnlyProfile = SubTab.Read_Only_Profile__c;
            ReadOnlyPermissionSet = SubTab.Read_Only_Permission_Set__c;
        }
 
        wrapper.tabWidgets = masterlabels;
        wrapper.deleteTab  = deleteTab;
        wrapper.isSelected = isSelect;
        wrapper.IsReadOnly = IsReadOnly;
        wrapper.ReadOnlyProfile = ReadOnlyProfile;
       wrapper.ReadOnlyPermissionSet = ReadOnlyPermissionSet;
            
        }   catch(exception ex){
              System.debug(''+ex.getMessage());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsController',ex,'Error_Log','RIO','Method Name-getPermissionSubTypes','Apex Controller');
        }
        return wrapper; 
     }
    
    @AuraEnabled(cacheable=false)
    public static RIO_InternalPermissionsService.permTypeClass getPermissionTypes(String[] names, String[] types){
       return RIO_InternalPermissionsService.getPermissionTypes(names, types);
    }
    
    @AuraEnabled(Cacheable=true)
   public static list<Permission_Tab_Configuration__mdt> getPermConfigMDTDetails(list<String> widget) {
       
       return RIO_InternalPermissionsService.getPermConfigMDTDetails(widget);
        
   }
    @AuraEnabled//(Cacheable=true)
    public static List<sObject> getObjectDetails(Id recordId,string mainTab, string roleName,string objName) {
        system.debug('dynamicName1 ' + recordId);
        system.debug('dynamicName2 ' + mainTab);
        system.debug('dynamicName3 ' + roleName);
        system.debug('dynamicName4 ' + objName);
        List<sObject> objRecList = new List<sObject>();
        SObject objRec;
        try{
        
        string dynamicName = '';
        if(objName == 'Company'){//objName will be contact for company as we will fectch contact details first and investor in relateddetails 
            dynamicName = RIO_InternalPermissionsService.getQueryName(mainTab,roleName,'Contact',objName);        
        }else{
		    dynamicName = RIO_InternalPermissionsService.getQueryName(mainTab,roleName,objName,objName);
        }
		system.debug('dynamicName5 ' + dynamicName);
		Dynamic_Query__mdt dyCon = RIO_InternalPermissionsService.getDynamicQueryMdtForContact(dynamicName);
        system.debug('dynamicName6 ' + dyCon);
        if(objName.equals('Company')){
            objRecList = RIO_InternalPermissionsService.getRecordDetailsForCompany(dyCon, recordId);
        }else{
		    objRec = RIO_InternalPermissionsService.getRecordDetails(dyCon, recordId);
        }
        if(objRec != null && !objName.equals('Company')){
            objRecList.add(objRec);
        }
		} catch(exception ex){
              System.debug(''+ex.getMessage()+':: '+ ex.getStackTraceString());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsController',ex,'Error_Log','RIO','Method Name-getPermissionSubTypes','Apex Controller');
        }
        system.debug('getObjectDetails returned records :: ' + objRecList);
        return objRecList;
		
		
}
    
    //To get the Fund Details
    @AuraEnabled
    public static FundInnerClass getFundDetails(Id ContactID,string mainTab,string roleName,string objName) { //in UI removed this logic, in future will include
        FundInnerClass FundInner = new FundInnerClass();
        try{
        Dynamic_Query__mdt dyFund = RIO_InternalPermissionsService.getDynamicQueryMdtforFund(roleName, mainTab, objName);
        
        List<CT_PE__Fund_Vehicle__c> fundList = RIO_InternalPermissionsService.getFundDetails(dyFund, contactID, roleName, mainTab, objName);
       // FundInnerClass FundInner = new FundInnerClass();
        FundInner.FundList = fundList;
        FundInner.AllFundList = fundList;
        FundInner.isWhole = dyFund.Whole_Search__c;
        if(!dyFund.Child_Query_Available__c && dyFund.Whole_Search__c){
            FundInner.AllFundList = Database.query('select ' +dyFund.Field__c + ' FROM ' + dyFund.Object__c + ' Limit ' + dyFund.Query_Limit__c);
        }
        } catch(exception ex){
              System.debug(''+ex.getMessage());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsController',ex,'Error_Log','RIO','Method Name-getPermissionSubTypes','Apex Controller');
        }
        return FundInner;    

    }

    public class queryClass{
        @AuraEnabled public string query{get;set;}
    }

    //To get the Search Records from the Popup by passing the search value
    @AuraEnabled(cacheable=true)
    public static list<sobject> InvestorSearchDetails(string value,string search,string query,string columns,list<string> investorIds,String objName) {

        System.debug('value :: '+value+ 'search' + search + ' query :: '+query);
        System.debug( 'columns :: '+ columns);
        System.debug('invstorids :: '+investorIds+'objName'+objName);
        list<sobject> InvestorList = New list<sobject>() ;
        try{            
            string searchString = '%'+search+'%';
            list<OptionsColumns> columsList = (list<OptionsColumns>)JSON.deserialize(columns,list<OptionsColumns>.class);
            queryClass queryRecord = (queryClass)JSON.deserialize(query,queryClass.class);
            query = queryRecord.query;
            string type = 'text';
            for(OptionsColumns col : columsList){
                if(value == col.fieldName){
                    type = col.type;
                }
            }
            list<string> queryList = query.split('Limit');
            string Newquery = queryList[0];
            if(type.toLowerCase() == 'boolean'){
                boolean searchBool = Boolean.valueof(search);
                //Newquery += ' where '+ value +'=' +searchBool;
                Newquery += ' AND '+ value +'=' +searchBool;
            }
            else{
                //Newquery += ' where ' + value +' LIKE: searchString';
                Newquery += ' AND '+ value +' LIKE: searchString';
            }
            
            Newquery += ' AND Id NOT IN: investorIds LIMIT '+queryList[1];
            
            System.debug('Query :: '+ Newquery);
            InvestorList = Database.query(Newquery);
            
            if(objName.equals('Investor')){
                System.debug('Results Returned :: ' + InvestorList);
                return InvestorList;
            }
            for(sobject sobj : InvestorList){
                for(OptionsColumns col : columsList){
                    if(col.type == 'REFERENCE'){
                        string fieldname = col.fieldName.replace('__c','__r');
                        System.debug('reference :: ' + fieldname);
                        System.debug('Objectdata :: ' + sobj);
                        sobj.put(col.fieldName,''+sobj.getsobject(fieldname).get('Name'));
                    }
                }
            }
            if(objName.equals('Company')){
                System.debug('Company Results Returned :: ' + InvestorList);
                return InvestorList;
            }
            
            // Checking Investor has data inCT_PE__Finaccount__c STARTs Here
            List<Id> setInvestorsIds = new List<Id>();            
            for(sobject sobj : InvestorList){
                setInvestorsIds.add(sobj.Id);
            }
            List<String> invIdsT = RIO_InternalPermissionsService.getInvestorsWithFunds(setInvestorsIds);
            Set<String> uniqueValues = new Set<String>(invIdsT);
            List<sobject> returnInvestorList = new list<sobject>() ;
            if(uniqueValues != null && uniqueValues.size() > 0) {
                for(string invId : uniqueValues) {
                    for(sobject sobj : InvestorList) {
                        if(invId == sobj.Id) {
                            returnInvestorList.add(sobj);
                        }
                    }
                }
                InvestorList = returnInvestorList ;
            }
            else {
                InvestorList = new list<sobject>() ;
            }
            // Checking Investor has data inCT_PE__Finaccount__c ENDs Here
            
            
        }catch(exception ex){
            System.debug(''+ex.getMessage()+' :: stack trace' +ex.getStackTraceString());
            KKRLogger KKL=New KKRLogger();    
            KKL.log('RIO_InternalPermissionsController',ex,'Error_Log','RIO','Method Name-InvestorSearchDetails','Apex Controller');
        }
        System.debug('Results Returned :: ' + InvestorList);
        return InvestorList;
    }
        @AuraEnabled
    public static InvestorInnerClass getRelatedRecordsDetails(Id recordId,string roleName,string mainTab,string objName) {
        InvestorInnerClass InvInner = new InvestorInnerClass();
        try{
        String getObject = (objName == 'Investor') ? 'Contact' : 'Investor';
        if(objName == 'Company'){
            getObject = 'Company';
            objName = 'Investor';
        }
        Dynamic_Query__mdt dyInv = RIO_InternalPermissionsService.getDynamicQueryMdt(roleName, mainTab, getObject,objName);
        system.debug('Hyma@@@@1'+dyInv);

       // List<SObject> recordsList = RIO_InternalPermissionsService.getInvestorDetails(dyInv, recordId, roleName, mainTab, objName);   
        List<SObject> recordsList = RIO_InternalPermissionsService.getRelatedRecordDetails(dyInv, recordId, roleName, mainTab, objName); 
        
       // InvestorInnerClass InvInner = new InvestorInnerClass();
        InvInner.recordsList = recordsList;
        InvInner.allRecordsList = recordsList;
        if(dyInv != NULL){     
            InvInner.isWhole = dyInv.Whole_Search__c;
        // :: Added By Priya Start Here ::
            InvInner.DeletePermissionsCategoryMapping = dyInv.Delete_Permissions_Category_Mapping__c;
            InvInner.isSearchVisible = dyInv.Show_Search_Button__c;
            InvInner.searchText = dyInv.Search_Button_Label__c;
            // added by hyma
            InvInner.SearchConfig = dyInv.Search_Popup_Config__c;
            InvInner.MasterLabel = dyInv.MasterLabel;
            // :: Added By Priya End Here::
            if(getObject == 'Company'){
                InvInner.parentSearchConfig = dyInv.Search_Popup_Config2__c;
                InvInner.isParentSearchVisible = dyInv.Show_Search_Button2__c;
                InvInner.parentsearchText = dyInv.Search_Button_Label2__c;
                //InvInner.isActive2 = dyInv.Active_Button2__c;
            }
        if(dyInv.Whole_Search__c){
            String filterCriteria = String.isBlank(dyInv.Filter__c) ||  objName != 'Investor' ? '' : ' WHERE ' + dyInv.Filter__c;
            InvInner.allRecordsList = Database.query('select ' +dyInv.Field__c + ' FROM ' + dyInv.Object__c  + filterCriteria + ' Limit ' + dyInv.Query_Limit__c);
        }
       }
            }catch(exception ex){
              System.debug(''+ex.getMessage() + ex.getLineNumber()+ex.getStackTraceString());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsController',ex,'Error_Log','RIO','Method Name-getInvestorDetails','Apex Controller');
        }
        System.debug('getRelatedRecordsDetails :: '+ InvInner);
        return InvInner;    
    }
    
    //To get the Investment Details
    @AuraEnabled
    public static InvestmentInnerClass getInvestmentDetails(Id ContactID,string roleName,string mainTab,string objName,List<Id> investorsList, List<Id> fundsList) { //currently removed this logic from UI
    InvestmentInnerClass InvstInner = new InvestmentInnerClass();
        try{
         Dynamic_Query__mdt dyInv = RIO_InternalPermissionsService.getDynamicQueryMdtForInvestment(roleName, mainTab, objName);

         List<CT_PE__Finaccount__c> investmentList = RIO_InternalPermissionsService.getInvestmentDetails(dyInv, contactID);               
        // InvestmentInnerClass InvstInner = new InvestmentInnerClass();
         InvstInner.InvestmentList = investmentList;
         InvstInner.AllInvestmentsList = investmentList;
         InvstInner.isWhole = dyInv.Whole_Search__c;
         if(!dyInv.Child_Query_Available__c && dyInv.Whole_Search__c){
            InvstInner.AllInvestmentsList = Database.query('select ' +dyInv.Field__c + ' FROM ' + dyInv.Object__c + ' Limit ' + dyInv.Query_Limit__c);
         }
        }catch(exception ex){
              System.debug(''+ex.getMessage());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsController',ex,'Error_Log','RIO','Method Name-getInvestorDetails','Apex Controller');
        }
         return InvstInner;         
    }


    @AuraEnabled(Cacheable=false)
    public static DynamicClass getRolePermissionsInvFund(Id contactId,string objectName,string tabName) {
        DynamicClass Dynamic = new DynamicClass();
        try{
        list<Permission_Tab_Configuration__mdt> customMetadata = RIO_InternalPermissionsService.getRolePermissionCustomMetadata(tabName);
        
        List<CT_PE__Permission__c> permsList = RIO_InternalPermissionsService.getPermissionList(customMetadata,contactId);
        System.debug('@@82024 permsList***' + permsList);
                                                      
       // DynamicClass Dynamic = new DynamicClass(); 
       if(!customMetadata.isEmpty()){
        Dynamic.CustomData = customMetadata[0];
       }
        Dynamic.permissionList = permsList;
            }catch(exception ex){
              System.debug(''+ex.getMessage());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsController',ex,'Error_Log','RIO','Method Name-getInvestorDetails','Apex Controller');
        }
        return Dynamic;
        
    }

    //Added By Hyma 12/28/2023
    @AuraEnabled
    public static string upsertPermissions(List<CT_PE__Permission__c> lstToUpsert){  
       // return RIO_InternalPermissionsDAO.upsertPermissions(lstToUpsert);
       list<PermissionSetAssignment> PermissionSetAssignmentList =	[SELECT Id, PermissionSet.Name, AssigneeId, Assignee.Name 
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
                if(perm.Id != null){
                    if((permissionMap.get(perm.Id).CT_PE__Status__c != 'Draft' && PermissionSetAssignmentList.isEmpty()) 
                       || (!PermissionSetAssignmentList.isEmpty()) || (UserInfo.getProfileId() == System.Label.System_Admin_Profile_Id)) {
                        lstToUpdate.add(perm);
                        perm.Internal_Permission__c = true;
                        perm.Created_Source__c = 'Internal Permission';
                    }
                }
                else{
                    perm.Internal_Permission__c = true;
                    perm.Created_Source__c = 'Internal Permission';
                    lstToInsert.add(perm);
                }
            }
            update lstToUpdate;
            insert lstToInsert;
            return 'ok';
       }
        catch (Exception e) {
            string errors = e.getMessage().split(',')[1];
            string errorMessage = errors;
            return errorMessage;
        }
    }

    @AuraEnabled // Added By Hyma 12/28/2023 -- RIO_InternalPermissionsService.ChunkClass // added string objName Added by Hyma 1/16/2024
    public static RIO_InternalPermissionsService.ChunkClass SaveRolePermission(CT_PE__Permission__c[] dataToUpsert,string objName){
        // added objName Added by Hyma 1/16/2024
        return RIO_InternalPermissionsService.SaveRolePermission(dataToUpsert,objName);
        
    }

    //To get the Selected Perm Details
    @AuraEnabled
    public static List<CT_PE__Permission__c> getPermData(Id ContactID, List<Id> fundIds, List<Id> invIds, List<String> permCategories, Boolean isInvestment, string queryString) {

        return RIO_InternalPermissionsService.getPermData(ContactID, fundIds, invIds, permCategories,isInvestment,queryString);
    }

   
    @AuraEnabled
    public static RIO_Permission_Action__c createRIOPermissionAction(string contactString,string contactId,string summary, Boolean deleteSel, String filterQue,list<string> permTypeList,list<string> permTypeNames,string objName) {
        return RIO_InternalPermissionsService.createRIOPermissionAction(contactString,contactId,summary,deleteSel,filterQue,permTypeList,permTypeNames,objName);
        
    }

     //To get the Popup SearchConfig field data from the Dynamic meta data 
    //And Getting the FilterFieldLabel,PopupTableColumns,Query to get the related records   
    @AuraEnabled
    public static InvestorClass getDynamicSearch(string masterLabel){
        InvestorClass InvestorClassRecord = new InvestorClass();
        try{
      Dynamic_Query__mdt DynamicQuery = RIO_InternalPermissionsService.getDynamicSearchQueryMdt(masterLabel);
      System.debug('Qynamic Query MDT :: '+ DynamicQuery);
        list<InvestorClass> InvestorClassList = new list<InvestorClass>();
        list<string> FilterLabelAPI = DynamicQuery.Filter_Field_Label__c.split(';');
        list<string> FilterLabelAPIMapping = DynamicQuery.Filter_Label_API_Mapping__c.split(';');
        list<string> popupcolumnList = DynamicQuery.Popup_Table_Columns__c.split(';');
        list<string> FieldList = DynamicQuery.Field__c.split(',');
        list<Options> OptionsFilterlist = new list<Options>();
        list<OptionsColumns> OptionsColumnslist = new list<OptionsColumns>();
      //  InvestorClass InvestorClassRecord = new InvestorClass();
        for(string str : FilterLabelAPIMapping){
            list<string> LabelList = str.replace('=',';').split(';');
            Options Opt = new Options();
            Opt.Label = LabelList[0];
            SObjectType r = ((SObject)(Type.forName('Schema.'+DynamicQuery.Object__c).newInstance())).getSObjectType();
            DescribeSObjectResult d = r.getDescribe();
            string Type = ''+ (d.fields.getMap().get(LabelList[1]).getDescribe().getType());
            if(Type == 'REFERENCE'){
                LabelList[1] = LabelList[1].replace('__c','__r.Name');
                System.debug('label List' + LabelList[1]);
            }
            Opt.value = LabelList[1];
            OptionsFilterlist.add(Opt);
        } 
        integer k = 0;
        string NewFields = '';
        for(string str : popupcolumnList){
            OptionsColumns Opt = new OptionsColumns();
            Opt.Label = str;
            SObjectType r = ((SObject)(Type.forName('Schema.'+DynamicQuery.Object__c).newInstance())).getSObjectType();
            DescribeSObjectResult d = r.getDescribe();
            string Type = ''+ (d.fields.getMap().get(FieldList[k]).getDescribe().getType());
            Opt.type = Type.toLowerCase();
            if(Type == 'REFERENCE'){
                NewFields = NewFields + ','+ FieldList[k].replace('__c','__r.Name');
                 Opt.type = Type;
            }
            Opt.fieldName = FieldList[k];
            OptionsColumnslist.add(Opt);
            k= k+1;
        } 
        
        string query = 'select Id,'+ DynamicQuery.Field__c +''+NewFields+ ' from ' + DynamicQuery.Object__c +  ' Where ' + DynamicQuery.Filter__c   + ' Limit '+ DynamicQuery.Query_Limit__c;
        InvestorClassRecord.OptionsFilter = OptionsFilterlist;
        InvestorClassRecord.OptionsData = OptionsColumnslist;
        InvestorClassRecord.query = query;
        InvestorClassRecord.MaxInvestorsLimit = DynamicQuery.Max_Investors_Limit__c;
     //   InvestorClassRecord.InvestorList = Database.query(query);
        }catch(exception ex){
              System.debug(''+ex.getMessage()+' :: '+ex.getLineNumber());
            KKRLogger KKL=New KKRLogger();  
            KKL.log('RIO_InternalPermissionsController',ex,'Error_Log','RIO','Method Name-getInvestorDetails','Apex Controller');
        }
        return InvestorClassRecord;
    }

    // added by hyma list<string> permTypeList,list<string> permTypeNames in method
    @AuraEnabled
    public static string saveBulkActions(string contactString,string contactId,string deletePermString,string summary, Boolean deleteSel, String filterQue,list<string> permTypeList,list<string> permTypeNames,string objName){
        
        System.debug('@@@filterQue' +filterQue);
        try {
            if(deletePermString != ''){
                // added by hyma permTypeList,permTypeNames
                RIO_Permission_Action__c rioPermAction = createRIOPermissionAction(contactString,contactId,summary,deleteSel,filterQue,permTypeList,permTypeNames,objName);
                 System.debug('rioPermAction' +rioPermAction);
                
                list<deletePermActionClass> deletePermActionList = (list<deletePermActionClass>)JSON.deserialize(deletePermString,list<deletePermActionClass>.class);
                list<RIO_Permission_Action_Item__c> rioPermActionItemList = new list<RIO_Permission_Action_Item__c>();
                for(deletePermActionClass deletePermAction : deletePermActionList){
                    RIO_Permission_Action_Item__c rioPermActionItem = new RIO_Permission_Action_Item__c();
                    if(objName == 'Contact'){
                         rioPermActionItem.Source_Field__c = 'CT_PE__Contact__c';
                    }
                    else if(objName == 'Investor'){
                         rioPermActionItem.Source_Field__c = 'CT_PE__Account_Vehicle__c';
                    }
                   
                    rioPermActionItem.Source_Label__c = contactString;
                    rioPermActionItem.Source_Value__c = contactId;
                    rioPermActionItem.Type__c = 'Delete';
                    rioPermActionItem.Permission_Key_Fields__c = deletePermAction.UniqueKeyField;
                    rioPermActionItem.Permission_Key_Labels__c = deletePermAction.UniqueKeyLabel;
                    rioPermActionItem.Permission_Key_Values__c = deletePermAction.UniqueKeyValue;
                    rioPermActionItem.RIO_Permission_Action__c = rioPermAction.Id;
                    rioPermActionItemList.add(rioPermActionItem);
                }
                if(!rioPermActionItemList.isEmpty())
                RIO_InternalPermissionsService.insertRioPermissionActionItems(rioPermActionItemList);
               
            }
            return 'ok';
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    // all the wrapper classes 
 
    public class TabWrapper {
        @AuraEnabled public List<String> tabWidgets { get; set; }
        @AuraEnabled public Boolean deleteTab { get; set; }
        @AuraEnabled public Boolean isSelected { get; set; } 
        @AuraEnabled public Boolean IsReadOnly { get; set; }
        @AuraEnabled public String ReadOnlyProfile { get; set; }
        @AuraEnabled public String ReadOnlyPermissionSet { get; set; }
    }   
    
    public class configurationClass{
        @AuraEnabled public Permission_Sub_Tabs__mdt subTabConfiguration{get;set;}
        @AuraEnabled public list<Permission_Tab_Configuration__mdt> tabConfiguration{get;set;}       
    }
    
    public class FundInnerClass{
        @AuraEnabled public list<CT_PE__Fund_Vehicle__c> FundList{get;set;}
        @AuraEnabled public list<CT_PE__Fund_Vehicle__c> AllFundList{get;set;}
       // @AuraEnabled public boolean isSelect{get;set;}
         @AuraEnabled public boolean isWhole{get;set;}
    }
    
    public class InvestorInnerClass{
       @AuraEnabled public list<CT_PE__Account_Vehicle__c> InvestorList{get;set;}
        @AuraEnabled public list<CT_PE__Account_Vehicle__c> AllInvestorList{get;set;}
        //@AuraEnabled public boolean isSelect{get;set;}
        @AuraEnabled public boolean isWhole{get;set;}
         // Added by Priya:: ex: Set:Internal Set;Solicitations Portal:Role, No Fund;ABC:XYZ
        @AuraEnabled public string DeletePermissionsCategoryMapping {get;set;}
        // Added by Priya:: For Search Button Visibility
        @AuraEnabled public Boolean isSearchVisible {get; set;}
        @AuraEnabled public String searchText {get; set;}
        @AuraEnabled public String SearchConfig {get; set;}
        @AuraEnabled Public String MasterLabel {get; set;}
        @AuraEnabled public List<SObject> recordsList {get; set;}
        @AuraEnabled public List<SObject> allRecordsList { get; set;}

        @AuraEnabled public Boolean isParentSearchVisible {get;set;}//for Company
        @AuraEnabled public String parentsearchText {get; set;}
        @AuraEnabled public String parentSearchConfig {get; set;}

    }
    
    public class InvestmentInnerClass{
        @AuraEnabled public list<CT_PE__Finaccount__c> InvestmentList{get;set;}
        @AuraEnabled public list<CT_PE__Finaccount__c> AllInvestmentsList{get;set;}
       // @AuraEnabled public boolean isSelect{get;set;}
        @AuraEnabled public boolean isWhole{get;set;}
    }
    
    public class DynamicClass{
        @AuraEnabled public Permission_Tab_Configuration__mdt CustomData{get;set;}
        @AuraEnabled public list<CT_PE__Permission__c> permissionList{get;set;}
    }
    
    public class deletePermActionClass{
        @AuraEnabled public string UniqueKeyField{get;set;}
        @AuraEnabled public string UniqueKeyLabel{get;set;}
        @AuraEnabled public string UniqueKeyValue{get;set;}
    }
    
    public class InvestorClass{
        @AuraEnabled public list<Options> OptionsFilter;
        @AuraEnabled public list<OptionsColumns> OptionsData;
        @AuraEnabled public string query;
        @AuraEnabled public double MaxInvestorsLimit;
     //   @AuraEnabled public list<CT_PE__Account_Vehicle__c> InvestorList;
    }

    public class Options{
        @AuraEnabled public string label;
        @AuraEnabled public string value;
    }

    public class OptionsColumns{
        @AuraEnabled public string label;
        @AuraEnabled public string fieldName;
        @AuraEnabled public string type;
        
    }
}