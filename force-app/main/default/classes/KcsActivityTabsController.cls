public with sharing class KcsActivityTabsController {
    public class ActivityWrapper {
        @AuraEnabled
        public List<Event> upcomingEvents { get; set; }
        @AuraEnabled
        public List<Event> pastEvents { get; set; }
        @AuraEnabled
        public List<Task> upcomingTasks { get; set; }
        @AuraEnabled
        public List<Task> pastTasks { get; set; }
        /*@AuraEnabled
        public List<EmailMessage> pastEmails { get; set; }*/
        @AuraEnabled
        public List<Task> pastEmails { get; set; }
    }

    
    @AuraEnabled(cacheable=true)
    public static ActivityWrapper getActivities(Id recordId, Date today, Integer rowLimit) {
        String idPrefix = String.valueOf(recordId).substring(0, 3);
        String idField = idPrefix == '003' ? 'WhoId' : 'WhatId';
        Boolean IsAccountObj = idPrefix == '001' ? true : false;
        ActivityWrapper wrapper = new ActivityWrapper();

        // Fetch upcoming events
        String queryUpcomingEvents = 'SELECT Subject, ActivityDate, StartDateTime, Activity_Extension__c FROM Event WHERE ' + idField + ' = :recordId AND ActivityDate >= :today AND Activity_Extension__c <> null ORDER BY StartDateTime Desc'; // KS1-4300 Changes - Added Activity_Extension__c in SELECT statement
        wrapper.upcomingEvents = Database.query(queryUpcomingEvents + ' LIMIT :rowLimit');

        // Fetch past events
        String queryPastEvents = 'SELECT Subject, ActivityDate,	StartDateTime, Activity_Extension__c FROM Event WHERE ' + idField + ' = :recordId AND ActivityDate < :today AND Activity_Extension__c <> null ORDER BY StartDateTime Desc'; // KS1-4300 Changes - Added Activity_Extension__c in SELECT statement
        wrapper.pastEvents = Database.query(queryPastEvents + ' LIMIT :rowLimit');

        // Fetch upcoming tasks                                                                                             // ActivityDate >= :today AND 
        String queryUpcomingTasks = 'SELECT Subject, ActivityDate, status FROM Task WHERE ' + idField + ' = :recordId AND Status = \'Open\' AND RecordType.Name = \'KCS\' AND (NOT Subject LIKE \'Email:%\') ORDER BY ActivityDate Desc';
        wrapper.upcomingTasks = Database.query(queryUpcomingTasks  + ' LIMIT :rowLimit');

        // Fetch past tasks                                                                                                       //ActivityDate < :today AND 
        String queryPastTasks = 'SELECT Subject, ActivityDate, status FROM Task WHERE ' + idField + ' = :recordId AND Status = \'Completed\' AND RecordType.Name = \'KCS\' AND (NOT Subject LIKE \'Email:%\') ORDER BY ActivityDate Desc';
        wrapper.pastTasks = Database.query(queryPastTasks  + ' LIMIT :rowLimit');
        //System.debug('Past tasks ' + wrapper.pastTasks);

        //Fetch Past Emails
        String queryPastEmails;
        /*if(idField == 'WhoId'){
            queryPastEmails = 'SELECT Id, Subject, MessageDate FROM EmailMessage where ID IN (select EmailMessageId from EmailMessageRelation  where RelationId =: recordId) ORDER BY MessageDate Desc';
        }else{
            queryPastEmails = 'SELECT Id, Subject, MessageDate FROM EmailMessage WHERE RelatedToId = : recordId ORDER BY MessageDate Desc';
        }*/
        if(IsAccountObj){
            List<Contact> relatedConlis = [select id from contact where AccountId =: recordId];
            queryPastEmails = 'SELECT Subject, ActivityDate, status FROM Task WHERE (' + idField + ' = :recordId or WhoId IN :relatedConlis) AND Subject LIKE \'Email:%\' ORDER BY ActivityDate Desc';
        
        }
        else{
            queryPastEmails = 'SELECT Subject, ActivityDate, status FROM Task WHERE ' + idField + ' = :recordId AND Subject LIKE \'Email:%\' ORDER BY ActivityDate Desc';
        
        }
        
        wrapper.pastEmails = Database.query(queryPastEmails + ' LIMIT :rowLimit');
        //System.debug('Past emails ' + wrapper.pastEmails);


        return wrapper;
        
    }
}