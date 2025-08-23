/***********************************************************************
@Apex Class : RIO_PermissionAppReqQueueable
@Author : Sridhar
@CreatedDate: 18 Jan 2024 
@Description: The queueable class is used to update permission records
              and delete the permission records
************************************************************************/
public class RIO_PermissionAppReqQueueable implements Queueable {
    List<Permission_Approval_Request__c> lstOfApproved = new List<Permission_Approval_Request__c>();
    List<Permission_Approval_Request__c> lstOfRejected = new List<Permission_Approval_Request__c>();
    public static final String DRAFT_STATUS = 'Draft';

    /***Constructor to assign the filtered permission approval requests ***/
    public RIO_PermissionAppReqQueueable(List<Permission_Approval_Request__c> lstOfApproved, List<Permission_Approval_Request__c> lstOfRejected){
        this.lstOfApproved = lstOfApproved;
        this.lstOfRejected = lstOfRejected;
    }
    /***Execute Method *****/
    public void execute(QueueableContext context) {
        
        List<CT_PE__Permission__c> lstOfPermToUpdate = new List<CT_PE__Permission__c>();
        List<CT_PE__Permission__c> lstOfPermToDelete = new List<CT_PE__Permission__c>();
        try{
            if(!lstOfApproved.isEmpty()){
                /***Invoke UpdateOrDeletePermissions Method ***/
                lstOfPermToUpdate = UpdateOrDeletePermissions(lstOfApproved);
            }
            if(!lstOfRejected.isEmpty()){
                /***Invoke UpdateOrDeletePermissions Method ***/
                lstOfPermToDelete = UpdateOrDeletePermissions(lstOfRejected);
            }
            system.debug('@@@lstOfPermToUpdate:'+lstOfPermToUpdate);
            if(!lstOfPermToUpdate.isEmpty()){
                for(CT_PE__Permission__c permObj:lstOfPermToUpdate){
                    permObj.CT_PE__Status__c = 'Active';
                    permObj.Draft_Indicator__c = null;
				}
                Database.SaveResult[] srList = Database.Update(lstOfPermToUpdate,false);
                List<Database.SaveResult> results = new List<Database.SaveResult>();
                for(Database.SaveResult sr : srList){
                   for(Database.error err: sr.getErrors()){
                       results.add(sr);
                   }
                }
                if(!results.isEmpty()){
                    KKRLogger KKL=New KKRLogger();
                    KKL.log('RIO_PermissionAppReqQueueable','Permission',results,'','RIO','Method Name-execute','QUE');
                }
			}
            if(!lstOfPermToDelete.isEmpty()){
                Database.Delete(lstOfPermToDelete,false);
            }
        }catch(Exception e){
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_PermissionAppReqQueueable',e,'Error_Log','RIO','Method Name-execute','QUE');
        }
    }
    /*********************************************************
    @Method Name : UpdateOrDeletePermissions
    @Author : Sridhar
    @CreatedDate: 18 Jan 2024
    @Description: The method will return the draft status
                   permission records
    *********************************************************/
    public static List<CT_PE__Permission__c> UpdateOrDeletePermissions(List<Permission_Approval_Request__c> lstOfPermAppReqs){
        set<Id> setOfContactIds = new  set<Id>();
        set<Id> setOfInvestors = new set<Id>();
        set<Id> setOfFunds = new set<Id>();
        set<Id> setOfInvestments = new set<Id>();
        set<String> setOfPermissions = new set<String>();
        List<CT_PE__Permission__c> lstOfPermissions = new List<CT_PE__Permission__c>();
        List<CT_PE__Permission__c> lstOfFilteredPerms = new List<CT_PE__Permission__c>();
        Map<Id,List<Permission_Approval_Request__c>> mapOfAppRequests = new Map<Id,List<Permission_Approval_Request__c>>();

        /**Iterate over the permission approval requests ***/
        for(Permission_Approval_Request__c permAppReq:lstOfPermAppReqs){
            if(permAppReq.Contact__c != null){
                setOfContactIds.add(permAppReq.Contact__c);
            }
            if(permAppReq.Investment__c != null){
                setOfInvestments.add(permAppReq.Investment__c);
            }
            if(permAppReq.Investor__c != null){
                setOfInvestors.add(permAppReq.Investor__c);
            }
            if(permAppReq.Fund__c != null){
                 setOfFunds.add(permAppReq.Fund__c);
            }
            /*** Permission Migration Id check***/
            if(permAppReq.Permission_Migration_ID__c != null){
                List<String> lstOfStrings = new List<String>();
                lstOfStrings = permAppReq.Permission_Migration_ID__c.split('\\s*,\\s*');
                setOfPermissions.addAll(lstOfStrings);
            }
        }
        system.debug('@@@setOfContactIds:'+setOfContactIds);
        system.debug('@@@setOfInvestments:'+setOfInvestments);
        system.debug('@@@setOfInvestors:'+setOfInvestors);
        system.debug('@@@setOfFunds:'+setOfFunds);
        system.debug('@@@setOfPermissions:'+setOfPermissions);
        Map<String,Schema.SObjectField> mapOfSObjectFields = new Map<String,Schema.SObjectField>();
        /***This method is used to fetch fields related to the object **/
        mapOfSObjectFields = getFieldsFromObject('CT_PE__Permission__c');
        /*String query = 'SELECT Id,CT_PE__Contact__c,CT_PE_Fund_Vehicle__c,CT_PE__Investment__c,CT_PE__Account_Vehicle__c,'+
            'CT_PE__Status__c,CT_PE__Permission_Type__c,CT_PE__Permission_Type__r.Migration_Id__c From CT_PE__Permission__c Where '+
            'CT_PE__Status__c =: DRAFT_STATUS';*/
        String query = 'SELECT ';
        for(String str:mapOfSObjectFields.keyset()){
             query +=  str + ',';
        }
        query += ' CT_PE__Permission_Type__r.Migration_Id__c From CT_PE__Permission__c';
        query += ' WHERE CT_PE__Status__c =: DRAFT_STATUS';
        if(!setOfPermissions.isEmpty()){
            query += ' AND CT_PE__Permission_Type__r.Migration_Id__c IN :setOfPermissions';
        }
        if(!setOfContactIds.isEmpty()){
            query += ' AND CT_PE__Contact__c IN :setOfContactIds';
        }
        /***Added OR Condition to handle the bulk permission approval requests**/
        if(!setOfInvestors.isEmpty() || !setOfInvestments.isEmpty() || !setOfFunds.isEmpty() ){
            query += ' AND (CT_PE__Account_Vehicle__c IN : setOfInvestors OR CT_PE__Investment__c IN :setOfInvestments OR CT_PE_Fund_Vehicle__c IN : setOfFunds)';
        }
        /*if(!setOfInvestors.isEmpty()){
            query += ' AND (CT_PE__Account_Vehicle__c IN : setOfInvestors';
        }
        if(!setOfInvestments.isEmpty()){
            query += ' OR CT_PE__Investment__c IN :setOfInvestments';
        }
        if(!setOfFunds.isEmpty()){
            query += ' OR CT_PE_Fund_Vehicle__c IN : setOfFunds)';
        }*/
        system.debug('@@@query is:'+query);
        Map<Id,List<CT_PE__Permission__c>> mapOfPermissions = new Map<Id,List<CT_PE__Permission__c>>();
        /***Added permissions into a Map key as contact id and list of permissions as values ***/
        for(CT_PE__Permission__c permObj: Database.query(query)){
            if(mapOfPermissions.containsKey(permObj.CT_PE__Contact__c)){
                List<CT_PE__Permission__c> permissionLst = mapOfPermissions.get(permObj.CT_PE__Contact__c);
                permissionLst.add(permObj);
                mapOfPermissions.put(permObj.CT_PE__Contact__c,permissionLst);

            }else{
                List<CT_PE__Permission__c> lstOfPermission = new List<CT_PE__Permission__c>();
                lstOfPermission.add(permObj);
                mapOfPermissions.put(permObj.CT_PE__Contact__c,lstOfPermission);
            }
        }
        /*if(!setOfPermissions.isEmpty() || !setOfContactIds.isEmpty() || !setOfInvestors.isEmpty() || !setOfInvestments.isEmpty() || !setOfFunds.isEmpty()){
            for(CT_PE__Permission__c permObj:[SELECT Id,CT_PE__Contact__c,CT_PE_Fund_Vehicle__c,CT_PE__Investment__c,CT_PE__Account_Vehicle__c,
            CT_PE__Status__c,CT_PE__Permission_Type__c,CT_PE__Permission_Type__r.Migration_Id__c From CT_PE__Permission__c Where (CT_PE__Contact__c IN :setOfContactIds AND CT_PE_Fund_Vehicle__c IN : setOfFunds
            AND CT_PE__Investment__c IN :setOfInvestments AND CT_PE__Account_Vehicle__c IN : setOfInvestors) AND 
            CT_PE__Status__c =: DRAFT_STATUS  AND CT_PE__Permission_Type__r.Migration_Id__c IN :setOfPermissions LIMIT 50000]){
                
                lstOfPermissions.add(permObj);
            }
        }*/
        /***Added permission approval request into a Map key as contact id and list of PAR as values ***/
        for(Permission_Approval_Request__c permReq:lstOfPermAppReqs){
            if(mapOfAppRequests.containsKey(permReq.Contact__c)){
                List<Permission_Approval_Request__c> permsLst = mapOfAppRequests.get(permReq.Contact__c);
                permsLst.add(permReq);
                mapOfAppRequests.put(permReq.Contact__c,permsLst);
            }else{
                List<Permission_Approval_Request__c> permsLst = new List<Permission_Approval_Request__c>();
                permsLst.add(permReq);
                mapOfAppRequests.put(permReq.Contact__c,permsLst);
            }
        }
        if(!setOfContactIds.isEmpty()){
            for(Id contactId : setOfContactIds){
                system.debug('@@@mapOfAppRequests.containsKey(contactId):'+mapOfAppRequests.containsKey(contactId));
                if(mapOfAppRequests.containsKey(contactId)){
                    List<Permission_Approval_Request__c> permsAppLst = mapOfAppRequests.get(contactId);
                    system.debug('@@@permsAppLst.size():'+permsAppLst.size());
                    if(permsAppLst.size() == 1){
                        List<String> lstOfStrings = new List<String>();
                        Permission_Approval_Request__c permAppReq = permsAppLst[0];
                        if(permAppReq.Permission_Migration_ID__c != null){
                            lstOfStrings = permAppReq.Permission_Migration_ID__c.split('\\s*,\\s*');
                        }
                        system.debug('@@@mapOfPermissions.containsKey(permAppReq.Contact__c):'+mapOfPermissions.containsKey(permAppReq.Contact__c));
                        if(mapOfPermissions.containsKey(permAppReq.Contact__c)){
                            List<CT_PE__Permission__c> permList = new List<CT_PE__Permission__c>();
                            permList = mapOfPermissions.get(permAppReq.Contact__c);
                            for(CT_PE__Permission__c permObj:permList){
                                /***Check for internal permissions ***/
                                if(permObj.Internal_Permission__c){
                                    if( permAppReq.Investor__c == permObj.CT_PE__Account_Vehicle__c && lstOfStrings.contains(permObj.CT_PE__Permission_Type__r.Migration_Id__c)){
                                        if(!lstOfPermissions.contains(permObj)){
                                            lstOfPermissions.add(permObj);
                                        }
                                    }
                                }else{
                                    if(permAppReq.Investment__c == permObj.CT_PE__Investment__c &&  permAppReq.Investor__c == permObj.CT_PE__Account_Vehicle__c 
                                        && permAppReq.Fund__c == permObj.CT_PE_Fund_Vehicle__c  && lstOfStrings.contains(permObj.CT_PE__Permission_Type__r.Migration_Id__c)){
                                        if(!lstOfPermissions.contains(permObj)){
                                            lstOfPermissions.add(permObj);
                                        }
                                    }
                                }
                            }
                        }
                    }else{
                        for(Permission_Approval_Request__c permAppReq:permsAppLst){
                            List<String> lstOfStrings = new List<String>();
                            if(permAppReq.Permission_Migration_ID__c != null){
                                lstOfStrings = permAppReq.Permission_Migration_ID__c.split('\\s*,\\s*');
                            }
                            if(mapOfPermissions.containsKey(permAppReq.Contact__c)){
                                List<CT_PE__Permission__c> permList = new List<CT_PE__Permission__c>();
                                permList = mapOfPermissions.get(permAppReq.Contact__c);
                                for(CT_PE__Permission__c permObj:permList){
                                    /***Check for internal permissions ***/
                                    if(permObj.Internal_Permission__c){
                                        if( permAppReq.Investor__c == permObj.CT_PE__Account_Vehicle__c && lstOfStrings.contains(permObj.CT_PE__Permission_Type__r.Migration_Id__c)){
                                            if(!lstOfPermissions.contains(permObj)){
                                                lstOfPermissions.add(permObj);
                                            }
                                        }
                                    }else{
                                        if(permAppReq.Investment__c == permObj.CT_PE__Investment__c &&  permAppReq.Investor__c == permObj.CT_PE__Account_Vehicle__c 
                                        && permAppReq.Fund__c == permObj.CT_PE_Fund_Vehicle__c  && lstOfStrings.contains(permObj.CT_PE__Permission_Type__r.Migration_Id__c)){
                                            if(!lstOfPermissions.contains(permObj)){
                                                lstOfPermissions.add(permObj);
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        return lstOfPermissions;
    }
    /****************************************************************************
    @Method Name : getFieldsFromObject
    @Description : This method is used to get the permission fields from any object  
    @Parameters  : Object Name
    @return      : Map<String,String> 
    *******************************************************************************
    @Modified    :
    *******************************************************************************/
    public static Map<String,Schema.SObjectField> getFieldsFromObject(String objectName){
        Map<String,Schema.SObjectField> mapOfFields = new Map<String,Schema.SObjectField>();
        Map<String, Schema.SObjectType> objectMap = Schema.getGlobalDescribe();
        Map<String, Schema.SObjectField> fieldMap = objectMap.get(objectName).getDescribe().fields.getMap();
        for(Schema.SObjectField field:fieldMap.values()){
            String fieldName= field.getDescribe().getName();
            Schema.DisplayType fieldDataType = fieldMap.get(fieldName).getDescribe().getType();
            String fieldType = String.valueOf(fieldDataType);
            mapOfFields.put(fieldName,field);
            
        }
        return mapOfFields;
    }
}