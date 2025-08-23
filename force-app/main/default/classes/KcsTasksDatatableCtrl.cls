public with Sharing class KcsTasksDatatableCtrl {

     @AuraEnabled
    public static void updateTasksRecords(Task taskdata) {
        try {
            update taskdata;
        } catch (DmlException e) {
            // Handle any errors that occur during the update
            throw new AuraHandledException('Error updating tasks: ' + e.getMessage());
        }
    }
    @AuraEnabled
    public static string updateTasks(Object data) {
        List<Task> tasksForUpdate = (List<Task>) JSON.deserialize(
            JSON.serialize(data),
            List<Task>.class
        );
        try {
            update tasksForUpdate;
            return 'Success: contacts updated successfully';
        }
        catch (Exception e) {
            return 'The following exception has occurred: ' + e.getMessage();
        }
    }
    
    @AuraEnabled
    public static Map<String, Object> getUpcomingTasks(Id accountId, Date today, Integer limitSize, Integer offset) {
    Map<String, Object> result = new Map<String, Object>();
    String idPrefix = String.valueOf(accountId).substring(0, 3);
    String idField = idPrefix == '003' ? 'WhoId' : 'WhatId';
    //Total number of records for this account

    String countQuery = 'SELECT Id FROM Task WHERE ' + idField + ' = :accountId AND Status = \'Open\' AND RecordType.Name = \'KCS\' AND (NOT Subject LIKE \'Email:%\')';
    String query = 'SELECT Id, Subject, Priority, WhatId, What.Name, OwnerId, Owner.Name, Description, ActivityDate, Status FROM Task WHERE ' + idField + ' = :accountId AND Status = \'Open\' AND RecordType.Name = \'KCS\' AND (NOT Subject LIKE \'Email:%\') ORDER BY ActivityDate ASC LIMIT :limitSize OFFSET :offset';
    List<Task> countResult = Database.query(countQuery);
    Integer totalUpcomingTasks = countResult.Size();
    List<Task> upcomingTasks = Database.query(query);

        
        if (upcomingTasks.isEmpty()) {
            // Handle the scenario where no records are found
            //throw new AuraHandledException('No records found.');
            result.put('error','No records found.');
            result.put('totalUpcomingTasks', 0);
            result.put('records', upcomingTasks);
            return result;
        }
    
        List<taskWrapper> upcomingTaskWrappers = new List<taskWrapper>();
        for (Task Tsk : upcomingTasks) {
            upcomingTaskWrappers.add(new taskWrapper(Tsk));
        }
        result.put('totalUpcomingTasks', totalUpcomingTasks);
        result.put('records', upcomingTaskWrappers);
        
        return result;
    }
    @AuraEnabled
    public static Map<String, Object> getPastTasks(Id accountId, Date today, Integer limitSize, Integer offset) {
    Map<String, Object> result = new Map<String, Object>();
    String idPrefix = String.valueOf(accountId).substring(0, 3);
    String idField = idPrefix == '003' ? 'WhoId' : 'WhatId';
    //Total number of records for this account
    String countQuery = 'SELECT Id FROM Task WHERE ' + idField + ' = :accountId AND Status = \'Completed\' AND RecordType.Name = \'KCS\' AND (NOT Subject LIKE \'Email:%\')';
    String query = 'SELECT Id, Subject, Priority, WhatId, What.Name, OwnerId, Owner.Name, Description, ActivityDate, Status FROM Task WHERE ' + idField + ' = :accountId AND Status = \'Completed\' AND RecordType.Name = \'KCS\' AND (NOT Subject LIKE \'Email:%\') ORDER BY ActivityDate DESC LIMIT :limitSize OFFSET :offset';
    
    List<Task> countResult = Database.query(countQuery);
    Integer totalPastTasks = countResult.Size();
    List<Task> pastTasks = Database.query(query);

        if (pastTasks.isEmpty()) {
            // Handle the scenario where no records are found
            //throw new AuraHandledException('No records found.');
            result.put('error','No records found.');
            result.put('totalPastTasks', 0);
            result.put('records', pastTasks);
            return result;
        }
    
        List<taskWrapper> pastTaskWrappers = new List<taskWrapper>();
        for (Task Tsk : pastTasks) {
            pastTaskWrappers.add(new taskWrapper(Tsk));
        }
        result.put('totalPastTasks', totalPastTasks);
        result.put('records', pastTaskWrappers);
        
        return result;
    }

    public class taskWrapper {
        @AuraEnabled public String Subject;
        @AuraEnabled public Date ActivityDate;
        @AuraEnabled public String status;
        @AuraEnabled public String Priority;
        @AuraEnabled public String Description;
        @AuraEnabled public String WhatId;
        @AuraEnabled public String RelatedTo;
        @AuraEnabled public String OwnerId;
        @AuraEnabled public String AssignedTo;
        @AuraEnabled public String Id;
		

        public taskWrapper(Task Tsk) {
            this.Subject = Tsk.Subject;
            this.ActivityDate = Tsk.ActivityDate;
            this.status = Tsk.status;
            this.Priority = Tsk.Priority;
            this.Description = Tsk.Description;
            this.WhatId = '/' + Tsk.WhatId;
            this.RelatedTo = Tsk.What.Name;
            this.AssignedTo = Tsk.Owner.Name;
            this.OwnerId = '/' + Tsk.OwnerId;
			this.Id = Tsk.id;
        }
    }

    
}