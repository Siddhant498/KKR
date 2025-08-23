public without sharing class RIO_CstIntakeFormController {
    
    Private static Group intakeFormQueueId = [Select id FROM Group WHERE Type='Queue' AND DeveloperName='IntakeFormQueue' LIMIT 1];
    public static User loggedInUser;
    static {
        loggedInUser = loggedInUser != null ? loggedInUser :
        [Select id,Name,Email,contactid from user where id =: UserInfo.getUserId() LIMIT 1];
            }
    
    @AuraEnabled(cacheable=true) 
    public static User fetchLoggedInUser(){
        return loggedInUser;
    }
    
    @AuraEnabled(cacheable=true)
    public static Boolean hasEditPermissions() {
        boolean HasEdit = true;
        try{
            String labelUser = System.Label.IntakeFormUserPermissionSets;
            String labelAdmin = System.Label.IntakeFormAdminPermissionSet;
            Set<String> allowedPermissionUserSets = new Set<String>(labelUser.split(';'));
            Set<String> allowedPermissionAdminSets = new Set<String>(labelAdmin.split(';'));
            
            boolean isUser = false;
            boolean isAdmin = false;
            for (PermissionSetAssignment psa : [SELECT PermissionSet.Name FROM PermissionSetAssignment WHERE AssigneeId = :UserInfo.getUserId()]) {
                if (allowedPermissionUserSets.contains(psa.PermissionSet.Name)) {
                    isUser = true; 
                }
                if (allowedPermissionAdminSets.contains(psa.PermissionSet.Name)) {
                    isAdmin = true; 
                }
            }
            //boolean HasEdit = true;
            if(isAdmin == true){
                HasEdit =  true;
            }
            if(isAdmin == false && isUser == true){
                HasEdit = false;
            }
            if(isUser == false && isAdmin == false){
                HasEdit = false;
            }
        }catch (Exception ex){
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_CstIntakeFormController',ex,'Error_Log','RIO','Method Name-hasEditPermissions','Apex Controller');
        }
        return HasEdit;
    }
    @AuraEnabled
    public static list<Admin_Console__c> getAdminConsoleList(string department){
        List<Admin_Console__c> AdminConsoleList = new List<Admin_Console__c>();
        try{
            
            AdminConsoleList =  [Select Id,Active__c,Department__c,DocumentType_Name__c,Document_SubType_Name__c,
                                 Rio_Mailing_Template_s__c,Mailing_Information_Section__c,Rio_Mailing_Template_Name__c,
                                 Due_Date__c, Meeting_Date__c, Effective_Date__c, Subject_Line__c,Title__c,
                                 Contact_Details__c,
                                 Report_Date__c,
                                 Period_Date__c,
                                 Product_Name__c,
                                 Free_Text__c,
                                 PortCo_Name__c,
                                 Deal_Name__c,
                                 Opt_Out_Language__c,
                                 Private_Footnote__c,
                                 Regulatory_Disclosure__c,
                                 Amount_Called__c,
                                 Amount_Received__c,
                                 Amount_Under_Over_funded__c,
                                 Commitment_Currency__c,
                                 Bank__c,
                                 Last_4_Account__c,Request_Type__c,Level__c
                                 from Admin_Console__c 
                                ];
            system.debug('Admin Console List '+AdminConsoleList);
        }catch (Exception ex) {
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_CstIntakeFormController',ex,'Error_Log','RIO','Method Name-getAdminConsoleList','Apex Controller');
        }                                                    
        return AdminConsoleList;
    }
    @AuraEnabled
    public static List<Case> insertCase(String customWrapper,string caseId, List<String> fileDataList, Boolean saveSubmit){
        List<Case> lstOfCases = new List<Case>();
        Id newCaseId;
        try{
            CustomCaseWrapper caseWrapper = (CustomCaseWrapper)JSON.deserialize(customWrapper,CustomCaseWrapper.class);
            List<Contact> lstOfContacts = new List<Contact>();
            for(Contact contactObj:[SELECT Id,Email From Contact Where Email =: caseWrapper.email limit 1]){
                lstOfContacts.add(contactObj);
            }
            Case caseObj = new Case();
            if(caseId != ''){
                caseObj.Id = caseId;
            }
            caseObj.Requested_For__c = caseWrapper.requestedFor;
            if(!lstOfContacts.isEmpty()){
                caseObj.contactId = lstOfContacts[0].Id;
            }
            caseObj.Department__c = caseWrapper.department;
            caseObj.Email__c = caseWrapper.email;
            caseObj.Status__c = caseWrapper.status;
            caseObj.Document_Type__c = caseWrapper.documentType;
            caseObj.Document_SubType__c = caseWrapper.documentSubType;
            caseObj.Posting_Mailing_Type__c = caseWrapper.postalType;
            caseObj.Attachment_File_Link_Pathway__c = caseWrapper.attachmentFile;
            caseObj.Mailing_Template__c = caseWrapper.mailingTemplate;
            caseObj.Due_Date__c = caseWrapper.dueDate;
            caseObj.Subject_Line__c = caseWrapper.subjectLine;
            caseObj.Meeting_Date__c = caseWrapper.meetingDate;
            caseObj.Effective_Date__c = caseWrapper.effeciveDate;
            caseObj.Title__c = caseWrapper.title;
            caseObj.Contact_Details__c = caseWrapper.contactDetails;
            caseObj.Request_Name__c = caseWrapper.requestName;
            caseObj.Request_Due_Date__c = caseWrapper.requestDueDate;
            caseObj.Priority_Level__c = caseWrapper.priorityLevel;
            caseObj.Level__c = caseWrapper.level;
            caseObj.Request_Type__c  = caseWrapper.requestType;
            caseObj.Cut_Ups__c   = caseWrapper.cutUps == 'Yes'? True : False;
            caseObj.Comments__c = caseWrapper.commentsfield;
            caseObj.RecordtypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Intake_Form').getRecordTypeId();
            caseObj.Report_date__c = caseWrapper.reportDate;
            caseObj.Period_Date__c = caseWrapper.periodDate;
            caseObj.Product_Name__c = caseWrapper.productName;
            caseObj.Amount_Called__c = caseWrapper.amountCalled;
            caseObj.Amount_Received__c = caseWrapper.amountReceived;
            caseObj.Commitment_Currency__c = caseWrapper.commitmentCurrency;
            caseObj.Last_4_Account__c = caseWrapper.last4Account;
            caseObj.Free_Text__c = caseWrapper.freeText;
            caseObj.PortCo_Name__c = caseWrapper.portCoName;
            caseObj.Deal_Name__c = caseWrapper.dealName;
            caseObj.Amount_Under_Over_funded__c = caseWrapper.amountUnderFunded;
            caseObj.Bank__c = caseWrapper.bank;
            caseObj.Batch_URLs__c = caseWrapper.batchURLs;
            caseObj.Posted_Date_Time__c = caseWrapper.postedDate;
            caseObj.Batch_IDs__c = caseWrapper.batchIds;
            caseObj.Campaign_URL__c = caseWrapper.campaignUrl;
            caseObj.Mailed_Date_Time__c = caseWrapper.mailedDateTime;
            caseObj.Portal_Type__c = ((saveSubmit == true && caseWrapper.portalType == null) || 
                                      (caseObj.Status__c != 'Draft' && caseObj.Status__c != 'Discard (Draft)' && caseWrapper.portalType == null)) 
                ? 'KKR LP Portal' : caseWrapper.portalType;
            caseObj.RIO_Funds__c = caseWrapper.funds;
            caseObj.RIO_Investors__c = caseWrapper.investors;
            //caseObj.OwnerId = caseObj.Status__c == 'Draft' ? loggedInUser.id : 
            //(saveSubmit == true) ? intakeFormQueueId.Id : //User clicked on Save&Submit button
            // intakeFormQueueId.Id;
            caseObj.OwnerId = (caseObj.Status__c == 'Draft' || caseObj.Status__c == 'Discard (Draft)') ? loggedInUser.id : intakeFormQueueId.Id;
            caseObj.Private_Footnote__c = (caseWrapper.privateFootNote != null && caseWrapper.privateFootNote == 'Yes') ? true : false;
            caseObj.Opt_Out_Language__c = (caseWrapper.optOutLanguage != null && caseWrapper.optOutLanguage == 'Yes') ? true : false;
            caseObj.Regulatory_Disclosure__c = (caseWrapper.regulatoryDisclosure != null && caseWrapper.regulatoryDisclosure == 'Yes') ? true : false;
            lstOfCases.add(caseObj);
            caseObj.Additional_Watchers__c = populateWatcherNamesOnCase(caseWrapper.watcherIds);
            caseObj.Distributors__c = populateDistributorNamesOnCase(caseWrapper.distributionIds); 
            caseObj.DPT_Processing_Assignee__c = caseWrapper.dptProcessingAssignee;
            caseObj.RIO_Processing_Assignee__c = caseWrapper.rioProcessingAssignee;
            
            String caseInsertStatusValue; 
            if(caseObj.Status__c != 'Draft' && caseObj.Status__c != 'Cancelled' && caseObj.Status__c != 'Discard (Draft)'){
                if(caseObj.Request_Type__c == 'Posting Only'){
                    caseObj.Posting_Status__c = (caseObj.Status__c == 'Document Posted - Closed') ? 'Complete' : 'Incomplete';
                    
                }
                else if(caseObj.Request_Type__c == 'Mailing Only'){
                    caseObj.Mailing_Status__c = (caseObj.Status__c == 'Mailing Sent - Closed') ? 'Complete' : 'Incomplete';
                } 
                else {
                    if(caseObj.Status__c == 'Document Posted - Open' || caseObj.Status__c == 'Document Posted - On Hold'){
                        caseObj.Posting_Status__c = 'Incomplete';
                        caseObj.Mailing_Status__c = 'Incomplete';
                    }
                    if(caseObj.Status__c == 'Document Posted - Closed' || caseObj.Status__c == 'Mailing Sent - Open' 
                       || caseObj.Status__c == 'Mailing Sent - Hold' || caseObj.Status__c == 'Mailing Sent - Closed'  ){
                           caseObj.Posting_Status__c = 'Complete';
                           caseObj.Mailing_Status__c = (caseObj.Status__c == 'Mailing Sent - Open' || caseObj.Status__c == 'Mailing Sent - Hold' || caseObj.Status__c == 'Document Posted - Closed') ? 'Incomplete' : 'Complete';
                       }
                }
            }
            
            if(caseId != '') {
                toDeleteExitingRecords(caseId);
                toCreateDistributorsRecords(caseId,caseWrapper.distributionIds);
                toCreateWatchersRecords(caseId,caseWrapper.watcherIds);
                caseObj.Status = (caseObj.Status__c == 'Discard (Draft)' || caseObj.Status__c == 'Cancelled' ) || 
                    (caseObj.Request_Type__c == 'Posting Only' && caseObj.Status__c == 'Document Posted - Closed') || 
                    ((caseObj.Request_Type__c == 'Mailing Only' || caseObj.Request_Type__c == 'Posting + Mailing') && caseObj.Status__c == 'Mailing Sent - Closed')
                    ? 'Closed' : caseObj.Status;  //Making standard field status to 'Closed' if Status__c is closed
                database.update(caseObj, false);
                if(caseObj.Request_Type__c == 'Posting + Mailing' && caseObj.Status__c == 'Document Posted - Closed'){
                    caseObj.Status__c = 'Mailing Sent - Open';
                    database.update(caseObj, false);
                }
                if(fileDataList!=null && !fileDataList.isEmpty()) {
                    updateIntakeFormFileRecords(caseObj.Id, fileDataList);
                }
            }
            else {    
                caseInsertStatusValue = caseObj.Status__c; // while doing Save and Submit changing the status to trigger flow
                //caseObj.Status__c = 'Document Posted - On Hold'; // while doing Save and Submit changing the status to trigger flow
                caseObj.Status__c = 'Draft';//
                caseObj.Status = 'In Progress'; //Making standard status to In Progress while inserting the record.
                Database.SaveResult sr = Database.insert(caseObj, false);
                if(sr.isSuccess()) {
                    newCaseId = sr.getId();
                    if(caseObj.Status__c == 'Draft' || caseObj.Status__c =='Document Posted - Open' || caseObj.Status__c == 'Mailing Sent - Open'){
                        if(fileDataList!=null && !fileDataList.isEmpty()) {
                            updateIntakeFormFileRecords(newCaseId, fileDataList);
                        }
                    }
                }
            }
            if(newCaseId != null && (caseWrapper.watcherIds != null || caseWrapper.distributionIds != null)){ 
                toCreateDistributorsRecords(newCaseId,caseWrapper.distributionIds);
                toCreateWatchersRecords(newCaseId,caseWrapper.watcherIds);
                Case objCaseToBeUpdate = new Case( Id = newCaseId,Status__c = caseInsertStatusValue  ); // // while doing Save and Submit changing the status to trigger flow
                update objCaseToBeUpdate; // To initate flow
            }
            
            lstOfCases = [SELECT Id, Subject, Requested_For__c, Department__c, Email__c, Status__c, Document_Type__c, Document_SubType__c, Posting_Mailing_Type__c, Attachment_File_Link_Pathway__c, Mailing_Template__c, Due_Date__c, Subject_Line__c, 
                          Meeting_Date__c, Effective_Date__c, Title__c, Contact_Details__c, Request_Name__c, Request_Due_Date__c, Priority_Level__c, Level__c, 
                          Request_Type__c, Cut_Ups__c, Comments__c, RecordtypeId, Report_date__c, Period_Date__c, Product_Name__c, Amount_Called__c, Amount_Received__c, Commitment_Currency__c, Last_4_Account__c,Free_Text__c, 
                          PortCo_Name__c, Deal_Name__c, Amount_Under_Over_funded__c, Bank__c, 
                          Batch_URLs__c, 
                          Posted_Date_Time__c, Batch_IDs__c, Campaign_URL__c,
                          Mailed_Date_Time__c, Portal_Type__c
                          ,Regulatory_Disclosure__c, Private_Footnote__c, Opt_Out_Language__c,Additional_Watchers__c,Distributors__c,RIO_Funds__c,RIO_Investors__c,Owner.Name,OwnerId,CaseNumber
                          FROM Case WHERE Id =: caseObj.Id LIMIT 1];
        }catch(Exception e){
            System.debug('e===================>'+e.getMessage()+'test====>'+e.getLinenumber());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_CstIntakeFormController',e,'Error_Log','RIO','Method Name-insertCase','Apex Controller');
        }
        return lstOfCases;
    }
    
    @AuraEnabled
    public static Intake_Form_Data__c saveComments(Id caseId, String comm,string formId) {
        System.debug('@@@1'+comm+' caseId '+caseId);
        Intake_Form_Data__c formDataRecord = new Intake_Form_Data__c();
        if(String.isNotBlank(comm)) {
            Intake_Form_Data__c formData = new Intake_Form_Data__c();
            formData.Comments__c = comm;
            formData.Inquiry__c = caseId;
            if(formId != '' && formId != null){
                formData.Id = formId;
            }
            try{
               System.debug('@@@2'+formData);
                Database.UpsertResult sr = Database.upsert(formData, false);
            
                //Start: Added as part of case comments notification to users
                Case objCase = [Select Id,IsCaseCommentsProvided__c FROM Case WHERE ID =:caseId ];           
                if(objCase != null) {
                    
                    objCase.Comments__c = comm;
                    if(objCase.IsCaseCommentsProvided__c == true){
                        objCase.IsCaseCommentsProvided__c = false;
                    }else if(objCase.IsCaseCommentsProvided__c == false){
                        objCase.IsCaseCommentsProvided__c = true; 
                    }
                    //update objCase;
                }
                // End:
                if (sr.isSuccess()) {                  
                   formDataRecord = [SELECT Id, Comments__c, Inquiry__c, CreatedDate, 
                                            CreatedBy.Name, CreatedBy.SmallPhotoUrl
                                        FROM Intake_Form_Data__c 
                                        WHERE Id = :sr.getId() ];
                } 
            }catch(Exception e){
             System.debug('@@@Error' + e.getMessage()+'line@@@'+e.getLineNumber());
             //   KKRLogger KKL=New KKRLogger();
               // KKL.log('RIO_CstIntakeFormController',e,'Error_Log','RIO','Method Name-addComments','Apex Controller');
            }
        }
        return formDataRecord;
    }
    
    @AuraEnabled
    public static List<Intake_Form_Data__c> addComments(Id caseId) {
        List<Intake_Form_Data__c>  formDataList = new list <Intake_Form_Data__c>();
        try{           
            formDataList= [Select Id, Comments__c, Inquiry__c, CreatedDate,
                           CreatedBy.Name, CreatedBy.SmallPhotoUrl,(select Id,isDeleted__c from Intake_form_files__r where isDeleted__c = false)
                           FROM Intake_Form_Data__c
                           where Inquiry__c =: caseId order By CreatedDate DESC];
            
            
        }catch(Exception e){
            System.debug('@@@Error' + e.getMessage()+'line@@@'+e.getLineNumber());
            //throw new AuraHandledException(e.getMessage());
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_CstIntakeFormController',e,'Error_Log','RIO','Method Name-addComments','Apex Controller');
        }
        if(!formDataList.isEmpty()) {
            return formDataList;
        }
        else {
            return null; 
        }
    }
    
    @AuraEnabled
    //public static List<Intake_form_files__c> getUploadedFileData(List<String> documentIds){
    public static List<Intake_form_files__c> getUploadedFileData(id caseId,string FormId){
        System.debug('---! Case Id : '+caseId);
        System.debug('---! FormId : '+formId);
        List<Intake_form_files__c> fileList = new List<Intake_form_files__c>();
        try{
            if(!String.isBlank(caseId)) {
                //if(documentIds != null && !documentIds.isEmpty()){
                if(FormId != ''){
                    fileList = [Select Id, File_Name__c, File_URL__c, Document_Id__c, File_Type__c,CreatedDate from Intake_form_files__c Where Inquiry__c =:caseId //Document_Id__c =:documentIds //
                            and File_Upload_Status__c = 'Success' and Intake_Form_Data__c =: FormId and isDeleted__c = false];
                }
               else{
                fileList = [Select Id, File_Name__c, File_URL__c, Document_Id__c, File_Type__c,CreatedDate from Intake_form_files__c Where Inquiry__c =:caseId //Document_Id__c =:documentIds //
                            and File_Upload_Status__c = 'Success' and Intake_Form_Data__c =: null and isDeleted__c = false ];  
                }
            }
        }catch(Exception e){
            KKRLogger.LogWrapper logWrpr = new KKRLogger.LogWrapper('RIO_CstIntakeFormController', KKRLogger.Level.Info, 'Intake form file', e, 'Error_Log', 'RIO', 'Method Name-getUploadedFileData','Apex Controller', null, null, null,null);
            KKRLogger.logWrapperList.add(logWrpr);
        }
        System.debug('@@@FilesList'+fileList);
        KKRLogger.processLogWrapperList();
        return fileList;
    }
    
    @AuraEnabled
    public static List<Intake_form_files__c> getDownloadFileData(string caseId,string documentId,string formId){
        List<Intake_form_files__c> fileList = new List<Intake_form_files__c>();
        try{
            if(!String.isBlank(caseId) || !String.isBlank(documentId) ) {
                fileList = [Select Id, File_Name__c, File_URL__c, Document_Id__c, File_Type__c,File_Upload_Status__c, CreatedDate from Intake_form_files__c 
                            Where  Document_Id__c =:documentId ]; //Document_Id__c =:documentId ]; //Inquiry__c =:caseId and
                List<String> fileNames = new List<String>();
                for(Intake_form_files__c iff : fileList) {
                    fileNames.add(iff.Id+'/'+iff.File_Name__c+'.'+iff.File_Type__c);
                }
                try{
                    System.debug('@@@fileNames'+fileNames);
                    if(!fileNames.isEmpty()){
                        Map<String,Object> ss1 = RIO_fileUploadAPI.getDownloadURL(fileNames);
                        Map<Id, String> intakeRecMap = RIO_fileUploadAPI.updateURLinFileUploadObj(ss1);  
                    }
                }catch(Exception e){
                    KKRLogger.LogWrapper logWrpr = new KKRLogger.LogWrapper('RIO_CstIntakeFormController', KKRLogger.Level.ERROR, 'Intake form file', e, 'Error_Log', 'RIO', 'Method Name-getUploadedFileData','Apex Controller', caseId, null, null,null);
                    KKRLogger.logWrapperList.add(logWrpr);
                }

                if(!String.isBlank(caseId)){
                    fileList = [Select Id, File_Name__c, File_URL__c, Document_Id__c, File_Type__c from Intake_form_files__c Where Inquiry__c =:caseId and Intake_Form_Data__c =: formId AND File_Upload_Status__c != 'Failed'];
                }                
                else if(!String.isBlank(documentId)){
                    fileList = [Select Id, File_Name__c, File_URL__c, Document_Id__c, File_Type__c from Intake_form_files__c Where Document_Id__c =:documentId and File_Upload_Status__c != 'Failed'];
                }
                System.debug('@@@FilesD'+fileList +caseId);
            }
        }catch(Exception e){
            KKRLogger.LogWrapper logWrpr = new KKRLogger.LogWrapper('RIO_CstIntakeFormController', KKRLogger.Level.Info, 'Intake form file', e, 'Error_Log', 'RIO', 'Method Name-getUploadedFileData','Apex Controller', caseId, null, null,null);
            KKRLogger.logWrapperList.add(logWrpr);
        }
        
        System.debug('@@@FilesList'+fileList);
        KKRLogger.processLogWrapperList();
        return fileList;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<sObject> fetchLookUpData(String searchKey, String objectApiName){
        List<sObject> lstOfSobjects = new List<sObject>();
        Id internalRecordTypeId =Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Internal_Contact').getRecordTypeId();
        try{
            if(String.isBlank(searchKey)){
                return lstOfSobjects;
            }else{
                String key ='%'+searchKey + '%';
                 String emailKey ='%'+'@kkr.com';
                String emailKey1 ='%'+'.kkr.com';
                String query = 'SELECT Id,Name,FirstName,LastName,RecordTypeId,Email from ';            
                // String query = 'SELECT Id,Name,FirstName,LastName,RecordTypeId,Email from '+ objectApiName + ' Where Name like :key AND RecordTypeId =: internalRecordTypeId order by Name Limit 5';
                query = query+ objectApiName + ' Where Name like :key AND (Email LIKE :emailKey OR Email LIKE :emailKey1) AND RecordTypeId =: internalRecordTypeId order by Name Limit 5';
                
                lstOfSobjects = Database.query(query);
            }
        }catch(Exception e){
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_CstIntakeFormController',e,'Error_Log','RIO','Method Name-fetchLookUpData','Apex Controller');
        }
        return lstOfSobjects;
    }
    
    
    @AuraEnabled(cacheable=true)
    public static List<sObject> fetchAdditionalWatchers(String searchKey, String objectApiName){
        List<sObject> lstOfSobjects = new List<sObject>();
        try{
            if(String.isBlank(searchKey)){
                return lstOfSobjects;
            }else{
                String key ='%'+searchKey + '%';
                String query = 'SELECT Id,Name from ';
                if( objectApiName == 'Additional_Watchers__c'){
                    query = 'SELECT Id,Name,Email__c from ';
                }
                query = query + objectApiName + ' Where Name like :key order by Name Limit 5';
                lstOfSobjects = Database.query(query);
                /*String query = 'SELECT Id,Name from '+ objectApiName + ' Where Name like :key order by Name Limit 5';
lstOfSobjects = Database.query(query);*/
            }
        }catch(Exception e){
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_CstIntakeFormController',e,'Error_Log','RIO','Method Name-fetchAdditionalWatchers','Apex Controller');
        }
        return lstOfSobjects;
    }
    
    @AuraEnabled(cacheable=true)
    public static Contact fetchLoggedInUserContactDetails(string contactName){
        Id internalRecordTypeId =Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Internal_Contact').getRecordTypeId();
        try{
            if(String.isBlank(contactName)){   
                // User loggedInUser = [Select id,Name,Email,contactid FROM user WHERE Id =: UserInfo.getUserId() limit 1];
                return [Select id,Department,Name,Email from Contact WHERE Email  =:loggedInUser.Email LIMIT 1];
            }else {
                return [Select id,Department,Name,Email from Contact WHERE Name =:contactName and RecordTypeId =: internalRecordTypeId LIMIT 1 ];
            } 
        }catch(Exception e){
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_CstIntakeFormController',e,'Error_Log','RIO','Method Name-fetchLoggedInUserContactDetails','Apex Controller');
            return null;
        }    
        
    }
    
    @AuraEnabled(cacheable=true)
    public static list<contact> getContactList(string searchRequestor){
        Id internalRecordTypeId =Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Internal_Contact').getRecordTypeId();
        list<contact> contactList = new list<contact>();
        try{
            string search = '%' + searchRequestor + '%';
            if(searchRequestor != ''){
                contactList = [SELECT Id, Name FROM contact WHERE Name LIKE: search and RecordTypeId =: internalRecordTypeId limit 500];
            }    
        }catch(Exception e){
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_CstIntakeFormController',e,'Error_Log','RIO','Method Name-getContactList','Apex Controller');
        } 
        return contactList;
    }
    @AuraEnabled(cacheable=true)
    public static Boolean fetchLoggedInUserQueue(){
        try{
            
            Id userId = UserInfo.getUserId();
            //List<Group> queues = [Select id FROM Group WHERE Type='Queue' AND DeveloperName='IntakeFormQueue' LIMIT 1];
            if(intakeFormQueueId != NULL){
                // List<GroupMember> queueMembers = [SELECT Id from GroupMember WHERE UserOrGroupId =:userId AND GroupId =:intakeFormQueueId.Id limit 1];
                List<GroupMember> queueMembers =[select id,UserOrGroupId,Groupid,Group.Name,Group.DeveloperName from GroupMember Where 
                                                 Group.DeveloperName='IntakeformPortalfield' and UserOrGroupId =:userId];
                return !queueMembers.isEmpty();
            }
            return false;
        }catch(Exception e){
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_CstIntakeFormController',e,'Error_Log','RIO','Method Name-fetchLoggedInUserQueue','Apex Controller');
        } 
        return false;
    }
    
     @AuraEnabled(cacheable=true)
    public static String getCaseDetails(String recordId) {
        try{
            if(String.isBlank(recordId)) {
                return null;
            }
            Case caseObj = [SELECT Id,CaseNumber, Subject, Requested_For__c, Department__c, Email__c, Status__c, Document_Type__c, Document_SubType__c, Posting_Mailing_Type__c, Attachment_File_Link_Pathway__c, Mailing_Template__c, Due_Date__c, Subject_Line__c,
                            Meeting_Date__c, Effective_Date__c, Title__c, Contact_Details__c, Request_Name__c, Request_Due_Date__c, Priority_Level__c, Level__c, Request_Type__c, Cut_Ups__c, Comments__c, RecordtypeId, Report_date__c, Period_Date__c,
                            Product_Name__c, Amount_Called__c, Amount_Received__c, Commitment_Currency__c, Last_4_Account__c,Free_Text__c,
                            PortCo_Name__c, Deal_Name__c, Amount_Under_Over_funded__c, Bank__c,
                            Batch_URLs__c,
                            Posted_Date_Time__c, Batch_IDs__c, Campaign_URL__c,
                            Mailed_Date_Time__c, Portal_Type__c
                            ,Regulatory_Disclosure__c, Private_Footnote__c, Opt_Out_Language__c,Additional_Watchers__c,Distributors__c,RIO_Funds__c,RIO_Investors__c,Owner.Name,OwnerId,DPT_Processing_Assignee__c,RIO_Processing_Assignee__c,Case_Number_frm__c
                            FROM Case WHERE Id =: recordId LIMIT 1];
            try{
                CustomCaseWrapper caseWrapper = new CustomCaseWrapper(caseObj);
                String jsonWrapper = JSON.serialize(caseWrapper);
                return jsonWrapper;
            }catch(Exception e){
                KKRLogger KKL=New KKRLogger();

                KKL.log('RIO_CstIntakeFormController',e,'Error_Log','RIO','Method Name-getCaseDetails','Apex Controller');
            } 
            return null;
        }catch(Exception e){
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_CstIntakeFormController',e,'Error_Log','RIO','Method Name-getCaseDetails','Apex Controller');
        } 
        return null;
    }
    
    private static string populateWatcherNamesOnCase(List<Id> listOfContactIds){ 
        String watchersName = '';
        for(Contact watcher : [SELECT Name FROM CONTACT WHERE ID IN: listOfContactIds]){
            watchersName = watchersName + watcher.Name + ',';
        }        
        return watchersName.removeEnd(',');
    }
    private static string populateDistributorNamesOnCase(List<Id> listOfDistributors){ 
        String distributorsName = '';
        for(Additional_Watchers__c distributor : [SELECT Name FROM Additional_Watchers__c WHERE ID IN: listOfDistributors]){
            distributorsName = distributorsName + distributor.Name + ',';
        }        
        return distributorsName.removeEnd(',');
    }
    private static void toCreateWatchersRecords( Id caseId,List<Id> watcherIds){
        
        if(watcherIds != null && caseId != null){
            List<Inquiry_Watchers__c> lstOfInqWatchers = new List<Inquiry_Watchers__c>();
            for(Id watcherId : watcherIds){
                Inquiry_Watchers__c inqWatcher = new Inquiry_Watchers__c();
                inqWatcher.Contact__c = watcherId;
                inqWatcher.Inquiry__c = caseId;
                lstOfInqWatchers.add(inqWatcher);
            }
            try{
                if(!lstOfInqWatchers.isEmpty()){
                    Database.SaveResult[] srList = Database.insert(lstOfInqWatchers,false);
                }
            }catch(Exception e){
                KKRLogger KKL=New KKRLogger();
                KKL.log('RIO_CstIntakeFormController',e,'Error_Log','RIO','Method Name-toCreateWatchersRecords','Apex Controller');
            } 
        }
    }
    private static void toCreateDistributorsRecords(Id caseId,List<Id> distributionIds){
        if(distributionIds != null && caseId != null){
            List<Inquiry_Distributors__c> lstOfInqDistributors = new List<Inquiry_Distributors__c>();
            for(Id distributionId : distributionIds){
                Inquiry_Distributors__c inqDistributor = new Inquiry_Distributors__c();
                inqDistributor.Additional_Watchers__c = distributionId;
                inqDistributor.Inquiry__c = caseId;
                lstOfInqDistributors.add(inqDistributor);
            }
            try{
                if(!lstOfInqDistributors.isEmpty()){
                    Database.SaveResult[] srList = Database.insert(lstOfInqDistributors,false);
                }
            }catch(Exception e){
                KKRLogger KKL=New KKRLogger();
                KKL.log('RIO_CstIntakeFormController',e,'Error_Log','RIO','Method Name-toCreateDistributorsRecords','Apex Controller');
            } 
        }        
    }
    private static void toDeleteExitingRecords(Id caseId){
        if( caseId != null ){
            List<Inquiry_Distributors__c> lstOfInqDistributors = [SELECT id FROM Inquiry_Distributors__c WHERE Inquiry__c =:caseId  ];               
            if(!lstOfInqDistributors.isEmpty()){
                Delete lstOfInqDistributors;
            }
            List<Inquiry_Watchers__c> lstOfInqWatchers = [SELECT id FROM Inquiry_Watchers__c WHERE Inquiry__c =:caseId  ]; 
            if(!lstOfInqWatchers.isEmpty()){
                Delete lstOfInqWatchers;
            }
        }        
    }
    
    @AuraEnabled 
    public static Map<String,Object> toGetFileURLs(List<String> documentIds) {
        Map<String, Object> localMapFileURL = new Map<String, Object>();
        Map<String, String> mapDocIdFilePath = new Map<String, String>();
        List<String> fileNames = new List<String>();
        List<Intake_form_files__c> fileList = [Select Id, File_Name__c, File_Type__c, Document_Id__c, Content_Version_Id__c, Inquiry__c from Intake_form_files__c Where Document_Id__c IN :documentIds ];//Inquiry__c =:caseId];
        system.debug('fileList@@@1 '+fileList);
        for(Intake_form_files__c iff : fileList) {
            fileNames.add(iff.Id+'/'+iff.File_Name__c+'.'+iff.File_Type__c);
            mapDocIdFilePath.put(iff.Id+'/'+iff.File_Name__c+'.'+iff.File_Type__c, iff.Document_Id__c);
        }
        if(fileNames != null && !fileNames.isEmpty()){
            Map<String, Object> mapFileURL = RIO_AWSFileUploadAPI.toGetFileURL(fileNames);
            if(mapFileURL != null && !mapFileURL.isEmpty()){
                for(String keyString : mapFileURL.keySet()) {
                    localMapFileURL.put(mapDocIdFilePath.get(keyString), mapFileURL.get(keyString));
                }
            }
        }
        KKRLogger.processLogWrapperList();
        system.debug('localMapFileURL '+localMapFileURL);
        return localMapFileURL;
    }
    
    public static void updateIntakeFormFileRecords(String caseId,List<String> documentIds) {
        List<Intake_form_files__c> filesToUpdate = new List<Intake_form_files__c>();
        List<Intake_form_files__c> intakeFormFiles =  [Select Id, File_Name__c,S3_File_Name__c, Document_Id__c, Content_Version_Id__c, Inquiry__c
                                                       FROM Intake_form_files__c 
                                                       WHERE Document_Id__c in:documentIds ];
        for(Intake_form_files__c file:intakeFormFiles ) {
            if(caseId != ''){
                file.Inquiry__c = caseId;
                filesToUpdate.add(file);  
            }
        }
        update filesToUpdate;
        
    }
    @AuraEnabled
    public static List<Intake_form_files__c> createIntakeFormFileRecords(List<String> documentIds,string caseId,string commentsId) {
        if(documentIds.size()>0) {
            Set<String> docIdSet=new Set<String>(documentIds);
            documentIds = new List<String>(docIdSet);
        }
        
        system.debug('filesToInsert@@@1'+documentIds);
         system.debug('filesToInsert@@@2'+commentsId);
        Map<Id, Intake_form_files__c> IntakeFormMap = new Map<Id, Intake_form_files__c>();
        Map<String, Intake_form_files__c> existingFilesMap = new Map<String, Intake_form_files__c>();
        for(Intake_form_files__c file : [Select Id, File_Name__c,S3_File_Name__c, Document_Id__c, Content_Version_Id__c, Inquiry__c
                                         FROM Intake_form_files__c 
                                         WHERE Document_Id__c in:documentIds ]){//AND Inquiry__c =: caseId]) {
                                             existingFilesMap.put(file.Document_Id__c, file);
                                         }
        
        List<Intake_form_files__c> filesToInsert = new List<Intake_form_files__c>();
        for(Integer i = 0; i < documentIds.size(); i++) {
            String docName = documentIds[i];
            if(!existingFilesMap.containsKey(docName)){
                
                Map<String, String> fileMapExtension = getFileNameAndExtension(docName);
                String filenameWOExtn = (fileMapExtension !=null && fileMapExtension.containsKey('filename') )  ?  fileMapExtension.get('filename') : null ;
                String fileExtension =  (fileMapExtension !=null && fileMapExtension.containsKey('extension') ) ?  fileMapExtension.get('extension') : null ;
                Intake_form_files__c filesRec = new Intake_form_files__c();
                // filesRec.Inquiry__c = caseId;
                filesRec.File_Name__c = filenameWOExtn;
                filesRec.File_Type__c = fileExtension;
                filesRec.Document_Id__c = docName;
                if(caseId != '' && caseId != null){
                 filesRec.Inquiry__c = caseId;
                }
                if(commentsId != '' && commentsId != null){
                   filesRec.Intake_Form_Data__c = commentsId;
                }
                filesToInsert.add(filesRec);
                
            }
        }
        system.debug('filesToInsert@@@2'+filesToInsert);
        List<Id> insertedRecordIds = new List<Id>();
        list<Intake_form_files__c> files = new list<Intake_form_files__c>();
        if(!filesToInsert.isEmpty()) {
            try {
                List<Database.SaveResult> intakeForms = Database.Insert(filesToInsert,true);
                
                for (Database.SaveResult sr : intakeForms) {
                    if (sr.isSuccess()) {
                        insertedRecordIds.add(sr.getId());
                    } 
                }
                files = [Select Id, File_Name__c,S3_File_Name__c, Document_Id__c, Content_Version_Id__c, Inquiry__c,CreatedDate
                         FROM Intake_form_files__c 
                         WHERE Id IN: insertedRecordIds];
                system.debug('filesToInsert@@@3'+filesToInsert);
            } catch(Exception e) {
                KKRLogger KKL=New KKRLogger();
                KKL.log('RIO_CstIntakeFormController',e,'Error_Log','RIO','Method Name-createIntakeFormFileRecords','Apex Controller');
            }
        }  
        return files;
    }
    
    private static Map<String, String> getFileNameAndExtension(String fileName) {
        System.debug('fileName=====>'+fileName);
        List<String> fileNameParts = fileName.split('\\.');
        Map<String, String> mapFileNameExtn = new Map<String, String>();
        if(fileNameParts.size() > 1) {
            Integer underscoreIndex = fileNameParts[0].indexOf('_');
            String fileNm = fileNameParts[0].substring(underscoreIndex + 1);
            mapFileNameExtn.put('filename',fileNm);
            mapFileNameExtn.put('extension',fileNameParts[fileNameParts.size() - 1]);
            
            return mapFileNameExtn;
        }
        return null;
    }
    @AuraEnabled
    public static String toDeleteFile(String docId){
        List<Intake_form_files__c> intakeFilesList = new List<Intake_form_files__c>();
        try {
            for(Intake_form_files__c intakeFile : [SELECT Id, Error__c,Inquiry__c,Document_Id__c,File_Upload_Status__c,isDeleted__c
                                                   FROM Intake_form_files__c Where Document_Id__c=:docId ]){
                                                      intakeFile.isDeleted__c = true;
                                                      intakeFile.Deleted_By__c= UserInfo.getUserId();
                                                      intakeFile.Deleted_Date__c = System.today();
                                                      intakeFilesList.add(intakeFile);
                                                   }
            if(!intakeFilesList.isEmpty()) {
                Database.update(intakeFilesList, false);
            }
        } catch(Exception ex) {
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_CstIntakeFormController',ex,'Error_Log','RIO','Method Name-toDeleteFile','Apex Controller');  
        }
        return 'Update';
    }
    @AuraEnabled(cacheable=true)
    public static list<User> getUserList(string userSearch){
        list<User> userList = new list<User>();
        try{
            string searchValue = '%' + userSearch + '%';
            // System.debug('searchValue================>'+searchValue);
            Boolean isTrue = true;
            if(userSearch != ''){
                userList= [SELECT Id, Name 
                           FROM User 
                           WHERE Name LIKE: searchValue AND isActive =:isTrue AND Profile.Name = 'Client Services' LIMIT 5];
                //  System.debug('userList========>'+userList);
            }    
        }catch(Exception e){
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_CstIntakeFormController',e,'Error_Log','RIO','Method Name-getUserList','Apex Controller');
        } 
        return userList;
    }
    
    @AuraEnabled(cacheable=false)
    public static void processFileUploadLogger(List<Object> listLogs, String caseId,string formId) {
        System.debug('listLogs ' +listLogs);
        for(Object obj : listLogs) {
            Map<Object, Object> logData = (Map<Object, Object>) obj;
            String url = String.valueOf(logData?.get('url'));
            String statusText = String.valueOf(logData?.get('statusText'));
            Integer statusCode = logData?.get('statusCode') != null ? Integer.valueOf(logData?.get('statusCode')) : null;
            string Id = caseId;
            if(formId != '' && formId != null){
                Id = formId;
            }
            //public LogWrapper(String className, KKRLogger.Level level, String objectName, Exception e, String recordTypeDeveloperName, String appName,String comments,String componentType, String recordId, String requestJson, String responseJson,Integer statusCode ) {
            KKRLogger.LogWrapper logWrpr = new KKRLogger.LogWrapper('RIO_CstIntakeFormController', KKRLogger.Level.Info, 'Intake form file', null, 'API', 'RIO', 'Method Name-processFileUploadLogger, JS:handleFilesUpload','Apex Controller', Id, 'Upload SignedURL: '+url, String.valueOf(logData), statusCode);
            KKRLogger.logWrapperList.add(logWrpr);  
        }
        KKRLogger.processLogWrapperList();
    }
    
    //Methods for DownloadAll     
    @AuraEnabled
    public static String startZipCreationJob(List<String> file){
        string zipCreationJobResponse;
        zipCreationJobResponse = RIO_fileUploadAPI.startZipCreationJob(file);  
        KKRLogger.processLogWrapperList();
        return zipCreationJobResponse;
    }
    
    @AuraEnabled
    public static String startDeleteAll(List<String> file){
       List<Intake_form_files__c> intakeFilesList = new List<Intake_form_files__c>();
        try {
            for(Intake_form_files__c intakeFile : [SELECT Id, Error__c,Inquiry__c,Document_Id__c,File_Upload_Status__c,isDeleted__c
                                                   FROM Intake_form_files__c Where Document_Id__c=:file ]){
                                                      intakeFile.isDeleted__c = true;
                                                      intakeFile.Deleted_By__c= UserInfo.getUserId();
                                                      intakeFile.Deleted_Date__c = System.today();
                                                       intakeFilesList.add(intakeFile);
                                                   }
            if(!intakeFilesList.isEmpty()) {
                Database.update(intakeFilesList, false);
            }
        } catch(Exception ex) {
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_CstIntakeFormController',ex,'Error_Log','RIO','Method Name-toDeleteFile','Apex Controller');  
        }
        return 'Update'; 
    }

    
    @AuraEnabled
    public static String getDownloadFileZip(list<fileZip> files,string jobId){
        string downloadFileZipResponse;
        List<String> fileNames = new List<String>();
        for(fileZip iff : files){
            fileNames.add(iff.fileId+'/'+iff.fileName);
        }
        downloadFileZipResponse = RIO_fileUploadAPI.getDownloadFileZip(fileNames,jobId);
        KKRLogger.processLogWrapperList();
        return downloadFileZipResponse;
        
    }
    
    @AuraEnabled
    public static String errorInUploadFile(String caseId,String docId, String error){
        List<Intake_form_files__c> intakeFilesList = new List<Intake_form_files__c>();
        try {
            for(Intake_form_files__c intakeFile : [SELECT Id, Error__c,Inquiry__c,Document_Id__c,File_Upload_Status__c 
                                                   FROM Intake_form_files__c Where Document_Id__c=:docId and Inquiry__c=:caseId ]) {
                                                       if(!String.isBlank(error)){
                                                           intakeFile.Error__c = error;
                                                           intakeFile.File_Upload_Status__c = 'Failed';
                                                           intakeFilesList.add(intakeFile);
                                                       }
                                                   }
            if(!intakeFilesList.isEmpty()) {
                Database.update(intakeFilesList, false);
            }
        } catch(Exception ex) {
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_CstIntakeFormController',ex,'Error_Log','RIO','Method Name-errorInUploadFile','Apex Controller'); 
        }
        return 'ok';
    }
    
    @AuraEnabled
    public static String successUploadfile(String caseId,String docId){
        List<Intake_form_files__c> intakeFilesList = new List<Intake_form_files__c>();
        try {
            for(Intake_form_files__c intakeFile : [SELECT Id, Error__c,Inquiry__c,Document_Id__c,File_Upload_Status__c
                                                   FROM Intake_form_files__c Where Document_Id__c=:docId ]){//and Inquiry__c=:caseId ]) {
                                                       intakeFile.File_Upload_Status__c = 'Success';
                                                       intakeFilesList.add(intakeFile);
                                                   }
            if(!intakeFilesList.isEmpty()) {
                Database.update(intakeFilesList, false);
            }
        } catch(Exception ex) {
            KKRLogger KKL=New KKRLogger();
            KKL.log('RIO_CstIntakeFormController',ex,'Error_Log','RIO','Method Name-successUploadfile','Apex Controller');  
        }
        return 'ok';
    }
    
    public class CustomCaseWrapper{
        
        public CustomCaseWrapper() {
            
        }
        public CustomCaseWrapper(Case caseObj) {
            this.requestedFor = caseObj.Requested_For__c;
            this.department = caseObj.Department__c;
            this.email = caseObj.Email__c;
            this.status = caseObj.Status__c;
            this.documentType = caseObj.Document_Type__c;
            this.documentSubType = caseObj.Document_SubType__c;
            this.postalType = caseObj.Posting_Mailing_Type__c;
            this.attachmentFile = caseObj.Attachment_File_Link_Pathway__c;
            this.mailingTemplate = caseObj.Mailing_Template__c;
            this.dueDate = caseObj.Due_Date__c;
            this.subjectLine = caseObj.Subject_Line__c;
            this.meetingDate = caseObj.Meeting_Date__c;
            this.effeciveDate = caseObj.Effective_Date__c;
            this.title = caseObj.Title__c;
            this.contactDetails = caseObj.Contact_Details__c;
            this.requestName = caseObj.Request_Name__c;
            this.requestDueDate = caseObj.Request_Due_Date__c;
            this.priorityLevel = caseObj.Priority_Level__c;
            this.level = caseObj.Level__c;
            this.requestType = caseObj.Request_Type__c;
            this.cutUps = caseObj.Cut_Ups__c ? 'Yes' : 'No';
            this.commentsfield = caseObj.Comments__c;
            this.reportDate = caseObj.Report_date__c;
            this.periodDate = caseObj.Period_Date__c;
            this.productName = caseObj.Product_Name__c;
            this.amountCalled = caseObj.Amount_Called__c;
            this.amountReceived = caseObj.Amount_Received__c;
            this.commitmentCurrency = caseObj.Commitment_Currency__c;
            this.last4Account = caseObj.Last_4_Account__c;
            this.freeText = caseObj.Free_Text__c;
            this.portCoName = caseObj.PortCo_Name__c;
            this.dealName = caseObj.Deal_Name__c;
            this.amountUnderFunded = caseObj.Amount_Under_Over_funded__c;
            this.bank = caseObj.Bank__c;
            this.batchURLs = caseObj.Batch_URLs__c;
            this.postedDate = caseObj.Posted_Date_Time__c?.date();
            this.batchIds = caseObj.Batch_IDs__c;
            this.campaignUrl = caseObj.Campaign_URL__c;
            this.mailedDateTime = caseObj.Mailed_Date_Time__c;
            this.portalType = caseObj.Portal_Type__c;
            this.privateFootNote = caseObj.Private_Footnote__c ? 'Yes' : 'No';
            this.optOutLanguage = caseObj.Opt_Out_Language__c ? 'Yes' : 'No';
            this.regulatoryDisclosure = caseObj.Regulatory_Disclosure__c ? 'Yes' : 'No';
            this.additionalWactchers = caseObj.Additional_Watchers__c;
            this.distributionList = caseObj.Distributors__c;
            this.funds = caseObj.RIO_Funds__c;
            this.investors = caseObj.RIO_Investors__c;
            this.owner = caseObj.Owner.Name;
            this.caseId = caseObj.Id;
            this.ownerId = caseObj.OwnerId;
            this.dptProcessingAssignee = caseObj.DPT_Processing_Assignee__c;  
            this.rioProcessingAssignee = caseObj.RIO_Processing_Assignee__c;
            this.caseNumber = caseObj.Case_Number_frm__c;
            
            List<String> selectedAdditionalWactchers = new List<String>();
            List<String> selectedDistributionList = new List<String>();
            
            for(Inquiry_Distributors__c objDist : [ SELECT Additional_Watchers__r.Id FROM Inquiry_Distributors__c WHERE Inquiry__c =:caseObj.Id ]){
                selectedDistributionList.add(objDist.Additional_Watchers__r.Id);            
            }            
            for(Inquiry_Watchers__c objWatchers :  [ SELECT Contact__r.Id FROM Inquiry_Watchers__c WHERE Inquiry__c =:caseObj.Id ] ){
                selectedAdditionalWactchers.add(objWatchers.Contact__r.Id);                
            }
            this.selectedDistributionList = selectedDistributionList;
            this.selectedAdditionalWactchers = selectedAdditionalWactchers;
            
        }
        @AuraEnabled
        public String caseNumber{get;set;}
        @AuraEnabled
        public String status{get;set;}
        
        @AuraEnabled
        public String caseId{get;set;}
        
        @AuraEnabled
        public String requestedFor{get;set;}
        @AuraEnabled
        public String department{get;set;}
        @AuraEnabled
        public String email{get;set;}
        @AuraEnabled
        public String documentType{get;set;}
        @AuraEnabled
        public String documentSubType{get;set;}
        @AuraEnabled
        public String postalType{get;set;}
        @AuraEnabled
        public String attachmentFile{get;set;}
        @AuraEnabled
        public String mailingTemplate{get;set;}
        @AuraEnabled
        public Date dueDate{get;set;}
        @AuraEnabled
        public String subjectLine{get;set;}
        @AuraEnabled
        public String title{get;set;}
        @AuraEnabled
        public Date meetingDate{get;set;}
        @AuraEnabled
        public Date effeciveDate{get;set;}
        @AuraEnabled
        public String contactDetails{get;set;}
        @AuraEnabled
        public String body{get;set;}
        @AuraEnabled
        public String priorityLevel{get;set;}
        @AuraEnabled
        public String requestType{get;set;}
        @AuraEnabled
        public String level{get;set;}
        @AuraEnabled
        public String requestName{get;set;}
        @AuraEnabled
        public Date requestDueDate{get;set;}
        @AuraEnabled
        public String comments{get;set;}
        @AuraEnabled
        public String cutUps{get;set;}
        @AuraEnabled
        public List<Id> watcherIds{get;set;}
        @AuraEnabled
        public List<Id> distributionIds{get;set;}
        @AuraEnabled
        public Date reportDate{get;set;}
        @AuraEnabled
        public Date periodDate{get;set;}
        @AuraEnabled
        public String productName{get;set;}
        @AuraEnabled
        public String amountCalled{get;set;}
        @AuraEnabled
        public String amountReceived{get;set;}
        @AuraEnabled
        public String commitmentCurrency{get;set;}
        @AuraEnabled
        public String last4Account{get;set;}
        @AuraEnabled
        public String freeText{get;set;}
        @AuraEnabled
        public String portCoName{get;set;}
        @AuraEnabled
        public String dealName{get;set;}
        @AuraEnabled
        public String amountUnderFunded{get;set;}
        @AuraEnabled
        public String bank{get;set;}
        @AuraEnabled
        public String batchURLs{get;set;}
        @AuraEnabled
        public Date postedDate{get;set;}
        @AuraEnabled
        public String batchIds{get;set;}
        @AuraEnabled
        public String campaignUrl{get;set;}
        @AuraEnabled
        public DateTime mailedDateTime{get;set;}
        @AuraEnabled
        public String portalType{get;set;}
        @AuraEnabled
        public String privateFootNote{get;set;}
        @AuraEnabled
        public String optOutLanguage{get;set;}
        @AuraEnabled
        public String regulatoryDisclosure{get;set;}
        @AuraEnabled
        public String additionalWactchers{get;set;}
        @AuraEnabled
        public String distributionList{get;set;}
        @AuraEnabled
        public String funds{get;set;}
        @AuraEnabled
        public String investors{get;set;}
        @AuraEnabled
        public String commentsfield{get;set;}
        
        @AuraEnabled
        public String owner{get;set;}
        @AuraEnabled
        public String ownerId{get;set;}
        
        @AuraEnabled        
        public List<String> selectedAdditionalWactchers{get;set;}
        @AuraEnabled
        public List<String> selectedDistributionList{get;set;}
        @AuraEnabled
        public String dptProcessingAssignee{get;set;}        
        @AuraEnabled
        public String rioProcessingAssignee{get;set;}
        
        
    }
    public class fileZip{
        @AuraEnabled public string id{get;set;}
        @AuraEnabled public string fileId{get;set;}
        @AuraEnabled public string fileName{get;set;}
        @AuraEnabled public string urlLink{get;set;}
        @AuraEnabled public string docId{get;set;}
        @AuraEnabled public string type{get;set;}
    }
}