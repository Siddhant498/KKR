/**
 * @description Trigger on Task object.
 * @author      Ness Digital Engineering
 * @CreatedDate July 11, 2025
 * @UserStory   KS1-2141 
 */
public with sharing class KCS_TaskTriggerHandler {
    
    /**
     * @description To update the Last Email Date on Company 
     * @param tasks 
     */
    public void updateRelatedCompanies(List<Task> tasks, Map<Id,Task> oldTasksRecords) {
        
        Set<Id> setTask = new Set<Id>();
        if( oldTasksRecords != NULL ){
            for( Task objTask  : tasks){
                setTask.add(objTask.Id);
            }
        }else{
            for( Task objTask  : tasks){
                setTask.add(objTask.Id); 
            }
        }
        
        Date currentDate =  System.today();  
        List<TaskRelation> lstTaskRelation = [ Select Id,AccountId from TaskRelation WHERE Account.RecordType.Name = 'CKA' AND TaskId IN: setTask AND ( Task.ActivityDate <= :currentDate OR Task.ActivityDate = NULL ) AND Task.Subject LIKE 'Email:%' ORDER BY Task.ActivityDate DESC NULLS LAST ];
        
        Set<Id> setAccountId = new Set<Id>();
        for( TaskRelation objTaskRelation : lstTaskRelation ){
            setAccountId.add(objTaskRelation.AccountId);
        }
        
        List<TaskRelation> lstTaskRelationByAccountId = [ Select Id,AccountId,Account.Name,RelationId,Task.Subject,Task.ActivityDate from TaskRelation WHERE Account.RecordType.Name = 'CKA' AND AccountId IN: setAccountId AND ( Task.ActivityDate <= :currentDate OR Task.ActivityDate = NULL ) AND Task.Subject LIKE 'Email:%' ORDER BY Task.ActivityDate DESC NULLS LAST ];
        
        set<Id> accountsIdsTobeUpdated = new set<Id>();
        List<Account> lstAccountTobeUpdated = new List<Account>();
        for( TaskRelation objTaskRelation :  lstTaskRelationByAccountId ){
            if(!accountsIdsTobeUpdated.contains(objTaskRelation.AccountId)){
               	lstAccountTobeUpdated.add( new Account( Id = objTaskRelation.AccountId, KCS_Last_Email_Date__c = objTaskRelation.Task.ActivityDate ));
                accountsIdsTobeUpdated.add(objTaskRelation.AccountId);
            }
        }

        try{
            if(!lstAccountTobeUpdated.isEmpty() && Schema.sObjectType.Account.isUpdateable()){
                UPDATE lstAccountTobeUpdated;
            }
        }catch(Exception ex) {
            KCSExceptionHandler.logException(ex,'KCS_TaskTriggerHandler','Apex Controller');
       }
    }
   
}