/***********************************************************************
@Apex Class : RIO_InquiryDistributorHelper
@Author : Sridhar
@CreatedDate: 03 May 2024 
@Description: The helper class is used to handle all DML operations
              on Inquiry_Distributors__c
************************************************************************/
public class RIO_InquiryDistributorHelper {
    /***********************************************************************
    @Method Name : UpdateDistributorsOnInquiry
    @Author : Sridhar
    @CreatedDate: 03 May 2024 
    @Description: The method is used to update Distributors on inquiry
                  Object
    ************************************************************************
    public static void UpdateDistributorsOnInquiry(List<Inquiry_Distributors__c> lstOfInqDistributors){
        set<Id> setOfInquiries = new set<Id>();
        List<Case> lstOfInquirysToUpdate = new List<Case>();
        List<Inquiry_Distributors__c> inquiryDistributorList = new List<Inquiry_Distributors__c>();
        Map<Id,List<Inquiry_Distributors__c>> mapOfInqDistributors = new Map<Id,List<Inquiry_Distributors__c>>();
        try{
            for(Inquiry_Distributors__c inqDistributorObj:lstOfInqDistributors){
                if(inqDistributorObj.Inquiry__c != null){
                   
                    setOfInquiries.add(inqDistributorObj.Inquiry__c);
                }
            }
            if(!setOfInquiries.isEmpty()){
               
                for(Inquiry_Distributors__c inqDistributorObj: [SELECT Id,Name,Inquiry__c,Additional_Watchers__c,Additional_Watchers__r.Name From Inquiry_Distributors__c Where Inquiry__c IN : setOfInquiries]){
                    if(mapOfInqDistributors.containsKey(inqDistributorObj.Inquiry__c)){
                        inquiryDistributorList = mapOfInqDistributors.get(inqDistributorObj.Inquiry__c);
                        inquiryDistributorList.add(inqDistributorObj);
                        mapOfInqDistributors.put(inqDistributorObj.Inquiry__c,inquiryDistributorList);
                    }else{
                        List<Inquiry_Distributors__c> inquiryDistributors = new List<Inquiry_Distributors__c>();
                        inquiryDistributors.add(inqDistributorObj);
                        mapOfInqDistributors.put(inqDistributorObj.Inquiry__c,inquiryDistributors);
                    }
                }
            }
            system.debug('@@@mapOfInqDistributors:'+mapOfInqDistributors);
            if(!mapOfInqDistributors.isEmpty()){
                for(Id inquiryId: setOfInquiries){
                    if(mapOfInqDistributors.containsKey(inquiryId)){
                        List<Inquiry_Distributors__c> inquiryDistributors = mapOfInqDistributors.get(inquiryId);
                        if(inquiryDistributors.size() == 1){
                            Case inquiryObj = new Case(Id = inquiryId);
                            inquiryObj.Distributors__c = inquiryDistributors[0].Additional_Watchers__r.Name;
                            lstOfInquirysToUpdate.add(inquiryObj);
                        }else{
                            Case inquiryObj = new Case(Id = inquiryId);
                            String distributors='';
                            for(Inquiry_Distributors__c inqDistributorObj: inquiryDistributors){
                                distributors = distributors + inqDistributorObj.Additional_Watchers__r.Name+',';
                            }
                            inquiryObj.Distributors__c = distributors.removeEnd(',');
                            if(!lstOfInquirysToUpdate.contains(inquiryObj)){
                                lstOfInquirysToUpdate.add(inquiryObj);
                            }
                        }
                    }
                }
            }
            system.debug('@@@lstOfInquirysToUpdate:'+lstOfInquirysToUpdate);
            if(!lstOfInquirysToUpdate.isEmpty()){
                Update lstOfInquirysToUpdate;
            }
        }catch(Exception e){
            e.getMessage();
        }   
    }*/
    /***********************************************************************
    @Method Name : PopulateEmailIds
    @Author : Sridhar
    @CreatedDate: 06 May 2024 
    @Description: The method is used to populate email ids on inquiry distributors
    ************************************************************************/
    public static void PopulateEmailIds(List<Inquiry_Distributors__c> lstOfInqDistributors){
        set<Id> setOfWatchers = new set<Id>();
        Map<Id,String> mapOfWatcherEmails = new Map<Id,String>();
        try{
            for(Inquiry_Distributors__c inqDistributorObj:lstOfInqDistributors){
                if(inqDistributorObj.Additional_Watchers__c != null){
                    /**Adding contact Ids to a set***/
                    setOfWatchers.add(inqDistributorObj.Additional_Watchers__c);
                }
            }
            if(!setOfWatchers.isEmpty()){
                for(Additional_Watchers__c watcherObj:[SELECT Id,Email__c From Additional_Watchers__c Where Id IN : setOfWatchers]){
                    mapOfWatcherEmails.put(watcherObj.Id,watcherObj.Email__c);
                }
            }
            for(Inquiry_Distributors__c inqDistributorObj:lstOfInqDistributors){
                if(mapOfWatcherEmails.containsKey(inqDistributorObj.Additional_Watchers__c)){
                    inqDistributorObj.Email__c = mapOfWatcherEmails.get(inqDistributorObj.Additional_Watchers__c);
                }
            }
        }catch(Exception e){
            e.getMessage();
        }
    }
}