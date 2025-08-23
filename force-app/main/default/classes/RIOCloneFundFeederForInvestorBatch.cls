@JsonAccess(serializable='always' deserializable='always')
global with sharing class RIOCloneFundFeederForInvestorBatch extends CT_PE.BatchApex_Base_Job implements Database.Stateful {
    Map<Id, List<CT_PE__Finaccount__c>> invstMap;
    Map<Id,Set<Id>> invWithFunds;    
    Set<Id> fundIds;
    List<CT_PE__Finaccount__c> invstList;
    Map<Id, Set<Id>> fundWithCons = new Map<Id, Set<Id>>();
    Set<String> fundInvPairs = new Set<String>();


    public RIOCloneFundFeederForInvestorBatch(Map<Id, List<CT_PE__Finaccount__c>> invstMap, Map<Id, Set<Id>> invWithFunds, Set<Id> fundIds, List<CT_PE__Finaccount__c> invstList) {
        this.invstMap = invstMap;
        this.invWithFunds = invWithFunds;
        this.fundIds = fundIds;
        this.invstList = invstList;
    }

    global override Database.QueryLocator start(Database.BatchableContext BC) {
    
        return Database.getQueryLocator([SELECT Id, CT_PE__Contact__c, CT_PE_Fund_Vehicle__c
                                            FROM CT_PE__Permission__c
                                            WHERE CT_PE__Permission_Type__r.Type__c IN ('Document','Mailing','Set') 
                                            AND CT_PE_Fund_Vehicle__c in: fundIds
                                            AND CT_PE__Account_Vehicle__c != NULL
                                            AND CT_PE_Fund_Vehicle__c != NULL 
                                            AND CT_PE__Contact__c != NULL 
                                            AND CT_PE__Contact__r.Deleted__c = FALSE
                                            AND CT_PE__Contact__r.Archived__c = FALSE 
                                            AND CT_PE__Contact__r.RecordType_Short_Name__c != 'CPG'
                                            AND CT_PE__Contact__r.PCMS_Contact_Type__c != 'KKR Provider' 
                                            ORDER BY CT_PE__Contact__r.Name,CT_PE_Fund_Vehicle__r.Name,CT_PE__Account_Vehicle__r.Name]);
    }

    global override void execute(Database.BatchableContext BC, List<sObject> scope) {

    Id underlinedfundInvestorPermissionTypeId = System.Label.Underlined_Fund_Investor_RecordId;
    Map<Id, Set<Id>> invWithCons = new Map<Id, Set<Id>>();   
    List<CT_PE__Permission__c> permissionRecordsToCreate = new List<CT_PE__Permission__c>();
    List<CT_PE__Permission__c> lstRecords = (List<CT_PE__Permission__c>) scope;
    System.debug('Size@@@' + scope.size());
        try {
            if(!lstRecords.isEmpty()) {
                for(CT_PE__Permission__c perm: lstRecords) {
                    if(fundWithCons == NULL) {
                        fundWithCons = new Map<Id, Set<Id>>();
                    }
                    if(fundWithCons != NULL && !fundWithCons.containsKey(perm.CT_PE_Fund_Vehicle__c)) {
                        fundWithCons.put(perm.CT_PE_Fund_Vehicle__c, new Set<Id>());
                        fundWithCons.get(perm.CT_PE_Fund_Vehicle__c).add(perm.CT_PE__Contact__c);
                    }
                    else {
                        fundWithCons.get(perm.CT_PE_Fund_Vehicle__c).add(perm.CT_PE__Contact__c);
                    }
                    System.debug('fundWithCons@@@' + fundWithCons);
                }
            }
            if(!fundWithCons.isEmpty()) {
                for(Id invId : invWithFunds.keySet()) {
                    for(Id fundId : invWithFunds.get(invId)) {
                        fundInvPairs.add(fundId + '-' + invId);
                        if(fundWithCons.containsKey(fundId)) {
                            if(!invWithCons.containsKey(invId)) {
                                invWithCons.put(invId, new Set<Id>());
                                invWithCons.get(invId).addAll(fundWithCons.get(fundId));
                            }
                            else {
                                invWithCons.get(invId).addAll(fundWithCons.get(fundId));
                            }
                        }
                    }
                }
                System.debug('invWithCons@@@' + invWithCons);
            }
            for(CT_PE__Finaccount__c invRec : invstList) {
                if(InvWithCons.containsKey(invRec.CT_PE__Account_Vehicle__c)) {
                    for(Id conId : invWithCons.get(invRec.CT_PE__Account_Vehicle__c)) {
                        CT_PE__Permission__c newPermission = new CT_PE__Permission__c();
                        newPermission.CT_PE_Fund_Vehicle__c = invRec.CT_PE__Fund_Vehicle__c;
                        newPermission.CT_PE__Permission_Type__c = underlinedfundInvestorPermissionTypeId; 
                        newPermission.CT_PE__Alert_Status__c = 'Inactive';
                        newPermission.CT_PE__Status__c = 'Active';
                        newPermission.Alert_on_Mailing__c = false;
                        newPermission.CT_PE__Active__c = true;
                        newPermission.CT_PE__Contact__c = conId;
                        newPermission.Created_Source__c ='Feeder Fund - Investor Batch Class';
                        permissionRecordsToCreate.add(newPermission);
                    }
                }
            }
            System.debug('permissionRecordsToCreate@@@' + permissionRecordsToCreate.size()+ permissionRecordsToCreate);
            if(!permissionRecordsToCreate.isEmpty()){
                // Insert the new permission records
                List<Database.SaveResult> results = Database.Insert(permissionRecordsToCreate, false);
                KKRLogger logInstance = new KKRLogger();
                logInstance.log('RIOCloneFundFeederForInvestorBatch',null,results,null,'RIO','Method Name-Execute','BatchApex');
            }
        }
        catch(exception ex){
            if(!ex.getMessage().contains('duplicate')) {
                KKRLogger KKL=New KKRLogger();
                KKL.log('RIOCloneFundFeederForInvestorBatch',ex,'Error_Log','RIO','Method Name-execute','BatchApex');
            }
        }       
    }
    global override void finish(Database.BatchableContext BC) {
        List<RIO_Permission_Action__c> RIOPermissionActionList = new List<RIO_Permission_Action__c>();
        Map<String, RIO_Permission_Action__c> permActMap = new Map<String, RIO_Permission_Action__c>();
        List<RIO_Permission_Action_Item__c> permActItemList = new List<RIO_Permission_Action_Item__c>();
        String actionItems_RecordTypeId = Schema.getGlobalDescribe().get('RIO_Permission_Action_Item__c').getDescribe().getRecordTypeInfosByDeveloperName().get('Structured_Product').getRecordTypeId();
        String action_RecordTypeId = Schema.getGlobalDescribe().get('RIO_Permission_Action__c').getDescribe().getRecordTypeInfosByDeveloperName().get('Structured_Product').getRecordTypeId();
        Set<Id> setcontactIds = new Set<Id>();


        if(!fundInvPairs.isEmpty()){
            for(RIO_Permission_Action__c rioAct : [SELECT Id, FundInvestorPair__c 
                                                    FROM RIO_Permission_Action__c
                                                    WHERE FundInvestorPair__c in: fundInvPairs]) {
                if(!permActMap.containsKey(rioAct.FundInvestorPair__c)) {
                    permActMap.put(rioAct.FundInvestorPair__c, rioAct);
                }
            }
        }
        if(permActMap != null) {
            for(Id invId : invWithFunds.keySet()) {
                for(Id fundId : invWithFunds.get(invId)) {
                    if(invstMap.containsKey(invId)) {
                        for(CT_PE__Finaccount__c finAcc : invstMap.get(invId)) {
                            if(fundWithCons.containsKey(fundId)) {
                                setcontactIds = fundWithCons.get(fundId);
                                RIO_Permission_Action_Item__c actionItem = new RIO_Permission_Action_Item__c();
                                actionItem.RIO_Permission_Action__c = permActMap.get(fundId + '-' + invId).Id;
                                actionItem.Fund_Id_s__c = finAcc.CT_PE__Fund_Vehicle__c;
                                actionItem.Contact_Ids__c = String.join(setcontactIds, ';');
                                actionItem.RecordTypeId = actionItems_RecordTypeId;
                                actionItem.Investor_ID_s__c = invId;
                                actionItem.Completed__c = true;
                                permActItemList.add(actionItem);
                            }
                        }
                    }
                }
            }
        }
        if(!permActItemList.isEmpty()) {
            Database.insert(permActItemList,false);
        }

    }
}