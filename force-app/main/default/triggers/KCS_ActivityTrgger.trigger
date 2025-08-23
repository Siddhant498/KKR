/**
 * @description     This trigger is used to update the last interaction date on pipelines for backfill data.
 * @author          Ness Digital Engineering.
 * @CreatedDate     Mar 10, 2025
 * @UserStory       KS1-3170 
 */
trigger KCS_ActivityTrgger on KCS_Activity__c  (after update) {

    if(Trigger.isAfter && Trigger.isUpdate) {
        if(System.Label.KCS_Stop_KCS_ActivityTrigger == 'No' || Test.isRunningTest())  {
            // Fetch all the Events associated with the Activity
            List<Event> eventsList = new List<Event>();
            List<Event> eventsToUpdate = new List<Event>();
            eventsList = [SELECT Id, Activity_Extension__c, WhatId FROM Event WHERE WhoId = null AND WhatId != null AND Activity_Extension__c IN :(trigger.newMap).keyset()];
            List<String>  objectList = System.Label.KCS_Last_Interaction_Objects != null ? System.Label.KCS_Last_Interaction_Objects.split(',') : new List<String>();
            for(Event evnt : eventsList) {
                if(objectList.contains(String.valueOf(evnt.whatId).substring(0,3))) {
                    eventsToUpdate.add(evnt);
                }
            }
            KCS_EventTriggerHandler objHandler = new KCS_EventTriggerHandler();
            objHandler.updateRelatedPipelines(eventsToUpdate);
        }
    }
}