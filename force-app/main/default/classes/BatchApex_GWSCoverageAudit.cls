/**
* @author          : Mahesh Dobariya
* @createdDate     : 10-15-2024
* @testClass       : BatchApex_GWSCoverageAudit
* @description     : Create records on GWS_Coverage_Audit__c
* @Last Modified: 10-14-2024 - Mahesh Dobariya - RIA Analysis Model
* @Last Modified: 10-15-2024 - Mahesh Dobariya - Added Null composite_id Check before add coverage record to list
* @Last Modified: 01-22-2024 - Mahesh Dobariya - Plus-2688
* @Last Modified: 02-20-2025 - Mahesh Dobariya - Plus-3229, Plus-3229 - Clone IBD and Wirehouse logic same as BatchApex_PWPZipCodeToContacts
* @Last Modified: 05-05-2025 - Mahesh Dobariya - Plus-3753 Company Region field logic using COverage object//  Rollbacked
* @Last Modified: 05-22-2025 - Mahesh Dobariya - Plus-4139 IBD/Wire run on mapping change or Contact's postalcode change
**/

@JsonAccess(serializable='always' deserializable='always')
global with sharing class BatchApex_GWSCoverageAudit extends CT_PE.BatchApex_Base_Job implements Database.Stateful {
    
    public String salesChannel;
    private Integer totalCovAuditInsSuc;
    private Integer totalCovAuditInsFail;

	global override  Database.QueryLocator start(Database.BatchableContext bc) {
        salesChannel = '';
        totalCovAuditInsSuc = 0;
        totalCovAuditInsFail = 0;
        super.initialize();//to connect with System Batch Job
        
        if (jobParameters.containsKey('salesChannel')) {
            salesChannel = string.valueOf(jobParameters.get('salesChannel'));
        }
        
        //initialize();//commented 02072025
        if(log == null) {
            log = new CT_PE.EventLogger('BatchApex_GWSCoverageAudit', 'Batch Apex');
            statistics = new BatchApex_Statistics();
            statistics.StartTime = Datetime.now();
            log.addMessage('Starting to run the GWS Coverage Audit Creation - Job started at ' + statistics.StartTime);
        }
        log.addMessage('Job Id: '+ bc.getJobId());
        log.addMessage('Job salesChannel: '+ salesChannel);
        
        
		//First query for salesChannel == 'RIA' 
		if(salesChannel == 'RIA'){
            String queryLocatorRIA = 'SELECT Id,Name, Generalist_RM__c, Internal_Coverage__c, AccountId, Account.Name, Account.BillingPostalCode, Account.RIA_Coverage_Model__c, Account.Relationship_Manager__c,  ' +
                ' Account.RIA_Company_Coverage__c, Account.Primary_RM__c, Account.Company_Id__c, Account.Company_Coverage_Override__c, Account.CKA_ID__c, CT_PE__Office__c, CT_PE__Office__r.CT_PE__Office_Postal_Code__c, ' +
                ' CT_PE__Office__r.RIA_Branch_Coverage__c,Division__c, CT_PE__Office__r.CT_PE__Account__r.GWS_Account__c, Account.Account_GWS_Region__c ' +
                ' FROM Contact ' +
                ' Where  Account.GWS_Account__c = \'RIA\' AND Account.RIA_Coverage_Model__c != Null AND Contact_Coverage_Override__c = False ' + 
                ' ORDER by LastModifiedDate  DESC';
			
			return Database.getQueryLocator(queryLocatorRIA);
		}else if(salesChannel == 'IBD' || salesChannel == 'Wirehouse'){
            //Same as BatchApex_PWPZipCodeToContacts, removed 1 territory condition as per Drew's request
            String queryLocatorIBD = 'SELECT Id, Generalist_RM__c, MailingPostalCode, RecordType.Name, Territory__c, Division__c, CPG_Type__c, Account.CKA_ID__c, Account.GWS_Account__c,Internal_Coverage__c ' +
                	' FROM Contact ' +
					' where Account.GWS_Account__c = :salesChannel AND RecordType.DeveloperName = \'FA_Contact\' AND MailingPostalCode != NULL ' + 
                	' AND CPG_Type__c != \'Home Office\' and GWS_Is_House_Account__c != True AND Contact_Coverage_Override__c = False ' +
                	' AND (Account.Territory__C != \'107865\' AND Account.Territory__C != \'US PWP - RIA\')   ' + 
                	' ORDER BY LastModifiedDate DESC ';
            
        	return Database.getQueryLocator(queryLocatorIBD);
		}else{return null;}
		
	}

	global override void execute (Database.BatchableContext bc, List<sObject> scope) {
        // Check if scope is null or empty
        if (scope == null || scope.isEmpty() ) {
            System.debug('Scope is null or empty, skipping this batch execution.');
            log.addMessage('Error: Scope is null or empty, skipping this batch execution.');
            return; // Exit early if no records to process
        }
        		
        //Variables using in entire class
		List<Contact> listContact = (List<Contact>) scope; //simply retriving contacts with very basic conditions so we should get data all the times
		List<Contact> contactsToUpdate = new List<Contact>();
        List<GWS_Coverage_Audit__c> coverageAuditConList = new List<GWS_Coverage_Audit__c>();//this is Main list for final insert on Audit table
		List<Account> accountsToUpdate = new List<Account>();
		List<CT_PE__Office__c> branchsToUpdate = new List<CT_PE__Office__c>();
		Map<String, PWP_National_Sales_by_Coverage__c> postalCodeToSalesByCoverage = new Map<String, PWP_National_Sales_by_Coverage__c>();
		Map<Id, GWS_Coverage_Audit__c> accountCoverageMap = new Map<Id, GWS_Coverage_Audit__c>();//Will use this to store new coverage recorde with AccountId
        Map<Id, GWS_Coverage_Audit__c> accountRegionMap = new Map<Id, GWS_Coverage_Audit__c>();//Will use this to store new Account Region recorde with AccountId
		Map<String, ID> coverageMap = new Map<String, ID>();
		Set<String> pwpPostalCodes = new Set<String>();
		Set<Id> accListRIACover = new Set<Id>();
		Set<Id> branchListRIACover = new Set<Id>();
		
		String postalCode = Null;
		String postalCodeBranch = Null;
		String postalCodeCompany = Null;
		String postalCodeOverride = Null;
		String branchRM = Null;
        String coverageRoute = Null;
		Boolean updateCon = false;
        String Composite_Id = Null;
		
		//Create list of postalcode to get related data from PWP National Sales Coverage records
		if(salesChannel == 'RIA'){
			for (Contact con : listContact){
                //We have bad data so it's good to filter with postalcode length = 5
				if (con.Account.RIA_Coverage_Model__c == 'Company'  && !String.isBlank(con.Account.BillingPostalCode) && con.Account.BillingPostalCode.length() == 5) {
					pwpPostalCodes.add(con.Account.BillingPostalCode);
				}else if(con.Account.RIA_Coverage_Model__c == 'Branch' && !String.isBlank(con.CT_PE__Office__r.CT_PE__Office_Postal_Code__c) && con.CT_PE__Office__r.CT_PE__Office_Postal_Code__c.length() == 5){
					pwpPostalCodes.add(con.CT_PE__Office__r.CT_PE__Office_Postal_Code__c);
					pwpPostalCodes.add(con.Account.BillingPostalCode);
				}
			}
		}
        if(salesChannel == 'IBD' || salesChannel == 'Wirehouse'){
            for (Contact con : listContact){
                //We have bad data so it's good to filter with postalcode length = 5
                if(con.MailingPostalCode != null && con.MailingPostalCode.length() == 5){ pwpPostalCodes.add(con.MailingPostalCode);}
            }
        }
		
		if(pwpPostalCodes!= Null){
			//if(salesChannel == 'RIA'){
                //Retrive PWP Coverage object record based on Sales Channel and postalcode to assign correct GWS RM, Coverage Record, Branch, etc.
				List<PWP_National_Sales_by_Coverage__c> PWPSalesByCoverage = [SELECT Id,Name,PWP_Postal_Code__c, Company__C,PWP_RM__c,PWP_RM__r.Name, PWP_RM__r.HRDM_Id__c, 
																			  PWP_Region__c, Internal_Coverage__c, PWP_Territory__c
																			FROM PWP_National_Sales_by_Coverage__c WHERE
																			Name IN :pwpPostalCodes and GWS_Account__c = :salesChannel];
            
				//making map of unique id from PWP national Object 
				for(PWP_National_Sales_by_Coverage__c pwpRec: PWPSalesByCoverage) {
					postalCodeToSalesByCoverage.put(pwpRec.PWP_Postal_Code__c, pwpRec);//creating this Map because we need PWP Coverage unique records based on postalcode
				}
            
				if(postalCodeToSalesByCoverage.size() > 0 ){
					for (Contact con : listContact){
						//make it null or False so previous postalcode doesn't execute for next
						postalCode = Null;
                        coverageRoute = Null;
                        updateCon = False;
                        PWP_National_Sales_by_Coverage__c  pwp ;//This if for multiporpose
                        PWP_National_Sales_by_Coverage__c  pwpBranch ;//if require diffrent fro branch
                        PWP_National_Sales_by_Coverage__c  pwpCompany ;//if require for Coverage
                        PWP_National_Sales_by_Coverage__c  pwpOverride ;//if company id exception the for coverage
                        
                        GWS_Coverage_Audit__c coverageAuditCon = new GWS_Coverage_Audit__c();
                        GWS_Coverage_Audit__c coverageAuditAcc = new GWS_Coverage_Audit__c();
                        GWS_Coverage_Audit__c coverageAuditBra = new GWS_Coverage_Audit__c();
                        
                        //RIA PWP Record Selection
                        if(salesChannel == 'RIA'){
                            postalCodeOverride = Null;
                            postalCodeBranch = Null;
                            postalCodeCompany = Null;
                            branchRM = Null; 
                            Composite_Id = Null;
                            
                            
                            //create unique postacode same as pwp.PWP_Postal_Code__c to select PWP national record
                            //This is to Create Coverage record for exception company
                            if (con.Account.Company_Coverage_Override__c == true && !String.isBlank(con.Account.CKA_ID__c) && !String.isBlank(con.Account.BillingPostalCode)) {
                                postalCodeOverride = con.Account.BillingPostalCode + '_RIA_' + con.Account.CKA_ID__c;//RIA exception
                            }
                            //This is to Create Coverage record and apply to Contacts where RIA model = Company
                            if(con.Account.RIA_Coverage_Model__c == 'Company' && !String.isBlank(con.Account.BillingPostalCode)){
                                postalCodeCompany = con.Account.BillingPostalCode + '_RIA';
                            }else if(con.Account.RIA_Coverage_Model__c == 'Branch'){
                                //This is to Create Coverage record and apply to Contacts as well as Branch where RIA model = Branch
                                if(!String.isBlank(con.CT_PE__Office__r.CT_PE__Office_Postal_Code__c)){postalCodeBranch = con.CT_PE__Office__r.CT_PE__Office_Postal_Code__c + '_RIA';}//for Branch and Contact
                                if(!String.isBlank(con.Account.BillingPostalCode)){postalCodeCompany = con.Account.BillingPostalCode + '_RIA';}//For Coverage record
                            }
                            
                            //Line-1 For these 3 lines order is important so don't chnage the order
                            if(!String.isBlank(postalCodeBranch) && postalCodeToSalesByCoverage.containsKey(postalCodeBranch)){pwpBranch = postalCodeToSalesByCoverage.get(postalCodeBranch);}//Order 1, This is Branch Model apply to Branch and Contact
                            if(!String.isBlank(postalCodeCompany) && postalCodeToSalesByCoverage.containsKey(postalCodeCompany)){pwpCompany = postalCodeToSalesByCoverage.get(postalCodeCompany);}//Order 2, This is Company model apply to Company/Coverage and Contact
                            if(!String.isBlank(postalCodeOverride) && postalCodeToSalesByCoverage.containsKey(postalCodeOverride)){pwpOverride = postalCodeToSalesByCoverage.get(postalCodeOverride);}//Order 3, this is always for Company Exception for Company/Coverage only
                            
                        
                            if(con.Account.RIA_Coverage_Model__c == 'Company' && pwpCompany != null){ pwp = pwpCompany; coverageRoute += ', RIA_Coverage_Model__c = Company(' + pwpCompany.id + ')';}
                            else if(con.Account.RIA_Coverage_Model__c == 'Branch' && pwpBranch != null ){ pwp = pwpBranch; coverageRoute += ', RIA_Coverage_Model__c = Branch(' + pwpBranch.id + ')';}
                        }
                        
                        //IBD PWP Record Selection
                        if(salesChannel == 'IBD'){
                            postalCode = con.MailingPostalCode + '_IBD';
                            pwp = postalCodeToSalesByCoverage.get(postalCode);
                            if(pwp != Null){coverageRoute = 'GWS National Sales Coverages ID: ' +  pwp.id;}
                        }
                        
                        //Wirehouse PWP Record Selection
                        if(salesChannel == 'Wirehouse'){
                            if(con.Account.CKA_ID__c != null){
                                //For wirehouse Exception like NY, NJ area
                                postalCodeOverride = con.MailingPostalCode + '_' + con.Account.CKA_ID__c;
                                pwp = postalCodeToSalesByCoverage.get(postalCodeOverride); 
                            }if(pwp == Null){
                                //For wirehouse Non Exception
                                pwp = postalCodeToSalesByCoverage.get(con.MailingPostalCode); 
                            }if(pwp != Null){coverageRoute = 'GWS National Sales Coverages ID: ' +  pwp.id;}
                        }
                        
                        //We want to use same pwp list for Contact, Branch and Coverage that why we are doing below if condition logic 
						//Contact record validation, if GWS RM, Internal Coverage, Region or Hybrid need to change(find incorrect) then it will create coverageAuditCon and we will add coverageAuditCon to coverageAuditConList
						if(pwp != null){
							if(pwp.PWP_RM__c != con.Generalist_RM__c){
                                coverageAuditCon.GWS_RM__c = con.Generalist_RM__c;
                                coverageAuditCon.GWS_RM_New__c = pwp.PWP_RM__c;
                                updateCon = true; 
                            }
							if(pwp.PWP_Region__c != con.Division__c){coverageAuditCon.Region_New__c = pwp.PWP_Region__c; coverageAuditCon.Region__c = con.Division__c; updateCon = true; }
							if(pwp.Internal_Coverage__c != con.Internal_Coverage__c){coverageAuditCon.Internal_Coverage_New__c = pwp.Internal_Coverage__c; coverageAuditCon.Internal_Coverage__c = con.Internal_Coverage__c; updateCon = true; }                            
                            //these fields we have in IBD and Wirehouse only
                            if(salesChannel == 'IBD' || salesChannel == 'Wirehouse'){
                                if(pwp.PWP_Territory__c != con.Territory__c){coverageAuditCon.Territory_New__c = pwp.PWP_Territory__c; coverageAuditCon.Territory__c = con.Territory__c; updateCon = true;}
                                if(con.CPG_Type__c == Null){
                                    coverageAuditCon.GWS_Contact_Type_New__c = 'Financial Advisor'; updateCon = true;
                                }
                            }
                            
                            
						}
                        //Contact record if validation = true(Need to update) the add to Audit record 
                        if(updateCon == true) {
                            coverageAuditCon.Record_Id__c = con.Id + '_Contact';
                            coverageAuditCon.Contact_ID__c = con.Id;
                            coverageAuditCon.Object_Name__c = 'Contact';
                            coverageAuditCon.Action__c = 'Update';
                            coverageAuditCon.Status__c = 'Ready';
                            coverageAuditCon.Sales_Channel__c = salesChannel;
                            coverageAuditCon.Coverage_Route__c = coverageRoute;
							coverageAuditConList.Add(coverageAuditCon);
						}
						
                        //Coverage For RIA only
            			if(salesChannel == 'RIA'){
                            //Identify Right PWP record again
                            if(con.Account.Company_Coverage_Override__c == true && pwpOverride != null){ pwp = pwpOverride; coverageRoute += 'Company_Coverage_Override__c = true(' + pwpOverride.id + ')';}
                            else if(con.Account.Company_Coverage_Override__c != true && pwpCompany != null){ pwp = pwpCompany; coverageRoute += 'Company_Coverage_Override__c = False(' + pwpCompany.id + ')';}
                            //Coverage record for all the companies then we will identify dow e ahve existing coverage record or not, we are using accountCoverageMap to add sigle record for a company
                            if(pwp != null){
                                /*   RIA Region Update on Account 0521add
                                if(pwp.PWP_Region__c != con.Account.Account_GWS_Region__c && !accListRIACover.contains(con.AccountId)){
                                    coverageAuditAcc.GWS_Region_Company_New__c = pwp.PWP_Region__c;
                                    coverageAuditAcc.GWS_Region_Company__c = con.Account.Account_GWS_Region__c;
                                    coverageAuditAcc.Account_Id__c = con.AccountId;
                                    coverageAuditAcc.Record_Id__c = con.AccountId + '_Account';
                                    coverageAuditAcc.Object_Name__c = 'Account';
                                    coverageAuditAcc.Action__c = 'Update';
                                    coverageAuditAcc.Coverage_Route__c = coverageRoute;
                                    coverageAuditAcc.Status__c = 'Ready';
                                    coverageAuditAcc.Sales_Channel__c = 'RIA';
                                    
                                    coverageAuditConList.Add(coverageAuditAcc);// Add to main list
                                    accListRIACover.add(con.AccountId); // to avoid duplicate Account in the list
                                }*/
                                if(!String.isBlank(con.Account.Company_Id__c)  && !accountCoverageMap.containsKey(con.AccountId)){
                                    //Company_Id__c on coverage has specific format CompanyID_HRDMID_Role, In our case Role  = Generalist RM
                                    GWS_Coverage_Audit__c gwsAudit = New GWS_Coverage_Audit__c();
                                    if(pwp.PWP_RM__c != null && !String.isBlank(pwp.PWP_RM__r.HRDM_Id__c) && !String.isBlank(con.Account.Company_Id__c)){
                                        Composite_Id = con.Account.Company_Id__c + '_' + pwp.PWP_RM__r.HRDM_Id__c + '_' +'Generalist RM';
                                    }else if(pwp.PWP_RM__c == null && !String.isBlank(con.Account.Company_Id__c)){
                                        Composite_Id = con.Account.Company_Id__c + '__' +'Generalist RM';
                                    }
                                    
                                    if(Composite_Id != Null){
                                        gwsAudit.put('Account_Id__c', con.AccountId);//required for coverage record
                                        gwsAudit.put('Composite_ID__c', Composite_Id);//required for coverage record
                                        gwsAudit.put('GWS_RM_New__c', pwp.PWP_RM__c);//required for coverage record
                                        gwsAudit.put('Coverage_Role__c', 'Generalist RM');//required for coverage record
                                        //gwsAudit.put('GWS_Region_Company_New__c', pwp.PWP_Region__c);//required for coverage record 0521remove
                                        gwsAudit.put('Coverage_Route__c', coverageRoute);// tracking purpose
                                    }
                                    // Store the SObject in the map
                                    accountCoverageMap.put(con.AccountId, gwsAudit);//Need in to identify unique records
                                    coverageMap.put(Composite_Id,con.AccountId);//Need in to identify unique records
                                }
                            }
                            
                            //Branch udpate, on Branch we update only 1 field is RIA_Branch_Coverage__c based on branch postalcode and suggeted RM from PWP Coverage record
                            if(con.Account.RIA_Coverage_Model__c == 'Branch'  && pwpBranch != Null && con.CT_PE__Office__r.CT_PE__Account__r.GWS_Account__c == 'RIA' && !branchListRIACover.contains(con.CT_PE__Office__c) && pwpBranch.PWP_RM__c != con.CT_PE__Office__r.RIA_Branch_Coverage__c){
                               	coverageAuditBra.GWS_RM__c = con.CT_PE__Office__r.RIA_Branch_Coverage__c;
                                coverageAuditBra.GWS_RM_New__c = pwpBranch.PWP_RM__c;
                                coverageAuditBra.Record_Id__c = con.CT_PE__Office__c + '_Branch';
                                coverageAuditBra.Object_Name__c = 'Branch';
                                coverageAuditBra.Action__c = 'Update';
                                coverageAuditBra.Coverage_Route__c = coverageRoute;
                                coverageAuditBra.Status__c = 'Ready';
                                coverageAuditBra.Sales_Channel__c = 'RIA';
                                
                                coverageAuditConList.Add(coverageAuditBra);// Add to main list
                                branchListRIACover.add(con.CT_PE__Office__c); // to avoid duplicate branch in the list
                            }
                    	}
					}
				}

                //Coverage For RIA only
            	if(salesChannel == 'RIA'){
                    //this is to identify Coverage record changes, accountCoverageMap contain all new expected coverage records
                    if(accountCoverageMap.size() > 0){
                        List<CT_PE__Coverage__c> existingCoverages = [SELECT Id,Composite_Id__c, CT_PE__Account__c,CT_PE__Employee__c,Coverage_Role__c FROM CT_PE__Coverage__c WHERE CT_PE__Account__c IN :accountCoverageMap.keySet() AND (CT_PE__Account__r.RIA_Coverage_Model__c != Null) AND  Coverage_Role__c = 'Generalist RM'	
                                                AND CT_PE__Account__r.GWS_Account__c = 'RIA'];
                        Map<Id, GWS_Coverage_Audit__c> removedCoverageMap = new Map<Id, GWS_Coverage_Audit__c>(); 

                        // Step 3: Prepare list for new Coverage__c records, remove if coverage record is already exisitng or delete exisiting coverage if it's not match the new list
                        for(CT_PE__Coverage__c covDel : existingCoverages){
                            if(coverageMap.containsKey(covDel.Composite_Id__c)){
                                /* //0521remove
                                if(accountCoverageMap.containsKey(covDel.CT_PE__Account__c)){
                                    GWS_Coverage_Audit__c coverageAuditCovNew = accountCoverageMap.get(covDel.CT_PE__Account__c);
                                    
									if(covDel.GWS_Region_Company__c != coverageAuditCovNew.GWS_Region_Company_New__c){
                                        GWS_Coverage_Audit__c coverageAuditCovUpdate = new GWS_Coverage_Audit__c();
                                        
                                        coverageAuditCovUpdate.Record_Id__c = covDel.Id + '_Coverage_Update';
                                        coverageAuditCovUpdate.Coverage_Id__c = covDel.Id;
                                        coverageAuditCovUpdate.Account_Id__c = covDel.CT_PE__Account__c;
                                        coverageAuditCovUpdate.Composite_ID__c = covDel.Composite_Id__c;
                                        coverageAuditCovUpdate.GWS_Region_Company_New__c = coverageAuditCovNew.GWS_Region_Company_New__c;
                                        coverageAuditCovUpdate.GWS_Region_Company__c = covDel.GWS_Region_Company__c;
                                        coverageAuditCovUpdate.Object_Name__c = 'Coverage';
                                        coverageAuditCovUpdate.Action__c = 'Update';
                                        coverageAuditCovUpdate.Status__c = 'Ready';
                                        coverageAuditCovUpdate.Sales_Channel__c = 'RIA';
                                        coverageAuditCovUpdate.Coverage_Route__c = coverageAuditCovNew.Coverage_Route__c;
                                        
                                        coverageAuditConList.Add(coverageAuditCovUpdate);
                                    }
                                } */
                                removedCoverageMap.put(covDel.CT_PE__Account__c, accountCoverageMap.get(covDel.CT_PE__Account__c));    
                                accountCoverageMap.remove(covDel.CT_PE__Account__c);//remove from new expectation if already exisit
								
								
                            }else{
                                GWS_Coverage_Audit__c coverageAuditCovDel = new GWS_Coverage_Audit__c();
                                GWS_Coverage_Audit__c coverageAuditCovNew = new GWS_Coverage_Audit__c();
                                if(accountCoverageMap.containsKey(covDel.CT_PE__Account__c)){
                                    coverageAuditCovNew =  accountCoverageMap.get(covDel.CT_PE__Account__c);
                                }else{
                                    coverageAuditCovNew =  removedCoverageMap.get(covDel.CT_PE__Account__c);
                                }
                                
                                coverageAuditCovDel.Record_Id__c = covDel.Id + '_Coverage';
                                coverageAuditCovDel.Coverage_Id__c = covDel.Id;
                                coverageAuditCovDel.Account_Id__c = covDel.CT_PE__Account__c;
                                coverageAuditCovDel.GWS_RM__c = covDel.CT_PE__Employee__c;
                                coverageAuditCovDel.Coverage_Role__c = covDel.Coverage_Role__c;
                                coverageAuditCovDel.Composite_ID__c = covDel.Composite_Id__c;
                                //coverageAuditCovDel.GWS_Region_Company__c = covDel.GWS_Region_Company__c; //0521remove
                                coverageAuditCovDel.Object_Name__c = 'Coverage';
                                coverageAuditCovDel.Action__c = 'Delete';
                                coverageAuditCovDel.Status__c = 'Ready';
                                coverageAuditCovDel.Sales_Channel__c = 'RIA';
                                coverageAuditCovDel.Coverage_Route__c = coverageAuditCovNew.Coverage_Route__c;
                                coverageAuditConList.Add(coverageAuditCovDel);
                            }
                        }

                        //Finally Prepare COverage Insert List 
                        if(accountCoverageMap.size() > 0){
                            for(GWS_Coverage_Audit__c covIns : accountCoverageMap.values()){
                                if(covIns.Composite_Id__c != Null){
                                    covIns.Record_Id__c = covIns.Composite_Id__c;// tracking purpose, On audit tracking we use composite_id for this field because it's insert for now we don't have SF ID
                                    covIns.Object_Name__c = 'Coverage';
                                    covIns.Action__c = 'Insert';
                                    covIns.Status__c = 'Ready';
                                    covIns.Sales_Channel__c = 'RIA';
                                    
                                    coverageAuditConList.Add(covIns);
                                }
                            }
                        }
                    }
               }
            
                //Find the Panding Coverage Records
                if (coverageAuditConList.size() > 0 ){
                    
                    List<GWS_Coverage_Audit__c> coverageAuditConListReady = [SELECT Id,Record_Id__c from GWS_Coverage_Audit__c 
                                                                             where Status__c = 'Ready' AND Record_Id__c != Null and Sales_Channel__c  = :salesChannel order by LastModifiedDate ];
                    Set<String> setReadyCovAuditCompIds = new Set<String>();
                    if(!coverageAuditConListReady.isEmpty()){
                        //Making set of unique ids
                        for(GWS_Coverage_Audit__c covAuditConListReady : coverageAuditConListReady){
                            if(covAuditConListReady != null ){
                                setReadyCovAuditCompIds.add(covAuditConListReady.Record_Id__c);
                            }
                        }
                        
                        //Comparing these records to New list if we have in ready stage we don't want duplicate entry
                        for (Integer i = coverageAuditConList.size() - 1; i >= 0; i--) {
                            if (setReadyCovAuditCompIds.contains(coverageAuditConList[i].Record_Id__c)) {
                                //here we are getting final list of Audit Coverage Insert
                                coverageAuditConList.remove(i);
                            }
                        }
                    }
                }
                
                //Insert Coverage Audit
                if (coverageAuditConList.size() > 0 ) {
                    try{
						Database.SaveResult[] insCoverageAudit = Database.Insert(coverageAuditConList, false);
                        // Handle insert results
                        for(Integer i=0; i < insCoverageAudit.size(); i++) {
                            if (insCoverageAudit[i].isSuccess()) {
                                totalCovAuditInsSuc += 1;
                            }else{
                                totalCovAuditInsFail += 1;
                            }
                        }
					}catch (Exception e) {
						System.debug('Coverage Audit Insert, An unexpected error occurred: ' + e.getMessage());
					}
                    
                }
			//}
		}
	}

	global override void finish(Database.BatchableContext BC) {
        //just inserting some batch details or Error
        try {
            //statistics.EndTime = Datetime.now();
        } catch (Exception e) {
            log.addError('Exception: ' + e.getMessage() + ' [ line ' + e.getLineNumber()  + ' ]\r\n', 'Alert', 'BatchApex_PWPZipCodeToContacts', 'finish');
        } finally {
            log.addMessage('Total Coverage Audit Record Inserted:  ' + totalCovAuditInsSuc);
            log.addMessage('Total Coverage Audit Record Inserted:  ' + totalCovAuditInsFail);
            log.addMessage('Finished job at ' + Datetime.now());
            
            log.writeLog();
            runNextInSequence();
        }

	}


}