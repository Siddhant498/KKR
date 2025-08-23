@JsonAccess(serializable='always' deserializable='always')
global with sharing class contactBounceUpdateBatch extends CT_PE.BatchApex_Base_Job implements Database.Stateful {

    global Map<Id, List<et4ae5__IndividualEmailResult__c>> conBounceMap = new Map<Id, List<et4ae5__IndividualEmailResult__c>>();
    global Map<Id, et4ae5__IndividualEmailResult__c> conBounceMapWithNoBounce = new Map<Id, et4ae5__IndividualEmailResult__c>();
    global Map<Id, Integer> conCountMap = new Map<Id, Integer>();
    
    global override Database.QueryLocator start(Database.BatchableContext BC) {
        
        return Database.getQueryLocator([SELECT Id, et4ae5__HardBounce__c, et4ae5__SoftBounce__c, et4ae5__Contact__c, 
                                         et4ae5__Contact__r.Contact_Bounce__c, Contact_Bounce__c
                                         FROM et4ae5__IndividualEmailResult__c
                                         WHERE et4ae5__Contact__c != null
                                         AND Contact_Bounce__c = false
                                         AND et4ae5__Contact__r.RIO_Contact__c = true
                                         AND et4ae5__Contact__r.RecordType.Name = 'External Contact'
                                         ORDER BY et4ae5__Contact__c, LastModifiedDate DESC]);
    }
    
    global override void execute(Database.BatchableContext BC, List<sObject> scope) {
        
        List<et4ae5__IndividualEmailResult__c> emailResList = new List<et4ae5__IndividualEmailResult__c>();
        
        
        List<et4ae5__IndividualEmailResult__c> lstRecords = (List<et4ae5__IndividualEmailResult__c>) scope;
        System.debug('Size@@@' + scope.size());
        System.debug('lstRecords@@@' + lstRecords);
        try {
            if(!lstRecords.isEmpty()) {
                for(et4ae5__IndividualEmailResult__c invER: lstRecords) {
                    invER.Contact_Bounce__c = true;
                    emailResList.add(invER);
                    if(invER.et4ae5__Contact__r.Contact_Bounce__c == false) {
                        if(conBounceMap == NULL) {
                            conBounceMap = new Map<Id, List<et4ae5__IndividualEmailResult__c>>();
                            conCountMap = new Map<Id, Integer>();
                            conBounceMap.put(invER.et4ae5__Contact__c, new List<et4ae5__IndividualEmailResult__c>());
                            conBounceMap.get(invER.et4ae5__Contact__c).add(invER);
                            if(invER.et4ae5__HardBounce__c == true || invER.et4ae5__SoftBounce__c == true) {
                                conCountMap.put(invER.et4ae5__Contact__c, 1);
                            }
                        }
                        else if(conBounceMap != NULL && !conBounceMap.containsKey(invER.et4ae5__Contact__c)) {
                            conBounceMap.put(invER.et4ae5__Contact__c, new List<et4ae5__IndividualEmailResult__c>());
                            conBounceMap.get(invER.et4ae5__Contact__c).add(invER);
                            if(invER.et4ae5__HardBounce__c == true || invER.et4ae5__SoftBounce__c == true) {
                                if(conCountMap == NULL) {
                                    conCountMap = new Map<Id, Integer>();
                                    conCountMap.put(invER.et4ae5__Contact__c, 1);
                                }
                                if(conCountMap != NULL && !conCountMap.containsKey(invER.et4ae5__Contact__c)) {
                                    conCountMap.put(invER.et4ae5__Contact__c, 1);
                                }
                            }
                        }
                        else {
                            if(conBounceMap.get(invER.et4ae5__Contact__c).size() < 3) {
                                conBounceMap.get(invER.et4ae5__Contact__c).add(invER);
                                if(invER.et4ae5__HardBounce__c == true || invER.et4ae5__SoftBounce__c == true) {
                                    if(conCountMap != NULL && conCountMap.containsKey(invER.et4ae5__Contact__c)) {
                                        conCountMap.put(invER.et4ae5__Contact__c, (conCountMap.get(invER.et4ae5__Contact__c)) + 1);
                                    }
                                }
                            }
                        }                        
                    }
                    if(invER.et4ae5__Contact__r.Contact_Bounce__c == true) {
                        if(conBounceMapWithNoBounce == NULL) {
                            conBounceMapWithNoBounce = new Map<Id, et4ae5__IndividualEmailResult__c>();
                            conBounceMapWithNoBounce.put(invER.et4ae5__Contact__c, invER);
                        }
                        else if(conBounceMapWithNoBounce != NULL && !conBounceMapWithNoBounce.containsKey(invER.et4ae5__Contact__c)) {
                            conBounceMapWithNoBounce.put(invER.et4ae5__Contact__c, invER);
                        }
                        System.debug('conBounceMapWithNoBounce@@@' + conBounceMapWithNoBounce);
                    }
                }
                System.debug('conCountMap@@@' + conCountMap);
            }
            if(!emailResList.isEmpty()){
                List<Database.SaveResult> emailResults = Database.Update(emailResList, false);
                KKRLogger logInst = new KKRLogger();
                logInst.log('contactBounceUpdateBatch',null,emailResults,null,'RIO','Method Name-Execute','BatchApex');
                
            }
        }
        catch(exception ex){
            KKRLogger KKL=New KKRLogger();
            KKL.log('contactBounceUpdateBatch',ex,'Error_Log','RIO','Method Name-execute','BatchApex');
        }       
    }
    global override void finish(Database.BatchableContext BC) {

    List<Contact> contactsToUpdate = new List<Contact>();
    Set<Id> conIds = new Set<Id>();
    Set<Id> conIdstoFalse = new Set<Id>();
        try {
            if(conCountMap != NULL) {
                System.debug('conCountMap22222@@@' + conCountMap);
                for(Id conId : conCountMap.keySet()) {
                    if(conCountMap.get(conId) == 3) {
                        conIds.add(conId);
                    }
                }
            }
            if(conBounceMapWithNoBounce != NULL){ 
                for(Id conId : conBounceMapWithNoBounce.keySet()) {
                    if(conBounceMapWithNoBounce.get(conId).et4ae5__HardBounce__c == false && conBounceMapWithNoBounce.get(conId).et4ae5__SoftBounce__c == false) {
                        if(!conIds.contains(conId)) {
                            conIdstoFalse.add(conId);
                        }
                    }
                }
            }
            if(conIds != NULL) {
                System.debug('conIds@@ ' + conIds);
                for(Id conId  : conIds) {
                    Contact conUp = new Contact();
                    conUp.Id = conId;
                    conUp.Contact_Bounce__c = true;
                    System.debug('InsideConIdsIf' +conUp.Contact_Bounce__c);
                    contactsToUpdate.add(conUp);
                }
                
            }
            if(conIdstoFalse != NULL) {
                System.debug('conIdstoFalse@@ ' + conIdstoFalse.size());
                System.debug('conIdstoFalse@@ ' + conIdstoFalse);
                for(Id conId  : conIdstoFalse) {
                    Contact conUp = new Contact();
                    conUp.Id = conId;
                    conUp.Contact_Bounce__c = false;
                    contactsToUpdate.add(conUp);
                }
            }            
            if(contactsToUpdate != NULL){
                System.debug('contactsToUpdate@@@' + contactsToUpdate.size() +'contactsToUpdate '+ contactsToUpdate);
                List<Database.SaveResult> results = Database.Update(contactsToUpdate, false);
                KKRLogger logInstance = new KKRLogger();
                logInstance.log('contactBounceUpdateBatch',null,results,null,'RIO','Method Name-Execute','BatchApex');
            }
        }
        catch(exception ex){
            KKRLogger KKL=New KKRLogger();
            KKL.log('contactBounceUpdateBatch',ex,'Error_Log','RIO','Method Name-execute','BatchApex');
        }        
    }
}