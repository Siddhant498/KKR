public without sharing class KCSDeleteInteractionRelations {
     public static void deleteActivityRelation(String actId, List<String> deleteIdSet)
    {
        
            List<Event> evtlist = [Select Id From Event Where (WhatId IN :deleteIdSet or WhoId IN :deleteIdSet) and Activity_Extension__c = :actId];
            if(!evtlist.isEmpty()){
                Database.Delete(evtlist,AccessLevel.SYSTEM_MODE);
             }          
    }
}