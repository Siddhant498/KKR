public with sharing class Investment_Trigger_Handler {

    private static final string CAPITAL_CALLS_DISTRIBUTIONS = 'Capital Calls/Distributions';
    private static final string GENERAL_INFORMATION = 'General Information';
    private static final string REGULATORY_LEGAL = 'Regulatory & Legal';
    private static final string REPORTING = 'Reporting';
    private static final string TAX_DOCUMENTS = 'Tax Documents';
    private static final string DECISION_MAKER = 'Decision Maker';
    private static final string FATCA = 'FATCA';
    //Added this line by Hyma(FECS-5294)
    private static final string PORTFOLIO_COMPANY_DOCS = 'Portfolio Company Documents';
    //Added This line by HYMA(FECS-6662)
    private static final string WIRE_INSTRUCTIONS = 'Wire Instructions';

    public void assignInvestmentUniqueId(List<CT_PE__Finaccount__c> lstInvestments) {
        Set<Id> setAccountVehicleIds = new Set<Id>();
        Set<Id> setFundVehicleIds = new Set<Id>();
        for (CT_PE__Finaccount__c investment : lstInvestments) {
            if (investment.CT_PE__Account_Vehicle__c != null) {
                setAccountVehicleIds.add(investment.CT_PE__Account_Vehicle__c);
            }
            if (investment.CT_PE__Fund_Vehicle__c != null) {
                setFundVehicleIds.add(investment.CT_PE__Fund_Vehicle__c);
            }
        }

        Map<Id, String> mapAccountVehicle_IRISId = new Map<Id, String>();
        Map<Id, String> mapFundVehicle_PCMSId = new Map<Id, String>();
        if (setAccountVehicleIds.size() > 0) {
            for (CT_PE__Account_Vehicle__c accountVehicle : [select Id, IRIS_ID__c from CT_PE__Account_Vehicle__c where Id in :setAccountVehicleIds]) {
                mapAccountVehicle_IRISId.put(accountVehicle.Id, accountVehicle.IRIS_ID__c);
            }
        }
        if (setFundVehicleIds.size() > 0) {
            for (CT_PE__Fund_Vehicle__c fundVehicle : [select Id, PCMS_ID__c from CT_PE__Fund_Vehicle__c where Id in :setFundVehicleIds]) {
                mapFundVehicle_PCMSId.put(fundVehicle.Id, fundVehicle.PCMS_ID__c);
            }
        }

        for (CT_PE__Finaccount__c investment : lstInvestments) {
            investment.Unique_ID__c = mapAccountVehicle_IRISId.get(investment.CT_PE__Account_Vehicle__c) + '_' + mapFundVehicle_PCMSId.get(investment.CT_PE__Fund_Vehicle__c);
        }
    }

    public void flagInvestmentsWithoutPermissions(List<CT_PE__Finaccount__c> lstInvestments) {
        Set<String> setIrisIds = new Set<String>();
        Set<Id> setFundIds = new Set<Id>();
        List<CT_PE__Finaccount__c> lstFilteredInvestments = new List<CT_PE__Finaccount__c>();
        Set<Id> setInvestorIds = new Set<Id>();
        for (CT_PE__Finaccount__c investment : lstInvestments) {
            //if (investment.Active_Investor__c && investment.CreatedDate > system.today().addDays(-7) && investment.CT_PE__Account_Vehicle__c != null) {
            lstFilteredInvestments.add(investment);
            if (investment.IRIS_Id__c != null)
                setIrisIds.add(investment.IRIS_Id__c);
            if (investment.CT_PE__Fund_Vehicle__c != null)
                setFundIds.add(investment.CT_PE__Fund_Vehicle__c);
            setInvestorIds.add(investment.CT_PE__Account_Vehicle__c);
            // }
        }

        //Set<String> setInvestorTypes = new Set<String>{'Co-invest', 'SMA', 'Aggregator', 'AIV', 'Blocker', 'Discretionary', 'Feeder', 'Balance Sheet', 'GP Vehicle', 'KKR Entity', 'GP'};
        Map<Id, CT_PE__Account_Vehicle__c> mapInvestors = new Map<Id, CT_PE__Account_Vehicle__c>([select Id, Investor_Type__c from CT_PE__Account_Vehicle__c where Id in :setInvestorIds]);// and Investor_Type__c not in :setInvestorTypes]);
       

        Map<String, Set<String>> mapType_InternalPermissions = new Map<String, Set<String>>();
        Map<String, Set<String>> mapType_NotInternalPermissions = new Map<String, Set<String>>();
        for (CT_PE__Permission__c permission : [select Id, CT_PE__Contact__c, CT_PE__Contact__r.PCMS_Contact_Type__c, CT_PE__Contact__r.Contact_Sub_Type__c, IRIS_ID__c, CT_PE_Fund_Vehicle__c, CT_PE__Permission_Type__r.Name from CT_PE__Permission__c where IRIS_Id__c in :setIrisIds and CT_PE_Fund_Vehicle__c in :setFundIds and CT_PE__Alert_Status__c='Active']) {
            if (permission.CT_PE__Contact__r.PCMS_Contact_Type__c == 'Internal' || permission.CT_PE__Contact__r.PCMS_Contact_Type__c == 'Client Provider' || permission.CT_PE__Contact__r.PCMS_Contact_Type__c == 'Client') {
                if (mapType_InternalPermissions.get(permission.CT_PE__Permission_Type__r.Name) == null) {
                    mapType_InternalPermissions.put(permission.CT_PE__Permission_Type__r.Name, new Set<String>());
                }
                mapType_InternalPermissions.get(permission.CT_PE__Permission_Type__r.Name).add(permission.IRIS_Id__c + '|' + permission.CT_PE_Fund_Vehicle__c);
                if (permission.CT_PE__Contact__r.PCMS_Contact_Type__c != 'Internal' || permission.CT_PE__Contact__r.Contact_Sub_Type__c == 'Alumni') {
                    if (mapType_NotInternalPermissions.get(permission.CT_PE__Permission_Type__r.Name) == null) {
                        mapType_NotInternalPermissions.put(permission.CT_PE__Permission_Type__r.Name, new Set<String>());
                    }
                    mapType_NotInternalPermissions.get(permission.CT_PE__Permission_Type__r.Name).add(permission.IRIS_Id__c + '|' + permission.CT_PE_Fund_Vehicle__c);
                }
            }
        }

        system.debug('lstFilteredInvestments: ' + lstFilteredInvestments);
        for (CT_PE__Finaccount__c investment : lstFilteredInvestments) {
            investment.Capital_Call_Mailing_Permission__c = setPermissionCheckbox(CAPITAL_CALLS_DISTRIBUTIONS, mapType_InternalPermissions, mapType_NotInternalPermissions, mapInvestors, investment);
            investment.General_Information_Permission__c = setPermissionCheckbox(GENERAL_INFORMATION, mapType_InternalPermissions, mapType_NotInternalPermissions, mapInvestors, investment);
            investment.Regulatory_Legal_Mailing_Permission__c = setPermissionCheckbox(REGULATORY_LEGAL, mapType_InternalPermissions, mapType_NotInternalPermissions, mapInvestors, investment);
            investment.Reporting_Mailing_Permission__c = setPermissionCheckbox(REPORTING, mapType_InternalPermissions, mapType_NotInternalPermissions, mapInvestors, investment);
            investment.Tax_Mailing_Permission__c = setPermissionCheckbox(TAX_DOCUMENTS, mapType_InternalPermissions, mapType_NotInternalPermissions, mapInvestors, investment);
            investment.Decision_Maker_Role__c = setPermissionCheckbox(DECISION_MAKER, mapType_InternalPermissions, mapType_NotInternalPermissions, mapInvestors, investment);
            investment.FATCA_Role__c = setPermissionCheckbox(FATCA, mapType_InternalPermissions, mapType_NotInternalPermissions, mapInvestors, investment);
            //Added By Hyma (FECS-5294)
            investment.Portfolio_Company__c = setPermissionCheckbox(PORTFOLIO_COMPANY_DOCS, mapType_InternalPermissions, mapType_NotInternalPermissions, mapInvestors, investment); 
            //Added By Hyma (FECS-6662)
            investment.Wire_Role__c = setPermissionCheckbox(WIRE_INSTRUCTIONS, mapType_InternalPermissions, mapType_NotInternalPermissions, mapInvestors, investment);
        }
    }

    private boolean setPermissionCheckbox(String permissionType, Map<String, Set<String>> mapType_InternalPermissions, Map<String, Set<String>> mapType_NotInternalPermissions, Map<Id, CT_PE__Account_Vehicle__c> mapInvestors, CT_PE__Finaccount__c investment) {
        if ((mapInvestors.get(investment.CT_PE__Account_Vehicle__c).Investor_Type__c == 'Internal' && mapType_InternalPermissions.get(permissionType) != null && mapType_InternalPermissions.get(permissionType).contains(investment.IRIS_Id__c + '|' + investment.CT_PE__Fund_Vehicle__c)) ||
                (mapInvestors.get(investment.CT_PE__Account_Vehicle__c).Investor_Type__c != 'Internal' && mapType_NotInternalPermissions.get(permissionType) != null && mapType_NotInternalPermissions.get(permissionType).contains(investment.IRIS_Id__c + '|' + investment.CT_PE__Fund_Vehicle__c))) {
            return true;
        } else {
            return false;
        }
    }
    
    public void clonePermForNewFunds(Map<Id, CT_PE__Finaccount__c> newMap, Map<Id, CT_PE__Finaccount__c> oldMap) {
        
        Map<Id, List<CT_PE__Finaccount__c>> invstMap = new Map<Id, List<CT_PE__Finaccount__c>>();
        Map<Id, Set<Id>> invWithFunds = new Map<Id, Set<Id>>();
        Set<Id> fundIds = new Set<Id>();
        List<CT_PE__Finaccount__c> invstList = new List<CT_PE__Finaccount__c>();
        Map<String, Underlined_Fund_Investor_relation__c> createMap = new Map<String, Underlined_Fund_Investor_relation__c>();
        Map<String, Underlined_Fund_Investor_relation__c> delMap = new Map<String, Underlined_Fund_Investor_relation__c>();
        
        
        for(CT_PE__Finaccount__c finAcc : newMap.values()) {
            if (!String.isBlank(finAcc.CT_PE__Account_Vehicle__c) && !String.isBlank(finAcc.CT_PE__Fund_Vehicle__c) && ((oldMap == null) 
                                                                                                                        ||((oldMap.get(finAcc.Id).CT_PE__Fund_Vehicle__c != finAcc.CT_PE__Fund_Vehicle__c || oldMap.get(finAcc.Id).CT_PE__Account_Vehicle__c != finAcc.CT_PE__Account_Vehicle__c) && oldMap != null))) {
                                                                                                                            if(!invstMap.containsKey(finAcc.CT_PE__Account_Vehicle__c)) {
                                                                                                                                invstMap.put(finAcc.CT_PE__Account_Vehicle__c, new List<CT_PE__Finaccount__c>());
                                                                                                                                invstMap.get(finAcc.CT_PE__Account_Vehicle__c).add(finAcc);
                                                                                                                                invstList.add(finAcc);
                                                                                                                            }
                                                                                                                            else {
                                                                                                                                invstMap.get(finAcc.CT_PE__Account_Vehicle__c).add(finAcc);
                                                                                                                                invstList.add(finAcc);
                                                                                                                            }
                                                                                                                        }
        }
        if(!invstMap.isEmpty()) {
            for(Underlined_Fund_Investor_relation__c underLinedRel : [SELECT Investor__c, Fund__c, Status__c, CreatedDate 
                                                                      FROM Underlined_Fund_Investor_relation__c 
                                                                      WHERE Investor__c IN: invstMap.keySet() 
                                                                      ORDER BY CreatedDate DESC]) {
                                                                          if(!createMap.containsKey(underLinedRel.Investor__c+'_'+underLinedRel.Fund__c)) {
                                                                              createMap.put(underLinedRel.Investor__c+'_'+underLinedRel.Fund__c, underLinedRel);
                                                                          }
                                                                      }
            System.debug('@@@@createMap:::'+createMap);
            System.debug('@@@@delMap:::'+delMap);
            for(String fundInv : createMap.keySet()) {
                if(createMap.get(fundInv).Status__c != 'Completed for Create permissions') {
                    createMap.remove(fundInv);
                }
                else {                        
                    Underlined_Fund_Investor_relation__c underLinedRel = new Underlined_Fund_Investor_relation__c();
                    underLinedRel = createMap.get(fundInv);
                    if(!invWithFunds.containsKey(underLinedRel.Investor__c)) {
                        invWithFunds.put(underLinedRel.Investor__c, new Set<Id>());
                        invWithFunds.get(underLinedRel.Investor__c).add(underLinedRel.Fund__c);
                        fundIds.add(underLinedRel.Fund__c);
                    }
                    else {
                        invWithFunds.get(underLinedRel.Investor__c).add(underLinedRel.Fund__c);  
                        fundIds.add(underLinedRel.Fund__c); 
                    }
                    
                }
            }
        }
        if(!invWithFunds.isEmpty() && !invstMap.isEmpty()) {
            try{
                if(!Test.isRunningTest()){
                    System.debug('@@@insideBatch');
                    Database.executeBatch(new RIOCloneFundFeederForInvestorBatch(invstMap, invWithFunds, fundIds, invstList), 200);
                }
            }
            catch(exception ex){
                KKRLogger KKL=New KKRLogger();
                KKL.log('Investment_Trigger_Handler',ex,'Error_Log','RIO','Method Name-clonePermForNewFunds','Apex Controller');   
            }
        }
    }
    //RIO -> FECS-11353 //Method used to create InternalPermissions whenever new fund added to investor by creating New Investment.
    public void createInternalPermForNewFunds(List<CT_PE__Finaccount__c> newInvestments){
        
        Set<Id> investmentIds = new Set<Id>();
        for(CT_PE__Finaccount__c finacc: newInvestments){
            if(finacc.CT_PE__Account_Vehicle__c != NULL && finacc.CT_PE__Fund_Vehicle__c != NULL){
                investmentIds.add(finacc.id);
            }            
        }
        if(!investmentIds.isEmpty()){
            if(!Test.isRunningTest()){
                //System.enqueueJob(new RIO_InvestmentPermissionsQueueable(investmentIds));
                Database.executeBatch(new RIO_InvestmentPermissionsBatch(investmentIds));
            }
        }
    }
    public void createInvestmentInquiries(List<CT_PE__Finaccount__c> newInvestments, Map<Id, CT_PE__Finaccount__c> oldMapInvestments){
        
        Set<Id> investmentIds = new Set<Id>();
        for(CT_PE__Finaccount__c finacc: newInvestments){
            if(finacc.CT_PE__Account_Vehicle__c != NULL && finacc.CT_PE__Fund_Vehicle__c != NULL){
                investmentIds.add(finacc.id);
				case c=new case();
				c.Original_Value__c=oldMapInvestments.get(finacc.id).CT_PE__Fund_Vehicle__c;
				c.Updated_Value__c=finacc.CT_PE__Fund_Vehicle__c;
				insert c;
            
        }
        }
    }
}