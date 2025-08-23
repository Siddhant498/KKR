public class UpdateContactsBatch implements Database.Batchable<sObject>{
   public Database.QueryLocator start(Database.BatchableContext BC){
      return Database.getQueryLocator([SELECT Id, LPAC_Member_Flag__c,(Select id from LPAC_Membership__r LIMIT 1),
                                            (select id from Interested_Parties__r LIMIT 1) From contact ORDER BY CreatedDate ASC]);
   }

   public void execute(Database.BatchableContext BC, List<Contact> scope){
       for(Contact con : scope){
            if(con.LPAC_Membership__r.isEmpty() && con.Interested_Parties__r.isEmpty()){
                con.LPAC_Member_Flag__c = False;
            } 
            else
               con.LPAC_Member_Flag__c = True;          
       }
       Database.update(scope,false);
   }

   public void finish(Database.BatchableContext BC){
   }
}