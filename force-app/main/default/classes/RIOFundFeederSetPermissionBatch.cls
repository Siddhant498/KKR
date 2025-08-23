global class RIOFundFeederSetPermissionBatch implements Database.Batchable<sObject>, Database.Stateful{
    public set<Id> fundids =  new Set<id>();
    public set<Id> investerIds =  new Set<id>();
    public Set<Id> setcontactid = new Set<id>();
    public Set<String> permKey = new Set<String>(); 
    public Set<String> permissionActionIds = new Set<String>();
    public Id fundId;
    public List<Id> investerList;
    public RIOFundFeederSetPermissionBatch(Id fundId, List<Id> investerList) {
        this.fundId = fundId;
        this.investerList = investerList;
    }
    global Database.QueryLocator start(Database.BatchableContext BC){
        return Database.getQueryLocator([Select id,Completed__c,Contact_Ids__c,Investor_ID_s__c,Fund_Id_s__c,RecordType.Name,RIO_Permission_Action__c from RIO_Permission_Action_Item__c where 
                                         Completed__c = false AND RecordType.Name = 'Structured Product' ] );
        
    }
    global void execute(Database.BatchableContext BC, List<RIO_Permission_Action_Item__c> scope) {
        if(scope.isEmpty())
        {
            return;
        }
        else {
            try{
                List<CT_PE__Permission__c> permissionRecordsToCreate = new List<CT_PE__Permission__c>();
                for(RIO_Permission_Action_Item__c actionItem: scope) {
                    permissionActionIds.add(actionItem.RIO_Permission_Action__c);
                    actionItem.Completed__c = true;
                    fundids.add(actionItem.Fund_Id_s__c);
                    investerIds.add(actionItem.Investor_ID_s__c);
                    String contactIds = actionItem.Contact_Ids__c;
                    if(String.isNotBlank(contactIds)){
                        for(String contactId: actionItem.Contact_Ids__c.split(';')){
                            setcontactid.add(contactId);
                        }   
                    }        
                }
                for (Id contactId : setcontactid) {
                    for (Id fund : fundids) {
                        CT_PE__Permission__c newPermission = new CT_PE__Permission__c();
                        String key = fund + '-' + contactId;
                        if(!permKey.contains(key)) {
                            newPermission.CT_PE_Fund_Vehicle__c = fund;
                            newPermission.CT_PE__Permission_Type__c = system.label.Underlined_Fund_Investor_RecordId; 
                            newPermission.CT_PE__Alert_Status__c = 'Inactive';
                            newPermission.CT_PE__Status__c = 'Active';
                            newPermission.Alert_on_Mailing__c = false;
                            newPermission.CT_PE__Active__c = true;
                            newPermission.CT_PE__Contact__c = contactId;
                            newPermission.Created_Source__c ='Feeder Fund';
                            permissionRecordsToCreate.add(newPermission);
                            permKey.add(key); 
                        }
                    }
                }
                if(!permissionRecordsToCreate.isEmpty()){
                    // Insert the new permission records
                    List<Database.SaveResult> results = Database.Insert(permissionRecordsToCreate, false);
                    KKRLogger logInstance = new KKRLogger();
                    
                    List<Database.Error> nonDuplicateErrors = new List<Database.Error>();
                    
                    for (Database.SaveResult res : results) {
                        if (!res.isSuccess()) {
                            for (Database.Error err : res.getErrors()) {
                                if (!err.getMessage().toLowerCase().contains('duplicate')) {
                                    nonDuplicateErrors.add(err);
                                }
                            }
                        }
                    }
                    if (!nonDuplicateErrors.isEmpty()) {
                        logInstance.log('RIOFundFeederSetPermissionBatch', null, results, null, 'RIO', 'Method Name-Execute insert', 'BatchApex');
                    }  
                }
                update scope;
                
            }catch(exception ex){
                if(!ex.getMessage().contains('duplicate')) {
                    KKRLogger KKL=New KKRLogger();
                    KKL.log('RIOFundFeederSetPermissionBatch',ex,'Error_Log','RIO','Method Name-execute','BatchApex');
                }
            }
        }
        
    }
    global void finish(Database.BatchableContext BC) {
        list<RIO_Permission_Action_Item__c> RIOActionItems = [select Id,
                                                              RIO_Permission_Action__c 
                                                              from RIO_Permission_Action_Item__c 
                                                              where RIO_Permission_Action__c IN: permissionActionIds AND Completed__c = false];
        Map<string,string> ActionMap = new Map<string,string>();
        if(!RIOActionItems.isEmpty()){
            for(RIO_Permission_Action_Item__c Actions : RIOActionItems){
                ActionMap.put(Actions.RIO_Permission_Action__c,Actions.Id);
            }
        }
        if(!permissionActionIds.isEmpty()){
            list<RIO_Permission_Action__c> RIOPermissionActions = new list<RIO_Permission_Action__c>();
            for(string str : permissionActionIds){
                if(ActionMap.get(str) == null){
                    RIO_Permission_Action__c RIOPermissionAction = new RIO_Permission_Action__c();
                    RIOPermissionAction.Id = str;
                    RIOPermissionAction.Status__c = 'Completed';
                    RIOPermissionActions.add(RIOPermissionAction);
                }
            }
            if(!RIOPermissionActions.isEmpty()){
                try {
                    update RIOPermissionActions;
                }
                catch(Exception ex) {
                    KKRLogger KKL=New KKRLogger();
                    KKL.log('RIOFundFeederSetPermissionBatch',ex,'Error_Log','RIO','Method Name-finish','BatchApex');
                }
            }
            AsyncApexJob apexJob = [Select Id, Status,ExtendedStatus,NumberOfErrors, JobItemsProcessed,TotalJobItems FROM AsyncApexJob where Id =:BC.getJobId()];
            List<Underlined_Fund_Investor_relation__c> ufirList = [Select Id, Status__c FROM Underlined_Fund_Investor_relation__c 
                                                                   where Fund__c =:this.fundId 
                                                                   and Investor__c in :this.investerList 
                                                                   and Status__c ='Submitted for Create permissions' ];
            for(Underlined_Fund_Investor_relation__c underLine : ufirList){
                if (String.isBlank(apexJob.ExtendedStatus)) {
                    underLine.Status__c = 'Completed for Create permissions';
                    underLine.Is_Deleted__c = true;
                } else {
                    underLine.Status__c = 'Error for Create permission';
                    underLine.Is_Deleted__c = false;
                }
            }
            
            List<Underlined_Fund_Investor_relation__c> checkPreviousUnderlineList = getUnderLinedFIRecBasedOnStatus(this.fundId,this.investerList,'Completed for Delete permissions');
            if(!checkPreviousUnderlineList.isEmpty()){
                for(Underlined_Fund_Investor_relation__c ufinRe : checkPreviousUnderlineList){
                    ufinRe.Is_Deleted__c = false;
                    ufirList.add(ufinRe);
                }
            }
            update ufirList;
            
        }
        
    }
    
    private static list<Underlined_Fund_Investor_relation__c> getUnderLinedFIRecBasedOnStatus(Id fundId,List<String> investorList,String status){
        return [select Id,Is_Deleted__c from Underlined_Fund_Investor_relation__c where Fund__c =: fundId 
                and Investor__c IN: investorList 
                AND Status__c =: status AND Is_Deleted__c = true];     
    }
    
}