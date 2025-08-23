global class RIO_InvestmentPermissionsBatch implements Database.Batchable<sObject>,Database.Stateful {
    private Set<Id> investmentIds;
    private List<String> permissionIds;
    private set<Id> investors = new set<Id>();
    private List<CT_PE__Finaccount__c> investments = new List<CT_PE__Finaccount__c>();
    private List<CT_PE__Permission__c> investorPermissions = new List<CT_PE__Permission__c>();
    
    public RIO_InvestmentPermissionsBatch(Set<Id> investmentIds) {
        this.investmentIds = investmentIds;
        this.permissionIds = new List<String>();
        this.investments = [ 
            SELECT Id, CT_PE__Account_Vehicle__c, CT_PE__Fund_Vehicle__c
            FROM CT_PE__Finaccount__c
            WHERE Id IN :investmentIds ];
        
        for(CT_PE__Finaccount__c inv : investments){
            if (inv.CT_PE__Account_Vehicle__c != null){
                this.investors.add(inv.CT_PE__Account_Vehicle__c);   
            }    
        }
        if (!String.isEmpty(System.Label.InternalSetPermissionsIds)) {
            this.permissionIds = System.Label.InternalSetPermissionsIds.split(';');
        }
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([
            SELECT Id, CT_PE__Permission_Type__c, CT_PE__Account_Vehicle__c, 
            CT_PE_Fund_Vehicle__c, CT_PE__Contact__c
            FROM CT_PE__Permission__c
            WHERE CT_PE__Account_Vehicle__c IN :investors
            AND CT_PE__Permission_Type__c IN :permissionIds
            AND CT_PE__Status__c = 'Active'
        ]);
    }
    
    global void execute(Database.BatchableContext BC, List<CT_PE__Permission__c> investorPermissionsBatch) {
        
        if (investorPermissionsBatch.isEmpty()) {
            return;
        }
        else{
            this.investorPermissions.addAll(investorPermissionsBatch);
        }
        
    }
    
    global void finish(Database.BatchableContext BC) {
        try{
            if (investorPermissions == null || investorPermissions.isEmpty()) {
                return;
            }  
            else{
                
                Map<String, Set<Id>> investorToContactsMap = new Map<String, Set<Id>>();
                Map<String, Set<Id>> investorToFundsMap = new Map<String, Set<Id>>();
                
                for(CT_PE__Permission__c permission : investorPermissions ){
                    String key = permission.CT_PE__Account_Vehicle__c + '-' + permission.CT_PE__Permission_Type__c;
                    if(!investorToContactsMap.containsKey(key)){
                        investorToContactsMap.put(key, new set<Id>());
                    } 
                    investorToContactsMap.get(key).add(permission.CT_PE__Contact__c); 
                    if(!investorToFundsMap.containsKey(key)){
                        investorToFundsMap.put(key, new set<Id>());
                        
                    }
                    investorToFundsMap.get(key).add(permission.CT_PE_Fund_Vehicle__c);
                    System.debug(key);
                }
                System.debug(investorToFundsMap);
                CT_PE__Permission__c[] newPermissionToInsert = new CT_PE__Permission__c[]{};
                    for(CT_PE__Finaccount__c inv : investments){
                        for(String permId : permissionIds){
                            String key = inv.CT_PE__Account_Vehicle__c  + '-' + permId;
                            if(investorToContactsMap.containsKey(key) && investorToFundsMap.containsKey(key) && !investorToFundsMap.get(key).contains(inv.CT_PE__Fund_Vehicle__c)){
                                for(String conId : investorToContactsMap.get(key)){
                                    newPermissionToInsert.add(new CT_PE__Permission__c(
                                        CT_PE__Account_Vehicle__c= inv.CT_PE__Account_Vehicle__c,
                                        CT_PE_Fund_Vehicle__c=inv.CT_PE__Fund_Vehicle__c,
                                        CT_PE__Permission_Type__c=permId,
                                        CT_PE__Contact__c=conId,
                                        CT_PE__Status__c = 'Active'
                                    ));
                                }
                            }
                        }
                        
                    }
                
                if(!newPermissionToInsert.isEmpty()){
                    List<Database.SaveResult> results = Database.Insert(newPermissionToInsert, false);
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
                        logInstance.log('RIO_InvestmentPermissionsBatch', null, results, null, 'RIO', 'Method Name-Finish insert', 'BatchApex');
                    }
                    
                }
            }
        } catch (Exception ex) {
            if (!ex.getMessage().contains('duplicate')) {
                KKRLogger KKL = new KKRLogger();
                KKL.log('RIO_InvestmentPermissionsBatch', ex, 'Error_Log', 'RIO', 'Method Name-Finish expection', 'BatchApex');
            }
        }
    }
}