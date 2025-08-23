@JsonAccess(serializable='always' deserializable='always')
global with sharing class RIOCloneFundFeederSetBatch extends CT_PE.BatchApex_Base_Job implements Database.Stateful{
    
    List<CT_PE__Permission__c> permsList = new List<CT_PE__Permission__c>();
    
    global override Database.QueryLocator start(Database.BatchableContext BC){
    DateTime dt = System.Now().addHours(-1);
    
        return Database.getQueryLocator([SELECT CT_PE__Permission_Type__c,CT_PE__Status__c,CT_PE__Alert_Status__c,Id,CT_PE__Contact__c,
                                            CT_PE_Fund_Vehicle__r.Name,CT_PE__Account_Vehicle__r.Name,CT_PE_Fund_Vehicle__c,CT_PE__Account_Vehicle__c,
                                            CT_PE__Account_Vehicle__r.CT_PE__Account__r.Name,CT_PE__Fund__c  
                                            FROM CT_PE__Permission__c 
                                            WHERE (CreatedDate>=:dt) AND CT_PE_Fund_Vehicle__r.CT_PE__Fund__r.Structured_Product__c= true 
                                            AND CT_PE__Permission_Type__r.Migration_Id__c !='199999' AND CT_PE__Permission_Type__r.Type__c IN ('Document', 'Mailing', 'Set')
                                            AND CT_PE_Fund_Vehicle__c != NULL 
                                            AND CT_PE__Contact__r.PCMS_Contact_Type__c != 'KKR Provider'
                                            AND CT_PE__Contact__c != NULL 
                                            AND CT_PE__Account_Vehicle__c != NULL
                                            AND CT_PE__Contact__r.Deleted__c = FALSE
                                            AND CT_PE__Contact__r.Archived__c = FALSE 
                                            AND CT_PE__Contact__r.RecordType_Short_Name__c != 'CPG']);
    }

    global override void execute(Database.BatchableContext BC, List<sObject> scope){
    Id underlinedfundInvestorPermissionTypeId = System.Label.Underlined_Fund_Investor_RecordId;
    Set<Id> fundIds = new Set<Id>();
    Set<Id> invIds = new Set<Id>();
    Set<Id> finalFundIds = new Set<Id>();
    Map<Id,Set<Id>> fundWithInv= new Map<Id,Set<Id>>();
    Map<Id,Set<Id>> fundWithFund= new Map<Id,Set<Id>>();
    Map<String, Underlined_Fund_Investor_relation__c> createMap = new Map<String, Underlined_Fund_Investor_relation__c>();
    Map<String, Underlined_Fund_Investor_relation__c> delMap = new Map<String, Underlined_Fund_Investor_relation__c>();
    Set<String> fundInvPair = new Set<String>();
    Map<String, CT_PE__Permission__c> uniqCombo = new Map<String, CT_PE__Permission__c>();
    
    System.debug('Size@@@' + scope.size());
    
    List<CT_PE__Permission__c> lstRecords = (List<CT_PE__Permission__c>) scope;
              
        try {
            for(CT_PE__Permission__c existingPerm : lstRecords) {
                if(!String.isBlank(existingPerm.CT_PE_Fund_Vehicle__c)) {
                    fundIds.add(existingPerm.CT_PE_Fund_Vehicle__c);
                }
            }
            if(!fundIds.isEmpty()) {
                for(Underlined_Fund_Investor_relation__c underLinedRel : [SELECT Investor__c, Fund__c, Status__c, CreatedDate 
                                                                            FROM Underlined_Fund_Investor_relation__c 
                                                                            WHERE Fund__c IN: fundIds 
                                                                            ORDER BY CreatedDate DESC]) {
                    if(!createMap.containsKey(underLinedRel.Investor__c+'_'+underLinedRel.Fund__c)) {
                            createMap.put(underLinedRel.Investor__c+'_'+underLinedRel.Fund__c, underLinedRel);
                    }
                }
                System.debug('@@@@createMap:::'+createMap + '@@@@delMap:::'+delMap);
                for(String fundInv : createMap.keySet()) {
                    if(createMap.get(fundInv).Status__c != 'Completed for Create permissions') {
                        createMap.remove(fundInv);
                    }
                    else {                        
                        Underlined_Fund_Investor_relation__c underLinedRel = new Underlined_Fund_Investor_relation__c();
                        underLinedRel = createMap.get(fundInv);
                        if(!String.isBlank(underLinedRel.Investor__c)) {
                            if(!fundInvPair.contains(createMap.get(fundInv).Fund__c+'-'+createMap.get(fundInv).Investor__c)) {
                                fundInvPair.add(createMap.get(fundInv).Fund__c+'-'+createMap.get(fundInv).Investor__c);
                            }
                            invIds.add(underLinedRel.Investor__c);
                            if(!fundWithInv.containsKey(underLinedRel.Fund__c)) {
                                fundWithInv.put(underLinedRel.Fund__c, new Set<Id>());
                                fundWithInv.get(underLinedRel.Fund__c).add(underLinedRel.Investor__c);
                            }
                            else {
                                fundWithInv.get(underLinedRel.Fund__c).add(underLinedRel.Investor__c);
                            }
                        }
                    }
                }
            }
            if(!fundWithInv.isEmpty()) { 
                for(CT_PE__Finaccount__c getFundsfromInv : [SELECT CT_PE__Fund__c, CT_PE__Fund_Vehicle__c, Active_Investor__c, CT_PE__Account_Vehicle__c
                                                                FROM CT_PE__Finaccount__c 
                                                                WHERE CT_PE__Account_Vehicle__c in: invIds]) {
				   if(!fundWithInv.isEmpty() && invIds.contains(getFundsfromInv.CT_PE__Account_Vehicle__c)) {
                        for(String key : fundWithInv.keySet()) {
                            if(fundWithInv.get(key).contains(getFundsfromInv.CT_PE__Account_Vehicle__c)){
								if(!fundWithFund.containsKey(key)) {
                                    fundWithFund.put(key, new Set<Id>());
                                    fundWithFund.get(key).add(getFundsfromInv.CT_PE__Fund_Vehicle__c);
                                }
                                else {
                                    fundWithFund.get(key).add(getFundsfromInv.CT_PE__Fund_Vehicle__c);
                                }
                           }
                        }
                    }
                }
            } 
			
			List<CT_PE__Permission__c> lstPermissionsToInsert = new List<CT_PE__Permission__c>();
            
            for(CT_PE__Permission__c permission : lstRecords) {
                if(fundWithFund.containsKey(permission.CT_PE_Fund_Vehicle__c)) {
                    for(Id fund : fundWithFund.get(permission.CT_PE_Fund_Vehicle__c)) {
                        if(uniqCombo != NULL && !uniqCombo.containsKey(permission.CT_PE_Fund_Vehicle__c + '|' + permission.CT_PE__Contact__c)) {
                            System.debug('@@fundId' + permission.CT_PE_Fund_Vehicle__c + 'fund@@@' +fund);
                            CT_PE__Permission__c clonedpermission = permission.clone(false, false, false, false);
                            clonedpermission.CT_PE_Fund_Vehicle__c = fund;
                            clonedpermission.CT_PE__Permission_Type__c = underlinedfundInvestorPermissionTypeId;
                            clonedpermission.Alert_on_Mailing__c = false;
                            clonedpermission.CT_PE__Alert_Status__c = 'Inactive';
                            clonedpermission.CT_PE__Active__c = true;
                            clonedpermission.CT_PE__Account_Vehicle__c =null;
                            clonedpermission.Created_Source__c ='Feeder Fund - Contact Batch Class';
                            String uniqueStr = clonedpermission.CT_PE_Fund_Vehicle__c + '|' + clonedpermission.CT_PE__Contact__c;
                            uniqCombo.put(uniqueStr, clonedpermission);
                            lstPermissionsToInsert.add(clonedpermission);
                            finalFundIds.add(fund);
                        }
                    }
                }
            }
            System.debug('@@@lstPermissionsToInsertSize::::' +lstPermissionsToInsert.size()+ '@@@lstPermissionsToInsert' +lstPermissionsToInsert);
            if(!lstPermissionsToInsert.isEmpty()) {
                List<RIO_Permission_Action_Item__c> actItemList = new List<RIO_Permission_Action_Item__c>();
                for(RIO_Permission_Action__c permAct : [SELECT Id, (SELECT Id, Contact_Ids__c, Completed__c,  
                                                                            RIO_Permission_Action__r.Name, Fund_Id_s__c
                                                                            FROM RIO_Permission_Action_Items__r
                                                                            WHERE Completed__c = true
                                                                            AND RecordType.Name = 'Structured Product'
                                                                            AND Fund_Id_s__c in: finalFundIds) 
                                                                FROM RIO_Permission_Action__c 
                                                                WHERE Status__c = 'Completed'
                                                                AND FundInvestorPair__c in: fundInvPair]) {
                    
                    actItemList.addAll(permAct.RIO_Permission_Action_Items__r);
                }
                if(!actItemList.isEmpty()) {
                    for(RIO_Permission_Action_Item__c rioActItm : actItemList) {
                        for(integer i=0;i<lstPermissionsToInsert.size();i++) {
                            if(!String.isBlank(rioActItm.Contact_Ids__c) && rioActItm.Contact_Ids__c.contains(lstPermissionsToInsert[i].CT_PE__Contact__c) 
                                && !String.isBlank(rioActItm.Fund_Id_s__c) && rioActItm.Fund_Id_s__c == lstPermissionsToInsert[i].CT_PE_Fund_Vehicle__c) {
                               System.debug('i::'+i);							   
							   lstPermissionsToInsert.remove(i);
                            }
                        }               
                    }
                }
                System.debug('@@@lstPermissionsToInsertbeforeSize::::' +lstPermissionsToInsert.size() + '@@@lstPermissionsToInsertbefore' +lstPermissionsToInsert);
                if(!lstPermissionsToInsert.isEmpty()) {
                    if(permsList == NULL) {
                        permsList = new List<CT_PE__Permission__c>();
                    }
                    permsList.addAll(lstPermissionsToInsert);
                    List<Database.SaveResult> results = Database.insert(lstPermissionsToInsert,false);

                    KKRLogger logInstance = new KKRLogger();
                    logInstance.log('RIOCloneFundFeederSetBatch',null,results,null,'RIO','Method Name-Execute','BatchApex');
                }
            }
        }
        catch(exception ex){
            system.debug('exception'+ex + 'errorMsg'+ex.getMessage());
            if(!ex.getMessage().contains('duplicate')) {
                KKRLogger KKL=New KKRLogger();
                KKL.log('RIOCloneFundFeederSetBatch',ex,'Error_Log','RIO','Method Name-execute','Batch Class');
            }
        }
    }
    global override void finish(Database.BatchableContext BC){
        List<RIO_Permission_Action_Item__c> acList = new List<RIO_Permission_Action_Item__c>();
        Map<Id, Set<Id>> fundIds = new Map<Id, Set<Id>>();
        String conStr;
        if(permsList != null) {
            for(CT_PE__Permission__c perm : permsList) {
                if(!fundIds.containsKey(perm.CT_PE_Fund_Vehicle__c)) {
                    fundIds.put(perm.CT_PE_Fund_Vehicle__c, new Set<Id>());
                    fundIds.get(perm.CT_PE_Fund_Vehicle__c).add(perm.CT_PE__Contact__c);
                }
                else {
                    fundIds.get(perm.CT_PE_Fund_Vehicle__c).add(perm.CT_PE__Contact__c);
                }
            }
            List<RIO_Permission_Action_Item__c> actItemList =  [SELECT Id, Contact_Ids__c, Completed__c, RIO_Permission_Action__r.Name, Fund_Id_s__c
                                                                FROM RIO_Permission_Action_Item__c
                                                                WHERE Completed__c = true
                                                                AND RecordType.Name = 'Structured Product' AND Fund_Id_s__c in: fundIds.keySet()];          
            for(Id fId : fundIds.keySet()) {
                for(RIO_Permission_Action_Item__c ac: actItemList) {
                    if(ac.Fund_Id_s__c == fId) {
                        conStr = '';
                        for(Id conId : fundIds.get(fId)) {
                            if(!String.isBlank(ac.Contact_Ids__c) && !ac.Contact_Ids__c.contains(conId) && !conStr.contains(conId)) {
                                if(!String.isBlank(conStr)) {
                                    conStr += ';' + conId; 
                                }
                                else {
                                    conStr = conId;     
                                }
                            } 
                        }                       
                        if(!String.isBlank(conStr)) {
                            if(!String.isBlank(ac.Contact_Ids__c)) {
                                ac.Contact_Ids__c = ac.Contact_Ids__c +';'+ conStr;
                            }
                            else if(String.isBlank(ac.Contact_Ids__c)) {
                                ac.Contact_Ids__c = conStr;
                            }
                            if(!acList.contains(ac)) {
                                acList.add(ac);
                            }
                        }
                    }
                }
            }
            if(!acList.isEmpty()) {
                Database.update(acList,false);
            }
        }
    }
}