/***********************************************************************
@Trigger Name : RIO_PermissionApprovalReq_Trigger
@Author : Sridhar
@CreatedDate: 18 Jan 2024
@Description: The trigger used to handle all DML operations on
              Permission_Approval_Request__c object    
************************************************************************/
trigger RIO_PermissionApprovalReq_Trigger on Permission_Approval_Request__c (before insert,after insert,before update,after update,before delete,after delete,after undelete) {
    
    if(Trigger.isAfter && Trigger.isUpdate){
        /***Invoke UpdatePermissionRecords Method**/
        RIO_PermissionAppReqHelper.UpdatePermissionRecords(Trigger.new,Trigger.oldMap);
    }
    if(Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate)){
        /***Invoke PopulateApproverDetails Method**/
        RIO_PermissionAppReqHelper.PopulateApproverDetails(Trigger.new,Trigger.oldMap);
        
    }
}