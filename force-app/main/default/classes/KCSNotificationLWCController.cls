public with sharing class KCSNotificationLWCController {
    
    public class CoverageTeamWrapperDemo {
        @AuraEnabled public String Id {get; set;}
        @AuraEnabled public String Name {get; set;}
        @AuraEnabled public String Email {get; set;}
        @AuraEnabled public String Department {get; set;}
    }
    @AuraEnabled(cacheable=true)
    public static List<CoverageTeamWrapperDemo> getCoverageTeam(String accountId) {
        CoverageTeamWrapperDemo ctobj = new CoverageTeamWrapperDemo();
        List<CoverageTeamWrapperDemo> ctobjList = new List<CoverageTeamWrapperDemo>();
        try{
            List<AccountTeamMember> memberList = [SELECT Id, User.Name, User.Email, User.Department FROM AccountTeamMember WHERE AccountId = :accountId ];
            for(AccountTeamMember ct:memberList)
            {
                ctobj = new CoverageTeamWrapperDemo();
                ctobj.Id = ct.Id;
                ctobj.Name = ct.User.Name;
                ctobj.Email = ct.User.Email;
                ctobj.Department = ct.User.Department;
                ctobjList.add(ctobj);
            }
        }
        catch(Exception ex){
            KCSExceptionHandler.logException(ex,'KCSNotificationLWCController','Apex Controller');
        }
        return ctobjList;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Contact> searchContacts(String searchTerm) {
        searchTerm = searchTerm + '%';
        return [SELECT Id, Name, Email, Department FROM Contact WHERE Name LIKE :searchTerm and RecordType.DeveloperName = 'Internal_Contact' LIMIT 20];
    }
    
    @AuraEnabled(cacheable=false)
    public static List<CoverageTeamWrapperDemo> getIntAttendees(String intAttList)
    {
        List<KCSMeetingNotesWrapper> genericList = new List<KCSMeetingNotesWrapper>();
        List<string> intAttIDList = new List<string>();
        List<Contact> conReclist = new List<Contact>();
        CoverageTeamWrapperDemo ctobj = new CoverageTeamWrapperDemo();
        List<CoverageTeamWrapperDemo> ctobjList = new List<CoverageTeamWrapperDemo>();
        try{
            if(intAttList!=''){
                genericList = (List<KCSMeetingNotesWrapper>) JSON.deserialize(intAttList,List<KCSMeetingNotesWrapper>.class);
                for(KCSMeetingNotesWrapper wrp:genericList)
                {
                    intAttIDList.add(wrp.recId);
                }
                conReclist = [select id, Name, Email, Department from Contact where Id IN:intAttIDList];
                for(Contact ct:conReclist)
                {
                    ctobj = new CoverageTeamWrapperDemo();
                    ctobj.Id = ct.Id;
                    ctobj.Name = ct.Name;
                    ctobj.Email = ct.Email;
                    ctobj.Department = ct.Department;
                    ctobjList.add(ctobj);
                }
                
            }
        }
        catch(Exception ex){
            KCSExceptionHandler.logException(ex,'KCSNotificationLWCController','Apex Controller');
        }
        return ctobjList;
    }
    
    @AuraEnabled(cacheable=false)
    public static List<NotificationWrapper> getRelatedNotificationListRecords(String actId){
        Set<Id> contactIds = new Set<Id>();
        List<KCS_Notification_List__c> listNotification = [select id,Name, Notification_Email__c,KCS_RecordId__c,KCS_Interaction_Notes__c  from KCS_Notification_List__c where KCS_Interaction_Notes__c =:actId ];
      
        List<NotificationWrapper> wrappedNotifications = new List<NotificationWrapper>();
        for (KCS_Notification_List__c notification : listNotification) {
            wrappedNotifications.add(new NotificationWrapper(notification));
        }
        return wrappedNotifications;
        
    }

    public class NotificationWrapper {
            @AuraEnabled
            public String Id { get; set; }
            @AuraEnabled
            public String Name { get; set; }
            @AuraEnabled
            public String Email { get; set; }
            @AuraEnabled
            public String Department { get; set; }
            @AuraEnabled
            public String NotificationType { get; set; }

            public NotificationWrapper(KCS_Notification_List__c notification) {
                this.Id = notification.KCS_RecordId__c;
                this.Name = notification.Name;
                this.Email = notification.Notification_Email__c;
                //this.Department = notification.KCS_RecordId__c; // Assuming this is Department
                //this.NotificationType = notification.KCS_Interaction_Notes__c; // Assuming this is Notification Type
            }
    }
    
    @AuraEnabled(cacheable=false)
    public static List<Contact> getInternalAtt(String actId){
        Set<Id> contactIds = new Set<Id>();
        List<Event> evtList = [select id,WhoId  from Event where Activity_Extension__c =:actId and KCS_Attendee_Type__c = 'Internal'];
        for(Event evt:evtList){
            contactIds.add(evt.WhoId);
        }
        List<Contact> listOfContact = [select Id,Name,Email, Department  from Contact where Id IN :contactIds ];
        return listOfContact;
        
    }
    
    @AuraEnabled
    public static boolean publishNotes(List<String> recipientList, String recordId)
    {
        
        Boolean isPublished = false;
        List<KCS_Notification_List__c> listNotification = new List<KCS_Notification_List__c>();
        List<KCS_Notification_List__c> listNotificationToInsert = new List<KCS_Notification_List__c>();
        List<String> notiExist = new List<String>();
        Map<string,string> oppMap = new Map<String,String>();
        
        List<KCS_Activity__c> intRec = new List<KCS_Activity__c>();
        List<Event> evtList = new List<Event>();
        try{
            if(recordId != null && recordId != '') {
                intRec = [select Id, Name, KCS_Contact_Attendees__c, KCS_KKR_Attendees__c, KCS_Notes__c,KCS_Originator__c,KCS_Related_Products__c from KCS_Activity__c where id = :recordId limit 1];
                evtList = [Select Id, What.Name, whatid from Event where Activity_Extension__c = :recordId and What.type = 'Opportunity'];
            }
            if(!evtList.isEmpty()){
                for(Event evt:evtList){
                    oppMap.put(evt.WhatId,evt.What.Name);   //Creating map to get all related pipelines
                }
            }
            if(!recipientList.isEmpty()){
                system.debug('recipientList:'+recipientList);
                KCSMeetingNotesLWCController.sendDynamicEmail(recipientList,intRec[0],oppMap);  // publishing notes
                isPublished = true;
                listNotification = [select id, Name, Notification_Email__c from KCS_Notification_List__c where KCS_Interaction_Notes__c =:recordId ];
                for(KCS_Notification_List__c notRec:listNotification){
                    notiExist.add(notRec.Notification_Email__c);
                }
                List<Contact> listOfContact = [select Id,Name,Email from Contact where Email IN :recipientList ];
                KCS_Notification_List__c nl;
                for(Contact cnt:listOfContact)
                {
                    nl = new  KCS_Notification_List__c();
                    if(!notiExist.contains(cnt.Email)){
                        nl.KCS_Interaction_Notes__c = recordId ;
                        nl.KCS_RecordId__c = cnt.Id;
                        nl.Notification_Email__c = cnt.Email;
                        nl.Name = cnt.Name;
                        listNotificationToInsert.add(nl); 
                    }
                }
                if(!listNotificationToInsert.isEmpty()){
                    insert listNotificationToInsert;
                }
            }
        }
        catch(Exception ex){
            KCSExceptionHandler.logException(ex,'KCSNotificationLWCController','Apex Controller');
        }
        
        return isPublished;
    }
    
    @AuraEnabled(cacheable=false)
    public static List<CoverageTeamWrapperDemo> getProjectLotusAtt()
    {
       // String  intAttIDList ;
        CoverageTeamWrapperDemo ctobj;
        List<CoverageTeamWrapperDemo> ctobjList = new List<CoverageTeamWrapperDemo>();
        List<Contact> conReclist = new List<Contact>();
        List<String> prjLotus =  Label.KCS_Project_Lotus_DL_List.split(';');
        conReclist = [select id, Name, Email, Department from Contact where Id IN:prjLotus];
        for(Contact rec : conReclist){
            ctobj = new CoverageTeamWrapperDemo();
                    ctobj.Id = rec.Id;
                    ctobj.Name = rec.Name;
                    ctobj.Email = rec.Email;
                    ctobj.Department = rec.Department;
            ctobjList.add(ctobj);
        }
        return ctobjList;
               
    }
    
     @AuraEnabled(cacheable=true)
    public static List<CoverageTeamWrapperDemo> getContactDetails(string contactId) {
         CoverageTeamWrapperDemo ctobj;
        List<CoverageTeamWrapperDemo> ctobjList = new List<CoverageTeamWrapperDemo>();
        List<Contact> conReclist = new List<Contact>();
        conReclist =  [SELECT Id, Name, Email FROM Contact WHERE Id = :contactId LIMIT 1];
        for(Contact rec : conReclist){
            ctobj = new CoverageTeamWrapperDemo();
                    ctobj.Id = rec.Id;
                    ctobj.Name = rec.Name;
                    ctobj.Email = rec.Email;
                   // ctobj.Department = rec.Department;
            ctobjList.add(ctobj);
        }
        return ctobjList;
    }
    
}