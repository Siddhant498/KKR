/**
* @author          : Mahesh Dobariya
* @createdDate     : 07-18-2024
* @testClass       : BatchApex_PWPCoverage_Test
* @description     : Mapping Contact Coverage and Other fields with PWP National Sales Coverage. Intially this is build to run manually because it can trigger platform events
* @Last Modified: 10-07-2024 - Mahesh Dobariya - RIA Analysis Model
* @Last Modified: 10-16-2024 - Mahesh Dobariya - Plus-2700
**/

@JsonAccess(serializable='always' deserializable='always')
global with sharing class BatchApex_PWPCoverage extends CT_PE.BatchApex_Base_Job implements Database.Stateful {
    
    //Few variables to use in entire class
    private CT_PE__System_Batch_Job__c jobDefinition;
    private String queryWhereClause;
    private String jobParameters;
    //private DateTime lastRunDateTime;
    private String salesChannel = Null;
    private Boolean batchRun = False;
    private Integer totalContUpdate;
    private Integer totalCovDel;
    private Integer totalCovIns;
    private Integer totalAccUpdate;
    private Integer totalBraUpdate;
    private Integer totalRMUpdate;
    private List<Contact> contactsToUpdateListCSV;
    private List<Account> accountsToUpdateListCSV;
    private List<CT_PE__Office__c> branchToUpdateListCSV;
    private List<CT_PE__Coverage__c> coveragToInsertListCSV;
    private List<CT_PE__Coverage__c> coveragToDeleteListCSV;
    

    global override  Database.QueryLocator start(Database.BatchableContext bc) {
        setup();//to get data from related System Batch Job record
        String CPGC_Institution_Type = '106218';//We are running for KCS Institution Type = Private Wealth
        //First query for salesChannel == 'RIA' then Wirehouse or IBD
        if(salesChannel == 'RIA'){
            Database.QueryLocator queryLocatorRIA =   Database.getQueryLocator([
                SELECT Id,Name, Generalist_RM__c, Internal_Coverage__c, AccountId, Account.Name, Account.BillingPostalCode, Account.RIA_Coverage_Model__c, Account.Relationship_Manager__c, 
                	Account.RIA_Company_Coverage__c, Account.Primary_RM__c, Account.Company_Id__c, Account.Company_Coverage_Override__c, Account.CKA_ID__c, CT_PE__Office__c, 
                	CT_PE__Office__r.CT_PE__Office_Postal_Code__c, CT_PE__Office__r.RIA_Branch_Coverage__c,Division__c 
                FROM Contact 
				where Account.GWS_Account__c = 'RIA' AND Account.RIA_Coverage_Model__c!= Null AND Contact_Coverage_Override__c = False
                	ORDER BY Division__c DESC
            ]);
            return queryLocatorRIA;
        }else if(salesChannel == 'IBD' || salesChannel == 'Wirehouse'){
            
            Database.QueryLocator queryLocator = Database.getQueryLocator([
                SELECT Id, Generalist_RM__c, MailingPostalCode, RecordType.Name, Division__c, PWP_Focus_Coverage__c, Account.CKA_ID__c, Account.GWS_Account__c, Internal_Coverage__c  
                FROM Contact 
                WHERE AccountId != NULL 
                AND Account.GWS_Account__c = :salesChannel 
                AND MailingPostalCode != NULL 
                AND Contact_Coverage_Override__c = False 
                ORDER BY Division__c DESC
            ]);
			
            return queryLocator;
        }else{return null;}
        
    }

    global override void execute (Database.BatchableContext bc, List<sObject> scope) {
        system.debug('Mahesh Line 64: ' + scope.size());
        //if(totalContUpdate > 151) {scope = null;}
        
        List<Contact> listContact = (List<Contact>) scope;
        List<Contact> contactsToUpdate = new List<Contact>();
        List<Account> accountsToUpdate = new List<Account>();
        List<CT_PE__Office__c> branchsToUpdate = new List<CT_PE__Office__c>();
        Map<String, PWP_National_Sales_by_Coverage__c> postalCodeToSalesByCoverage = new Map<String, PWP_National_Sales_by_Coverage__c>();
        Map<Id, CT_PE__Coverage__c> accountCoverageMap = new Map<Id, CT_PE__Coverage__c>();
        Map<String, CT_PE__Coverage__c> coverageMap = new Map<String, CT_PE__Coverage__c>();
        Set<String> pwpPostalCodes = new Set<String>();
        Set<Id> accListRIACover = new Set<Id>();
        Set<Id> BranchListRIACover = new Set<Id>();
        
        String postalCode = Null;
        String postalCodeBranch = Null;
        String postalCodeCompany = Null;
        String postalCodeOverride = Null;
        String branchRM = Null;
        
        //Retrive list of postalcode to get related data from PWP National Sales Coverage object
        if(salesChannel == 'RIA'){
            for (Contact con : listContact){

                if (con.Account.RIA_Coverage_Model__c == 'Company'  && !String.isBlank(con.Account.BillingPostalCode)) {
                    pwpPostalCodes.add(con.Account.BillingPostalCode);
                }else if(con.Account.RIA_Coverage_Model__c == 'Branch'){
                    if(!String.isBlank(con.CT_PE__Office__r.CT_PE__Office_Postal_Code__c)){pwpPostalCodes.add(con.CT_PE__Office__r.CT_PE__Office_Postal_Code__c);}
                    if(!String.isBlank(con.Account.BillingPostalCode)){pwpPostalCodes.add(con.Account.BillingPostalCode);}
                }
            }
        }else if(salesChannel == 'IBD' || salesChannel == 'Wirehouse'){
            for (Contact con : listContact){
                pwpPostalCodes.add(con.MailingPostalCode); //No need to check pwpPostalCodes null because we have filter on query
			}
        }
             
        if(pwpPostalCodes!= Null){
            if(salesChannel == 'RIA'){
                List<PWP_National_Sales_by_Coverage__c> PWPSalesByCoverage = [SELECT Id,Name,PWP_Postal_Code__c, Company__C,PWP_RM__c,PWP_RM__r.Name, PWP_RM__r.HRDM_Id__c, 
                                                                              PWP_Region__c,Internal_Coverage__c
                                                                            FROM PWP_National_Sales_by_Coverage__c WHERE
                                                                            Name IN :pwpPostalCodes and GWS_Account__c = 'RIA'];
        		//making map of unique id from PWP national Object 
                for(PWP_National_Sales_by_Coverage__c pwpRec: PWPSalesByCoverage) {
                    postalCodeToSalesByCoverage.put(pwpRec.PWP_Postal_Code__c, pwpRec);
                }
                
                if(postalCodeToSalesByCoverage.size() > 0 ){
                	for (Contact con : listContact){
                        postalCode = null;//make it null so previous postalcode doesn't execute for next
                        postalCodeOverride = null;//make it null so previous postalcode doesn't execute for next
                        postalCodeBranch = Null;
        				postalCodeCompany = Null;
                        branchRM = null;
                        PWP_National_Sales_by_Coverage__c  pwp ;
                        PWP_National_Sales_by_Coverage__c  pwpBranch ;
                        PWP_National_Sales_by_Coverage__c  pwpCompany ;
                        PWP_National_Sales_by_Coverage__c  pwpOverride ;
                        
                        Contact conUpdate = new Contact();
                        
                        //create unique postacode to select PWP national record
                        if (con.Account.Company_Coverage_Override__c == true && !String.isBlank(con.Account.CKA_ID__c) && !String.isBlank(con.Account.BillingPostalCode)) {
                            postalCodeOverride = con.Account.BillingPostalCode + '_RIA_' + con.Account.CKA_ID__c;//RIA exception
                        }
                        if(con.Account.RIA_Coverage_Model__c == 'Company' && !String.isBlank(con.Account.BillingPostalCode)){
                            postalCodeCompany = con.Account.BillingPostalCode + '_RIA';
                        }else if(con.Account.RIA_Coverage_Model__c == 'Branch'){
                            if(!String.isBlank(con.CT_PE__Office__r.CT_PE__Office_Postal_Code__c)){postalCodeBranch = con.CT_PE__Office__r.CT_PE__Office_Postal_Code__c + '_RIA';}
                            if(!String.isBlank(con.Account.BillingPostalCode)){postalCodeCompany = con.Account.BillingPostalCode + '_RIA';}
                        }
                        
                        if(!String.isBlank(postalCodeBranch) && postalCodeToSalesByCoverage.containsKey(postalCodeBranch)){pwpBranch = postalCodeToSalesByCoverage.get(postalCodeBranch);}
                        if(!String.isBlank(postalCodeCompany) && postalCodeToSalesByCoverage.containsKey(postalCodeCompany)){pwpCompany = postalCodeToSalesByCoverage.get(postalCodeCompany);}
                        if(!String.isBlank(postalCodeOverride) && postalCodeToSalesByCoverage.containsKey(postalCodeOverride)){pwpOverride = postalCodeToSalesByCoverage.get(postalCodeOverride);}
                        
                        if(con.Account.RIA_Coverage_Model__c == 'Company' && pwpCompany != null){ pwp = pwpCompany;}
                        else if(con.Account.RIA_Coverage_Model__c == 'Branch' && pwpBranch != null ){ pwp = pwpBranch;}
                        
                        if(pwp != null && ((con.Account.RIA_Coverage_Model__c == 'Branch') || con.Account.RIA_Coverage_Model__c == 'Company')){
                            if(pwp.PWP_RM__c != con.Generalist_RM__c){conUpdate.Generalist_RM__c = pwp.PWP_RM__c ; if(!batchRun){totalRMUpdate = totalRMUpdate + 1;}}
                            if(pwp.PWP_Region__c != con.Division__c){conUpdate.Division__c = pwp.PWP_Region__c;}
                            if(pwp.Internal_Coverage__c != con.Internal_Coverage__c){conUpdate.Internal_Coverage__c = pwp.Internal_Coverage__c;}
                        }
                        
                        
                        if(con.Account.Company_Coverage_Override__c == true && pwpOverride != null){ pwp = pwpOverride;}
                        else if(con.Account.Company_Coverage_Override__c != true && pwpCompany != null){ pwp = pwpCompany;}
                        
                        if(pwp != null){
                            if(!accListRIACover.contains(con.AccountId) && pwp != null){
                                    Account accUpdate = new Account();  
                                    if(pwp.PWP_RM__r.Name != con.Account.Primary_RM__c){accUpdate.Primary_RM__c = pwp.PWP_RM__r.Name ;}
                                    
                                    if(accUpdate != null && !accUpdate.equals(new Account())) {
                                        accUpdate.id = con.AccountId;
                                        accountsToUpdate.add(accUpdate);
                                        accListRIACover.add(con.AccountId);
                                    }
                            }
                            if(!String.isBlank(con.Account.Company_Id__c)  && !accountCoverageMap.containsKey(con.AccountId)){
                                String Composite_Id;
                                CT_PE__Coverage__c  coverage = new CT_PE__Coverage__c ();
                                if(pwp.PWP_RM__c != null && !String.isBlank(pwp.PWP_RM__r.HRDM_Id__c) ){
                                    Composite_Id = con.Account.Company_Id__c + '_' + pwp.PWP_RM__r.HRDM_Id__c + '_' +'Generalist RM';
                                }else{Composite_Id = con.Account.Company_Id__c + +'__Generalist RM';}
                                
                                
                                coverage.put('CT_PE__Account__c', con.AccountId);
                                coverage.put('Composite_Id__c', Composite_Id);
                                coverage.put('CT_PE__Employee__c', pwp.PWP_RM__c);
                                coverage.put('Coverage_Role__c', 'Generalist RM');
                                
                                // Store the SObject in the map
                                accountCoverageMap.put(con.AccountId, coverage);
                                coverageMap.put(Composite_Id,coverage);
                            }
                        }
                        
                        if(con.Account.RIA_Coverage_Model__c == 'Branch'  && pwpBranch != Null && !BranchListRIACover.contains(con.CT_PE__Office__c) && pwpBranch.PWP_RM__c != con.CT_PE__Office__r.RIA_Branch_Coverage__c){
                            branchsToUpdate.add(new CT_PE__Office__c(Id = con.CT_PE__Office__c, RIA_Branch_Coverage__c = pwpBranch.PWP_RM__c));
                            BranchListRIACover.add(con.CT_PE__Office__c);
                        }                        
                        if(conUpdate != null && !conUpdate.equals(new Contact())) {
                            conUpdate.Id = con.Id; 
                            contactsToUpdate.Add(conUpdate);
                        }
                    }
                	
                }
                
                List<CT_PE__Coverage__c> existingCoverages = new List<CT_PE__Coverage__c>();
                List<CT_PE__Coverage__c> coveragesToDelete = new List<CT_PE__Coverage__c>();
                List<CT_PE__Coverage__c> coveragesToInsert = new List<CT_PE__Coverage__c>();
                //Find exisitng coverage record related to Account and Create Coverage Delete List
                if(accountCoverageMap.size() > 0){
                    existingCoverages = [SELECT Id,Composite_Id__c, CT_PE__Account__c FROM CT_PE__Coverage__c WHERE CT_PE__Account__c IN :accountCoverageMap.keySet() AND (CT_PE__Account__r.RIA_Coverage_Model__c != Null) AND  Coverage_Role__c = 'Generalist RM'
                                            AND CT_PE__Account__r.GWS_Account__c = 'RIA' ];
                    
                    // Step 3: Prepare list for new Coverage__c records
                    for(CT_PE__Coverage__c cov : existingCoverages){
                        if(coverageMap.keySet().contains(cov.Composite_Id__c)){
                            accountCoverageMap.remove(cov.CT_PE__Account__c);       
                        }else{
                            coveragesToDelete.add(cov);
                        }
                    }
                    coveragesToInsert.addAll(accountCoverageMap.values());
                }
                
                
                // Delete existing Coverage__c records
                if (!coveragesToDelete.isEmpty() && batchRun) {
                    try{
                        Database.DeleteResult[] deleCoverRes = Database.Delete(coveragesToDelete, false);
                    }catch (Exception e) {
                        System.debug('Coverage Delete, An unexpected error occurred: ' + e.getMessage());
                    }
                }else {
                    totalCovDel += (!coveragesToDelete.isEmpty()) ? coveragesToDelete.size() : 0;
                    if (!coveragesToDelete.isEmpty() && coveragesToDelete != null) {
                        coveragToDeleteListCSV.addAll(coveragesToDelete);
                    }
                }
                
                // Insert Coverage__c records
                if (!coveragesToInsert.isEmpty() && batchRun) {
                    try{
                        Database.SaveResult[] insCoverRes = Database.insert(coveragesToInsert, false);
                	}catch (Exception e) {
                        System.debug('Coverage Insert, An unexpected error occurred: ' + e.getMessage());
                    }
                }else{
                    totalCovIns += (!coveragesToInsert.isEmpty()) ? coveragesToInsert.size() : 0; 
                    if (!coveragesToInsert.isEmpty() && coveragesToInsert != null) {
                        coveragToInsertListCSV.addAll(coveragesToInsert);
                    }
                }
                
                //Update Account with RIA Coverage RM
                if (!accountsToUpdate.isEmpty() && !accountsToUpdate.equals(new Account()) && batchRun) {
                    try{
                        Database.SaveResult[] accToUpdateRes = Database.update(accountsToUpdate, false);
                    }catch (Exception e) {
                        System.debug('Coverage Insert, An unexpected error occurred: ' + e.getMessage());
                    }
                }else{
                    totalAccUpdate += (!accountsToUpdate.isEmpty()) ? accountsToUpdate.size() : 0;
                    if (!accountsToUpdate.isEmpty() && accountsToUpdate != null) {
                        accountsToUpdateListCSV.addAll(accountsToUpdate);
                    }
                }
                
                //Update Branch with RIA Coverage RM
                if (!branchsToUpdate.isEmpty() && batchRun) {
                    try{
                        Database.SaveResult[] branchToUpdateRes = Database.update(branchsToUpdate, false);
                    }catch (Exception e) {
                        System.debug('Coverage Insert, An unexpected error occurred: ' + e.getMessage());
                    }
                }else{
                    totalBraUpdate += (!branchsToUpdate.isEmpty()) ? branchsToUpdate.size() : 0;
                    
                    if (!branchsToUpdate.isEmpty() && branchsToUpdate != null) {
                        branchToUpdateListCSV.addAll(branchsToUpdate);
                    }
                }
            }
            else if(salesChannel == 'IBD' || salesChannel == 'Wirehouse'){
				List<PWP_National_Sales_by_Coverage__c> PWPSalesByCoverage = [SELECT Id,Name, Company__r.CKA_ID__C, Company__r.Territory__C,
                                                                            PWP_RM__c, PWP_Territory__c,
                                                                            PWP_Region__c,PWP_Postal_Code__c,PWP_Auto_Number__c, Internal_Coverage__c
                                                                            FROM PWP_National_Sales_by_Coverage__c WHERE
                                                                            Name IN :pwpPostalCodes and (GWS_Account__c = :salesChannel)];
        		
                //making map of unique id from PWP national Object 
                for(PWP_National_Sales_by_Coverage__c pwpRec: PWPSalesByCoverage) {
                    postalCodeToSalesByCoverage.put(pwpRec.PWP_Postal_Code__c, pwpRec);
                }
                
                if(postalCodeToSalesByCoverage.size() > 0){
                	for (Contact con : listContact){
                        postalCode = con.MailingPostalCode; //assigning value 
                                                
                        //IBD has no exception
                        if(salesChannel == 'IBD'){
                            postalCode = con.MailingPostalCode + '_IBD';
                        }else if(salesChannel == 'Wirehouse'){
                            //Wirehouse Exception Case
                            if(con.Account.CKA_ID__c != Null){
                                postalCode = con.MailingPostalCode + '_' + con.Account.CKA_ID__c;
                            }
                            //Wirehouse Regular Case
                            if(!postalCodeToSalesByCoverage.containsKey(postalCode)){
                                postalCode = con.MailingPostalCode;
                            }
                        }
                        
                        if(!String.isBlank(postalCode) && postalCodeToSalesByCoverage.containsKey(postalCode)) {
                            PWP_National_Sales_by_Coverage__c pwp = postalCodeToSalesByCoverage.get(postalCode);
                           if(con.Generalist_RM__c != pwp.PWP_RM__c || con.Internal_Coverage__c != pwp.Internal_Coverage__c || con.Division__c != pwp.PWP_Region__c){
                                Contact conUpdate = new Contact();
                                conUpdate.Id = con.Id;
                                   
                                if(con.Generalist_RM__c != pwp.PWP_RM__c) {conUpdate.Generalist_RM__c = pwp.PWP_RM__c;  if(!batchRun){totalRMUpdate = totalRMUpdate + 1;}}
                                //conUpdate.Territory__c = pwp.PWP_Territory__c != Null ? pwp.PWP_Territory__c : Null ;
                                if(con.Division__c != pwp.PWP_Region__c) {conUpdate.Division__c = pwp.PWP_Region__c;}
                                if(con.Internal_Coverage__c != pwp.Internal_Coverage__c) {conUpdate.Internal_Coverage__c = pwp.Internal_Coverage__c;}
                                contactsToUpdate.add(conUpdate);
                            }
                        }
                	}
                }
            }
			
			//Update Contact for RIA,IBD,Wirehouse            
            if (!contactsToUpdate.isEmpty() && batchRun) {
                try{
                    Database.SaveResult[] conToUpdateRes = Database.update(contactsToUpdate, false);
                }catch (Exception e) {
                    System.debug('Coverage Insert, An unexpected error occurred: ' + e.getMessage());
                }
            }else{
                totalContUpdate += (!contactsToUpdate.isEmpty()) ? contactsToUpdate.size() : 0;
                // Check if the list is empty
                if (!contactsToUpdate.isEmpty() && contactsToUpdate != null) {
                    contactsToUpdateListCSV.addAll(contactsToUpdate);
                }
            }
        }
    }

    global override void finish(Database.BatchableContext BC) {
        //Using this for logs
        try{
            log.addMessage('Batch job finished at: ' + System.now().format('MM/dd/yyyy HH:mm:ss', UserInfo.getTimeZone().toString()));
            if(!batchRun && salesChannel == 'RIA'){
                log.addMessage('Total Contacts to Update: ' + totalContUpdate +  ', Total RM to Update: ' + totalRMUpdate + ', Total Coverages to Delete: ' + totalCovDel + ', Total Coverages to Insert: ' + totalCovIns + 
                           ', Total Accounts to Update: ' + totalAccUpdate + ', Total Branches to Update: ' + totalBraUpdate);
            }else if(!batchRun){
                log.addMessage('Total Contacts to Update: ' + totalContUpdate + ', totalRMUpdate: ' + totalRMUpdate);
            }
            
            if(!contactsToUpdateListCSV.isEmpty()){
                List<String> csvConRows = new List<String>();
                csvConRows.add('ID,Generalist_RM__c,Division__c,Internal_Coverage__c'); // CSV header
                
                for (Contact contact : contactsToUpdateListCSV) {
                     String conRow = String.format('{0},{1},{2},{3},{4}',
                     	new List<String>{
                            contact.Id,
                            contact.Generalist_RM__c == null ? '' : contact.Generalist_RM__c,
                            contact.Division__c == null ? '' : contact.Division__c,
                            contact.Internal_Coverage__c == null ? '' : contact.Internal_Coverage__c                               
                        }
                    );
                	csvConRows.add(conRow);
                }
            	String csvConContent = String.join(csvConRows, '\n');
                csvGenerate(csvConContent, 'contactUpdate');
            }
            
            if(!accountsToUpdateListCSV.isEmpty()){
                List<String> csvAccRows = new List<String>();
                csvAccRows.add('ID,Primary_RM__c'); // CSV header
                for (Account account : accountsToUpdateListCSV) {
                     String accRow = String.format('{0},{1}',
                     	new List<String>{
                            account.Id,
                            account.Primary_RM__c == null ? '' : account.Primary_RM__c
                        }
                    );
                	csvAccRows.add(accRow);
                }
            	String csvAccContent = String.join(csvAccRows, '\n');
                csvGenerate(csvAccContent, 'AccountUpdate');
            }
            
            if(!branchToUpdateListCSV.isEmpty()){
                List<String> csvBranchRows = new List<String>();
                csvBranchRows.add('ID,RIA_Branch_Coverage__c'); // CSV header
                for (CT_PE__Office__c branch : branchToUpdateListCSV) {
                     String branchRow = String.format('{0},{1}',
                     	new List<String>{
                            branch.Id,
                            branch.RIA_Branch_Coverage__c == null ? '' : branch.RIA_Branch_Coverage__c
                        }
                    );
                	csvBranchRows.add(branchRow);
                }
            	String csvBranchContent = String.join(csvBranchRows, '\n');
                csvGenerate(csvBranchContent, 'BranchUpdate');
            }
            
            
            if(!coveragToInsertListCSV.isEmpty() || !coveragToDeleteListCSV.isEmpty()){
                List<String> csvCoverageRows = new List<String>();
                csvCoverageRows.add('ID,CT_PE__Account__c,CT_PE__Employee__c,Coverage_Role__c,Composite_Id__c'); // CSV header
                for (CT_PE__Coverage__c coverage : coveragToDeleteListCSV) {
                     String covDelRow = String.format('{0},{1},{2},{3},{4}',
                     	new List<String>{
                            coverage.Id,'','','',''
                        }
                    );
                	csvCoverageRows.add(covDelRow);
                }
                for (CT_PE__Coverage__c coverage : coveragToInsertListCSV) {
                     String covInsRow = String.format('{0},{1},{2},{3},{4}',
                     	new List<String>{
                            coverage.Id,
                            coverage.CT_PE__Account__c == null ? '' : coverage.CT_PE__Account__c,
                            coverage.CT_PE__Employee__c == null ? '' : coverage.CT_PE__Employee__c,
                            coverage.Coverage_Role__c == null ? '' : coverage.Coverage_Role__c,
                            coverage.Composite_Id__c == null ? '' : coverage.Composite_Id__c
                        }
                    );
                	csvCoverageRows.add(covInsRow);
                }
            	String csvCoverageContent = String.join(csvCoverageRows, '\n');
                csvGenerate(csvCoverageContent, 'CoverageInsertDelete');
            }
            
            
        }catch(Exception e){     
        }finally {
            log.writeLog();
            runNextInSequence();
        }
    }
    
    private void csvGenerate(String csvContent, String contactUpdate){
        // Create ContentVersion record
        ContentVersion cv = new ContentVersion();
        cv.Title = contactUpdate + '.csv';
        cv.PathOnClient = contactUpdate + '.csv';
        cv.VersionData = Blob.valueOf(csvContent);
        cv.IsMajorVersion = true;
        
        insert cv;
        
        // Get the ContentDocumentId
        cv = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id];
        
        log.addMessage(' ContentDocumentId ' + contactUpdate + ': ' + cv);
    }
    
    private void setup() {
        salesChannel = Null;
        batchRun = false;
        totalContUpdate = 0;
        totalCovDel = 0;
        totalCovIns = 0;
        totalAccUpdate = 0;
        totalBraUpdate = 0;
        totalRMUpdate = 0;
        contactsToUpdateListCSV = new List<Contact>();
        accountsToUpdateListCSV = new List<Account>();
        branchToUpdateListCSV = new List<CT_PE__Office__c>();
        coveragToInsertListCSV = new List<CT_PE__Coverage__c>();
        coveragToDeleteListCSV = new List<CT_PE__Coverage__c>();
        //his Invester Flow's standard structure
        log = new CT_PE.EventLogger('Batch Apex', SystemBatchJobName);
        List<CT_PE__System_Batch_Job__c> systemBatchJob = [
            SELECT Id, Name, CT_PE__Job_Parameters__c, CT_PE__Active__c, CT_PE__Apex_Class__c, CT_PE__Last_Query_Date_Time__c, CT_PE__Frequency_Minutes__c, CT_PE__Next_Run__c, CT_PE__Last_Trigger_Id__c, 
            	   CT_PE__Query_Where_Clause__c, CT_PE__Related_Query_Where_Clause__c, CT_PE__Batch_Iterator_Type__c, CT_PE__Scope_Size__c
            FROM CT_PE__System_Batch_Job__c
            WHERE CT_PE__Active__c = TRUE AND Name = :SystemBatchJobName
            LIMIT 1
        ];
        
        if (systemBatchJob.size() > 0) {
            jobDefinition = systemBatchJob.get(0);
            log.log.CT_PE__System_Batch_Job__c = jobDefinition.Id;
            log.addMessage('Starting run of '+systemBatchJobName+' at '+System.now().format('MM/dd/yyyy HH:mm:ss', UserInfo.getTimeZone().toString()));
            
            /* List<AsyncApexJob> lastTimeBtchRun = [SELECT Id, Status, CompletedDate, JobType, ApexClass.Name FROM AsyncApexJob WHERE JobType = 'BatchApex' AND Status = 'Completed' 
                                                  AND ApexClass.Name = : jobDefinition.CT_PE__Apex_Class__c ORDER BY CompletedDate DESC LIMIT 1];
				*/

            if(!String.isBlank(jobDefinition.CT_PE__Job_Parameters__c)){
                
                log.addMessage('Job Parameters: ' + jobDefinition.CT_PE__Job_Parameters__c);
                jobParameters = jobDefinition.CT_PE__Job_Parameters__c;
                // Deserialize JSON string into a Map
                Map<String, Object> jobParaMap = (Map<String, Object>) JSON.deserializeUntyped(jobDefinition.CT_PE__Job_Parameters__c);
                //	String startDateStr;
                try {
                    // Retrieve values from the Map
                    salesChannel = (String) jobParaMap.get('salesChannel');
                    //startDateStr =(String) jobParaMap.get('lastModified');
                    
                    String batchRunString = (String) jobParaMap.get('batchRun');
                    batchRun = batchRunString == 'true' ? true : false;
                    
                    // Debug output to verify values
                    /*
                    if(String.isNotBlank(startDateStr)){//if we have inputs from UI
                        lastRunDateTime = Datetime.valueOf(startDateStr);
                        log.addMessage('Last Job Run time: '+lastRunDateTime);
                    }else if(systemBatchJob.size() > 0){//if we don't have inputs from UI, take last run time
                        if(lastTimeBtchRun != Null && lastTimeBtchRun[0].CompletedDate != Null){
                            lastRunDateTime = !Test.isRunningTest() ? lastTimeBtchRun[0].CompletedDate : lastTimeBtchRun[0].CompletedDate.addHours(-1);
                            log.addMessage('JobLast Run time: '+lastRunDateTime);
                        }
                    }else{//if we don't have inputs from UI and last run time just take current time so batch doesn't fail
                        lastRunDateTime = !Test.isRunningTest() ? DateTime.valueOf(System.now()) : DateTime.valueOf(System.now().addHours(-1)) ;
                        log.addMessage('Job Last Run Not Found. Taking current date time: ' + lastRunDateTime);
                    } */
                }catch (Exception e) {
                    // Date parsing failed, dateString is not a valid date or in incorrect format
                    //lastRunDateTime = !Test.isRunningTest() ? DateTime.valueOf(System.now()) : DateTime.valueOf(System.now().addHours(-1)) ;
                    //log.addMessage('Job Last Run Not Found. Taking current date time Catch: ' + lastRunDateTime);
                    log.addMessage('Batch Parameter Fatching error: ' + e);
                }
            } else {
                log.addMessage('Job ran with no parameters.');
            }
            
            if(!String.isBlank(jobDefinition.CT_PE__Query_Where_Clause__c)){
                queryWhereClause = jobDefinition.CT_PE__Query_Where_Clause__c;
                log.addMessage('Job Parameters: '+jobDefinition.CT_PE__Query_Where_Clause__c);
            } else {
                log.addMessage('Job ran with no Where Clause.');
            }
        } else {
            log.addError('Failed to locate job with name: ' + SystemBatchJobName);
        }
        log.writeLog();
    }
}