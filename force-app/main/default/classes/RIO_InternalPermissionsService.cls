/*
* @File Name : RIO_InternalPermissionsService.cls
* @Description : All the necessary logic for invoking the 'rio_internalPermissionsController' class is contained within this service
* @Author :Boonguzhali Patchayappan
*/

public with sharing class RIO_InternalPermissionsService {
    private static final List<String> PERM_TYPES = new List<String>{'Internal Set','Role'}; 
        
        //Wrapper class for getPermissionTypes
        public class permTypeClass {
            @AuraEnabled public Map<String, String[]> permTypesMap { get; set; }
            @AuraEnabled public Map<String, CT_PE__Permission_Type__c> permIdMap { get; set; }
        }
    
    // Service method to get Logged in User Details
    public static User getUserDetailsData() {
        // Call the DAO method to retrieve data
        return RIO_InternalPermissionsDAO.getUserDetailsData();
    }
    
    // Service method to get the List of Logged in User Permission Sets
    public static List<String> getPermissionSetAssigmentDetails() {
        List<String> permSetList = new List<String>();
        // Call the DAO method to retrieve data
        List<PermissionSetAssignment> permSetAssgn = RIO_InternalPermissionsDAO.getPermissionSetAssigmentDetails();
        for(PermissionSetAssignment psa : permSetAssgn) {
            permSetList.add(psa.PermissionSet.Name);
        }
        return permSetList;
    }
    
    // Service method to get Metadata Details
    public static List<Manage_Permission_Tab__mdt> getMetadataDetails(String objName) {
        // Call the DAO method to retrieve data
        return RIO_InternalPermissionsDAO.getMetadataDetails(objName);
    }
    
    // Service method to get Permission SubTypes
    public static List<Permission_Sub_Tabs__mdt> getPermissionSubTypes(String[] mainTab, String roleName) {
        // Call the DAO method to retrieve data
        return RIO_InternalPermissionsDAO.getPermissionSubTypes(mainTab, roleName);
    }
    
    // Service method to get Permission Configuration MDT Details
    public static List<Permission_Tab_Configuration__mdt> getPermConfigMDTDetails(List<String> widget) {
        // Call the DAO method to retrieve data
        return RIO_InternalPermissionsDAO.getPermConfigMDTDetails(widget);
    }
    
    //service method to getQueryName
    public static string getQueryName(string mainTab,string roleName,string objectName,string mainObj){
        string Name;
        System.debug('getQueryName :: Rolename:: '+roleName+':: mainTab - '+mainTab+':: objectName - ' + objectName+':: mainObj - '+mainObj);
        try{
            List<Permission_Sub_Tabs__mdt> objectTabDetails = RIO_InternalPermissionsDAO.getPermissionSubTabs(mainTab); 
            System.debug('getQueryName :: ' + objectTabDetails);
            string masterlabel = '';
            boolean IsSelect = false;
            list<string> masterlabels = new list<string>();     
            for(Permission_Sub_Tabs__mdt SubTab : objectTabDetails){
                masterlabels = SubTab.Tab_Widgets__c.split(';');
                for(string str : masterlabels){
                    if(str.contains(roleName)){
                        masterlabel = str;
                    }
                }
            }
            
            Map<String, Permission_Tab_Configuration__mdt> ptcMap = new Map<String, Permission_Tab_Configuration__mdt>();
            
            List<Permission_Tab_Configuration__mdt> permConfigDetails = RIO_InternalPermissionsDAO.getPermissionTabConfig(masterlabels,roleName);
            
            //string Name = '';
            Name = '';
            for(Permission_Tab_Configuration__mdt perm : permConfigDetails){
                list<string> relatedList = perm.Related_Object_Dynamic_List__c.split(';');
                system.debug('dynamicName7 ' + relatedList);
                for(string rel : relatedList){
                    if((rel.contains(objectName) && rel.contains(mainObj))){
                        // if(rel.contains(mainObj)){
                        System.debug('getQueryName : relatedlist :; ' + rel);
                        if(Name == '')
                            Name = rel;
                    }
                }
            }
        }catch(exception ex){
            System.debug(''+ex.getMessage());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsService',ex,'Error_Log','RIO','Method Name-getQueryName','Service/Handler Class');
            
        }
        System.debug('getQuery Name :: '+ Name);
        return Name;    
    }
    
    //Service Method to get the PermissionNames
    public static permTypeClass getPermissionTypes(String[] names, String[] types) {
        Map<String, String[]> typesMap = new Map<String, String[]>();
        Map<String, CT_PE__Permission_Type__c> permIdMap = new Map<String, CT_PE__Permission_Type__c>();
        List<CT_PE__Permission_Type__c> permissionTypes = RIO_InternalPermissionsDAO.getPermissionTypes(names, types);
        for(string str : names){
            for (CT_PE__Permission_Type__c pt : permissionTypes) {
                if(str == pt.Name){
                    if (typesMap.containsKey(pt.Type__c)) {
                        typesMap.get(pt.Type__c).add(pt.Name);
                    } else {
                        typesMap.put(pt.Type__c, new String[]{pt.Name});
                    }
                }
                permIdMap.put(pt.Name, pt);
            }
        }
        
        permTypeClass permType = new permTypeClass();
        permType.permTypesMap = typesMap;
        permType.permIdMap = permIdMap;
        
        return permType;
    }
    
    //service method to get Permission data
    public static List<CT_PE__Permission__c> getPermData(Id ContactID, List<Id> fundIds, List<Id> invIds, List<String> permCategories, Boolean isInvestment, string queryString) {
        String executeSOQL;
        try{
            List<CT_PE__Permission__c> finalResultCTPEPermissions = new List<CT_PE__Permission__c>();
            List<CT_PE__Permission__c> lstInvestors = new List<CT_PE__Permission__c>();
            List<CT_PE__Permission__c> lstFunds = new List<CT_PE__Permission__c>();
            System.debug('permCategories :: ' +permCategories );
            /* if(invIds != null && invIds.size() > 0 && permCategories.contains('Role')) {
lstInvestors = RIO_InternalPermissionsDAO.lstInvestors(ContactID, fundIds, invIds, permCategories);
}

if(permCategories.contains('Set')) {
lstFunds = RIO_InternalPermissionsDAO.lstFunds(ContactID, fundIds, invIds, permCategories);
}

for(CT_PE__Permission__c ctpe : lstInvestors) {
finalResultCTPEPermissions.add(ctpe);
}
for(CT_PE__Permission__c ctpe : lstFunds) {
finalResultCTPEPermissions.add(ctpe);
}*/
            executeSOQL = ' SELECT Id, CT_PE__Investment__c, CT_PE__Contact__c,CT_PE__Investment__r.Name, CT_PE_Fund_Vehicle__c, CT_PE_Fund_Vehicle__r.Name, CT_PE__Account_Vehicle__r.Name, CT_PE__Account_Vehicle__c, CT_PE__Permission_Type__r.Name, Alert_on_Mailing__c, CT_PE__Permission_Type__r.Type__c  FROM CT_PE__Permission__c WHERE ';
            
            executeSOQL = executeSOQL + ' ' + queryString;
        }catch(exception ex){
            System.debug(''+ex.getMessage());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsService',ex,'Error_Log','RIO','Method Name-getPermData','Service/Handler Class');
        }
        return Database.query(executeSOQL);
    }
    
    //service method to create RIO permission action
    public static RIO_Permission_Action__c createRIOPermissionAction(string contactString,string contactId,string summary, Boolean deleteSel, String filterQue,list<string> permTypeList,list<string> permTypeNames,string objName ) {
        RIO_Permission_Action__c rioPermAction = new RIO_Permission_Action__c();
        try{
            string nameStr = 'Delete Permissions from '+ contactString;
            if(nameStr.length() > 79){
                nameStr = nameStr.substring(0,79);
            }
            
            //RIO_Permission_Action__c rioPermAction = new RIO_Permission_Action__c();
            rioPermAction.Name = nameStr; 
            if(!deleteSel) {
                string Type = '(';
                for(string permType : permTypeList){
                    Type += '\''+permType+'\',';
                }
                Type = Type.removeEnd(',') + ')';
                
                string Names = '(';
                for(string permNames : permTypeNames){
                    Names += '\''+permNames+'\',';
                }
                Names = Names.removeEnd(',') + ')';
                if(objName == 'Contact'){
                    rioPermAction.Filter_Criteria__c = 'CT_PE__Contact__c = \''+contactId+'\'' + ' AND CT_PE__Permission_Type__r.Type__c IN '+ Type + ' AND CT_PE__Permission_Type__r.Name IN '+ Names;
                }
                else if(objName == 'Investor'){
                    rioPermAction.Filter_Criteria__c = 'CT_PE__Account_Vehicle__c = \''+contactId+'\'' + ' AND CT_PE__Permission_Type__r.Type__c IN '+ Type + ' AND CT_PE__Permission_Type__r.Name IN '+ Names;
                }
                
                
            }
            else {
                if(filterQue != null) {
                    rioPermAction.Filter_Criteria__c = filterQue;
                }
            }
            rioPermAction.Status__c = 'Submitted';
            rioPermAction.Type__c = 'Permission';
            rioPermAction.Permission_Information__c = summary;
            insert rioPermAction;
            
        }catch(exception ex){
            System.debug('rioPermAction' +ex.getMessage());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsService',ex,'Error_Log','RIO','Method Name-createRIOPermissionAction','Service/Handler Class');
        }
        return rioPermAction;
    }
    //service method to save role permission    
    public class ChunkClass{
        @AuraEnabled public string response;
        @AuraEnabled public integer totalRecords;
        @AuraEnabled public list<permissionsClass> permissionsList;
    }
    public class permissionsClass{
        @AuraEnabled  public list<CT_PE__Permission__c> lstToUpsert;
    }
    public static ChunkClass SaveRolePermission(CT_PE__Permission__c[] dataToUpsert,string objName){
        Boolean setPerm = false;
        Set<Id> invIds = new Set<Id>();
        Set<Id> setInvIds = new Set<Id>();
        List<Id> setPermTypeId = new List<Id>();
        list<string> conId = new list<string>();
        ChunkClass msg = new ChunkClass();
        msg.response = 'ok';
        Set<Id> permIdSet = new Set<Id>();
        List<CT_PE__Permission__c> filteredList = new List<CT_PE__Permission__c>();
        List<CT_PE__Permission_Type__c> permissionTypes = RIO_InternalPermissionsDAO.getPermissionTypeonName(PERM_TYPES);
        system.debug('permissionTypes ' +permissionTypes);
        
        Set<Id> permTypeIds = (new Map<Id,CT_PE__Permission_Type__c>(permissionTypes)).keySet();
        system.debug('permTypeIds ' +permTypeIds);        
        
        try {
            string Error = '';
            Set<Id> accountVehicleSet = new Set<Id>();
            for(CT_PE__Permission__c ctPermission : dataToUpsert) {
                permIdSet.add(ctPermission.Id);
                if(ctPermission.CT_PE__Account_Vehicle__c != null){
                    accountVehicleSet.add(ctPermission.CT_PE__Account_Vehicle__c);
                    
                    if(permTypeIds.contains(ctPermission.CT_PE__Permission_Type__c)) {
                        setPerm = true;
                        if(ctPermission.Id != null) {
                            setInvIds.add(ctPermission.CT_PE__Account_Vehicle__c);
                            conId.add(ctPermission.CT_PE__Contact__c);
                            setPermTypeId.add(ctPermission.CT_PE__Permission_Type__c);
                        }
                    }
                }
            }                                   
            List<CT_PE__Finaccount__c> lstFinAccounts = RIO_InternalPermissionsDAO.getInvstrsFromInvstmt(accountVehicleSet);
            List<CT_PE__Permission__c> lstPermissions = RIO_InternalPermissionsDAO.getPermissionsOnTypes(setInvIds, conId, setPermTypeId);
            Map<Id, CT_PE__Permission__c> existingPermMap = RIO_InternalPermissionsDAO.getExistingPermDetails(permIdSet);
            Set<String> conInvStr = new Set<String>();
            List<String> autoFundIds = (System.Label.Internal_Permissions_Fund_Id).split(';');
            // if(!lstFinAccounts.isEmpty() && setPerm)
            system.debug('setPerm ' +setPerm);
            if(setPerm)
            {
                List<CT_PE__Permission__c> lstToUpsert = new List<CT_PE__Permission__c>();
                Set<Id> permissionAccountVehicles = new Set<Id>();
                Map<Id, CT_PE__Permission__c[]> accountVehicleIdToPermissions = new Map<Id,CT_PE__Permission__c[]>();
                Map<Id, CT_PE__Permission__c[]> permissionTypeIdToPermissions = new Map<Id,CT_PE__Permission__c[]>();
                for(CT_PE__Permission__c ct: dataToUpsert) {
                    if (ct.CT_PE__Account_Vehicle__c != null) {
                        if (accountVehicleIdToPermissions.containsKey(ct.CT_PE__Account_Vehicle__c)) {
                            accountVehicleIdToPermissions.get(ct.CT_PE__Account_Vehicle__c).add(ct);
                        } else {
                            accountVehicleIdToPermissions.put(ct.CT_PE__Account_Vehicle__c, new CT_PE__Permission__c[] {ct});
                        }
                    }
                    
                    if (ct.CT_PE__Permission_Type__c != null) {
                        if (permissionTypeIdToPermissions.containsKey(ct.CT_PE__Permission_Type__c)) {
                            permissionTypeIdToPermissions.get(ct.CT_PE__Permission_Type__c).add(ct);
                        } else {
                            permissionTypeIdToPermissions.put(ct.CT_PE__Permission_Type__c, new CT_PE__Permission__c[] {ct});
                        }
                    }
                }
                
                for(CT_PE__Finaccount__c eachFund: lstFinAccounts) {
                    CT_PE__Permission__c[] permissions = accountVehicleIdToPermissions.get(eachFund.CT_PE__Account_Vehicle__c);
                    for(CT_PE__Permission__c ct: permissions) {
                        System.debug(eachFund.CT_PE__Account_Vehicle__c + ' :: ct :: ' + ct.CT_PE__Account_Vehicle__c + ' :: '+ct.Id);
                        if(ct.Id == null) {
                            CT_PE__Permission__c newPermission = ct.clone(false, false, false, false);
                            newPermission.CT_PE_Fund_Vehicle__c = eachFund.CT_PE__Fund_Vehicle__c;
                            lstToUpsert.add(newPermission);
                            permissionAccountVehicles.add(ct.CT_PE__Account_Vehicle__c);
                        }
                    }
                }

                //Adding Permissions For AutoFunds (General Docs, Discretionary for Set Tab)
                for(CT_PE__Permission__c ct: dataToUpsert) {
                    if(!conInvStr.contains(ct.CT_PE__Contact__c+'_'+ct.CT_PE__Account_Vehicle__c+'_'+ct.CT_PE__Permission_Type__c) && ct.Id == null) {
                        for(String fundId : autoFundIds) {
                            CT_PE__Permission__c autoPerm = ct.clone(false, false, false, false);
                            autoPerm.CT_PE_Fund_Vehicle__c = fundId;
                            conInvStr.add(ct.CT_PE__Contact__c+'_'+ct.CT_PE__Account_Vehicle__c+'_'+ct.CT_PE__Permission_Type__c);
                            lstToUpsert.add(autoPerm);
                        }
                    }
                }
                
                set<Id> permIds = new set<Id>();
                if(!lstPermissions.isEmpty()) {
                    for(CT_PE__Permission__c perm: lstPermissions) {
                        CT_PE__Permission__c[] permissions = permissionTypeIdToPermissions.get(perm.CT_PE__Permission_Type__c);
                        for(CT_PE__Permission__c ct: permissions) {
                            system.debug('objName::'+objName);
                            system.debug('ct.CT_PE__Status__c::'+ct.CT_PE__Status__c);
                            //Boolean permTypecheck = (perm.CT_PE__Permission_Type__c == ct.CT_PE__Permission_Type__c);
                            Boolean vehicleCheck = (perm.CT_PE__Account_Vehicle__c == ct.CT_PE__Account_Vehicle__c);
                            Boolean contactCheck =(perm.CT_PE__Contact__c == ct.CT_PE__Contact__c);
                            
                            /*if (perm.CT_PE__Account_Vehicle__r != null && perm.CT_PE__Contact__r != null &&
                                        ct.CT_PE__Account_Vehicle__r != null && ct.CT_PE__Contact__r != null) {
            
                            String permCombination = perm.CT_PE__Account_Vehicle__r.Id + ' +test+ ' + perm.CT_PE__Contact__r.Id;
                            String ctCombination = ct.CT_PE__Account_Vehicle__r.Id + ' +test+ ' + ct.CT_PE__Contact__r.Id;
                            Boolean isCombinationMatch = (permCombination == ctCombination);

                            System.debug('permCombination: ' + permCombination);
                            System.debug('ctCombination: ' + ctCombination);
                            System.debug('isCombinationMatch: ' + isCombinationMatch);

                            }    //test

                            /*List<id> checkPermList = new List<id>();
                            checkPermList.add(ct.CT_PE__Contact__r.id);
                            List<id> checkPermList1 = new List<id>();
                            checkPermList1.add(ct.CT_PE__Account_Vehicle__r.id);

                            List<CT_PE__Permission__c> permList = [SELECT id,CT_PE__Account__r.Id,CT_PE__Contact__r.Id,CT_PE__Status__c FROM CT_PE__Permission__c where
                                                                   CT_PE__Contact__r.Id IN:checkPermList AND CT_PE__Account_Vehicle__r.id IN :checkPermList1 ];
                                                                
                            List<String> permCombination = new List<String>(); 
                            permCombination.add(perm.CT_PE__Account_Vehicle__r.id +' +test+ '+ perm.CT_PE__Contact__r.id);
                            List<String> ctCombination = new List<String>(); 
                            ctCombination.add(ct.CT_PE__Account_Vehicle__r.id +' +test+ '+ ct.CT_PE__Contact__r.id);
                            system.debug('permCombination test:'+permCombination);
                            system.debug('ctCombination test:'+ctCombination);*/

                           // Boolean companyCheck =(perm.CT_PE__Account__c == ct.CT_PE__Account__c);//test
                            //system.debug('check::'+permTypecheck);
                            system.debug('ct.Id::'+ct.Id);
                            system.debug('objName::'+objName);
                            system.debug('CT_PE__Account_Vehicle__c check::'+vehicleCheck);
                            system.debug('CT_PE__Contact__c check::'+contactCheck);
                            //system.debug('Perm status::'+existingPermMap.get(perm.Id).CT_PE__Status__c+'_'+perm.Id);
                            
                            if(perm.CT_PE__Status__c != ct.CT_PE__Status__c && ct.Id != null) {
                                if(((objName == 'Contact' && vehicleCheck) || (objName == 'Investor' &&  contactCheck) || (objName == 'Company' && vehicleCheck && contactCheck))) {//test
                                    if (ct.CT_PE__Status__c == 'Inactive') {
                                        system.debug('inside inactive loop');//test
                                        perm.CT_PE__Active__c =  false;
                                        perm.Alert_on_Mailing__c = false;
                                        perm.CT_PE__Status__c = 'Inactive';
                                        perm.CT_PE__Alert_Status__c = 'Inactive';
                                        if(!permIds.contains(perm.Id)){
                                            lstToUpsert.add(perm);
                                            permIds.add(perm.Id);
                                        }
                                    } else if (ct.CT_PE__Status__c == 'Active') {
                                        system.debug('inside active loop');//test
                                        perm.CT_PE__Active__c = true;
                                        perm.Alert_on_Mailing__c = ct.Alert_on_Mailing__c;
                                        perm.CT_PE__Status__c = 'Active';
                                        perm.CT_PE__Alert_Status__c = ct.CT_PE__Alert_Status__c;
                                        if(!permIds.contains(perm.Id)){ //added by
                                            lstToUpsert.add(perm);
                                            permIds.add(perm.Id);// added by
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                for(CT_PE__Permission__c ctU: dataToUpsert) {
                    if((existingPermMap.containsKey(ctU.Id) && existingPermMap.get(ctU.Id).CT_PE__Status__c != ctU.CT_PE__Status__c) 
                       || !existingPermMap.containsKey(ctU.Id)) {
                           if(ctU.Id != null && !permTypeIds.contains(ctU.CT_PE__Permission_Type__c)) {
                               lstToUpsert.add(ctU);
                           }
                           else if(permissionAccountVehicles.size() > 0 && 
                                   !permissionAccountVehicles.contains(ctU.CT_PE__Account_Vehicle__c )
                                   && ((!permIds.contains(ctU.Id) && ctU.Id != null) || (ctU.Id == null))) {
                                       lstToUpsert.add(ctU);
                                       permIds.add(ctU.Id);
                                   }
                           /*else if(permissionAccountVehicles.size() <= 0 && ctu.Id == null){
                               System.debug('InsideOfLine@@407'+lstToUpsert.size() +lstToUpsert);
                               //lstToUpsert.add(ctU);
                               System.debug('lstToUpsert'+lstToUpsert.size() +lstToUpsert);
                           }*/
                       }
                }
                
                if(!lstToUpsert.isEmpty()) {
                    if(lstToUpsert.size() <= 100){
                        system.debug('inside if condition line 356');//test
                        msg.response = RIO_InternalPermissionsDAO.upsertPermissions(lstToUpsert);
                        
                    }                    
                    else{
                        system.debug('inside else condition line 360');//test
                        msg = getChunkData(lstToUpsert);
                    }
                }
            }
            else{
                system.debug('inside else condition at @@@417Line');//test
                for(CT_PE__Permission__c ctU: dataToUpsert) {
                    if((existingPermMap.containsKey(ctU.Id) && existingPermMap.get(ctU.Id).CT_PE__Status__c != ctU.CT_PE__Status__c) 
                       || !existingPermMap.containsKey(ctU.Id)) {
                           filteredList.add(ctU);
                       }
                }
                if(filteredList.size() > 0 && filteredList.size() <= 100){
                    system.debug('inside else condition size < 100');//test
                    msg.response = RIO_InternalPermissionsDAO.upsertPermissions(filteredList);
                }
                else{
                    system.debug('inside else condition getChunkData method');//test
                    msg = getChunkData(filteredList);
                }  
            }
            return msg;
        } catch (Exception e) {
            string errors = e.getMessage().split(',')[1];
            string errorMessage = errors;
            system.debug('RIO****errorMessage'+errorMessage);
            //system.debug('RIO****'+e.getMessage().split(',')[1]);
            msg.response = errorMessage;
            return msg;
            //return errorMessage;
            //throw new AuraHandledException(errorMessage);
        }
    }
    public static ChunkClass getChunkData(List<CT_PE__Permission__c> lstToUpsert){
        ChunkClass msg = new ChunkClass();
        Integer chunkSize = 100;
        list<permissionsClass> permissionsList = new list<permissionsClass>();
        lstToUpsert.sort(new StatusComparator());
        for (Integer i = 0; i < lstToUpsert.size(); i += chunkSize) {
            system.debug('testing inside the getChunkdata methods');
            List<CT_PE__Permission__c> chunk = new List<CT_PE__Permission__c>();
            for (Integer j = i; j < Math.min(i + chunkSize, lstToUpsert.size()); j++) {
                chunk.add(lstToUpsert[j]);
            }
            permissionsClass perms = new permissionsClass();
            perms.lstToUpsert = chunk;
            permissionsList.add(perms);
        }
        
        msg.response = 'Chunk Records';
        msg.totalRecords = lstToUpsert.size();
        msg.permissionsList = permissionsList;
        return msg;
    }
    public class StatusComparator implements Comparator<CT_PE__Permission__c> {
        public Integer compare(CT_PE__Permission__c a, CT_PE__Permission__c b) {
            String statusA = a.CT_PE__Status__c;
            String statusB = b.CT_PE__Status__c;
            
            if (statusA == 'Inactive' && statusB != 'Inactive') {
                return -1; 
            } else if (statusA != 'Inactive' && statusB == 'Inactive') {
                return 1; 
            } else {
                return 0;
            }
        }
    }
    
    //srvice method to call the investmentdetails
    public static Dynamic_Query__mdt getDynamicQueryMdt(string roleName,string mainTab,string objName,String mainObj) {
        System.debug('getDynamicQueryMDT :: Rolename:: '+roleName+' mainTab :: '+mainTab+' objName :: ' + objName);
        string widgetName = '';
        if(objName == 'Investor'){
            widgetName = getQueryName(mainTab,roleName,'Contact',objName);
        }
        else if(objName == 'Contact'){
            widgetName = getQueryName(mainTab,roleName,'Investor',objName);  
        }
        else if(objName == 'Company'){
            widgetName = getQueryName(mainTab, roleName, 'Company', mainObj);
        }
        System.debug('getDynamicQueryMDT :: ' + widgetName);
        Dynamic_Query__mdt dyInv = RIO_InternalPermissionsDAO.getDynamicQueryMdtForWidget(widgetName);
        return dyInv;
    }
    
    public static Dynamic_Query__mdt getDynamicQueryMdtForInvestment(string roleName,string mainTab,string objName) {
        string widgetName = getQueryName(mainTab,roleName,'Investment',objName);
        Dynamic_Query__mdt dyInv = RIO_InternalPermissionsDAO.getDynamicQueryMdtForWidget(widgetName);   
        return dyInv;
    }
    
    public static List<CT_PE__Finaccount__c>  getInvestmentDetails(Dynamic_Query__mdt dyInv, Id contactID) {
        
        List<CT_PE__Finaccount__c> investmentList = RIO_InternalPermissionsDAO.getInvestmentDetails(dyInv, contactID);
        
        return investmentList;
    }
    //Added By Boon
    public static List<SObject>  getRelatedRecordDetails(Dynamic_Query__mdt dyInv, Id recordId,string roleName,string mainTab,string objName) {
        Schema.SObjectType record = recordId.getsobjecttype();
        SObject sobjRecord = record.newSObject();
        String objectType = string.valueof(record);
        if (objectType == 'Contact') {
            sobjRecord = RIO_InternalPermissionsDAO.getContactFromContactId(recordId);
        } else if (objectType == 'CT_PE__Account_Vehicle__c') {
            sobjRecord = RIO_InternalPermissionsDAO.getInvestorFromInvestorId(recordId);
        }else if (objectType == 'Account') {
            sobjRecord = RIO_InternalPermissionsDAO.getCompanyFromCompanyId(recordId);
        }
        List<SObject> investorList = RIO_InternalPermissionsDAO.getRelatedRecordsList(dyInv, recordId, mainTab,sobjRecord );
        return investorList;
    }
    
    //srvice method to call the Fund details
    public static Dynamic_Query__mdt getDynamicQueryMdtforFund(string roleName,string mainTab,string objName) {
        string widgetName = getQueryName(mainTab,roleName,'Fund',objName);
        Dynamic_Query__mdt dyFund = RIO_InternalPermissionsDAO.getDynamicQueryMdtForWidget(widgetName);   
        return dyFund;
    }
    
    //service method to call the fund details
    public static List<CT_PE__Fund_Vehicle__c>  getFundDetails(Dynamic_Query__mdt dyFund, Id contactID,string roleName,string mainTab,string objName) {
        Contact contRecord = RIO_InternalPermissionsDAO.getContactFromContactId(contactID);
        List<CT_PE__Fund_Vehicle__c> fundList = RIO_InternalPermissionsDAO.getFundList(dyFund, contactID, mainTab,contRecord );
        
        return fundList;
    }
    
    //srvice method to call the contact details
    public static Dynamic_Query__mdt getDynamicQueryMdtForContact(string dynamicName) {
        // Dynamic_Query__mdt dyCon = RIO_InternalPermissionsDAO.getDynamicQueryMdtForDynamicName(dynamicName);   
        Dynamic_Query__mdt dyCon = RIO_InternalPermissionsDAO.getDynamicQueryMdtForWidget(dynamicName);
        return dyCon;
    }
    
    public static Sobject getRecordDetails(Dynamic_Query__mdt dyCon, Id recordId){
        Sobject record = RIO_InternalPermissionsDAO.getObjectDetails(dyCon,recordId);
        return record; 
        
    }
    
    public static List<Sobject> getRecordDetailsForCompany(Dynamic_Query__mdt dyCon, Id recordId){
        List<Sobject> record = RIO_InternalPermissionsDAO.getObjectDetailsForCompany(dyCon,recordId);
        return record; 
        
    }
    
    public static void insertRioPermissionActionItems (list<RIO_Permission_Action_Item__c> rioPermActionItemList){
        RIO_InternalPermissionsDAO.insertRioPermActionItemList(rioPermActionItemList);
        //insert rioPermActionItemList;
    } 
    
    public static list<Permission_Tab_Configuration__mdt> getRolePermissionCustomMetadata (String tabName){
        return RIO_InternalPermissionsDAO.getRolePermissionCustomMetadata(tabName);
    }
    
    public static list<CT_PE__Permission__c> getPermissionList(list<Permission_Tab_Configuration__mdt> customMetadata,string contactId){
        return RIO_InternalPermissionsDAO.getpermissionList(customMetadata,contactId);
    }
    
    
    // The following methods have been added by Priya. 
    public static List<RIO_Permission_Action__c> GetAllRIOPermissionActionsByStatus(String status, String actionType) {
        return RIO_InternalPermissionsDAO.GetAllRIOPermissionActionsByStatus(status, actionType);
    }
    
    public static Map<Id, List<RIO_Permission_Action_Item__c>> GetMapRioPermissionActionWithItems(List<RIO_Permission_Action_Item__c> records) {
        Map<Id, List<RIO_Permission_Action_Item__c>> mapRIOActionWithItems = new Map<Id, List<RIO_Permission_Action_Item__c>>();
        try{
            for(RIO_Permission_Action_Item__c rai : records) {
                if (mapRIOActionWithItems.get(rai.RIO_Permission_Action__c) == null) {
                    mapRIOActionWithItems.put(rai.RIO_Permission_Action__c, new List<RIO_Permission_Action_Item__c>());
                }
                mapRIOActionWithItems.get(rai.RIO_Permission_Action__c).add(rai);
            }
        }catch(exception ex){
            System.debug(''+ex.getMessage());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsService',ex,'Error_Log','RIO','Method Name-GetMapRioPermissionActionWithItems','Service/Handler Class');
        }
        return mapRIOActionWithItems;
    }
    
    // Need to check this.
    public static Map<String, Set<String>> GetMapRioItemsSourceKeyWithValues(List<RIO_Permission_Action_Item__c> records) {
        Map<String, Set<String>> mapSourceField_SourceValues = new Map<String, Set<String>>();
        try{
            for(RIO_Permission_Action_Item__c rai : records) {
                if (rai.Source_Field__c != null) {
                    if (mapSourceField_SourceValues.get(rai.Source_Field__c) == null) {
                        mapSourceField_SourceValues.put(rai.Source_Field__c, new Set<String>());
                    }
                    mapSourceField_SourceValues.get(rai.Source_Field__c).add(rai.Source_Value__c);
                }
            }
        }catch(exception ex){
            System.debug(''+ex.getMessage());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsService',ex,'Error_Log','RIO','Method Name-GetMapRioItemsSourceKeyWithValues','Service/Handler Class');
        }
        return mapSourceField_SourceValues;
    }
    
    public static Set<Id> UpdateContactPermissions(Map<Id, List<RIO_Permission_Action_Item__c>> mapBulkActionId_BulkActionItemsDELETE, Map<Id, List<CT_PE__Permission__c>> mapContact_Permissions , Set<Id> setBulkActionsWithErrors, Map<Id, Map<String, Id>> mapBulkActionId_MapUniqueKeyFieldsValues)
    {
        List<RIO_Permission_Action_Item__c> lstBulkActionItemsRelatedToDelete = new List<RIO_Permission_Action_Item__c>();
        List<CT_PE__Permission__c> lstPermissionsToDelete = new List<CT_PE__Permission__c>();
        Set<Id> permissionidSet = new Set<Id>();
        Set<Id> bulkItemsSet = new Set<Id>();
        try{
            for (Id bulkActionId : mapBulkActionId_BulkActionItemsDELETE.keySet()) {
                for (RIO_Permission_Action_Item__c item : mapBulkActionId_BulkActionItemsDELETE.get(bulkActionId)) {
                    if (mapContact_Permissions.get(Id.valueOf(item.Source_Value__c)) != null) {
                        for (CT_PE__Permission__c p : mapContact_Permissions.get(Id.valueOf(item.Source_Value__c))) {
                            Boolean isValid =  matchValues(p, mapBulkActionId_MapUniqueKeyFieldsValues.get(item.Id), null
                                                           , null, null);
                            if (isValid) {
                                p.CT_PE__Alert_Status__c = 'Inactive';
                                p.CT_PE__Status__c = 'Inactive';
                                // Check if Id alreay exists or not from collection.
                                if (!permissionidSet.contains(p.Id)) {
                                    permissionidSet.add(p.Id);
                                    lstPermissionsToDelete.add(p);
                                }
                                
                                // Check If duplicate records exists in the collection.
                                if (!bulkItemsSet.contains(item.Id)) {
                                    bulkItemsSet.add(item.Id);
                                    item.Completed__c = true; // #6 Priya Need to update the status
                                    lstBulkActionItemsRelatedToDelete.add(item); 
                                }
                            }
                        }
                    }
                }
            }
        }catch(exception ex){
            System.debug(''+ex.getMessage());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsService',ex,'Error_Log','RIO','Method Name-UpdateContactPermissions','Service/Handler Class');
        }
        return RIO_InternalPermissionsDAO.UpdatePermissionsByRIOBulkActionActionItems(lstPermissionsToDelete, lstBulkActionItemsRelatedToDelete);
    }
    
    public static void UpdateRIOBulkActions(List<RIO_Permission_Action__c> lstBulkActions, Set<Id> setBulkActionsWithErrors) {
        for (RIO_Permission_Action__c ra : lstBulkActions) { 
            // ra.status__c = setBulkActionsWithErrors.contains(ra.Id) ? 'Pending Support' : 'Completed';
            if (setBulkActionsWithErrors != null && setBulkActionsWithErrors.size() > 0 && setBulkActionsWithErrors.contains(ra.Id)) {
                ra.status__c = 'Pending Support';
            } else {
                ra.status__c = 'Completed';
            }
        }
        RIO_InternalPermissionsDAO.UpdateRIOBulkActions(lstBulkActions);
    }
    
    public static Map<Id, List<CT_PE__Permission__c>> GetPEPermissions(String strFilter){
        Set<String> setPermissionFields = new Set<String>();
        Map<Id, List<CT_PE__Permission__c>> mapContact_Permissions = new Map<Id, List<CT_PE__Permission__c>>();
        try{
            for (Schema.SObjectField field : Schema.getGlobalDescribe().get('CT_PE__Permission__c').getDescribe().fields.getMap().values()) {
                DescribeFieldResult fieldResult = field.getDescribe();
                if (!fieldResult.isCalculated() && fieldResult.isCreateable()) {
                    setPermissionFields.add(field.getDescribe().getName());
                }
            }
            setPermissionFields.add('CT_PE__Permission_Type__c');
            setPermissionFields.add('CT_PE__Contact__c');
            setPermissionFields.add('CT_PE__Account__c');
            setPermissionFields.add('CT_PE_Fund_Vehicle__c');
            setPermissionFields.add('CT_PE__Account_Vehicle__c');
            setPermissionFields.add('LPAC_Membership__c');
            
            List<String> lstPermissionFields = new List<String>(setPermissionFields);
            System.debug(' RIO :: strFilter :: ' + strFilter );
            List<CT_PE__Permission__c> result = RIO_InternalPermissionsDAO.GetPEPermissions(lstPermissionFields, strFilter);
            
            //   Map<Id, List<CT_PE__Permission__c>> mapContact_Permissions = new Map<Id, List<CT_PE__Permission__c>>();
            for (CT_PE__Permission__c p : result) {
                if (mapContact_Permissions.get(p.CT_PE__Contact__c) == null) {
                    mapContact_Permissions.put(p.CT_PE__Contact__c, new List<CT_PE__Permission__c>());
                }
                //if(!mapContact_Permissions.containsKey(p.CT_PE__Contact__c)) {
                mapContact_Permissions.get(p.CT_PE__Contact__c).add(p);
                //}
                
                if (mapContact_Permissions.get(p.CT_PE__Account_Vehicle__c) == null) {
                    mapContact_Permissions.put(p.CT_PE__Account_Vehicle__c, new List<CT_PE__Permission__c>());
                }
                //if(!mapContact_Permissions.containsKey(p.CT_PE__Account_Vehicle__c)) {
                mapContact_Permissions.get(p.CT_PE__Account_Vehicle__c).add(p);
                //}
            }
        } catch(exception ex){
            System.debug(''+ex.getMessage());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsService',ex,'Error_Log','RIO','Method Name-GetPEPermissions','Service/Handler Class');
        }
        return mapContact_Permissions;
    }  
    
    // #1 Need to move to Helper class
    private static Boolean matchValues(CT_PE__Permission__c p, Map<String, Id> mapKeyField_Value, Set<String> setDuplicateCompositeIds, String sourceValue, String targetValue) {
        Boolean returnBool;
        try{
            returnBool = true;
            if (mapKeyField_Value != null) {
                for (String uniqueField : mapKeyField_Value.keySet()) {
                    if ((mapKeyField_Value.get(uniqueField) != null && p.get(uniqueField) == null) ||
                        (mapKeyField_Value.get(uniqueField) == null && p.get(uniqueField) != null) ||
                        (p.get(uniqueField) != null && mapKeyField_Value.get(uniqueField) != null 
                         && Id.valueOf(String.valueOf(p.get(uniqueField))) != mapKeyField_Value.get(uniqueField))) {
                             returnBool = false;
                             break;
                         }
                }
            }
        }catch(exception ex){
            System.debug(''+ex.getMessage());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_InternalPermissionsService',ex,'Error_Log','RIO','Method Name-matchValues','Service/Handler Class');
        }
        return returnBool;
    }
    
    
    //service method to call the dynamic search Details
    public static Dynamic_Query__mdt getDynamicSearchQueryMdt(string masterLabel) {
        Dynamic_Query__mdt dyInv = RIO_InternalPermissionsDAO.getDynamicQueryMdtForWidget(masterLabel);   
        return dyInv;
    }
    
    //service method to get the Investors with Funds
    public static List<String> getInvestorsWithFunds(List<String> investorIds) {
        List<String> invIds = RIO_InternalPermissionsDAO.getInvestorsWithFunds(investorIds);   
        return invIds;
    }
    
}