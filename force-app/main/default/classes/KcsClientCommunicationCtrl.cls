// Updated to Without sharing : To get the visibility of emails under the interactions tab on the account page.
public without Sharing class KcsClientCommunicationCtrl {

    @AuraEnabled(cacheable=true)
    public static List<Map<String, String>> getInteractionTypeOptions() {
        List<Map<String, String>> options = new List<Map<String, String>>();
        Schema.DescribeFieldResult fieldResult = Kcs_Activity__c.KCS_Meeting_Type__c.getDescribe();
        List<Schema.PicklistEntry> picklistEntries = fieldResult.getPicklistValues();
        
        for (Schema.PicklistEntry entry : picklistEntries) {
            Map<String, String> option = new Map<String, String>();
            option.put('value', entry.getValue());
            option.put('label', entry.getLabel());
            options.add(option);
        }
        
        return options;
    }
    
    
    //Method to get KKR CLO (US) or EU CLOs product
    @AuraEnabled(cacheable=true)
    public static list<string> getProducts(){
        Map<String, KCS_Interactions_Attendee_Bypass__mdt> products = KCS_Interactions_Attendee_Bypass__mdt.getAll();
        List<String> interactionsProducts = new List<String>();
        for(KCS_Interactions_Attendee_Bypass__mdt product : products.values()){
            interactionsProducts.add(product.Product_Id__c);
        } 
        return interactionsProducts;
    }
    
    
    @AuraEnabled(cacheable=false)
    public static Map<String, Object> getUpcomingEvents(Id accountId, Date today, Integer limitSize, Integer offset, String interactionTypeFilter) {
    Map<String, Object> result = new Map<String, Object>();
    String idPrefix = String.valueOf(accountId).substring(0, 3);
    String idField = idPrefix == '003' ? 'WhoId' : 'WhatId';
    //Total number of records for this account
    String countQuery = 'SELECT Id FROM Event WHERE ' + idField + ' = :accountId AND ActivityDate >= :today AND Activity_Extension__c <> null';
    String query = 'SELECT id, subject, StartDateTime, ActivityDate,  Activity_Extension__r.KCS_Originator__r.Name, Activity_Extension__r.KCS_Contact_Attendees__c, Activity_Extension__r.KCS_KKR_Attendees__c, Activity_Extension__r.KCS_ActivityDate__c,'+
                   ' Activity_Extension__r.KCS_Meeting_Type__c, Activity_Extension__r.KCS_Notes__c, Activity_Extension__r.KCS_Related_Companies__c, Activity_Extension__r.KCS_Related_Pipelines__c, Activity_Extension__r.KCS_Related_Products__c'+ 
                   ' from Event WHERE ' + idField + ' = :accountId AND ActivityDate >= :today AND Activity_Extension__c <> null ';
    if (String.isNotBlank(interactionTypeFilter)) {
        query += ' AND Activity_Extension__r.KCS_Meeting_Type__c = :interactionTypeFilter ';
        countQuery += ' AND Activity_Extension__r.KCS_Meeting_Type__c = :interactionTypeFilter ';
    }

    query += ' ORDER BY StartDateTime ASC LIMIT :limitSize OFFSET :offset';
    List<Event> countResult = Database.query(countQuery);
    Integer totalUpcomingEvents = countResult.Size();
    List<Event> upcomingEvents = Database.query(query);

        
        if (upcomingEvents.isEmpty()) {
            // Handle the scenario where no records are found
            //throw new AuraHandledException('No records found.');

            result.put('totalUpcomingEvents', 0);
            result.put('records', upcomingEvents);
            result.put('error', 'No records found.');
            return result;
        }
    
        List<eventWrapper> upcomingEventWrappers = new List<eventWrapper>();
        for (Event Evt : upcomingEvents) {
            upcomingEventWrappers.add(new eventWrapper(Evt));
        }
        result.put('totalUpcomingEvents', totalUpcomingEvents);
        result.put('records', upcomingEventWrappers);
        
        return result;
    }
    @AuraEnabled(cacheable=false)
    public static Map<String, Object> getAllEvents(Id accountId, Date today, Integer limitSize, Integer offset, String interactionTypeFilter) {
    Map<String, Object> result = new Map<String, Object>();
    String idPrefix = String.valueOf(accountId).substring(0, 3);
    String idField = idPrefix == '003' ? 'WhoId' : 'WhatId';
    //Total number of records for this account
    String countQuery = 'SELECT Id FROM Event WHERE ' + idField + ' = :accountId AND Activity_Extension__c <> null';
    String query = 'SELECT id, subject, StartDateTime, ActivityDate, Activity_Extension__r.KCS_Originator__r.Name, Activity_Extension__r.KCS_Contact_Attendees__c, Activity_Extension__r.KCS_KKR_Attendees__c, Activity_Extension__r.KCS_ActivityDate__c,'+
                   'Activity_Extension__r.KCS_Meeting_Type__c, Activity_Extension__r.KCS_Notes__c, Activity_Extension__r.KCS_Related_Companies__c, Activity_Extension__r.KCS_Related_Pipelines__c, Activity_Extension__r.KCS_Related_Products__c'+ 
                   ' from Event WHERE ' + idField + ' = :accountId AND Activity_Extension__c <> null ';
    if (String.isNotBlank(interactionTypeFilter)) {
        query += ' AND Activity_Extension__r.KCS_Meeting_Type__c = :interactionTypeFilter ';
        countQuery += ' AND Activity_Extension__r.KCS_Meeting_Type__c = :interactionTypeFilter ';
    }

    query += ' ORDER BY StartDateTime Desc LIMIT :limitSize OFFSET :offset';
    List<Event> countResult = Database.query(countQuery);
    Integer totalAllEvents = countResult.Size();
    List<Event> allEvents = Database.query(query);

        if (allEvents.isEmpty()) {
            // Handle the scenario where no records are found
            //throw new AuraHandledException('No records found.');
            result.put('error', 'No records found.');
            result.put('totalAllEvents', 0);
            result.put('records', new List<eventWrapper>());
            return result;
        }
    
        List<eventWrapper> allEventWrappers = new List<eventWrapper>();
        for (Event Evt : allEvents) {
            allEventWrappers.add(new eventWrapper(Evt));
        }
        result.put('totalAllEvents', totalAllEvents);
        result.put('records', allEventWrappers);
        
        return result;
    }
    @AuraEnabled(cacheable=true)
    public static Map<String, Object> getPastEmails(Id accountId, Date today, Integer limitSize, Integer offset) {
    Map<String, Object> result = new Map<String, Object>();
    String idPrefix = String.valueOf(accountId).substring(0, 3);
    String idField = idPrefix == '003' ? 'WhoId' : 'WhatId';
    Boolean IsAccountObj = idPrefix == '001' ? true : false;
    String queryPastEmails;
    String countQuery;
    if(IsAccountObj){
        //List<Contact> relatedConlis = [select id from contact where AccountId =: accountId];
        Set<Id> relatedConTaskIds = new Set<Id>();
        for(TaskWhoRelation tskWho : [Select TaskId from TaskWhoRelation where RelationId In (Select Id from Contact Where AccountId =: accountId)]){
            relatedConTaskIds.add(tskWho.TaskId );
        }
        queryPastEmails = 'SELECT Id, Subject, ActivityDate, status, From_Address__c, From_Contact__c, From_Contact__r.Name, Description FROM Task WHERE (' + idField + ' = :accountId or Id IN :relatedConTaskIds) AND Subject LIKE \'Email:%\' ORDER BY ActivityDate Desc LIMIT :limitSize OFFSET :offset';
        countQuery = 'SELECT Id FROM Task WHERE  (' + idField + ' = :accountId or Id IN :relatedConTaskIds) AND Subject LIKE \'Email:%\'';
    }
    else if(idPrefix == '003'){
        queryPastEmails = 'SELECT Id, Subject, ActivityDate, status, From_Address__c, From_Contact__c, From_Contact__r.Name, Description FROM Task WHERE Id In (Select TaskId from TaskWhoRelation where RelationId =:accountId ) AND Subject LIKE \'Email:%\' ORDER BY ActivityDate Desc LIMIT :limitSize OFFSET :offset';
        countQuery = 'SELECT Id FROM Task WHERE Id In (Select TaskId from TaskWhoRelation where RelationId =:accountId ) AND Subject LIKE \'Email:%\'';
    }
    else{
        queryPastEmails = 'SELECT Id, Subject, ActivityDate, status, From_Address__c, From_Contact__c, From_Contact__r.Name, Description FROM Task WHERE ' + idField + ' = :accountId AND Subject LIKE \'Email:%\' ORDER BY ActivityDate Desc LIMIT :limitSize OFFSET :offset';
        countQuery = 'SELECT Id FROM Task WHERE ' + idField + ' = :accountId AND Subject LIKE \'Email:%\'';
    }
   
    List<Task> countResult = Database.query(countQuery);
    Integer totalPastEmails = countResult.Size();
    List<Task> pastEmails = Database.query(queryPastEmails);

        if (pastEmails.isEmpty()) {
            // Handle the scenario where no records are found
            //throw new AuraHandledException('No records found.');
            result.put('totalPastEvents', 0);
            result.put('records', new List<taskWrapper>());
            result.put('error', 'No records found.');
            return result;
        }
    
        List<taskWrapper> pastEmailWrappers = new List<taskWrapper>();
        for (Task tsk : pastEmails) {
            pastEmailWrappers.add(new taskWrapper(tsk));
        }
        result.put('totalPastEmails', totalPastEmails);
        result.put('records', pastEmailWrappers);
        
        return result;
    }

    @AuraEnabled(cacheable=true)
    public static List<Map<String, String>> getCommentTypeOptions() {
        List<Map<String, String>> options = new List<Map<String, String>>();
        Schema.DescribeFieldResult fieldResult = KCS_Comment__c.Comment_Type__c.getDescribe();
        List<Schema.PicklistEntry> picklistEntries = fieldResult.getPicklistValues();
        
        for (Schema.PicklistEntry entry : picklistEntries) {
            Map<String, String> option = new Map<String, String>();
            option.put('value', entry.getValue());
            option.put('label', entry.getLabel());
            options.add(option);
        }
        
        return options;
    }

    @AuraEnabled(cacheable=true)
    public static Map<String, Object> getRelatedComments(Id accountId, Integer limitSize, Integer offset, String commentTypeFilter) {
    Map<String, Object> result = new Map<String, Object>();
    String query = 'SELECT Id, Comment_Date__c, Comment_Type__c, Title__c, Comment__c, Comment_URL__c, 	CreatedById, CreatedBy.Name FROM KCS_Comment__c WHERE Company__c = :accountId';
    String countQuery = 'SELECT Id FROM KCS_Comment__c WHERE Company__c = :accountId';
    if (String.isNotBlank(commentTypeFilter)) {
        query += ' AND Comment_Type__c = :commentTypeFilter ';
        countQuery += ' AND Comment_Type__c = :commentTypeFilter ';
    }

    query += ' LIMIT :limitSize OFFSET :offset';
    List<KCS_Comment__c> countResult = Database.query(countQuery);
    Integer totalComments = countResult.Size();
    List<KCS_Comment__c> allComments = Database.query(query);

        if (allComments.isEmpty()) {
            // Handle the scenario where no records are found
            //throw new AuraHandledException('No records found.');
            result.put('error', 'No records found.');
            result.put('totalComments', 0);
            result.put('records', new List<commentWrapper>());
            return result;
        }
    
        List<commentWrapper> allCommentsWrappers = new List<commentWrapper>();
        for (KCS_Comment__c Cmt : allComments) {
            allCommentsWrappers.add(new commentWrapper(Cmt));
        }
        result.put('totalComments', totalComments);
        result.put('records', allCommentsWrappers);
        
        return result;
    }

    @AuraEnabled
    public static List<string> interactionEmailList(Id interactionId){
        List<string> result = new List<string>();
        List<KCS_Notification_List__c> interactions = [select id, KCS_Interaction_Notes__c, Notification_Email__c from KCS_Notification_List__c WHERE KCS_Interaction_Notes__c = :interactionId];
        for(KCS_Notification_List__c intr: interactions ){
            result.add(intr.Notification_Email__c);
        }
        return result;
    }
//Added for ks1-3322 to get the interaction details.
      @AuraEnabled
    public static KCS_Activity__c getinteractiondetails(Id interactionId){
        
         return [select id, CreatedById, OwnerId,KCS_Originator__c,KCS_Primary_Company__c from KCS_Activity__c WHERE Id = :interactionId LIMIT 1];
      
    }
   //Added for ks1-3322 to delete the interaction form lwc componet.
          @AuraEnabled
    public static boolean kcsdeleteinteraction(Id interactionId){
        
            try{
                sObject kscinteraction= [select id, CreatedById, OwnerId,KCS_Originator__c from KCS_Activity__c WHERE Id = :interactionId LIMIT 1];
                delete kscinteraction;
                return true;
            }
            catch(Exception e)
            {
                return false;
            }
   
    }//end kcsdeleteinteraction

   

    public class eventWrapper {
        @AuraEnabled public String Subject;
        @AuraEnabled public String Host;
        @AuraEnabled public String HostUrl;
        @AuraEnabled public DateTime StartDateTime;
        @AuraEnabled public Date ActivityDate;
        @AuraEnabled public String InteractionType;
        @AuraEnabled public String RelatedProducts;
        @AuraEnabled public String RelatedCompanies;
        @AuraEnabled public String RelatedPipelines;
        @AuraEnabled public String EventID;
        @AuraEnabled public String ActivityID;
		@AuraEnabled public String ContactAttendees;
        @AuraEnabled public String KKRAttendees;
        @AuraEnabled public String MeetingNotes;

        public eventWrapper(Event Evt) {
            this.Subject = Evt.Subject;
            this.StartDateTime = Evt.StartDateTime;
            this.Host = Evt.Activity_Extension__r.KCS_Originator__r.Name;
            this.HostUrl = '/' + Evt.Activity_Extension__r.KCS_Originator__r.Id;
            this.InteractionType = Evt.Activity_Extension__r.KCS_Meeting_Type__c;
            this.RelatedProducts = Evt.Activity_Extension__r.KCS_Related_Products__c;
            this.RelatedCompanies = Evt.Activity_Extension__r.KCS_Related_Companies__c;
            this.RelatedPipelines = Evt.Activity_Extension__r.KCS_Related_Pipelines__c;
            this.ContactAttendees = Evt.Activity_Extension__r.KCS_Contact_Attendees__c;
            this.KKRAttendees = Evt.Activity_Extension__r.KCS_KKR_Attendees__c;
            this.MeetingNotes = Evt.Activity_Extension__r.KCS_Notes__c;
            this.EventID = Evt.id;
            this.ActivityID = Evt.Activity_Extension__r.id;
            
        }
    }

    public class taskWrapper {
        @AuraEnabled public String Subject;
        @AuraEnabled public Date ActivityDate;
        @AuraEnabled public String Status;
        @AuraEnabled public String FromAddress;
        @AuraEnabled public String FromContact;
        @AuraEnabled public String FromContactUrl;
        @AuraEnabled public String Comments;
        @AuraEnabled public String TskId;

        public taskWrapper(Task tsk) {
            this.Subject = tsk.Subject;
            this.ActivityDate = tsk.ActivityDate;
            this.Status = tsk.Status;
            this.FromAddress = tsk.From_Address__c;
            if (tsk.From_Contact__r != null) {
                this.FromContact = tsk.From_Contact__r.Name;
                this.FromContactUrl = '/' + tsk.From_Contact__c;
            } else {
                this.FromContact = ''; 
                this.FromContactUrl = ''; 
            }
            this.Comments = tsk.Description;
            this.TskId = tsk.Id;
        }
    }

    public class commentWrapper {
        @AuraEnabled public Date CommentDate;
        @AuraEnabled public String CommentType;
        @AuraEnabled public String Title;
        @AuraEnabled public String Comment ;
        @AuraEnabled public String CommentURL;
        @AuraEnabled public String CreatedBy;
        @AuraEnabled public String CreatedByUrl;
        @AuraEnabled public String CmtId;

        public commentWrapper(KCS_Comment__c Cmt) {
            this.CommentDate = Cmt.Comment_Date__c;
            this.CommentType = Cmt.Comment_Type__c;
            this.Comment = Cmt.Comment__c;
            this.Title = Cmt.Title__c;
            this.CommentURL = Cmt.Comment_URL__c;
            this.CmtId = Cmt.Id;
            this.CreatedBy = Cmt.CreatedBy.Name;
            this.CreatedByUrl = '/' + Cmt.CreatedById;
           
        }
    }
    
    //KS1-4250
    @Auraenabled
    public static List<Event> getExpandedInteractions( Id sContactId ){
        List<Event> lstEvent = [SELECT Id, Activity_Extension__r.KCS_Notes__c, ActivityDate, Subject FROM Event WHERE Activity_Extension__c != Null AND WhoId =: sContactId LIMIT 200];
        return lstEvent;
        //return null;
        
    }

    
}