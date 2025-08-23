global class RIO_PermissionUpdateBatch implements Database.Batchable<sObject>, Database.Stateful  {
    global Database.QueryLocator start(Database.BatchableContext BC){
        string query = System.label.soql_query;
        return Database.getQueryLocator(query);
        
    }
    global void execute(Database.BatchableContext BC, List<CT_PE__Permission__c> scope) {
        system.debug('Test@@ '+scope);
        Set<Id> setAccountVehicles = new Set<Id>();
        Set<Id> setFundVehicles = new Set<Id>();
        Set<Id> setFundVehiclesWithoutAccount = new Set<Id>();
        List<CT_PE__Permission__c> lstReleventPermissions = new List<CT_PE__Permission__c>();
        for (CT_PE__Permission__c permission : scope) {
            if (permission.CT_PE_Fund_Vehicle__c != null) {
                lstReleventPermissions.add(permission);
                if(permission.CT_PE__Account_Vehicle__c != null){
                    setAccountVehicles.add(permission.CT_PE__Account_Vehicle__c);
                    setFundVehicles.add(permission.CT_PE_Fund_Vehicle__c);
                } else {
                    setFundVehiclesWithoutAccount.add(permission.CT_PE_Fund_Vehicle__c);
                }
            }
        }
        system.debug(setAccountVehicles);
        system.debug(setFundVehicles);
        Map<String, Id> mapKey_FindAccountId = new Map<String, Id>();
        //Note this is for the  CT Fund Id, KKR Product Id
        Map<String, Id> mapKey_FindFundId = new Map<String, Id>();
        if(!setAccountVehicles.isEmpty() && !setFundVehicles.isEmpty()){
            for (CT_PE__Finaccount__c finAccount:
                 [select Id, CT_PE__Account_Vehicle__c, CT_PE__Fund_Vehicle__c, CT_PE__Fund_Vehicle__r.CT_PE__Fund__c, Active_Investor__c
                  from CT_PE__Finaccount__c
                  where CT_PE__Account_Vehicle__c in :setAccountVehicles
                  and CT_PE__Fund_Vehicle__c in :setFundVehicles]) {
                      if (finAccount.Active_Investor__c && mapKey_FindAccountId.get(finAccount.CT_PE__Account_Vehicle__c + '_' + finAccount.CT_PE__Fund_Vehicle__c) == null) {
                          mapKey_FindAccountId.put(finAccount.CT_PE__Account_Vehicle__c + '_' + finAccount.CT_PE__Fund_Vehicle__c, finAccount.Id);
                      }
                  }
        }
        System.debug('%%%%%%%%%%%%%%%%%%'+mapKey_FindAccountId.size());
        List<CT_PE__Permission__c> up = new List<CT_PE__Permission__c>();
        for (CT_PE__Permission__c permission : lstReleventPermissions) {
            if (mapKey_FindAccountId.get(permission.CT_PE__Account_Vehicle__c + '_' + permission.CT_PE_Fund_Vehicle__c) != null) {
                permission.CT_PE__Investment__c = mapKey_FindAccountId.get(permission.CT_PE__Account_Vehicle__c + '_' + permission.CT_PE_Fund_Vehicle__c);
                up.add(permission);
            }
        }
        System.debug('*************'+up);
        System.debug('******************'+up.size());
        Database.Update(up, false);
        
    }
    global void finish(Database.BatchableContext BC){
        System.debug('Job ran succesfully');
    }
}