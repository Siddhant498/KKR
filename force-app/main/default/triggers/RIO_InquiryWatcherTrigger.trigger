/***********************************************************************
@Trigger Name : RIO_InquiryWatchersTrigger
@Author : Sridhar
@CreatedDate: 30 Apr 2024 
@Description: The Trigger is used handle all DML operations
              on Inquiry_Watchers__c
************************************************************************/
trigger RIO_InquiryWatcherTrigger on Inquiry_Watchers__c (before insert,after insert,before update,after update,before delete,after delete,after undelete) {
    if(Trigger.isBefore && Trigger.isInsert){
        RIO_InquiryWatchersHelper.PopulateEmailIds(Trigger.new);
    }
    /*if(Trigger.isAfter && Trigger.IsInsert){
        RIO_InquiryWatchersHelper.UpdateWatchersOnInquiry(Trigger.new);
    }*/
}