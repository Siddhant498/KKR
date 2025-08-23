global class RIOStructredPermissionActionBatch implements Database.Batchable<sObject>, Database.Stateful {
    public List<Id> investerList;
    public Id fundId;
    public Set<Id> fundids = new Set<id>();
    public Set<Id> setcontactid = new Set<id>();
    public Set<String> permKey = new Set<String>();  
    public Map<string, Set<Id>> investorFundMap = new Map<string, Set<Id>>(); 
    public String operationType; // New variable to hold operation type (e.g., "Delete" or "Insert")
    
    public RIOStructredPermissionActionBatch(Id fundId, List<Id> investerList, String operationType) {
        this.investerList = investerList;
        this.fundId = fundId;
        this.operationType = operationType;
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {       
        return Database.getQueryLocator([
            SELECT Id, CT_PE__Permission_Type__c, CT_PE__Status__c, CT_PE__Alert_Status__c, CT_PE__Contact__c,
            CT_PE_Fund_Vehicle__r.Name, CT_PE__Account_Vehicle__r.Name, CT_PE__Contact__r.Name, CT_PE__Contact__r.Contact_String__c,
            CT_PE_Fund_Vehicle__c, CT_PE_Fund_Vehicle__r.PCMS_ID__c, CT_PE__Account_Vehicle__c, CT_PE__Account_Vehicle__r.IRIS_ID__c,
            CT_PE__Account_Vehicle__r.CT_PE__Account__r.Name, CT_PE__Fund__c, CT_PE__Contact__r.PCMS_Contact_Type__c, CT_PE__Contact__r.AccountId
            FROM CT_PE__Permission__c
            WHERE CT_PE__Permission_Type__r.Type__c IN ('Document','Mailing','Set') 
            AND CT_PE_Fund_Vehicle__c = :fundId
            AND CT_PE__Account_Vehicle__c != NULL
            AND CT_PE_Fund_Vehicle__c != NULL 
            AND CT_PE__Contact__c != NULL 
            AND CT_PE__Contact__r.Deleted__c = FALSE
            AND CT_PE__Contact__r.Archived__c = FALSE 
            AND CT_PE__Contact__r.RecordType_Short_Name__c != 'CPG'
            AND CT_PE__Contact__r.PCMS_Contact_Type__c != 'KKR Provider' 
            ORDER BY CT_PE__Contact__r.Name, CT_PE_Fund_Vehicle__r.Name, CT_PE__Account_Vehicle__r.Name
        ]);
    }
    
    global void execute(Database.BatchableContext BC, List<CT_PE__Permission__c> scope) {
        if (scope.isEmpty()) {
            return;
        } else {
            for (CT_PE__Permission__c perm : scope) {
                if (perm.CT_PE_Fund_Vehicle__c == fundId && !setcontactid.contains(perm.CT_PE__Contact__c)) {
                    setcontactid.add(perm.CT_PE__Contact__c);
                }   
            }
        }
    }
    
    private string constructContactIdsString(Set<Id> contactIds) {
        string contactString = '';
        for (Id contactId : contactIds) {
            if (contactString != '') {
                contactString += ';';
            }
            contactString += contactId;
        }
        return contactString;
    }    
    
    global void finish(Database.BatchableContext BC) {
        // Query to get financial accounts
        Set<Id> investorsWithFinaccounts = new Set<Id>();
        Set<Id> investorsWithoutFinaccounts = new Set<Id>(investerList);
        
        List<CT_PE__Finaccount__c> finaccounts = [
            SELECT Name, CT_PE__Fund__c, CT_PE__Fund_Vehicle__c, CT_PE__Account_Vehicle__c
            FROM CT_PE__Finaccount__c 
            WHERE CT_PE__Account_Vehicle__c IN :investerList
        ];
        
        for (CT_PE__Finaccount__c finacc : finaccounts) {
            fundids.add(finacc.CT_PE__Fund_Vehicle__c);
            if (investorFundMap.get(finacc.CT_PE__Account_Vehicle__c) == null) {
                investorFundMap.put(finacc.CT_PE__Account_Vehicle__c, new Set<Id>());
            }                  
            investorFundMap.get(finacc.CT_PE__Account_Vehicle__c).add(finacc.CT_PE__Fund_Vehicle__c);
            investorsWithFinaccounts.add(finacc.CT_PE__Account_Vehicle__c);
        }
        investorsWithoutFinaccounts.removeAll(investorsWithFinaccounts);
        List<RIO_Permission_Action_Item__c> actionItemsToupsert = new List<RIO_Permission_Action_Item__c>();
        List<String> filtercondtionList = new List<String>();
        //if(fundids.isEmpty() || setcontactid.isEmpty()){
        if(!investorsWithoutFinaccounts.isEmpty() || setcontactid.isEmpty() ){
            List<Underlined_Fund_Investor_relation__c> ufirs = new List<Underlined_Fund_Investor_relation__c>(); 
            for (Id investor : investorsWithoutFinaccounts) {
                filtercondtionList.add(this.fundId + '-' + investor);
                Underlined_Fund_Investor_relation__c ufir = new Underlined_Fund_Investor_relation__c();
                ufir.Fund__c = this.fundId;
                ufir.Investor__c = investor;
                ufir.Status__c='No permissions';
                ufirs.add(ufir); 
            }
            if (!ufirs.isEmpty()) {
                insert ufirs;
                
            }
        }
        if(operationType == 'Insert'){
            List<Underlined_Fund_Investor_relation__c> ufirs = new List<Underlined_Fund_Investor_relation__c>(); 
            // for (Id investor : this.investerList) {
            for (Id investor : investorsWithFinaccounts) {
                filtercondtionList.add(this.fundId + '-' + investor);
                Underlined_Fund_Investor_relation__c ufir = new Underlined_Fund_Investor_relation__c();
                ufir.Fund__c = this.fundId;
                ufir.Investor__c = investor;
                ufir.Is_Deleted__c = true;
                ufir.Status__c='Submitted for Create permissions';
                ufirs.add(ufir); 
            }
            if (!ufirs.isEmpty()) {
                insert ufirs;
            }
        } else if (operationType == 'Delete') {
            List<Underlined_Fund_Investor_relation__c> ufirs = new List<Underlined_Fund_Investor_relation__c>(); 
            //  for (Id investor : this.investerList) {
            for(Id investor : investorsWithFinaccounts){
                filtercondtionList.add(this.fundId + '-' + investor);
                Underlined_Fund_Investor_relation__c ufir = new Underlined_Fund_Investor_relation__c();
                ufir.Fund__c = this.fundId;
                ufir.Investor__c = investor;
                ufir.Status__c='Submitted for Delete permissions';
                ufirs.add(ufir); 
            }
            if (!ufirs.isEmpty()) {
                insert ufirs;
                
            }
        }
        // Fetch record type IDs
        String actionItems_RecordTypeId = Schema.getGlobalDescribe().get('RIO_Permission_Action_Item__c').getDescribe().getRecordTypeInfosByDeveloperName().get('Structured_Product').getRecordTypeId();
        String action_RecordTypeId = Schema.getGlobalDescribe().get('RIO_Permission_Action__c').getDescribe().getRecordTypeInfosByDeveloperName().get('Structured_Product').getRecordTypeId();
        
        Map<String, String> existingMap = new Map<String, String>();
        Map<String, List<RIO_Permission_Action_Item__c>> actionItemMap = new Map<String, List<RIO_Permission_Action_Item__c>>();
        List<RIO_Permission_Action_Item__c> existingPermissions = [
            SELECT Id, 
            Fund_Id_s__c, 
            Contact_Ids__c,Deleted_ContactIds__c, RIO_Permission_Action__c, RIO_Permission_Action__r.FundInvestorPair__c 
            FROM RIO_Permission_Action_Item__c 
            WHERE RIO_Permission_Action__r.FundInvestorPair__c IN :filtercondtionList
        ];
        
        // Organize existing permissions by FundInvestorPair
        for (RIO_Permission_Action_Item__c permAction : existingPermissions) {
            existingMap.put(permAction.RIO_Permission_Action__r.FundInvestorPair__c, permAction.RIO_Permission_Action__c);
            if (actionItemMap.get(permAction.RIO_Permission_Action__r.FundInvestorPair__c) == null) {
                actionItemMap.put(permAction.RIO_Permission_Action__r.FundInvestorPair__c, new List<RIO_Permission_Action_Item__c>()); 
            }
            actionItemMap.get(permAction.RIO_Permission_Action__r.FundInvestorPair__c).add(permAction);
        }
        
        List<RIO_Permission_Action__c> RIOPermissionActionList = new List<RIO_Permission_Action__c>();
        for (Id investorId : this.investerList) {
            //FirstTime RIO Permission Action Insertion
            if (existingMap.get(this.fundId + '-' + investorId) == null && investorFundMap.get(investorId) != null && operationType != 'Delete') {
                RIO_Permission_Action__c rioPermAction = new RIO_Permission_Action__c();
                rioPermAction.Name = 'RIO Permission Action for Structured Product';
                rioPermAction.Status__c = 'Submitted';
                rioPermAction.RecordTypeId = action_RecordTypeId;
                rioPermAction.FundInvestorPair__c = this.fundId + '-' + investorId; 
                RIOPermissionActionList.add(rioPermAction);
                //If RIO Permission action and actionItems already exists
            } else if (actionItemMap.get(this.fundId + '-' + investorId) != null && existingMap.get(this.fundId + '-' + investorId) != null) {
                if (investorFundMap.get(investorId) != null) {
                    Set<Id> contactIds = new Set<Id>();
                    Set<Id> setcontactIdCopy = new Set<Id>();
                    Set<Id> RIOfundIds = new Set<Id>();
                    Set<Id> fundIdsCopy = new Set<Id>();
                    Set<Id> deleteContactIds = new Set<Id>();
                    
                    for (RIO_Permission_Action_Item__c RIOAction : actionItemMap.get(this.fundId + '-' + investorId)) {
                        if (String.isNotBlank(RIOAction.Contact_Ids__c)) {
                            for (String conIds : RIOAction.Contact_Ids__c.split(';')) {
                                contactIds.add(conIds);
                            }
                        }
                        
                        Set<Id> tempIds = new Set<Id>(contactIds);
                        system.debug(operationType + ' ****** ' + tempIds);
                        // If operationType is "Delete", manage deletion and update
                        if (operationType == 'Delete') {
                            deleteContactIds.addAll(tempIds);
                            tempIds.removeAll(setcontactid);
                        } else {
                            tempIds.addAll(setcontactid);
                        }
                        
                        List<Id> tempIdList = new List<Id>(tempIds);
                        if (contactIds.size() != tempIdList.size()) {
                            RIOAction.Contact_Ids__c = String.join(tempIdList, ';');
                            if (!deleteContactIds.isEmpty()) {
                                RIOAction.Deleted_ContactIds__c = String.join(new List<Id>(deleteContactIds), ';');
                            }
                        }
                        if(operationType != 'Delete'){
                            RIOAction.Completed__c = false;
                            RIOAction.Deleted_ContactIds__c = '';
                        }
                        
                        actionItemsToupsert.add(RIOAction);
                        RIOfundIds.add(RIOAction.Fund_Id_s__c);
                    }
                    
                    setcontactIdCopy = new Set<Id>(setcontactid);
                    setcontactIdCopy.removeAll(contactIds);  
                    fundIdsCopy = new Set<Id>(investorFundMap.get(investorId));
                    fundIdsCopy.removeAll(RIOfundIds);  
                    
                    if ((!fundIdsCopy.isEmpty() || !setcontactIdCopy.isEmpty()) && operationType != 'Delete') {
                        for (Id funds : fundIdsCopy) {
                            RIO_Permission_Action_Item__c actionItem = new RIO_Permission_Action_Item__c();
                            actionItem.RIO_Permission_Action__c = existingMap.get(this.fundId + '-' + investorId);
                            actionItem.Fund_Id_s__c = funds;
                            actionItem.Contact_Ids__c = String.join(setcontactid, ';');
                            actionItem.RecordTypeId = actionItems_RecordTypeId;
                            actionItem.Investor_ID_s__c = investorId;
                            actionItemsToupsert.add(actionItem);  
                        }
                    }
                }
            }
        }
        
        upsert RIOPermissionActionList;
        List<RIO_Permission_Action__c> RIOPermissionRecordActionList = [
            SELECT Id, FundInvestorPair__c 
            FROM RIO_Permission_Action__c 
            WHERE Id IN :RIOPermissionActionList
        ];
        
        Map<String, String> RIOPermissionRecordActionMap = new Map<String, String>();
        for (RIO_Permission_Action__c RIOPerm : RIOPermissionRecordActionList) {
            RIOPermissionRecordActionMap.put(RIOPerm.FundInvestorPair__c, RIOPerm.Id);
        }
        
        for (Id investorId : this.investerList) {  
            if (investorFundMap.get(investorId) != null && RIOPermissionRecordActionMap.get(this.fundId + '-' + investorId) != null) {
                for (Id fund : investorFundMap.get(investorId)) {
                    RIO_Permission_Action_Item__c actionItem = new RIO_Permission_Action_Item__c();
                    actionItem.RIO_Permission_Action__c = RIOPermissionRecordActionMap.get(this.fundId + '-' + investorId);
                    actionItem.Fund_Id_s__c = fund;
                    actionItem.Contact_Ids__c = constructContactIdsString(setcontactid);
                    actionItem.RecordTypeId = actionItems_RecordTypeId;
                    actionItem.Investor_ID_s__c = investorId;
                    actionItemsToupsert.add(actionItem);                   
                }
            }
        }
        
        Database.upsert(actionItemsToupsert, false);
        try {   
            if (!Test.isRunningTest()) {          
                if(operationType != 'Delete'){
                    RIOFundFeederSetPermissionBatch PermissionBatch = new RIOFundFeederSetPermissionBatch(this.fundId,this.investerList);
                    Database.executeBatch(PermissionBatch, 1);
                }
                else{
                    RIOFundFeederDeletePermissionBatch PermissionBatch = new RIOFundFeederDeletePermissionBatch(this.fundId,this.investerList);
                    Database.executeBatch(PermissionBatch, 1);
                }
        	}
        } catch (Exception ex) {
            KKRLogger KKL = new KKRLogger();
            KKL.log('RIOStructredPermissionActionBatch', ex, 'Error_Log', 'RIO', 'Method Name-Finish', 'BatchApex');   
        } 
    }
}