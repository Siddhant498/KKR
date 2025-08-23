global class KCSEventUpdateBatch implements Database.Batchable<SObject>, Database.Stateful  {
    global String failedRecordIds = '';
    global Database.QueryLocator start(Database.BatchableContext BC) {
        DateTime startDateTime = DateTime.valueOfGMT(Label.KcsBatchStartDate);  
        DateTime endDateTime = DateTime.valueOfGMT(Label.KcsBatchEndDate);  
        return Database.getQueryLocator([
            SELECT Id, KCS_Related_Companies__c, KCS_Related_Pipelines__c, 
            KCS_Related_Products__c, KCS_KKR_Attendees__c, KCS_Contact_Attendees__c 
            FROM Kcs_Activity__c 
            WHERE LastModifiedBy.Name IN ('Atharva Aher', 'Malathi Gottimukkula', 'Saranya Ravi','Sushil Verma','CT Admin','srinivas sattoor') AND KCS_ActivityDate__c < :endDateTime
            AND KCS_ActivityDate__c > :startDateTime Order By KCS_ActivityDate__c DESC
        ]);
    }
    
    global void execute(Database.BatchableContext BC, List<Kcs_Activity__c> scope) {
        Set<Id> kcsActivityIds = new Set<Id>();
        for (Kcs_Activity__c activity : scope) {
            kcsActivityIds.add(activity.Id);
        }
        
        List<Event> events = [
            SELECT Id, WhatId, WhoId, What.Name, Who.Name, Who.RecordType.Name,KCS_Attendee_Type__c, Activity_Extension__c 
            FROM Event 
            WHERE Activity_Extension__c IN :kcsActivityIds order by ActivityDate Desc
        ];
        
        System.debug('size of child events: '+events.size());
        
        Map<Id, Set<String>> relatedAccountsMap = new Map<Id, Set<String>>();
        Map<Id, Set<String>> relatedOpportunitiesMap = new Map<Id, Set<String>>(); 
        Map<Id, Set<String>> relatedProductsMap = new Map<Id, Set<String>>();
        Map<Id, Set<String>> relatedExternalContactsMap = new Map<Id, Set<String>>();
        Map<Id, Set<String>> relatedInternalContactsMap = new Map<Id, Set<String>>();
        
        for (Event event : events) {
            Id parentActivityId = event.Activity_Extension__c;
            
            if (parentActivityId != null) {
                if (event.WhatId != null) {
                    if (event.WhatId.getSObjectType() == Account.SObjectType) {
                        if (!relatedAccountsMap.containsKey(parentActivityId)) {
                            relatedAccountsMap.put(parentActivityId, new Set<String>());
                        }
                        relatedAccountsMap.get(parentActivityId).add(event.What.Name); 
                    } else if (event.WhatId.getSObjectType() == Opportunity.SObjectType) {
                        if (!relatedOpportunitiesMap.containsKey(parentActivityId)) {
                            relatedOpportunitiesMap.put(parentActivityId, new Set<String>());
                        }
                        relatedOpportunitiesMap.get(parentActivityId).add(event.What.Name); 
                    } else if (event.WhatId.getSObjectType() == KCS_Fund_Product__c.SObjectType) {
                        if (!relatedProductsMap.containsKey(parentActivityId)) {
                            relatedProductsMap.put(parentActivityId, new Set<String>());
                        }
                        relatedProductsMap.get(parentActivityId).add(event.What.Name); 
                    }
                }
                
                if (event.WhoId != null) {
                    if (event.KCS_Attendee_Type__c == 'External') {
                        if (!relatedExternalContactsMap.containsKey(parentActivityId)) {
                            relatedExternalContactsMap.put(parentActivityId, new Set<String>());
                        }
                        relatedExternalContactsMap.get(parentActivityId).add(event.Who.Name);
                    } else {
                        if (!relatedInternalContactsMap.containsKey(parentActivityId)) {
                            relatedInternalContactsMap.put(parentActivityId, new Set<String>());
                        }
                        relatedInternalContactsMap.get(parentActivityId).add(event.Who.Name);
                    }
                }
            }
        }
        
        List<Kcs_Activity__c> activitiesToUpdate = new List<Kcs_Activity__c>();
        for (Kcs_Activity__c activity : scope) {
            Kcs_Activity__c updatedActivity = new Kcs_Activity__c(Id = activity.Id);
            if (relatedAccountsMap.containsKey(activity.Id)) {
                String cmp = String.join(new List<String>(relatedAccountsMap.get(activity.Id)), ';');
                updatedActivity.KCS_Related_Companies__c = (cmp != '' && cmp.length() > 252) ? (cmp.substring(0, 252) +'...'):cmp;
            }
            if (relatedOpportunitiesMap.containsKey(activity.Id)) {
                String opt = String.join(new List<String>(relatedOpportunitiesMap.get(activity.Id)), ';');
                updatedActivity.KCS_Related_Pipelines__c = (opt != '' && opt.length() > 252) ? (opt.substring(0, 252) +'...'):opt;
            }
            if (relatedProductsMap.containsKey(activity.Id)) {
                String pdt = String.join(new List<String>(relatedProductsMap.get(activity.Id)), ';');
                updatedActivity.KCS_Related_Products__c = (pdt != '' && pdt.length() > 252) ? (pdt.substring(0, 252) +'...'):pdt;
            }
            if (relatedExternalContactsMap.containsKey(activity.Id)) {
                updatedActivity.KCS_Contact_Attendees__c = String.join(new List<String>(relatedExternalContactsMap.get(activity.Id)), ';');
            }
            if (relatedInternalContactsMap.containsKey(activity.Id)) {
                updatedActivity.KCS_KKR_Attendees__c = String.join(new List<String>(relatedInternalContactsMap.get(activity.Id)), ';');
            }
            activitiesToUpdate.add(updatedActivity);
        }
        
        if (!activitiesToUpdate.isEmpty()) {
            system.debug('activity update list: '+activitiesToUpdate.Size());
            List<Database.SaveResult> saveResults = Database.update(activitiesToUpdate, false);
            
            Integer successCount = 0;
            Integer failureCount = 0;
            
            for (Database.SaveResult result : saveResults) {
                if (result.isSuccess()) {
                    successCount++;
                } else {
                    failureCount++;
                    failedRecordIds += result.getId() + ';'; 
                    System.debug('Failed to update activity ID: ' + result.getId() + ' Errors: ' + result.getErrors());
                }
            }
            
            System.debug('Total Success: ' + successCount);
            System.debug('Total Failed: ' + failureCount);
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        if (!String.isEmpty(failedRecordIds)) {
            System.debug('Failed Record IDs: ' + failedRecordIds);
            //KCSExceptionHandler.logException(ex, 'KcsActivityUpadateBatch', 'Apex Controller');
        } else {
            System.debug('No records failed.');
        }
    }
}