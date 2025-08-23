/**
 * @description To update the Last Email Date on Company( Account)
 * @author      Ness Digital Engineering
 * @CreatedDate July 25, 2025
 * @UserStory   KS1-2141 
 */
public class KCS_LastEmailDateUpdateBatch implements Database.Batchable<sObject>, Schedulable{
    
    public String query;
    
    /**
     * @description START Method for batch 
     * @param BC 
     * @return  `Database.QueryLocator`
     */
    public Database.QueryLocator start(Database.BatchableContext BC){
        
       query = 'SELECT Id, KCS_Last_Email_Date__c FROM Account WHERE RecordType.Name=\'CKA\' WITH SECURITY_ENFORCED';

        return Database.getQueryLocator(query);
    }
    
    /**
     * @description     ExECUTE Method for batch
     * @param BC 
     * @param companyRecords 
     */
    public void execute(Database.BatchableContext BC, List<Account> companyRecords){
        
       try {

           List<Account> lstAccountTobeUpdated = new List<Account>();
           
           Date currentDate =  System.today();
           
           for(Account objAccount : companyRecords){
               
               List<TaskRelation> taskRelationRecords = [SELECT Id, Task.ActivityDate,AccountId FROM TaskRelation WHERE AccountID =:objAccount.Id AND (Task.ActivityDate <= :currentDate OR Task.ActivityDate = NULL) AND Task.Subject LIKE 'Email:%' ORDER BY Task.ActivityDate DESC NULLS LAST LIMIT 1];
               
               if(!taskRelationRecords.isEmpty()){
                   if(taskRelationRecords[0].Task.ActivityDate != objAccount.KCS_Last_Email_Date__c){
                       lstAccountTobeUpdated.add( new Account( Id = objAccount.Id, KCS_Last_Email_Date__c = taskRelationRecords[0].Task.ActivityDate ));
                   }
               }else{
                   if(objAccount.KCS_Last_Email_Date__c != NULL){
                       lstAccountTobeUpdated.add( new Account( Id = objAccount.Id, KCS_Last_Email_Date__c = NULL ));
                   }
                   
               }
               
           }
                      
           if(!lstAccountTobeUpdated.isEmpty() && Schema.sObjectType.Account.isUpdateable()){
               update lstAccountTobeUpdated;
           }
           
       } catch(Exception ex) {
            KCSExceptionHandler.logException(ex,'KCS_LastEmailDateUpdateBatch','Apex Controller');
       }
    }

    /**
     * @description Finish method for batch
     * @param BC 
     */
    public void finish(Database.BatchableContext BC){
        
    }
    
    /**
     * @description Schedulable class method
     * @param sc 
     */
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new KCS_LastEmailDateUpdateBatch(), 180);
    }
}