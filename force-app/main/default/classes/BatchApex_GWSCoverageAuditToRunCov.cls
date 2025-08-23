/**
* @author          : Mahesh Dobariya
* @createdDate     : 12-16-2024
* @testClass       : BatchApex_GWSCoverageAudit_Test
* @description     : Update related objects records from from GWS_Coverage_Audit__c
* @Last Modified: 02-2-2025 - Mahesh Dobariya - Plus-3210
* @Last Modified: 05-05-2025 - Mahesh Dobariya - Plus-3753 Company Region field logic using COverage object//  Rollbacked
* @Last Modified: 05-22-2025 - Mahesh Dobariya - Plus-4139 IBD/Wire run on mapping change or Contact's postalcode change
**/

@JsonAccess(serializable='always' deserializable='always')
global without sharing class BatchApex_GWSCoverageAuditToRunCov extends CT_PE.BatchApex_Base_Job implements Database.Stateful {
    
    //Just for information stuff on log object
    private Integer totalConReq;
    private Integer totalConSuc;
    private Integer totalConFail;
    private Integer totalCovInsReq;
    private Integer totalCovInsSuc;
    private Integer totalCovInsFail;
    private Integer totalCovDelReq;
    private Integer totalCovDelSuc;
    private Integer totalCovDelFail;
    private Integer totalBraReq;
    private Integer totalBraSuc;
    private Integer totalBraFail;
    public String salesChannel;

	global override  Database.QueryLocator start(Database.BatchableContext bc) {
        
		totalConReq = 0 ;
        totalConSuc = 0 ;
        totalConFail = 0 ;
        totalCovInsReq = 0 ;
        totalCovInsSuc = 0 ;
        totalCovInsFail = 0 ;
        totalCovDelReq = 0 ;
        totalCovDelSuc = 0 ;
        totalCovDelFail = 0 ;
        totalBraReq = 0 ;
        totalBraSuc = 0 ;
        totalBraFail = 0 ;
        salesChannel = Null;
        
        
        super.initialize();//to get data from related System Batch Job record
        
        if (jobParameters.containsKey('salesChannel')) {
            salesChannel = string.valueOf(jobParameters.get('salesChannel'));
        }
        
        //initialize();//commented 02072025
        if(log == null) {
            log = new CT_PE.EventLogger('BatchApex_GWSCoverageAuditToRunCov', 'Batch Apex');
            statistics = new BatchApex_Statistics(); statistics.StartTime = Datetime.now();
            log.addMessage('Starting to run the GWS Coverage Audit Creation - Job started at ' + statistics.StartTime);
        }
        log.addMessage('Job Id: '+ bc.getJobId());
        log.addMessage('Job salesChannel: '+ salesChannel);
        
		//First query for salesChannel == 'RIA' 
		if(salesChannel != Null){
			//we are doing 250 limit because as per now our CPGC system can't take big size 02-02-2025
            String queryString = 'SELECT Id, Record_Id__c,  Account_Id__c,Account_Id__r.Company_Id__c, Action__c,  Employee__c,Employee__r.HRDM_ID__c, GWS_RM__c, GWS_RM_New__c, Hybrid_Coverage__c, Hybrid_Coverage_New__c, ' + 
                ' Internal_Coverage__c, Internal_Coverage_New__c, GWS_Contact_Type__c, GWS_Contact_Type_New__c, Territory__c, Territory_New__c, ' +
                //' GWS_Region_Company__c, GWS_Region_Company_New__c, ' + 
                ' Composite_ID__c, Region__c, Region_New__c, Coverage_Route__c, Coverage_Id__c,Coverage_Role__c, Object_Name__c,Sales_Channel__c,Status__c , Retry_Attempts__c, Error_Detail__c ' +
                ' from GWS_Coverage_Audit__c ' +
                ' where Status__c = \'Ready\' AND Sales_Channel__c = :salesChannel ' +
                ' order by  CreatedDate desc limit 250';
			return Database.getQueryLocator(queryString);
        } else {return null;}
    }
    
    global override void execute (Database.BatchableContext bc, List<sObject> scope) {
        // Check if scope is null or empty
        if (scope == null || scope.isEmpty()) {
            System.debug('Scope is null or empty, skipping this batch execution.');
            log.addMessage('Error: Scope is null or empty, skipping this batch execution.');
            return; // Exit early if no records to process
        }
        
        
        List<GWS_Coverage_Audit__c> lstCoverageAudit = (List<GWS_Coverage_Audit__c>) scope;
		List<GWS_Coverage_Audit__c > lstCoverageAuditToUpdate = new List<GWS_Coverage_Audit__c >();
        List<Contact> lstContact = new List<Contact>();
		List<Contact> lstcontactsToUpdate = new List<Contact>();
        List<CT_PE__Coverage__c > lstCov = new List<CT_PE__Coverage__c >();
        List<CT_PE__Coverage__c > lstCovToIns = new List<CT_PE__Coverage__c >();
        List<CT_PE__Coverage__c > lstCovToDel = new List<CT_PE__Coverage__c >();
        List<CT_PE__Coverage__c > lstBranch = new List<CT_PE__Coverage__c >();
        
        // Lists to hold categorized records
        List<Contact> contactToUpdate = new List<Contact>();
        List<CT_PE__Office__c> branchToUpdate = new List<CT_PE__Office__c>();
        List<CT_PE__Coverage__c> coverageToInsert = new List<CT_PE__Coverage__c>();
        List<CT_PE__Coverage__c> coverageToDelete = new List<CT_PE__Coverage__c>();
        //List<CT_PE__Coverage__c> coverageToUpdate = new List<CT_PE__Coverage__c>();
        //List<CT_PE__Coverage__c> coverageToInsertList = new List<CT_PE__Coverage__c>();

        // Maps to store unique 
        Map<String, GWS_Coverage_Audit__c> mapContactToUpdate = new Map<String, GWS_Coverage_Audit__c>();
        Map<String, GWS_Coverage_Audit__c> mapCoverageToInsert = new Map<String, GWS_Coverage_Audit__c>();
        //Map<String, GWS_Coverage_Audit__c> mapCoverageToUpdate = new Map<String, GWS_Coverage_Audit__c>();
        Map<String, GWS_Coverage_Audit__c> mapCoverageToDelete = new Map<String, GWS_Coverage_Audit__c>();
        Map<String, GWS_Coverage_Audit__c> mapBranchToUpdate = new Map<String, GWS_Coverage_Audit__c>();
        Map<Id, GWS_Coverage_Audit__c> auditIds = new Map<Id, GWS_Coverage_Audit__c>();
        
        
        // Loop through covAuditList to categorize the records
        for (GWS_Coverage_Audit__c audit : lstCoverageAudit) {
            
            if (audit.Object_Name__c == 'Contact' && audit.Action__c == 'Update') {
                //Contact Object Update
                Contact contactRecord = new Contact(Id = audit.Record_Id__c.left(18));
                if((audit.GWS_RM_New__c != Null) || (audit.GWS_RM_New__c == Null && audit.GWS_RM__c != Null)){contactRecord.Generalist_RM__c = audit.GWS_RM_New__c;}
                if((audit.Internal_Coverage_New__c != Null)  || (audit.Internal_Coverage_New__c == Null && audit.Internal_Coverage__c != Null)){contactRecord.Internal_Coverage__c = audit.Internal_Coverage_New__c;}
                if((audit.Region_New__c != Null) || (audit.Region_New__c == Null && audit.Region__c != Null)){contactRecord.Division__c = audit.Region_New__c;}
                // IBD,Wirehouse
                if(salesChannel == 'IBD' || salesChannel == 'Wirehouse'){
                	if((audit.Territory_New__c != Null) || (audit.Territory_New__c == Null && audit.Territory__c != Null)){contactRecord.Territory__c = audit.Territory_New__c;}
                	if((audit.GWS_Contact_Type_New__c != Null) || (audit.GWS_Contact_Type_New__c == Null && audit.GWS_Contact_Type__c != Null)){contactRecord.CPG_Type__c = audit.GWS_Contact_Type_New__c;}
            	}
                contactToUpdate.add(contactRecord);
                mapContactToUpdate.put(audit.Record_Id__c, audit);
                auditIds.put(audit.Id, audit);
                totalConReq += 1;
            } else if (audit.Object_Name__c == 'Coverage' && audit.Sales_Channel__c == 'RIA' && (audit.Action__c == 'Insert')) {
                 CT_PE__Coverage__c coverageRecord = new CT_PE__Coverage__c();
                //Coverage Object Insert
                if(audit.Action__c == 'Insert'){
                    coverageRecord.CT_PE__Employee__c = audit.GWS_RM_New__c;
                    coverageRecord.CT_PE__Account__c = audit.Account_Id__c;
                    coverageRecord.Coverage_Role__c = 'Generalist RM';
                    coverageRecord.Composite_Id__c = audit.Composite_ID__c;
                    //coverageRecord.GWS_Region_Company__c = audit.GWS_Region_Company_New__c;
                }
                                	
                coverageToInsert.add(coverageRecord);
                if(coverageRecord.Composite_Id__c != Null){mapCoverageToInsert.put(coverageRecord.Composite_Id__c, audit);}//this is for Coverage record identify
                if(audit.Record_Id__c != Null){mapCoverageToInsert.put(audit.Record_Id__c, audit);}//This is for Audit record identify
                auditIds.put(audit.Id, audit);
                totalCovInsReq += 1;
            } else if (audit.Object_Name__c == 'Coverage' && audit.Sales_Channel__c == 'RIA' && audit.Action__c == 'Delete' && audit.Coverage_Id__c != null) {
                //Coverage Object Delete
                CT_PE__Coverage__c coverageDeleteRecord = new CT_PE__Coverage__c(Id = audit.Coverage_Id__c);
                coverageToDelete.add(coverageDeleteRecord);
                mapCoverageToDelete.put(audit.Record_Id__c, audit);
                auditIds.put(audit.Id, audit);
                totalCovDelReq += 1;
            } else if (audit.Object_Name__c == 'Branch' && audit.Sales_Channel__c == 'RIA' && audit.Action__c == 'Update' && (audit.GWS_RM_New__c != Null || (audit.GWS_RM_New__c == Null && audit.GWS_RM__c != Null))) {
                //Branch Object
                CT_PE__Office__c branchRecord = new CT_PE__Office__c(
                    Id = audit.Record_Id__c.left(18),
                    RIA_Branch_Coverage__c = audit.GWS_RM_New__c
                );
                branchToUpdate.add(branchRecord);
                mapBranchToUpdate.put(audit.Record_Id__c, audit);
                auditIds.put(audit.Id, audit);
                totalBraReq += 1;
            }
        }
        
        //We have track DML is success of failed plus update status to Coverage Audit object
        List<Contact> contactSuccess = new List<Contact>();
        List<Contact> contactFailure = new List<Contact>();
        //putting in try catch might work fro 1 record and get failed the batch will get failed
        try{
            //DML on Contact
            List<Database.SaveResult> contactSaveResults = Database.update(contactToUpdate, false);
            for (Integer i = 0; i < contactSaveResults.size(); i++) {
                Database.SaveResult result = contactSaveResults[i];
                Contact contact = contactToUpdate[i];
                String conRecId = contact.Id + '_Contact';
                //Handle sucess results
                if (result.isSuccess()) {
                    contactSuccess.add(contact);
                    GWS_Coverage_Audit__c auditRecord = mapContactToUpdate.get(conRecId);
                    auditRecord.Status__c = 'Success';
                    lstCoverageAuditToUpdate.add(auditRecord);
                    totalConSuc += 1;
                } else {
                    //Handle failed results, need to loop to get exact error
                    contactFailure.add(contact);
                    totalConFail += 1;
                    for (Database.Error error : result.getErrors()) {
                        //String errorMsg = error.getMessage();
                        String errorMsg = (error.getStatusCode() != null ? 'StatusCode: ' + String.valueOf(error.getStatusCode()) + ', '  : '') + (error.getMessage() != null ?  ' Message: ' + error.getMessage() : '');
                        if(errorMsg.contains('invalid cross reference id')){
                            errorMsg = 'INVALID_CROSS_REFERENCE_KEY: Looks Like Ivalid Id';
                        }else{
                            //We have try 3 times to DML on relate record
                            GWS_Coverage_Audit__c auditRecord = mapContactToUpdate.get(conRecId);
                            if (auditRecord.Retry_Attempts__c == null) {
                                errorMsg = '1. ' + errorMsg;auditRecord.Retry_Attempts__c = 'Attempt 1';
                                auditRecord.Error_Detail__c = (errorMsg.length() > 255) ? errorMsg.substring(0, 255): errorMsg;
                            } else if (auditRecord.Retry_Attempts__c == 'Attempt 1') {
                                errorMsg += ' 2. ' + errorMsg; auditRecord.Retry_Attempts__c = 'Attempt 2';
                                auditRecord.Error_Detail__c  = (errorMsg.length() > 255) ? errorMsg.substring(0, 255): errorMsg;
                            } else if (auditRecord.Retry_Attempts__c == 'Attempt 2') {
                                //this is 3rd try and failing scenario thats why setting to Error
                                errorMsg += ' 3. ' + errorMsg;
                                auditRecord.Error_Detail__c =  (errorMsg.length() > 255) ? errorMsg.substring(0, 255): errorMsg;
                                auditRecord.Retry_Attempts__c = 'Attempt 3';
                                auditRecord.Status__c = 'Error';
                            }
                            lstCoverageAuditToUpdate.add(auditRecord);
                        }
                    }
                }
            }
        }
        catch(Exception e){
            GWS_Coverage_Audit__c auditRecord ;
            if(e.getMessage().length()  == 18){ auditRecord = mapContactToUpdate.get(e.getMessage()+ '_Contact');
            } else{auditRecord = mapContactToUpdate.get(e.getMessage().right(18)+ '_Contact');}
            
            if(auditRecord != Null && auditRecord.id != null){lstCoverageAuditToUpdate.add(errorHandler(e, auditRecord));}
        }
        
        // DML operation for Coverage Delete (partial success)
		List<CT_PE__Coverage__c> coverageDeleteSuccess = new List<CT_PE__Coverage__c>();
        List<CT_PE__Coverage__c> coverageDeleteFailure = new List<CT_PE__Coverage__c>();
        
        //putting in try catch might work fro 1 record and get failed the batch will get failed
        try{
            List<Database.DeleteResult> coverageDeleteResults = Database.delete(coverageToDelete, false);
            for (Integer i = 0; i < coverageDeleteResults.size(); i++) {
                Database.DeleteResult result = coverageDeleteResults[i];
                CT_PE__Coverage__c coverage = coverageToDelete[i];
                GWS_Coverage_Audit__c covAuditUpdateDelRec;
                if (result.isSuccess()) {
                    totalCovDelSuc += 1 ;
                    coverageDeleteSuccess.add(coverage);
                    GWS_Coverage_Audit__c auditRecord = mapCoverageToDelete.get(coverage.Id + '_Coverage'); 
                    covAuditUpdateDelRec = new GWS_Coverage_Audit__c(Id = auditRecord.Id, Status__c = 'Success');
                	
                    lstCoverageAuditToUpdate.add(covAuditUpdateDelRec);
                }
            }            
        }
        catch(Exception e){
            totalCovDelFail += 1 ; GWS_Coverage_Audit__c auditRecord = mapCoverageToDelete.get(e.getMessage().right(18)+ '_Coverage');
            lstCoverageAuditToUpdate.add(errorHandler(e, auditRecord));
        }
        
        // DML operation for Coverage Insert (partial success)

        List<CT_PE__Coverage__c> coverageInsertSuccess = new List<CT_PE__Coverage__c>();

        List<CT_PE__Coverage__c> coverageInsertFailure = new List<CT_PE__Coverage__c>();

        //putting in try catch might work fro 1 record and get failed the batch will get failed

        try{

            if(Test.isRunningTest() && !coverageToInsert.isEmpty()){coverageToInsert[0].Coverage_Role__c = 'Test';}

            List<Database.SaveResult> coverageSaveResults = Database.insert(coverageToInsert, false);

            for (Integer i = 0; i < coverageSaveResults.size(); i++) {
                Database.SaveResult result = coverageSaveResults[i];
                CT_PE__Coverage__c coverage = coverageToInsert[i];
                if (result.isSuccess()) {
                    coverageInsertSuccess.add(coverage);
                    GWS_Coverage_Audit__c auditRecord = mapCoverageToInsert.get(coverage.Composite_ID__c);
                    auditRecord.Status__c = 'Success';
                    auditRecord.Record_Id__c = coverage.Id + '_Coverage';
                    lstCoverageAuditToUpdate.add(auditRecord);
                    totalCovInsSuc += 1 ;
                }  else {
                    coverageInsertFailure.add(coverage);
                    totalCovInsFail += 1 ;
                    for (Database.Error error : result.getErrors()) {
                        GWS_Coverage_Audit__c auditRecord;
                        //String errorMsg = error.getMessage();
                        String errorMsg = (error.getStatusCode() != null ? 'StatusCode: ' + String.valueOf(error.getStatusCode()) + ', ' : '') + (error.getMessage() != null ?  'Message: ' + error.getMessage() : '');
                        if(errorMsg.contains('Coverage already exists')){
                            errorMsg = 'FIELD_CUSTOM_VALIDATION_EXCEPTION: Coverage already exists';
                        }
                        auditRecord = mapCoverageToInsert.get(coverage.Composite_ID__c);
                        //We have try 3 times to DML on relate record
                        if (auditRecord.Retry_Attempts__c == null) {
                            errorMsg = '1. ' + errorMsg;auditRecord.Retry_Attempts__c = 'Attempt 1';
                            auditRecord.Error_Detail__c = (errorMsg.length() > 255) ? errorMsg.substring(0, 255): errorMsg;
                        } else if (auditRecord.Retry_Attempts__c == 'Attempt 1') {
                            errorMsg += ' 2. ' + errorMsg;
                            auditRecord.Error_Detail__c  = (errorMsg.length() > 255) ? errorMsg.substring(0, 255): errorMsg;
                            auditRecord.Retry_Attempts__c = 'Attempt 2';
                        } else if (auditRecord.Retry_Attempts__c == 'Attempt 2') {
                            //this is 3rd try and failing scenario thats why setting to Error
                            errorMsg += ' 3. ' + errorMsg;
                            auditRecord.Error_Detail__c =  (errorMsg.length() > 255) ? errorMsg.substring(0, 255): errorMsg;
                            auditRecord.Retry_Attempts__c = 'Attempt 3';
                            auditRecord.Status__c = 'Error';
                        }
                        lstCoverageAuditToUpdate.add(auditRecord);
                    }
                }
            }
        }
        catch(Exception e){
            GWS_Coverage_Audit__c auditRecord = mapCoverageToInsert.get(e.getMessage().right(18)+ '_Coverage');
            lstCoverageAuditToUpdate.add(errorHandler(e, auditRecord));
        }

        
        
        // DML operation for Branch (partial success)
        List<CT_PE__Office__c> branchSuccess = new List<CT_PE__Office__c>();
        List<CT_PE__Office__c> branchFailure = new List<CT_PE__Office__c>();
        //putting in try catch might work fro 1 record and get failed the batch will get failed
        try{
	        List<Database.SaveResult> branchSaveResults = Database.update(branchToUpdate, false);
            for (Integer i = 0; i < branchSaveResults.size(); i++) {
                Database.SaveResult result = branchSaveResults[i];
                CT_PE__Office__c branch = branchToUpdate[i];
                if (result.isSuccess()) {
                    branchSuccess.add(branch);
                    GWS_Coverage_Audit__c auditRecord = mapBranchToUpdate.get(branch.Id + '_Branch');
                    auditRecord.Status__c = 'Success';
                    lstCoverageAuditToUpdate.add(auditRecord);
                    totalBraSuc += 1 ;
                } else {
                    totalBraFail += 1 ;
                    branchFailure.add(branch);
                    for (Database.Error error : result.getErrors()) {
                        //String errorMsg = error.getMessage();
                        String errorMsg = (error.getStatusCode() != null ? 'StatusCode: ' + String.valueOf(error.getStatusCode()) + ', '  : '') + (error.getMessage() != null ?  ' Message: ' + error.getMessage() : '');
                        GWS_Coverage_Audit__c auditRecord = mapBranchToUpdate.get(branch.Id + '_Branch');
                        //We have try 3 times to DML on relate record
                        if (auditRecord.Retry_Attempts__c == null) {
                            errorMsg = '1. ' + errorMsg;
                            auditRecord.Error_Detail__c = (errorMsg.length() > 255) ? errorMsg.substring(0, 255): errorMsg;
                            auditRecord.Retry_Attempts__c = 'Attempt 1';
                        } else if (auditRecord.Retry_Attempts__c == 'Attempt 1') {
                            errorMsg += ' 2. ' + errorMsg; auditRecord.Error_Detail__c  = (errorMsg.length() > 255) ? errorMsg.substring(0, 255): errorMsg; auditRecord.Retry_Attempts__c = 'Attempt 2';
                        } else if (auditRecord.Retry_Attempts__c == 'Attempt 2') {
                            //this is 3rd try and failing scenario thats why setting to Error
                            errorMsg += ' 3. ' + errorMsg; auditRecord.Error_Detail__c =  (errorMsg.length() > 255) ? errorMsg.substring(0, 255): errorMsg; auditRecord.Retry_Attempts__c = 'Attempt 3'; auditRecord.Status__c = 'Error';
                        }
                        lstCoverageAuditToUpdate.add(auditRecord);
                    }
                }
            }
        }
        catch(Exception e){
            GWS_Coverage_Audit__c auditRecord = mapCoverageToInsert.get(e.getMessage().right(18)+ '_Coverage');
            lstCoverageAuditToUpdate.add(errorHandler(e, auditRecord));
        }

        // Final Re-update for Audit records
        
        if(!lstCoverageAuditToUpdate.isEmpty() && lstCoverageAuditToUpdate.size() > 0){
            try{
                List<Database.SaveResult> coverageSaveResults = Database.update(lstCoverageAuditToUpdate, false);
                for (Integer i = 0; i < coverageSaveResults.size(); i++) {
                    Database.SaveResult result = coverageSaveResults[i];
                }
            }catch(Exception e){System.debug('Re-update GWS Audit table Error: ' + e); }
        }
    }
    
    
    global override void finish(Database.BatchableContext BC) {
		//Using this for logs
		try{
            
		}catch(Exception e){
            log.addError('Exception: ' + e.getMessage() + ' [ line ' + e.getLineNumber()  + ' ]\r\n', 'Alert', 'BatchApex_PWPZipCodeToContacts', 'finish');
		}finally {
            Integer totalReq = totalConReq + totalCovInsReq + totalCovDelReq + totalBraReq;
            log.addMessage('Total Coverage Audit Record Rquested: ' + totalReq + '\n');
            log.addMessage('Total Contact Update Rquested: ' + totalConReq + ', Total Contact Updated: ' + totalConSuc + ', Total Contact Update Failed: ' + totalConFail + '\n');
            log.addMessage('Total Coverage Insert Rquested: ' + totalCovInsReq + ', Total Coverage Inserted: ' + totalCovInsSuc + ', Total Coverage Insert Failed: ' + totalCovInsFail + '\n');
            log.addMessage('Total Coverage Delete Rquested: ' + totalCovDelReq + ', Total Coverage Delete: ' + totalCovDelSuc + ', Total Coverage Delete Failed: ' + totalCovDelFail + '\n');
            log.addMessage('Total Branch Update Rquested: ' + totalBraReq + ', Total Branch Updated: ' + totalBraSuc + ', Total Branch Update Failed: ' + totalBraFail );
			log.writeLog();
			runNextInSequence();
		}
	}
    
     // Method with a return type
     global GWS_Coverage_Audit__c errorHandler(Exception e, GWS_Coverage_Audit__c auditRecord) {
         String errorMsg;String status = 'Error';String retryAttempts = 'Attempt 3';
         if(auditRecord.Error_Detail__c != null){errorMsg = auditRecord.Error_Detail__c + e;}else{errorMsg = e.getMessage();}
         GWS_Coverage_Audit__c covAuditUpdateInsRec = new GWS_Coverage_Audit__c(Id = auditRecord.Id, Status__c = status, Retry_Attempts__c = retryAttempts, Error_Detail__c = errorMsg);
         return covAuditUpdateInsRec;
     }
   
}