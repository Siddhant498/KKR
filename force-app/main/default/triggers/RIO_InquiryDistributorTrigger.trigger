/***********************************************************************
@Trigger Name : RIO_InquiryDistributorTrigger
@Author : Sridhar
@CreatedDate: 03 May 2024 
@Description: The Trigger is used handle all DML operations
              on Inquiry_Distributors__c
************************************************************************/

trigger RIO_InquiryDistributorTrigger on Inquiry_Distributors__c (before insert,after insert,before update,after update,before delete,after delete,after undelete) {
    /*if(Trigger.isAfter && Trigger.IsInsert){
        RIO_InquiryDistributorHelper.UpdateDistributorsOnInquiry(Trigger.new);
    }*/
    if(Trigger.isBefore && Trigger.IsInsert){
        RIO_InquiryDistributorHelper.PopulateEmailIds(Trigger.new);
    }
}