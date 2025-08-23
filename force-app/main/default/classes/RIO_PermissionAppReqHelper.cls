/***********************************************************************
@Apex Class : RIO_PermissionAppReqHelper
@Author : Sridhar
@CreatedDate: 18 Jan 2024 
@Description: The helper class is used to handle all DML operations
              on Permission_Approval_Request__c
************************************************************************/
public class RIO_PermissionAppReqHelper {

    /*********************************************************
    @Method Name : UpdatePermissionRecords
    @Author : Sridhar
    @CreatedDate: 18 Jan 2024
    @Description: The method is used to filter the permission approval 
                  requests based on the status
    *********************************************************/
    public static void UpdatePermissionRecords(List<Permission_Approval_Request__c> lstOfReqs, Map<Id,Permission_Approval_Request__c> mapOfOldReqs){
        List<Permission_Approval_Request__c> lstOfApproved = new List<Permission_Approval_Request__c>();
        List<Permission_Approval_Request__c> lstOfRejected = new List<Permission_Approval_Request__c>();
        try{
            /*Iterate over the permission approval requests ***/
            for(Permission_Approval_Request__c permReq:lstOfReqs){
                /**Check the status is "Approved" and prior status is "Submitted" ***/
                if(permReq.Status__c == 'Approved' && mapOfOldReqs.get(permReq.Id).Status__c == 'Submitted') {
                    lstOfApproved.add(permReq);
                }
                /**Check the status is "Rejected" and prior status is "Submitted" ***/
                if(permReq.Status__c == 'Rejected' && mapOfOldReqs.get(permReq.Id).Status__c == 'Submitted') {
                    lstOfRejected.add(permReq);
                }
            }
            if(!lstOfApproved.isEmpty() || !lstOfRejected.isEmpty()){
                ID jobID = System.enqueueJob(new RIO_PermissionAppReqQueueable(lstOfApproved,lstOfRejected));
            }
        }catch(Exception e){
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_PermissionAppReqHelper',e,'Error_Log','RIO','Method Name-UpdatePermissionRecords','HEL');
        }
    }
    /*********************************************************
    @Method Name : PopulateApproverDetails
    @Author : Sridhar
    @CreatedDate: 19 Jan 2024
    @Description: The method is used to populate the approved user
                  and approved date
    *********************************************************/
    public static void PopulateApproverDetails(List<Permission_Approval_Request__c> lstOfReqs, Map<Id,Permission_Approval_Request__c> mapOfOldReqs){
        try{
            /***Check if it is a record insert***/
            if(Trigger.isInsert){
                for(Permission_Approval_Request__c permReq:lstOfReqs){
                    /**Check if the status is "Approved" ***/
                    if(permReq.Status__c == 'Approved' || permReq.Status__c=='Rejected'){
                        permReq.Approver__c = UserInfo.getUserId();
                        permReq.Approved_Date__c = Datetime.now();
                    }
                }
            }else{
                /***Check if it is a record update***/
                if(Trigger.isUpdate){
                    for(Permission_Approval_Request__c permReq:lstOfReqs){
                        /**Check if the status is "Approved" and old value not equal to new value ***/
                        Permission_Approval_Request__c oldPerReq = mapOfOldReqs.get(permReq.Id);
                        if((permReq.Status__c == 'Approved' && oldPerReq.Status__c =='Submitted' ) || (permReq.Status__c == 'Rejected' && oldPerReq.Status__c =='Submitted')){
                            permReq.Approver__c = UserInfo.getUserId();
                            permReq.Approved_Date__c = Datetime.now();
                        }
                    }
                }
            }
        }catch(Exception e){
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_PermissionAppReqHelper',e,'Error_Log','RIO','Method Name-PopulateApproverDetails','HEL');
        }
    }
}