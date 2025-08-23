/**
* @author          : Mahesh Dobariya
* @createdDate     : 06-15-2024
* @testClass       : BatchApex_BatchApex_GWStoKCS_Interactions_Test
* @description     : GWS Activity data Cloning to KCS Activity Data, we are uisng multiple objects with Parent chaild relationship, this batch is expected to run every day qith query parameter lastrun date of batch succes.
					so this will take all the latest record from CT_PE__Activity__c and child record from CT_PE__Activity_Link__c and we are cloning this records on KCS_Activity__c and Event Object. We are working on Deleted records too.
					Update back GWS Interaction with has_KCS_Interaction__c. Commented code for  GWS_Interaction_Link_ID__c beause code come through pipeline, 
					for more information please read https://jira-kkr.atlassian.net/wiki/spaces/CPGC/pages/16612261915/GWS+Interaction+to+KCS+Interactions
* @Last Modified: 07-17-2024 - Mahesh Dobariya - Added Country in KCS_Activity__c
* @Last Modified: 09-23-2024 - Mahesh Dobariya - Plus-2554
* @Last Modified: 09-23-2024 - Mahesh Dobariya - Plus-2601
* @Last Modified: 09-23-2024 - Mahesh Dobariya - Plus-3130
* @Last Modified: 03-20-2025 - Divya Kalra     - KS1-1372
* @Last Modified: 05-20-2025 - Ness Digital Engineering - KS1-3748
**/
@JsonAccess(serializable='always' deserializable='always')
global with sharing class BatchApex_GWStoKCS_Interactions extends CT_PE.BatchApex_Base_Job implements Database.Batchable<sObject>, Database.Stateful {
	global DateTime lastRunDateTime;
    // Start method to retrieve CT_PE__Activity__c records modified yesterday
    global override  Database.QueryLocator start(Database.BatchableContext bc) {
        
        initialize();

        Date historyDatadeploymentDate = Date.newInstance(2024,07,17);//Don't change or update this date, create new varibale if required
        log.addMessage('Job Id: '+ bc.getJobId());
              // Added Public_Affairs__c in the query as a part of KS1-3748
        String query = 'SELECT CT_PE__Related_Account_List_RTF__c,Public_Affairs__c, CT_PE__Related_Contact_List__c,CT_PE__Related_Contact_List_RTF__c, Country_CPGC_Legacy__c, CreatedById, CreatedDate, CurrencyIsoCode, IsDeleted,' +
                        ' Interaction_Sub_Type__c, CT_PE__Type__c, CT_PE__Related_Employee_List__c, CT_PE__Related_Employee_List_RTF__c, LastModifiedById, LastModifiedDate, LastReferencedDate,LastViewedDate,' + 
                        ' CT_PE__Email_Body__c, UserRecordAccessId, CT_PE__Originator_Email__c,OwnerId,CT_PE__Related_Account_List__c,CT_PE__Related_Opportunity_List__c, CT_PE__Related_Opportunity_List_RTF__c, Primary_Company__c, Primary_Company__r.CPGC_Institution_Type__c, Location__c, ' + 
                        ' CT_PE__Related_Fund_List__c, CT_PE__Related_Fund_List_RTF__c, Id, Name,Interaction_Type_CPG__c,CT_PE__Start_Date_Time__c,CT_PE__End_Date_Time__c,Has_KCS_Activity__c, Note_RTF__c ' + 
            			' FROM CT_PE__Activity__c  WHERE (Interaction_Type_CPG__c in (\'Event / Meeting\',\'Call\',\'Broad Engagement\') OR Interaction_Type_CPG__c = Null) AND ' + 
            			' LastModifiedDate > :lastRunDateTime AND LastModifiedDate > :historyDatadeploymentDate  limit 10 ALL ROWS' ;
		
        return Database.getQueryLocator(query);
    }
    
    // Execute method to process the retrieved records
    global override void execute(Database.BatchableContext bc, List<sObject> scope) {
        //We retrieve by query with Developer name because we have different ID for KCS Event recordtype in different orgs. In future if we have same ID we can remove this query
        List<RecordType> eventRecordType  = [SELECT id, name, DeveloperName  from recordtype where DeveloperName   = 'KCS_Event' limit 1];
        //Using this metadata to Map picklist value of GWS to KCS
  		Map<String, Interaction_Meeting_Types_Format__mdt> mapIntMdt = new Map<String, Interaction_Meeting_Types_Format__mdt>();
            for (Interaction_Meeting_Types_Format__mdt recIntMdt : [SELECT DeveloperName,MasterLabel, KCS_Meeting_Type_Format__c,Type_Format__c FROM Interaction_Meeting_Types_Format__mdt]) {
                mapIntMdt.put(recIntMdt.MasterLabel, recIntMdt);
        }
        
        //Retrive Interaction Links to get Country 
        List<CT_PE__Activity_Link__c>  activityLinkCountry = new List<CT_PE__Activity_Link__c>([Select id,CT_PE__Activity__c,CT_PE__Employee__c,CT_PE__Employee__r.country__c, CT_PE__Employee__r.MailingCountry, CT_PE__Employee__r.OtherCountry, 
                                                                                                CT_PE__Account__c, CT_PE__Account__r.HQ_Country__c, CT_PE__Account__r.BillingCountry, CT_PE__Account__r.RecordType.DeveloperName 
                                                                                                from CT_PE__Activity_Link__c where CT_PE__Activity__c  in :scope and (CT_PE__Account__c != Null OR CT_PE__Employee__c != null) 
                                                                                                order by CT_PE__Activity__c, CT_PE__Account__c ASC NULLS LAST ]);
    
        //Create a map to store CT_PE__Activity__c > ID and CT_PE__Activity_Link__c > CT_PE__Account__c > BillingCountry, ignore duplicate record
        Map<Id, String> activityCountryMap = new Map<Id, String>();
        Set<Id> gwsInterHasKcsCompany = New Set<Id>();
        if(activityLinkCountry != Null){
			for (CT_PE__Activity_Link__c activity : activityLinkCountry) {
                if(String.isNotBlank(activity.CT_PE__Account__c) && activity.CT_PE__Account__r.RecordType.DeveloperName == 'CKA'){
                    gwsInterHasKcsCompany.add(activity.CT_PE__Activity__c);
                }
                
                if(!activityCountryMap.containsKey(activity.CT_PE__Activity__c)){
                    if(String.isNotBlank(activity.CT_PE__Account__c) && String.isNotBlank(activity.CT_PE__Account__r.HQ_Country__c)){
                        activityCountryMap.put(activity.CT_PE__Activity__c, activity.CT_PE__Account__r.HQ_Country__c);
                    }else if(String.isNotBlank(activity.CT_PE__Account__c) && String.isNotBlank(activity.CT_PE__Account__r.BillingCountry)){
                        activityCountryMap.put(activity.CT_PE__Activity__c, activity.CT_PE__Account__r.BillingCountry);
                    }else if(activity.CT_PE__Employee__c != null && String.isNotBlank(activity.CT_PE__Employee__r.country__c)){
                        activityCountryMap.put(activity.CT_PE__Activity__c, activity.CT_PE__Employee__r.country__c);
                    }else if(activity.CT_PE__Employee__c != null && String.isNotBlank(activity.CT_PE__Employee__r.MailingCountry)){
                        activityCountryMap.put(activity.CT_PE__Activity__c, activity.CT_PE__Employee__r.MailingCountry);
                    }else if(activity.CT_PE__Employee__c != null && String.isNotBlank(activity.CT_PE__Employee__r.othercountry)){
                        activityCountryMap.put(activity.CT_PE__Activity__c, activity.CT_PE__Employee__r.othercountry);
                    }
                }
        	}            
        }
		        
        List<Id> activitiesDeleted = new List<Id>();//GWS Deleted Interactions
    	List<KCS_Activity__c> kcsActivities = new List<KCS_Activity__c>();   //KCS Interactions to Upsert
        List<KCS_Activity__c> kcsActivitiesToDelete = new List<KCS_Activity__c>(); //Event Interactions to Delete
        List<Event> deleteEvents = new List<Event>(); //list if delete events
        Map<String, String> defaultKCSMeetingFormat = new Map<String, String>{'Meeting' => 'Meeting (Virtual)', 'Call' => 'Phone Call (Outbound - Connected)','Broad Engagement' => 'Event (Virtual)'};
        
        // Add CT_PE__Activity__c records to the list,listInteractionMdt
        for (CT_PE__Activity__c act : (List<CT_PE__Activity__c>)scope) {
            String KCS_Meeting_Type = Null;
            String KCS_Meeting_Format = Null;
            String kcsCountry = Null;
            if (act.CT_PE__Start_Date_Time__c != null && act.IsDeleted == False && gwsInterHasKcsCompany.contains(act.Id)){
                //String.isNotBlank(act.Interaction_Type_CPG__c) && String.isNotBlank(act.Interaction_Sub_Type__c)  &&
                if (String.isNotBlank(act.Interaction_Type_CPG__c) && mapIntMdt.containsKey(act.Interaction_Type_CPG__c) ) {
                    if(mapIntMdt.get(act.Interaction_Type_CPG__c).Type_Format__c == 'Type'){
                        KCS_Meeting_Type = mapIntMdt.get(act.Interaction_Type_CPG__c).KCS_Meeting_Type_Format__c;
                    }
                }else if(String.isBlank(act.Interaction_Type_CPG__c)){
                    KCS_Meeting_Type = 'Meeting';
                }
                
                if (String.isNotBlank(act.Interaction_Sub_Type__c) && mapIntMdt.containsKey(act.Interaction_Sub_Type__c) ) {
                    if(mapIntMdt.get(act.Interaction_Sub_Type__c).Type_Format__c == 'Format'){
                        KCS_Meeting_Format = mapIntMdt.get(act.Interaction_Sub_Type__c).KCS_Meeting_Type_Format__c;
                    }
                }else if(KCS_Meeting_Type != Null && KCS_Meeting_Format == Null){
                    KCS_Meeting_Format = defaultKCSMeetingFormat.get(KCS_Meeting_Type);
                }
                
                if(String.isNotBlank(act.Country_CPGC_Legacy__c) && act.Country_CPGC_Legacy__c != '--'){
                    kcsCountry = act.Country_CPGC_Legacy__c ;
                }else if(String.isNotBlank(activityCountryMap.get(act.Id))){
                    kcsCountry = activityCountryMap.get(act.Id);
                }
                                    
                KCS_Activity__c kcsAct = new KCS_Activity__c();
                kcsAct.GWS_Interaction_ID__c = String.valueOf(act.id);
                kcsAct.Name = act.Name;
                kcsAct.gws_interaction_lookup__c =  act.id; // Added as a part of KS1-1372
                kcsAct.KCS_Meeting_Type__c = KCS_Meeting_Type;
                kcsAct.KCS_Meeting_Format__c = KCS_Meeting_Format;
                kcsAct.KCS_Notes__c = act.Note_RTF__c != Null ? act.Note_RTF__c : act.CT_PE__Email_Body__c;
                kcsAct.KCS_Primary_Company__c = act.Primary_Company__c;
                kcsAct.KCS_Contact_Attendees__c = act.CT_PE__Related_Contact_List__c;
                kcsAct.KCS_KKR_Attendees__c = act.CT_PE__Related_Employee_List__c;
                kcsAct.KCS_Interaction_Created_from_Mobile__c = False;
                kcsAct.KCS_ActivityDate__c = act.CT_PE__Start_Date_Time__c;
                kcsAct.KCS_End_Date_Time__c = act.CT_PE__End_Date_Time__c;
                kcsAct.KCS_Location__c = act.Location__c;
                kcsAct.KCS_Originator__c = act.OwnerId;
                kcsAct.KCS_Public_Affairs__c = act.Public_Affairs__c; // Added as a part of KS1-3748
                kcsAct.KCS_Country__c = (kcsCountry == Null ? Null : ((kcsCountry == 'South Korea' || kcsCountry == 'Korea (South)') ? 'Korea, Republic of' : 
                                                                      ((kcsCountry == 'North Korea' || kcsCountry == 'Korea (North)') ? 'Korea, Democratic People\'s Republic of' : 
                                                                       (kcsCountry == 'US' ? 'United States' : kcsCountry) ))) ; 
                if (String.isNotBlank(act.CT_PE__Related_Opportunity_List__c)) {
                    kcsAct.KCS_Related_Pipelines__c = truncateStringto254(act.CT_PE__Related_Opportunity_List__c);
                }
                //KCS Interactions to Upsert
                if(kcsAct != null ){kcsActivities.add(kcsAct); }

            }else if(act.IsDeleted == True){
                //GWS Interactions deleted list
                activitiesDeleted.add(act.id);
            }
        }
        
        List<KCS_Activity__c> kcsActupsertSuccess = new List<KCS_Activity__c>(); //Upsert result
        Set<Id> kcsActDeleteSuccess = new Set<Id>(); //Upsert result
        Map<ID,KCS_Activity__c> orgActDesAct = new  Map<ID,KCS_Activity__c>();// map to generate relationship between GWS and KCS Activity so can use it for KCS Events
        //Set<Id> kcsActId = new Set<Id>(); //KCS ID Usert success
        Set<Id> actId = new Set<Id>(); //GWS Interactions list to query to update CT_PE__Activity__c back with Has_KCS_Activity__c = true
        
        //KCS Interactions Upsert Operation
        try {
            if(!kcsActivities.isEmpty()){
                Database.UpsertResult[] kcsActupsertRes = Database.upsert(kcsActivities, KCS_Activity__c.Fields.GWS_Interaction_ID__c, false);
                // Handle insert results
                for(Integer i=0; i < kcsActupsertRes.size(); i++) {
                    if (kcsActupsertRes[i].isSuccess()) {
                        kcsActupsertSuccess.add(kcsActivities[i]);
                        orgActDesAct.put(kcsActivities[i].GWS_Interaction_ID__c,kcsActivities[i]);
                        actId.add(kcsActivities[i].GWS_Interaction_ID__c);
                    }
                }
            }
        } catch (DmlException e) {
            System.debug('KCS Interactions Upsert Failed: ' + e.getMessage());
        }
           
        
        //KCS Interactions Delete Operation
        try{
             //Retrive and Delete KCS Activities            
            kcsActivitiesToDelete = [Select id from KCS_Activity__c where GWS_Interaction_ID__c in : activitiesDeleted];
            if(!kcsActivitiesToDelete.isEmpty()){
                Database.DeleteResult[] kcsActDelRes = Database.Delete(kcsActivitiesToDelete, false);
                // Handle insert results
                for(Integer i=0; i < kcsActDelRes.size(); i++) {
                    if (kcsActDelRes[i].isSuccess()) {
                        kcsActDeleteSuccess.add(kcsActivitiesToDelete[i].id);
                        // Handle success 
                    }
                }
            }
            
            //Retrive Related events
            deleteEvents.addAll([Select ID from Event where (Activity_Extension__c in : kcsActDeleteSuccess OR (Activity_Extension__c in :kcsActupsertSuccess  AND WhatId = Null AND WhoId = Null))]);
            
        }catch (DmlException e) {
            System.debug('KCS Interactions Delete Failed: ' + e.getMessage());
        }
        
        List<CT_PE__Activity__c> GWSActRecToUpdate = [SELECT Id, Has_KCS_Activity__c FROM CT_PE__Activity__c WHERE Id IN :actId];
        //Update GWS Interaction that KCS Interaction Successful
        try{
            for (CT_PE__Activity__c GWSActRec : GWSActRecToUpdate) {
                GWSActRec.Has_KCS_Activity__c = true;
            }
            
            Database.Update(GWSActRecToUpdate, false);
        	//update GWSActRecToUpdate;
        }catch (DmlException e) {
            System.debug('GWS Activity UpdateFailed: ' + e.getMessage());
        }
        
        Map<String, ID> kcsExistingEvents = new Map<String, ID>();//Need to update GWS_Interaction_Link_ID__c on exising Events with GWS Interaction Links ID 
        Map<String, ID> kcsExistingEventsUpdated = new Map<String, ID>();//we need this because of Fund Product we have two diffrent objects CT_PE__Fund__c and KCS_Fund_Product__c
        Set<ID> eventExistingKCSFunds = new Set<ID>();
        
        //retrive exising Events
        List<Event> existingEvents = [Select ID,WhatId, WhoId,Activity_Extension__c from Event where Activity_Extension__c in :kcsActupsertSuccess  and (WhatId != Null OR WhoId != Null)];
        
        for (Event exEvent : existingEvents){
           	String eventUnique = exEvent.Activity_Extension__c + '_' + (String.isNotBlank(exEvent.WhoId)? exEvent.WhoId : exEvent.WhatId);
            kcsExistingEvents.put(eventUnique, exEvent.ID);
            if(exEvent.WhatId != null && (exEvent.WhatId).getSObjectType().getDescribe().getName()=='KCS_Fund_Product__c'){eventExistingKCSFunds.add(exEvent.WhatId);}
        }
        
        //find KCS_Fund_Product__c based on CT_PE__Fund__c
        Set<String> kcsAppinId = new Set<String>();
        Map<String, ID> kcsExiFundMap = new Map<String, ID>();
        for (KCS_Fund_Product__c exKcsFunds : [Select id, KCS_Appian_ID__c from KCS_Fund_Product__c where id in : eventExistingKCSFunds]){
            kcsAppinId.add(exKcsFunds.KCS_Appian_ID__c);
            kcsExiFundMap.put(exKcsFunds.KCS_Appian_ID__c,exKcsFunds.id);
        }
        
        for (CT_PE__Fund__c exGWSFunds : [Select id, Appian_ID__c from CT_PE__Fund__c where Appian_ID__c in :kcsAppinId]){
            for(String kcsExiEvent : kcsExistingEvents.keyset()){
                if(kcsExiEvent.contains(kcsExiFundMap.get(exGWSFunds.Appian_ID__c))){
                    String newKey = kcsExiEvent.replace(kcsExiFundMap.get(exGWSFunds.Appian_ID__c), exGWSFunds.id);
                    kcsExistingEventsUpdated.put(newKey, kcsExistingEvents.get(kcsExiEvent));
                }else{
                    kcsExistingEventsUpdated.put(kcsExiEvent, kcsExistingEvents.get(kcsExiEvent));
                }
            }    
            
        }
        
        // Replace the original map with the updated one
		kcsExistingEvents = kcsExistingEventsUpdated;

        Set<String> gwsAppianIds = new Set<String>();
 		Set<ID> goodEventsId = new Set<ID>();//to seperate events we don't have anymore in sorce but have in destination
        List<Event> upsertEvents = new List<Event>();//Upsert KCS Events
        
        Map<String, ID> kcsFundProducts = new Map<String, ID>();//map to get KCS fund product id 
        //retrive source Interaction Links
        List<CT_PE__Activity_Link__c> newActLinks = [SELECT Id,CT_PE__Activity__c,CT_PE__Activity__r.name,CT_PE__Account__c,CT_PE__Employee__c,CT_PE__Contact__c,CT_PE__Fund__c,CT_PE__Fund__r.Appian_ID__c ,CT_PE__Opportunity__c, CT_PE__Activity_End_Date_Time__c, 
                                                     CT_PE__Activity_Start_Date_Time__c, CT_PE__Activity__r.CT_PE__Start_Date_Time__c, CT_PE__Activity__r.CT_PE__End_Date_Time__c FROM CT_PE__Activity_Link__c 
                                                     where CT_PE__Activity__c in :actId and ((CT_PE__Account__c != Null AND CT_PE__Account__r.RecordType.DeveloperName = 'CKA') OR CT_PE__Contact__c != Null OR 
                                                                                              CT_PE__Employee__c != Null OR CT_PE__Opportunity__c != Null OR CT_PE__Fund__c != Null)];
        
        //Retrive GWS Fund Products appian ids
        for(CT_PE__Activity_Link__c actLinkFund : newActLinks){
            if(actLinkFund.CT_PE__Fund__c != Null) {gwsAppianIds.add(actLinkFund.CT_PE__Fund__r.Appian_ID__c);}
        }
        
        //based on GWS Fund Products appian ids retrive KCS Fund Product
        for(KCS_Fund_Product__c appianId: [Select id, KCS_Appian_ID__c from KCS_Fund_Product__c where KCS_Appian_ID__c in :gwsAppianIds]){
            kcsFundProducts.put(appianId.KCS_Appian_ID__c,appianId.id);
        }
        
        //make a list of Event Upsert
        for (CT_PE__Activity_Link__c actLink : newActLinks) {
            //At the Sorce Interaction Link we have seperate fiedls for all object while in the destination Event object we have only WhatID and Who id
            String sorLinkItem = String.isNotBlank(actLink.CT_PE__Account__c)? actLink.CT_PE__Account__c : (String.isNotBlank(actLink.CT_PE__Employee__c) ? actLink.CT_PE__Employee__c : 
                                 ( String.isNotBlank(actLink.CT_PE__Contact__c)? actLink.CT_PE__Contact__c : String.isNotBlank(actLink.CT_PE__Opportunity__c) ? actLink.CT_PE__Opportunity__c : 
                                 ( String.isNotBlank(actLink.CT_PE__Fund__c)? String.valueOf(actLink.CT_PE__Fund__c): '' ) )) ;
            String sorLinkUnique = orgActDesAct.get(actLink.CT_PE__Activity__c).ID + '_' + sorLinkItem;
            Event eventData = new Event();
            
            //On the Event object Duration is required field
            Integer minutesDiff;
            if(kcsExistingEvents.containsKey(sorLinkUnique)){
                goodEventsId.add(kcsExistingEvents.get(sorLinkUnique));
            }else if(orgActDesAct.get(actLink.CT_PE__Activity__c).ID != Null){
                if(actLink.CT_PE__Activity_End_Date_Time__c != null && actLink.CT_PE__Activity_Start_Date_Time__c != null){
                    eventData.StartDateTime = actLink.CT_PE__Activity_Start_Date_Time__c;
                    eventData.EndDateTime = actLink.CT_PE__Activity_End_Date_Time__c ;
                    // Calculate the difference in milliseconds
                    Long  millisDiff = Datetime.valueOf(actLink.CT_PE__Activity_End_Date_Time__c).getTime() - Datetime.ValueOf(actLink.CT_PE__Activity_Start_Date_Time__c).getTime();
                    
                    // Convert milliseconds to minutes
                    minutesDiff = (Integer)(millisDiff / (1000 * 60));
                }else{
                    if(actLink.CT_PE__Activity_Start_Date_Time__c != null){
                        eventData.StartDateTime = actLink.CT_PE__Activity_Start_Date_Time__c;
                    }
                    if(actLink.CT_PE__Activity_End_Date_Time__c != null){
                        eventData.EndDateTime = actLink.CT_PE__Activity_End_Date_Time__c ;
                    }
                }
                eventData.RecordTypeId = eventRecordType[0].id;
                eventData.DurationInMinutes = minutesDiff != null ? minutesDiff : 30;
                
                eventData.Activity_Extension__c = orgActDesAct.get(actLink.CT_PE__Activity__c).ID;// lookup to KCS_Activity__c
                eventData.Subject = orgActDesAct.get(actLink.CT_PE__Activity__c).Name;
                //eventData.GWS_Interaction_Link_ID__c = actLink.Id;// External ID for Interaction Link object for reporting purpose  //GWS_Interaction_Link_ID__c changes
                if(actLink.CT_PE__Account__c != null){
                    eventData.WhatId = actLink.CT_PE__Account__c;
                }else if(actLink.CT_PE__Contact__c != null){
                    eventData.WhoId = actLink.CT_PE__Contact__c;
                    eventData.KCS_Attendee_Type__c = 'External';
                }else if(actLink.CT_PE__Employee__c != null){
                    eventData.WhoId = actLink.CT_PE__Employee__c;
                    eventData.KCS_Attendee_Type__c = 'Internal';
                }else if(actLink.CT_PE__Opportunity__c	 != null){
                    eventData.WhatId = actLink.CT_PE__Opportunity__c;
                }else if(actLink.CT_PE__Fund__c != null){
                    eventData.WhatId = kcsFundProducts.get(actLink.CT_PE__Fund__r.Appian_ID__c);// We must have to insert KCS Fund object ID
                }                
            }
            if(eventData != Null && eventData.Activity_Extension__c != Null && (eventData.WhatId != Null || eventData.WhoId != Null)){upsertEvents.add(eventData);}
        }        
        
        //Retrive Events to Delete
        for(Event eve: existingEvents){
            if(!goodEventsId.contains(eve.ID)){deleteEvents.add(eve);}
        }
        
       
        //Upsert Events, for now it's inser as per updated request ignore variable name
        if(!upsertEvents.isEmpty()){
            try{
                Database.insert(upsertEvents, false);
            }catch (DmlException e) {
                // Handle DML exceptions
                System.debug('Upsert Events, An unexpected error occurred: ' + e.getMessage());
        	}
        }
        
        //Delete event which deleted in source
        if(!deleteEvents.isEmpty()){
            try{
                 Database.Delete(deleteEvents,false);
                 //Delete deleteEvents;
            }catch (DmlException e) {
                // Handle DML exceptions
                System.debug('Detelte Events, An unexpected error occurred : ' + e.getMessage());
        	}
        }
        
        List<KCS_Activity__c> updateKCSInteractions = new List<KCS_Activity__c> ();
        List<Event> kcsEvents = new List<Event> ([Select ID, WhoId, WhatId, What.Name, Activity_Extension__c from Event where (Activity_Extension__c in :kcsActupsertSuccess  AND WhatId != Null)]);
        
        // Create a Map to hold Product data
        Map<Id, ProductWrapper> productWrapperMap = new Map<Id, ProductWrapper>();
        for(Event kcsEvent : kcsEvents){
            // Initialize ProductWrapper if not already in map with kcsInteraction
            if (!productWrapperMap.containsKey(kcsEvent.Activity_Extension__c)) {
                productWrapperMap.put(kcsEvent.Activity_Extension__c, new ProductWrapper());
            }
            ProductWrapper wrapper = productWrapperMap.get(kcsEvent.Activity_Extension__c);
			String whatIdStr = String.valueOf(kcsEvent.WhatId);
            // Handle WhatId for Product, kcsRelatedCompanies
            if(kcsEvent.WhatId != null && whatIdStr.startsWith('a6d')){
                // Append product name to kcsRelatedProducts
                if (String.isNotEmpty(wrapper.kcsRelatedProducts)) {
                    wrapper.kcsRelatedProducts += ',';
                }
                wrapper.kcsRelatedProducts += kcsEvent.What.Name;
                // Set kcsPrimaryProduct
                if (wrapper.kcsPrimaryProduct == null) {
                    wrapper.kcsPrimaryProduct = kcsEvent.WhatId;
                }
            }
            
            if(kcsEvent.WhatId != null && whatIdStr.startsWith('001')){
                // Append product name to kcsRelatedProducts
                if (String.isNotEmpty(wrapper.kcsRelatedCompanies)) {
                    wrapper.kcsRelatedCompanies += ',';
                }
                wrapper.kcsRelatedCompanies += kcsEvent.What.Name;
            }
            
            if (kcsEvent.WhatId != null && whatIdStr.startsWith('006')) { // Assuming '007' is the prefix for Pipeline__c
                if(productWrapperMap.containsKey(kcsEvent.Activity_Extension__c) ) {
                    ProductWrapper wrapperInner = productWrapperMap.get(kcsEvent.Activity_Extension__c);
    
                    // Now check if kcsPrimaryPipeline is null
                    if (wrapperInner.kcsPrimaryPipeline == null) {
                    	wrapper.kcsPrimaryPipeline = kcsEvent.WhatId;
                    }
                }else if(wrapper.kcsPrimaryPipeline == null){
                    wrapper.kcsPrimaryPipeline = kcsEvent.WhatId;
                }
            }
        }
        
        for (Id kcsInteractionId : productWrapperMap.keySet()) {
            //kcsAct.KCS_Related_Companies__c = truncateStringto254(act.CT_PE__Related_Account_List__c);
            ProductWrapper wrapper = productWrapperMap.get(kcsInteractionId);
            KCS_Activity__c kcsInter = new KCS_Activity__c(Id = kcsInteractionId);

            kcsInter.KCS_Related_Products__c = String.isNotBlank(wrapper.kcsRelatedProducts) ? truncateStringto254(wrapper.kcsRelatedProducts) : Null;
            kcsInter.KCS_Primary_Product__c = String.isNotBlank(wrapper.kcsPrimaryProduct) ? wrapper.kcsPrimaryProduct : Null;
            kcsInter.KCS_Primary_Pipeline__c = String.isNotBlank(wrapper.kcsPrimaryPipeline) ? wrapper.kcsPrimaryPipeline : Null;
            kcsInter.KCS_Related_Companies__c = String.isNotBlank(wrapper.kcsRelatedCompanies) ? truncateStringto254(wrapper.kcsRelatedCompanies) : Null;

            updateKCSInteractions.add(kcsInter);
        }
        
        if(!updateKCSInteractions.isEmpty()){
            try{
                //Database.upsert(updateKCSInteractions, false);
                Database.upsert(updateKCSInteractions, false);
            }catch (DmlException e) {
                // Handle DML exceptions
                System.debug('Upsert Events, An unexpected error occurred: ' + e.getMessage());
        	}
        }
    }
    
    // Finish method for post-processing or cleanup
    global override void finish(Database.BatchableContext bc) {
        // Any post-processing or cleanup logic can be added here
    }
    
    global override void initialize(){
        
        log = new CT_PE.EventLogger('Batch Apex', SystemBatchJobName);
        //load all custom fields and Id in org for the batch job
        List<String> batchJobFields = new List<String>();
        
        for(String fieldName:CT_UI.Common_Schema.getSobjectFields('CT_PE__System_Batch_Job__c').keyset()){
            if(fieldName.contains('__c') || fieldName.equalsIgnoreCase('Id')){
                batchJobFields.add(fieldName);
            }
        }
        
        List<CT_PE__System_Batch_Job__c> SystemBatchJobSettings = [
                SELECT Id, Name, CT_PE__Job_Parameters__c, CT_PE__Active__c, CT_PE__Apex_Class__c, CT_PE__Last_Query_Date_Time__c, CT_PE__Frequency_Minutes__c,
                        CT_PE__Next_Run__c, CT_PE__Last_Trigger_Id__c, CT_PE__Query_Where_Clause__c, CT_PE__Related_Query_Where_Clause__c,
                        CT_PE__Batch_Iterator_Type__c, CT_PE__Scope_Size__c,CT_PE__Last_Run__c
                FROM CT_PE__System_Batch_Job__c
                WHERE CT_PE__Active__c = TRUE AND NAME =: SystemBatchJobName
                LIMIT 1
        ];
		
        if (SystemBatchJobSettings.size() > 0) {
            systemBatchJob = SystemBatchJobSettings.get(0);
            log.log.CT_PE__System_Batch_Job__c = systemBatchJob.Id;
            log.addMessage('Starting run of '+systemBatchJobName+' at '+System.now().format('MM/dd/yyyy HH:mm:ss', UserInfo.getTimeZone().toString()));
            if(!String.isBlank(systemBatchJob.CT_PE__Job_Parameters__c)){
                log.addMessage('Job Parameters: '+systemBatchJob.CT_PE__Job_Parameters__c);
            } else {
                log.addMessage('Job ran with no parameters.');
            }

            List<AsyncApexJob> lastTimeBtchRun = [SELECT Id, Status, CompletedDate, JobType, ApexClass.Name FROM AsyncApexJob WHERE JobType = 'BatchApex' AND Status = 'Completed' AND ApexClass.Name = : systemBatchJob.CT_PE__Apex_Class__c ORDER BY CompletedDate DESC LIMIT 1];
            
            if(lastTimeBtchRun.size() > 0){
                if(lastTimeBtchRun[0].CompletedDate != null){
                    lastRunDateTime = lastTimeBtchRun[0].CompletedDate;
                    log.addMessage('JobLast Run time: '+lastRunDateTime);
                }
            }else{
                lastRunDateTime = DateTime.valueOf(System.now());
                log.addMessage('Job Last Run Not Found. Taking current date time: ' + lastRunDateTime);
            }

            log.writeLog();
        } else {
            System.debug('No System Batch Job Found');
        }
    }
    
    
    // Private method for truncating the string
    private String truncateStringto254(String inputString) {
        if (inputString.length() > 254) {
            return inputString.substring(0, 254);
        } else {
            return inputString;
        }
    }
                                         
    //Wrapper to prepare dataset to update KCS Interaction
    public class ProductWrapper {
        public String kcsRelatedProducts;
        public Id kcsPrimaryProduct;
        public Id kcsPrimaryPipeline;
        public String kcsRelatedCompanies;
        
        public ProductWrapper() {
            this.kcsRelatedProducts = '';
            this.kcsPrimaryProduct = null;
            this.kcsPrimaryPipeline = null;
            this.kcsRelatedCompanies = '';
        }

    }


}