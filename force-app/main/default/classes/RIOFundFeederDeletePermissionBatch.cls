global class RIOFundFeederDeletePermissionBatch implements Database.Batchable<sObject>, Database.Stateful {
    public Set<Id> fundids = new Set<Id>();
    public set<Id> investerIds =  new Set<id>();
    public Set<Id> setcontactid = new Set<Id>();
    public List<Id> investerList;
    public Id fundId;
    public Set<String> permissionActionIds = new Set<String>();
    public List<String> filtercondtionList = new List<String>();
    
    public RIOFundFeederDeletePermissionBatch(Id fundId, List<Id> investerList) {
        this.investerList = investerList;
        this.fundId = fundId;
        for(Id investor: this.investerList ){
            filtercondtionList.add(this.fundId + '-' + investor);
        }
    }
    
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([
            SELECT Id, Completed__c, Deleted_ContactIds__c, 
            Investor_ID_s__c, Fund_Id_s__c, 
            RecordType.Name, RIO_Permission_Action__c 
            FROM RIO_Permission_Action_Item__c 
            WHERE RIO_Permission_Action__r.FundInvestorPair__c IN : this.filtercondtionList AND 
            Completed__c = true AND RecordType.Name = 'Structured Product'
        ]);
    }
    
    global void execute(Database.BatchableContext BC, List<RIO_Permission_Action_Item__c> scope) {
        if (scope.isEmpty()) {
            return;
        } else {
            try {
                List<CT_PE__Permission__c> permissionRecordsToDelete = new List<CT_PE__Permission__c>();
                
                for (RIO_Permission_Action_Item__c actionItem : scope) {
                    permissionActionIds.add(actionItem.RIO_Permission_Action__c);
                    fundids.add(actionItem.Fund_Id_s__c);
                    investerIds.add(actionItem.Investor_ID_s__c);
                    String contactIds = actionItem.Deleted_ContactIds__c;
                    if (String.isNotBlank(contactIds)) {
                        for (String contactId : contactIds.split(';')) {
                            setcontactid.add(contactId);
                        }
                    }
                }
                // Query existing permissions to delete them based on fund and contact criteria
                if (!setcontactid.isEmpty() && !fundids.isEmpty()) {
                    permissionRecordsToDelete = [
                        SELECT Id 
                        FROM CT_PE__Permission__c 
                        WHERE CT_PE__Permission_Type__c =: system.label.Underlined_Fund_Investor_RecordId AND 
                        CT_PE_Fund_Vehicle__c IN :fundids AND CT_PE__Contact__c IN :setcontactid AND CT_PE__Status__c = 'Active'
                    ];
                }
                
                // Delete the permissions
                if (!permissionRecordsToDelete.isEmpty()) {
                    List<Database.DeleteResult> results = Database.delete(permissionRecordsToDelete, false);
                    KKRLogger logInstance = new KKRLogger();
                    List<Database.Error> nonDuplicateErrors = new List<Database.Error>();
                    for (Database.DeleteResult res : results) {
                        if (!res.isSuccess()) {
                            for (Database.Error err : res.getErrors()) {
                                if (!err.getMessage().toLowerCase().contains('duplicate')) {
                                    nonDuplicateErrors.add(err);
                                }
                            }
                        }
                    }
                    if (!nonDuplicateErrors.isEmpty()) {
                        logInstance.log('RIOFundFeederDeletePermissionBatch', null,null,null,results,null,'RIO', 'Method Name-Execute insert', 'BatchApex');
                    }
                }
                
            } catch (Exception ex) {
                if (!ex.getMessage().contains('duplicate')) {
                    KKRLogger KKL = new KKRLogger();
                    KKL.log('RIOFundFeederDeletePermissionBatch', ex, 'Error_Log', 'RIO', 'Method Name-execute', 'BatchApex');
                }
            }
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        try{
            
        AsyncApexJob apexJob = [Select Id, Status,ExtendedStatus,NumberOfErrors, JobItemsProcessed,TotalJobItems FROM AsyncApexJob where Id =:BC.getJobId()];
        List<Underlined_Fund_Investor_relation__c> underlineList = [select Id,Is_Deleted__c 
                                                                    FROM Underlined_Fund_Investor_relation__c 
                                                                    WHERE Fund__c =: this.fundId 
                                                                    AND Investor__c IN: this.investerList
                                                                    AND Status__c = 'Submitted for Delete permissions' order By CreatedDate DESC];
        
        for(Underlined_Fund_Investor_relation__c underLine : underlineList){
            if (String.isBlank(apexJob.ExtendedStatus)) {
                underLine.Status__c = 'Completed for Delete permissions';
                underLine.Is_Deleted__c = true;
            } else {
                underLine.Status__c = 'Error for Delete permissions';
                underLine.Is_Deleted__c = false;
            }
        }
        
        List<Underlined_Fund_Investor_relation__c> checkPreviousUnderlineList = getUnderLinedFIRecBasedOnStatus(this.fundId,this.investerList,'Completed for Create permissions');
        if(!checkPreviousUnderlineList.isEmpty()){
            for(Underlined_Fund_Investor_relation__c ufinRe : checkPreviousUnderlineList){
                ufinRe.Is_Deleted__c = false;
                underlineList.add(ufinRe);
            }
        }
        Update underlineList;
    }catch (Exception ex) {
            KKRLogger KKL = new KKRLogger();
            KKL.log('RIOFundFeederDeletePermissionBatch', ex, 'Error_Log', 'RIO', 'Method Name-Finish', 'BatchApex');   
        } 
    }
    
    private static list<Underlined_Fund_Investor_relation__c> getUnderLinedFIRecBasedOnStatus(Id fundId,List<String> investorList,String status){
        return [select Id,Is_Deleted__c from Underlined_Fund_Investor_relation__c where Fund__c =: fundId 
                and Investor__c IN: investorList 
                AND Status__c =: status AND Is_Deleted__c = true];     
    }
}