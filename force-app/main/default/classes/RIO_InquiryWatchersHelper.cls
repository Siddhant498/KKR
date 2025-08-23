/***********************************************************************
@Apex Class : RIO_InquiryWatchersHelper
@Author : Sridhar
@CreatedDate: 30 Apr 2024 
@Description: The helper class is used to handle all DML operations
              on Inquiry_Watchers__c
************************************************************************/
public class RIO_InquiryWatchersHelper {
    /***********************************************************************
    @Method Name : UpdateWatchersOnInquiry
    @Author : Sridhar
    @CreatedDate: 30 Apr 2024 
    @Description: The method is used to update Additional watchers on inquiry
                  Object
    ***********************************************************************
    public static void UpdateWatchersOnInquiry(List<Inquiry_Watchers__c> lstOfInqWatchers){
        set<Id> setOfInquiries = new set<Id>();
        List<Case> lstOfInquirysToUpdate = new List<Case>();
        List<Inquiry_Watchers__c> inquiryWatcherList = new List<Inquiry_Watchers__c>();
        Map<Id,List<Inquiry_Watchers__c>> mapOfInqWatchers = new Map<Id,List<Inquiry_Watchers__c>>();
        try{
            for(Inquiry_Watchers__c inqWatcherObj:lstOfInqWatchers){
                if(inqWatcherObj.Inquiry__c != null){
                    
                    setOfInquiries.add(inqWatcherObj.Inquiry__c);
                }
            }
            system.debug('@@@setOfInquiries:'+setOfInquiries);
            if(!setOfInquiries.isEmpty()){
              
                for(Inquiry_Watchers__c inqWatcherObj: [SELECT Id,Name,Inquiry__c,Contact__c,Contact__r.Name From Inquiry_Watchers__c Where Inquiry__c IN : setOfInquiries]){
                    if(mapOfInqWatchers.containsKey(inqWatcherObj.Inquiry__c)){
                        inquiryWatcherList = mapOfInqWatchers.get(inqWatcherObj.Inquiry__c);
                        inquiryWatcherList.add(inqWatcherObj);
                        mapOfInqWatchers.put(inqWatcherObj.Inquiry__c,inquiryWatcherList);
                    }else{
                        List<Inquiry_Watchers__c> inquiryWatchers = new List<Inquiry_Watchers__c>();
                        inquiryWatchers.add(inqWatcherObj);
                        mapOfInqWatchers.put(inqWatcherObj.Inquiry__c,inquiryWatchers);
                    }
                }
            }
            system.debug('@@@mapOfInqWatchers:'+mapOfInqWatchers);
            if(!mapOfInqWatchers.isEmpty()){
                for(Id inquiryId: setOfInquiries){
                    if(mapOfInqWatchers.containsKey(inquiryId)){
                        List<Inquiry_Watchers__c> inquiryWatchers = mapOfInqWatchers.get(inquiryId);
                        system.debug('@@@inquiryWatchers:'+inquiryWatchers.size());
                        if(inquiryWatchers.size() == 1){
                            Case inquiryObj = new Case(Id = inquiryId);
                            inquiryObj.Additional_Watchers__c = inquiryWatchers[0].Contact__r.Name;
                            lstOfInquirysToUpdate.add(inquiryObj);
                        }else{
                            Case inquiryObj = new Case(Id = inquiryId);
                            String additionalWatcher='';
                            for(Inquiry_Watchers__c inqWatcherObj: inquiryWatchers){
                                additionalWatcher = additionalWatcher + inqWatcherObj.Contact__r.Name+',';
                            }
                            inquiryObj.Additional_Watchers__c = additionalWatcher.removeEnd(',');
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
    @Description: The method is used to populate email ids on inquiry watchers
    ************************************************************************/
    public static void PopulateEmailIds(List<Inquiry_Watchers__c> lstOfInqWatchers){
        set<Id> setOfContactIds = new set<Id>();
        Map<Id,String> mapOfContactEmails = new Map<Id,String>();
        try{
            for(Inquiry_Watchers__c inqWatcherObj:lstOfInqWatchers){
                if(inqWatcherObj.Contact__c != null){
                    /**Adding contact Ids to a set***/
                    setOfContactIds.add(inqWatcherObj.Contact__c);
                }
            }
            if(!setOfContactIds.isEmpty()){
                for(Contact contactObj:[SELECT Id,Email From Contact Where Id IN : setOfContactIds]){
                    mapOfContactEmails.put(contactObj.Id,contactObj.Email);
                }
            }
            for(Inquiry_Watchers__c inqWatcherObj:lstOfInqWatchers){
                if(mapOfContactEmails.containsKey(inqWatcherObj.Contact__c)){
                    inqWatcherObj.Email__c = mapOfContactEmails.get(inqWatcherObj.Contact__c);
                }
            }
        }catch(Exception e){
            e.getMessage();
        }
    }
}