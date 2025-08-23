public class KCSMeetingNotesLWCController {
    
    @AuraEnabled(cacheable=false)
    public static String createActivity(String actId,List<String> deleteIdSet, String objList,String actDetail, List<String> emailIds,String notificationList, String actionType)
    {
        String relCompanies ='';
        String relPipelines = '';
        String relatedProducts = '';
        String intAttendees = '';
        String extAttendees = '';
        String subject;
        String primaryAcc = '';
        String primaryOpp = '';
        String primaryPrdt = '';
        Boolean isProjectLotus = false;
        List<String> pdtList = new List<String>();
        List<String> oppList = new List<String>();
        KCS_Activity__c actRec = new KCS_Activity__c();
        KCS_Activity__c actObj = new KCS_Activity__c();
        List<string> intAttenEmailList = new List<string>();
        Map<string,string> oppMap = new Map<String,String>();
         //added as a part of Story KS1-3748
        String roleName = null;
        // Ended KS1-3748
        List<KCSMeetingNotesWrapper> genericList = new List<KCSMeetingNotesWrapper>();
        /************************************Notification List Creation Start ****************/
        List<ContactInfo> preselectedValues = new List<ContactInfo>();
        Savepoint sp = Database.setSavepoint();
         //added as a part of Story KS1-3748
        try{
            
            User currentUser = [SELECT Id, UserRole.Name FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
            if (currentUser.UserRole != null){
                roleName = currentUser.UserRole.Name;
            }
         //Ended KS1-3748
            if (notificationList != null && notificationList.trim().length() > 0) {
                preselectedValues = (List<ContactInfo>) JSON.deserialize(notificationList, List<ContactInfo>.class);
            }
            /************************************Notification List Creation end ****************/
            
            /***************Remove Activity Relation*******************/
            if(actId != null && deleteIdSet != null){
                KCSDeleteInteractionRelations.deleteActivityRelation(actId,deleteIdSet);
            }
            
            /************************************************************/
            
            if(objList != ''){
                genericList = (List<KCSMeetingNotesWrapper>) JSON.deserialize(objList,List<KCSMeetingNotesWrapper>.class);
                System.debug('genericList:'+genericList);
                for(KCSMeetingNotesWrapper wrp:genericList){
                    System.debug('wrp:'+wrp);
                    if(wrp.recId.startswith('001') && wrp.recName != null){
                        relCompanies = (relCompanies == '')?wrp.recName:(relCompanies+';'+wrp.recName);
                            if(primaryAcc == ''){
                                primaryAcc = wrp.recId;
                            }
                        
                    }else if(wrp.recId.startswith('003') && wrp.recName != null && wrp.recType != 'External'){
                        intAttendees = (intAttendees == '')?wrp.recName:(!intAttenEmailList.contains(wrp.recEmail)?(intAttendees+';'+wrp.recName):intAttendees);
                            intAttenEmailList.add(wrp.recEmail);
                       // cntList.add(wrp.recId);
                    }else if(wrp.recId.startswith('003') && wrp.recName != null && wrp.recType == 'External'){
                        extAttendees = (extAttendees == '')?wrp.recName:(extAttendees+';'+wrp.recName);
                          //  cntList.add(wrp.recId);
                    }else if(wrp.recId.startswith('006') && wrp.recName != null && (oppList.isEmpty() || !oppList.contains(wrp.recId))){
                        relPipelines = (relPipelines == '')?wrp.recName:(relPipelines+';'+wrp.recName);
                            oppList.add(wrp.recId);
                        	oppMap.put(wrp.recId,wrp.recName);
                        if(primaryOpp == ''){
                            primaryOpp = wrp.recId;
                        }
                    }else if((pdtList.isEmpty() || !pdtList.contains(wrp.recId)) && (((Id)(wrp.recId)).getSObjectType().getDescribe().getName()=='KCS_Fund_Product__c')){
                        relatedProducts = (relatedProducts == '')?wrp.recName:(relatedProducts+';'+wrp.recName);
                            pdtList.add(wrp.recId);
                            if(Label.KCS_Severity_Product.contains(wrp.recName)){
                                isProjectLotus = true;
                            }
                            if(primaryPrdt == ''){
                                primaryPrdt = wrp.recId;
                            }
                    }
                }
            }
            
            /****************Get Related Account to skip Company creation*****************************/
            // Set<String> accList = new Set<String>();//getRelatedAccount(oppList,cntList);//
            /****************************************************************/
            
            
            if(actDetail != ''){
                actRec = (KCS_Activity__c) JSON.deserialize(actDetail,KCS_Activity__c.class);
                
                /************Create Custom Activity**************/
                
                if(actId != null){
                    actObj.id =  actId; 
                }
                subject = actRec.KCS_Subject_Line_Prefix__c +(actRec.KCS_Append_to_Subject__c!=null? '-' + actRec.KCS_Append_to_Subject__c:'');
                String sub = subject.length() > 77 ? (subject.substring(0, 77) +'...'):subject;
                actObj.Name = sub;
                actObj.KCS_Subject_Line_Prefix__c = actRec.KCS_Subject_Line_Prefix__c;
                actObj.KCS_Append_to_Subject__c = actRec.KCS_Append_to_Subject__c;
                actObj.KCS_Meeting_Format__c = actRec.KCS_Meeting_Format__c;
                actObj.KCS_ActivityDate__c = actRec.KCS_ActivityDate__c;
                actObj.KCS_Originator__c = actRec.KCS_Originator__c;
                actObj.KCS_Meeting_Type__c = actRec.KCS_Meeting_Type__c;
                actObj.KCS_Notes__c = actRec.KCS_Notes__c;
                actObj.KCS_Meeting_Details__c = actRec.KCS_Meeting_Details__c;
                actObj.KCS_Country__c = actRec.KCS_Country__c;
                actObj.KCS_Location__c = actRec.KCS_Location__c;
                actObj.KCS_Related_Companies__c =  (relCompanies != '' && relCompanies.length() > 252) ? (relCompanies.substring(0, 252) +'...'):relCompanies;
                actObj.KCS_Related_Pipelines__c =  (relPipelines != '' && relPipelines.length() > 252) ? (relPipelines.substring(0, 252) +'...'):relPipelines;
                actObj.KCS_Related_Products__c =  (relatedProducts != '' && relatedProducts.length() > 252) ? (relatedProducts.substring(0, 252) +'...'):relatedProducts;
                actObj.KCS_KKR_Attendees__c = intAttendees;
                actObj.KCS_Contact_Attendees__c = extAttendees;
                actObj.KCS_Primary_Company__c = (primaryAcc != '')?primaryAcc:null;
                actObj.KCS_Primary_Pipeline__c = (primaryOpp != '')?primaryOpp:null;
                actObj.KCS_Primary_Product__c = (primaryPrdt != '')?primaryPrdt:null;
                actObj.KCS_Interaction_Created_from_Mobile__c = false;
                actObj.KCS_End_Date_Time__c = actRec.KCS_End_Date_Time__c;
                actObj.KCS_Location__c = actRec.KCS_Location__c;
                actObj.KCS_Severity__c = isProjectLotus ? actRec.KCS_Severity__c:'';
                actObj.KCS_2024_commitment_s_likely_to_be__c = isProjectLotus ? actRec.KCS_2024_commitment_s_likely_to_be__c:false;
                actObj.KCS_Solutions_Related__c = actRec.KCS_Solutions_Related__c;
                actObj.KCS_Servicing_Related__c	= actRec.KCS_Servicing_Related__c; // Added as a Part Of Story KS1-3085
                //added as a part of Story KS1-3748
                if (roleName == 'Public Affairs'){
                   actObj.KCS_Public_Affairs__c	 = true;
                // Ended KS1-3748
                }
                upsert actObj;
                /************************************************/
            }
            
            /********************Create OOB Event for related Companies/Pipelines/Contacts**************/
            string key;
            Event eventObj = new Event();
            List<string> attendeeList = new List<string>();
            Map<string, Event> evtMap = new Map<string, Event>();
            List<String> availableRelation = new List<String>();
            if(actId != null){
                availableRelation = getActivityRelation(actId);
            }
            
            for(KCSMeetingNotesWrapper wrp:genericList){
                eventObj = new Event();
                if((!availableRelation.isEmpty() && availableRelation.Contains(wrp.recId)))
                {    system.debug('*****'+wrp);
                 continue; //do nothing
                }else{
                    eventObj.Subject = actObj.Name;
                    
                    if(wrp.recId.startswith('003')){
                        
                        eventObj.WhoId = wrp.recId;
                        eventObj.KCS_Attendee_Type__c = wrp.recType;
                        // attendeeList.add(wrp.recId);
                    }else{
                        eventObj.WhatId = wrp.recId;
                    }
                    eventObj.ActivityDateTime =   actObj.KCS_ActivityDate__c;
                    if( actObj.KCS_End_Date_Time__c != null){
                        eventObj.EndDateTime = actObj.KCS_End_Date_Time__c;
                        
                    }else{
                        eventObj.DurationInMinutes = 5;
                    }
                    
                  //  eventObj.Description = actObj.KCS_Meeting_Details__c;
                    eventObj.Activity_Extension__c = actObj.id;
                    eventObj.RecordTypeId = Schema.SObjectType.Event.getRecordTypeInfosByName().get('KCS Event').getRecordTypeId();
                    key = actObj.id + wrp.recId;
                    evtMap.put(key,eventObj);
                    
                }
                
            }
            Database.insert(evtMap.values());
            
            /*******************************Send Notification*****************/
            if(actionType =='Publish' && !emailIds.isEmpty()){
                sendDynamicEmail(emailIds,actObj,oppMap);
            }
            if(actionType =='Publish' && !intAttenEmailList.isEmpty()){
                sendBellNotification(intAttenEmailList,actObj.id, subject);            
            }
            
            /**********************Create Notification List******************/
            Set<Id> existingRecordIds = new Set<Id>();
            List<KCS_Notification_List__c> listOfNotificationRecord = New List<KCS_Notification_List__c>();
            if (preselectedValues != null && !preselectedValues.isEmpty()) {
                for (ContactInfo rec : preselectedValues) {
                    existingRecordIds.add(rec.Id);
                }
            }
            
            List<KCS_Notification_List__c> notificationListApex = [SELECT KCS_RecordId__c, KCS_Interaction_Notes__c 
                                                                   FROM KCS_Notification_List__c 
                                                                   WHERE KCS_Interaction_Notes__c = :actObj.Id
                                                                  ];
            Map<String, KCS_Notification_List__c> existingRecordsMap = new Map<String, KCS_Notification_List__c>();
            if (notificationListApex != null && !notificationListApex.isEmpty()) {
                for (KCS_Notification_List__c record : notificationListApex) {
                    existingRecordsMap.put(record.KCS_RecordId__c, record);
                }
            }
            
            
            for(ContactInfo rec : preselectedValues){
                if (!existingRecordsMap.containsKey(rec.Id)) {
                    KCS_Notification_List__c notiRec = new KCS_Notification_List__c();
                    notiRec.Name = rec.Name;
                    notiRec.Notification_Email__c = rec.Email;
                    notiRec.KCS_Interaction_Notes__c = actObj.id;
                    notiRec.KCS_RecordId__c = rec.Id;
                    listOfNotificationRecord.add(notiRec);
                }
                
            }
            List<KCS_Notification_List__c> recordsToDelete = new List<KCS_Notification_List__c>();
            
            for (String kcsRecordId : existingRecordsMap.keySet()) {
                if (!existingRecordIds.contains(kcsRecordId)) {
                    recordsToDelete.add(existingRecordsMap.get(kcsRecordId));
                }
            }
            if (!recordsToDelete.isEmpty()) {
                delete recordsToDelete;
            }
            if (!listOfNotificationRecord.isEmpty()) {
                Database.insert(listOfNotificationRecord);
            }
             return actObj.id;
        }
        Catch(Exception e){
            Database.rollback(sp);
            if(!e.getMessage().contains('REQUIRED_FIELD_MISSING')){
                KCSExceptionHandler.logException(e,'KCSMeetingNotesLWCController','Apex Controller');
            }                        
            return e.getMessage();
        }                        
    }
    public class ContactInfo {
        public String Email { get; set; }
        public String Id { get; set; }
        public String Name { get; set; }
    }
  
    
    @AuraEnabled
    public static void sendDynamicEmail(List<String> recipientEmail, KCS_Activity__c actObj,Map<string,string> oppMap) {
        
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.setToAddresses(recipientEmail);
        email.setSubject(actObj.Name);
        system.debug('NOTE#####'+actObj.KCS_Notes__c);
        // Create the email body
        String emailBody = UserInfo.getName() +' has requested the note below be emailed to you.';
        emailBody += '<br/>';
        emailBody += '<b>'+'Contact Attendees:'+'</b><br/>'+actObj.KCS_Contact_Attendees__c;
        emailBody += '<br/>';
        emailBody += '<b>'+'KKR Attendees:'+'</b><br/>'+actObj.KCS_KKR_Attendees__c;
        emailBody += '<br/>';
        emailBody += '<b>'+'Related Products:'+'</b><br/>'+(actObj.KCS_Related_Products__c != null?actObj.KCS_Related_Products__c:'');
        emailBody += '<br/>';
         
        emailBody += '<b>'+'Conversation Highlights/Note Description:'+'</b><br>' +(actObj.KCS_Notes__c != null?((actObj.KCS_Notes__c.replace('<p><br></p>','<br>')).replace('</p>','<br>')).replace('<p>',''):'');
        emailBody += '<br/>'+ generateOpportunityList(oppMap);
       // emailBody = '<p style="line-height: 0.5;">'+emailBody+'</p>';
        // Set the email body
        email.setHtmlBody(emailBody); // Use setPlainTextBody for plain text body
        
        // Send the email
        try{
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] {email});  
        }
        catch(Exception ex){
            throw ex;
        }
        
    }
    
    
    public static void sendBellNotification(List<String> recipientEmailList, Id actId, String title)
    {
        Set<String> recipientList = new Set<String>();
        try{
            List<User> usrList = [Select id From User where isActive = true AND Email IN:recipientEmailList];
            for(User usr:usrList){
                recipientList.add(usr.Id);
            }
            Id typeId = [SELECT Id FROM CUstomNotificationType WHERE DeveloperName = 'KCS_New_Interaction'].Id;
            if(!recipientList.isEmpty()){
                Messaging.CustomNotification notification = new Messaging.CustomNotification();
                notification.setBody('New Interaction Created');
                notification.setTitle(title);
                notification.setSenderId(Userinfo.getUserId());
                notification.setNotificationTypeId(typeId );
                notification.setTargetId(actId); // target object id
                notification.send(recipientList);
            }
        }
        Catch(Exception ex){
            throw ex;
        }
        
    }
    
    
    @AuraEnabled(cacheable=false)
    public static List<SObJectResult> getRelatedRecords(String actId, String objName, String attType)
    {
        List<SObJectResult> sObjectResultList = new List<SObJectResult>();
        List<Event> evtAct = new List<Event>();
        List<Id> accIdlist = new List<Id>();
        List<Id> oppIdlist = new List<Id>();
        List<Id> prdtIdlist = new List<Id>();
        List<Id> cntIdlist = new List<Id>();
        try{
            if(actId != '')
            {
                if(attType != '')
                {
                    evtAct = [select id, WhatId,WhoId From Event Where Activity_Extension__c = :actId and KCS_Attendee_Type__c =:attType];  
                }else{
                    evtAct = [select id, WhatId,WhoId From Event Where Activity_Extension__c = :actId Order By createdDate ASC];
                }
                
                for(event evt:evtAct){
                    if(evt.WhatId != null && ((string)evt.WhatId).startswith('001')){
                        accIdlist.add(evt.WhatId);
                    }else if(evt.WhatId != null && ((string)evt.WhatId).startswith('006')){
                        oppIdlist.add(evt.WhatId);
                    }else if(evt.WhatId != null && ((evt.WhatId).getSObjectType().getDescribe().getName()=='KCS_Fund_Product__c')){
                        prdtIdlist.add(evt.WhatId);
                    } else if(evt.WhoId != null && ((string)evt.WhoId).startswith('003')){
                        cntIdlist.add(evt.WhoId);
                    }
                } 
                if(objName == 'Account' && !accIdlist.IsEmpty()){
                    sObjectResultList =  getResultsOfRecords(accIdlist);
                }else if(objName == 'Opportunity' && !oppIdlist.IsEmpty()){
                    sObjectResultList =  getResultsOfRecords(oppIdlist);
                }else if(objName == 'Product' && !prdtIdlist.IsEmpty()){
                    sObjectResultList =  getResultsOfRecords(prdtIdlist);
                }else if(objName == 'Contact' && !cntIdlist.IsEmpty()){
                    sObjectResultList =  getResultsOfRecords(cntIdlist);
                    system.debug('Contact Called:'+attType+sObjectResultList);
                }
            }
        }
        Catch(Exception ex){
            KCSExceptionHandler.logException(ex,'KCSMeetingNotesLWCController','Apex Controller');
        }
        return  sObjectResultList; 
    }
    
    
    @AuraEnabled(cacheable=false)
    public static List<SObJectResult> getAttendeesAccount(String attList) {
        system.debug('attList:'+attList);
        List<Contact> cntList = new List<Contact>();
        List<String> emailList = new List<String>() ;
        Set<String> accIdList = new Set<String>();
        List<String> accIds = new List<String>();
        List<SObJectResult> sObjectResultList = new List<SObJectResult>();
        List<KCSOutlookEventWrapper.Attendee> reqAtt = new List<KCSOutlookEventWrapper.Attendee>();
        List<KCSOutlookEventWrapper.Attendee> optAtt = new List<KCSOutlookEventWrapper.Attendee>();
        try{
            if(attList != null){
                KCSOutlookEventWrapper evtWrpr = (KCSOutlookEventWrapper) JSON.deserialize(attList,KCSOutlookEventWrapper.class);
                reqAtt = evtWrpr.requiredAttendees;
                optAtt = evtWrpr.optionalAttendees;
                if(reqAtt != null){
                for(KCSOutlookEventWrapper.Attendee att:reqAtt){
                    emailList.add(att.email);
                }
                }
                if(optAtt != null){
                for(KCSOutlookEventWrapper.Attendee att:optAtt){
                    emailList.add(att.email);
                }
                }
            }
            if(!emailList.isEmpty()){
                cntList = [Select Id,AccountId From Contact Where Email IN: emailList];
                for(Contact cnt:cntList)
                {
                    accIdList.add(cnt.AccountId); 
                }
                if(!accIdList.isEmpty()){
                	accIds.addAll(accIdList);
                }
                sObjectResultList = getResultsOfRecords(accIds);
            }
        }
        catch(Exception ex){
            KCSExceptionHandler.logException(ex,'KCSMeetingNotesLWCController','Apex Controller');
        }
        return sObjectResultList;      
    }
    
    
    @AuraEnabled(cacheable=false)
    public static List<SObJectResult> getResultsOfRecords(List<Id> recordIdFromParent) {
        List<SObJectResult> sObjectResultList = new List<SObJectResult>();
        List<String> excludeCompany;
        String query;
        try{
            String sObjName = recordIdFromParent[0].getSObjectType().getDescribe().getName();
            if(sObjName == 'Opportunity')
                query = 'Select Id,Name,AccountId FROM Opportunity WHERE Id IN :recordIdFromParent';  
            if(sObjName == 'Account'){
                excludeCompany = new List<String>();
                excludeCompany = Label.KCS_Exclude_Company_For_Interaction.split(';');
                query = 'Select Id,Name FROM Account WHERE Id IN :recordIdFromParent and ID NOT IN: excludeCompany';
            }
            if(sObjName == 'Contact')
                query = 'Select Id,Name,Email,AccountId FROM Contact WHERE Id IN :recordIdFromParent';
            if(sObjName == 'KCS_Fund_Product__c')
                query = 'Select Id,Name FROM KCS_Fund_Product__c WHERE Id IN :recordIdFromParent';
            
            
            if(sObjName == 'Opportunity'){
                for(sObject so : Database.Query(query)) {
                    String fieldvalue = (String)so.get('Name');
                    Id fieldvalue2 = (String)so.get('AccountId');
                    sObjectResultList.add(new SObjectResult(fieldvalue,fieldvalue2, so.Id));
                }
                
            }else if(sObjName == 'Contact'){
                for(sObject so : Database.Query(query)) {
                    String fieldvalue = (String)so.get('Name');
                    String fieldvalue2 = (String)so.get('Email');
                    Id fieldvalue3 = (String)so.get('AccountId');
                    sObjectResultList.add(new SObjectResult(fieldvalue,fieldvalue2,fieldvalue3, so.Id));
                }
                
            }else{
                Map<string, sObject> sobjMap = new Map<string, sObject>();
					for (sObject so : Database.Query(query)) {
    					sobjMap.put(so.Id, so);
					}
                List<sObject> sortedRecords = new List<sObject>();
				for (string recId : recordIdFromParent) {
    				if (sobjMap.containsKey(recId)) {
        				sortedRecords.add(sobjMap.get(recId));
    				}
				}
                for(sObject so : sortedRecords) {
                    String fieldvalue = (String)so.get('Name');
                    sObjectResultList.add(new SObjectResult(fieldvalue, so.Id));
                }
                
            }
        }
        catch(Exception ex){
            throw ex;
        }
        
        return sObjectResultList;
    }
    
    @AuraEnabled
    public static List<Event> fetchActivityRecordId(string param) {
        // Retrieve data from Apex, for example
        return ([Select Id,WhatId, WhoId, Activity_Extension__c from Event Where id = :param]);
    }
    
    public class SObjectResult {
        @AuraEnabled
        public String recName;
        @AuraEnabled
        public Id recId;
        @AuraEnabled
        public String recEmail;
        @AuraEnabled
        public Id objId;
        
        public SObJectResult(String recNameTemp,String recEmailTemp,Id recIdTemp) {
            recName = recNameTemp;
            recId = recIdTemp;
            recEmail = recEmailTemp;
        }
        public SObJectResult(String recNameTemp,String recEmailTemp,Id objIdTemp,Id recIdTemp) {
            recName = recNameTemp;
            recEmail = recEmailTemp;
            recId = recIdTemp;
            objId = objIdTemp;
        }
        public SObJectResult(String recNameTemp,Id objIdTemp,Id recIdTemp) {
            recName = recNameTemp;
            recId = recIdTemp;
            objId = objIdTemp;
        }
        public SObJectResult(String recNameTemp,Id recIdTemp) {
            recName = recNameTemp;
            recId = recIdTemp;
        }
        public SObJectResult() {
            
        }
    }
    
    
   
    
    public static List<String> getActivityRelation(String actId)
    {	
        List<string> evtIdList = new List<string>();
        try{
            List<Event> evtlist = [Select Id,whoId, WhatId From Event Where Activity_Extension__c = :actId];
            if(!evtlist.isEmpty()){
                for(Event evt : evtlist)
                {
                    
                    evtIdList.add((evt.whoId !=null)?evt.whoId:evt.whatId);
                }
            }
        }
        catch(Exception ex){
            throw ex;
        }
        return evtIdList;
    }
    @AuraEnabled(cacheable=false)
    public static List<Opportunity> getOpenOpportunities(String recordId) {
        List<String> accIdlist = new List<String>();
        List<Opportunity> opptylist = new List<Opportunity>();
        try{
            List<Event> evtlist =  [select id, WhatId,WhoId From Event Where Activity_Extension__c = :recordId];
            for(Event evt :evtlist)
            {
                if(evt.WhatId != null && ((string)evt.WhatId).startswith('001')){
                    accIdlist.add(evt.WhatId);
                }
            }
            opptylist = [
                SELECT Id, Name, Amount,KCS_Product_Confidence__c,KCS_RM_Confidence__c, KCS_Low_Opportunity_Amount_Est__c,KCS_High_Opportunity_Amount_Est__c,StageName,KCS_Product_Close_Date_Name__r.Name,KCS_Sales_Close_Date_Name__r.Name
                FROM Opportunity
                WHERE AccountId IN :accIdlist and RecordType.DeveloperName = 'KCS_Investor' and isClosed = false
            ];
        }
        catch(Exception ex){
            KCSExceptionHandler.logException(ex,'KCSMeetingNotesLWCController','Apex Controller');
        }
        return opptylist;
    }
    @AuraEnabled //added for ks1-1298
    public static void updateOpportunities(List<Opportunity> opposforUpdate) {
        try{
            update opposforUpdate; 
        }
        catch(Exception ex){
            KCSExceptionHandler.logException(ex,'KCSMeetingNotesLWCController','Apex Controller');
        }
        
    }
    
    @AuraEnabled(cacheable=false)
    public static String hanndleSave(List<opportunity> opptyList) {
        
        Integer count = 0;
        String msg;
        try{
            if(!opptyList.isEmpty()){
                Database.SaveResult[] srList = Database.update(opptyList,false);
                for (Database.SaveResult sr : srList) {
                    if (sr.isSuccess()) {
                        count++; 
                    }
                    
                }
                if(opptyList.size() == count){
                    msg = 'Success';
                }else if(count == 0){
                    msg = 'Failed';
                }else{
                    msg = 'Partial Success';
                } 
            }
        }
        catch(Exception ex){
            KCSExceptionHandler.logException(ex,'KCSMeetingNotesLWCController','Apex Controller');
        }
        return msg;
    }
    
     // Method to generate the HTML content dynamically for Email
    public static String generateOpportunityList(Map<string,string> oppMap) {
        String htmlOutput = '<h4>Pipelines Discussed:</h4>';
        htmlOutput += '<ul>';
        if(oppMap != null){
            for (String oppId : oppMap.Keyset()) {
                String recordUrl = URL.getOrgDomainUrl().toExternalForm()+'/'+oppId;
                htmlOutput += '<li><a href="' + recordUrl + '" target="_blank">' + oppMap.get(oppId) + '</a></li>';
            }
        }
        htmlOutput += '</ul>';
        return htmlOutput;
    }
    
    // START : KS1-3026 Changes
    /**
     * @description     Method to identify and fetch the User Details based on the email address
     * @param emailAddress 
     * @return  `string`
     */
    @AuraEnabled
    public static string identifyAndFetchUserDetails(String emailAddress){
        String userIdToBeConsidered='';
        String defaultUserId = userIdToBeConsidered = UserInfo.getUserId();
        Boolean hasToConsiderDefaultUser = true;
        try {
            List<Contact> conList = [SELECT Id, Name, RecordType.DeveloperName, RecordType.Name, Email FROM Contact WHERE Email = :emailAddress OR Portal_Email__c =: emailAddress WITH SECURITY_ENFORCED];
            List<User> userList = [SELECT Id, Name, Email FROM User WHERE Email = :emailAddress LIMIT 1];
            if(conList != null && !conList.isEmpty()){
                String recordTypeName = conList[0].RecordType.DeveloperName;
                if(recordTypeName == 'Internal_Contact' && userList != null && !userList.isEmpty()){
                    userIdToBeConsidered = userList[0].Id; 
                    hasToConsiderDefaultUser = false;
                }
            }
            if(hasToConsiderDefaultUser) {
                userIdToBeConsidered = defaultUserId;
            }
        } catch (Exception ex) {
            KCSExceptionHandler.logException(ex,'KCSMeetingNotesLWCController','Apex Controller');
        }
        return userIdToBeConsidered;
    }
    // END : KS1-3026 Changes
}