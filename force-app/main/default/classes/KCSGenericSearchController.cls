public with sharing class KCSGenericSearchController {
    
    @AuraEnabled(cacheable=true)
    public static List<SObJectResult> getResults(String ObjectName, String fieldName, String value, List<String> selectedRecId, String attType, List<String> selectedAccId) {
        List<SObJectResult> sObjectResultList = new List<SObJectResult>();
        String query;
        String Condition;
        String internalContact = 'Internal_Contact' ;
        String externalContact = 'External_Contact' ;
        String cpgContact = 'CPG_Contact' ;
        String faContact = 'FA_Contact';
        String rowLimit = ' Limit 20';
        List<String> excludeCompany;
        try{
            if(ObjectName == 'Account'){
                excludeCompany = new List<String>();
                excludeCompany = Label.KCS_Exclude_Company_For_Interaction.split(';');
            }
            if(selectedRecId == null){
                selectedRecId = new List<String>();
            }
            
            for (Integer i = selectedRecId.size() - 1; i >= 0; i--) {
                if (selectedRecId[i] == null) {
                    selectedRecId.remove(i);
                }
            }
            
            if(attType == 'Internal')
            {
                Condition = ' and RecordType.DeveloperName =\'' + internalContact + '\''; 
            }else if(attType == 'External')
            {
                Condition = ' and AccountId IN: selectedAccId and ( RecordType.DeveloperName =\'' + externalContact + '\''+' or RecordType.DeveloperName =\'' + faContact + '\'' +' or RecordType.DeveloperName =\'' + cpgContact + '\')';
            }
            
            if(String.isNotEmpty(value)) {
                if(ObjectName == 'Contact'){
                    query = 'Select Id,Email,'+fieldName+' FROM '+ObjectName+' WHERE '+fieldName+' LIKE \'%' + value.trim() + '%\' and ID NOT IN: selectedRecId'+Condition + rowLimit;
                }else if(ObjectName == 'Opportunity'){
                    query = 'Select Id,CloseDate, KCS_Product_Close_Date_Name__r.KCS_Product_Close_Date__c, '+fieldName+' FROM '+ObjectName+' WHERE '+fieldName+' LIKE \'%' + value.trim() + '%\' and ID NOT IN: selectedRecId and AccountId IN: selectedAccId'+ rowLimit; // Added CloseDate to the query as part of KS1-2277
                }else if(ObjectName == 'Account') {
                    query = 'Select Id,Commonly_Known_As__c,'+fieldName+' FROM '+ObjectName+' WHERE '+'(Commonly_Known_As__c LIKE \'%' + value.trim() + '%\' OR '+fieldName+' LIKE \'%' + value.trim() + '%\') and ID NOT IN: selectedRecId and ID NOT IN: excludeCompany'+ rowLimit;  
                }else{
                    query = 'Select Id,KCS_AKA_Name_s__c, KCS_Asset_Class__c, '+fieldName+' FROM '+ObjectName+' WHERE '+'(KCS_AKA_Name_s__c LIKE \'%' + value.trim() + '%\' OR '+   fieldName+' LIKE \'%' + value.trim() + '%\') and ID NOT IN: selectedRecId'+ rowLimit;  
                }
                if(ObjectName == 'Contact'){
                    for(sObject so : Database.Query(query)) {
                        String fieldvalue = (String)so.get(fieldName);
                        String fieldvalue2 = (String)so.get('Email');
                        sObjectResultList.add(new SObjectResult(fieldvalue,fieldvalue2, so.Id));
                    }
                }else if(ObjectName == 'KCS_Fund_Product__c' || ObjectName == 'Account'){
                    String subtext = (ObjectName == 'KCS_Fund_Product__c')?'KCS_AKA_Name_s__c':'Commonly_Known_As__c';
                    for(sObject so : Database.Query(query)) {
                        String fieldvalue1 = (String)so.get(fieldName);
                        String fieldvalue2 = (String)so.get(subtext);
                        // START : KS1-2151 Changes
                        if('KCS_Fund_Product__c'.equalsIgnoreCase(ObjectName)) {
                            fieldvalue2 = String.isNotBlank(fieldvalue2) ? fieldvalue2 : '';    
                            String fieldvalue3 = (String)so.get('KCS_Asset_Class__c');
                            fieldvalue3 = String.isNotBlank(fieldvalue3) ? fieldvalue3 : '';
                            fieldvalue2 = String.isNotBlank(fieldvalue2) ? fieldvalue2 + (String.isNotBlank(fieldvalue3) ? ' • ' + fieldvalue3 : '') : + fieldvalue3;
                        }
                        // END : KS1-2151 Changes
                        sObjectResultList.add(new SObjectResult(so.Id,fieldvalue1,fieldvalue2));
                    }
                }else if(ObjectName == 'Opportunity'){ // START: KS1-2277 Changes
                    for(sObject so : Database.Query(query)) {
                        Opportunity opp = (Opportunity)so;
                        String fieldvalue = (String)so.get(fieldName);
                        String fieldvalue2 = '';
                        if(opp.CloseDate != null) {
                            DateTime dt = DateTime.newInstance(opp.CloseDate,Time.newInstance(0, 0, 0, 0)) ;
                            fieldvalue2 = dt.format('MM/dd/yyyy');
                        }
                        sObjectResultList.add(new SObjectResult(so.Id, fieldvalue, fieldvalue2));
                    } // END: KS1-2277 Changes
                }else{
                    for(sObject so : Database.Query(query)) {
                        String fieldvalue = (String)so.get(fieldName);
                        sObjectResultList.add(new SObjectResult(fieldvalue,so.Id));
                    }
                }
                
            }
        }
        catch(Exception ex){
            KCSExceptionHandler.logException(ex,'KCSGenericSearchController','Apex Controller');
            
        }
        system.debug('sObjectResultList:'+sObjectResultList);
        return sObjectResultList;
    }
    @AuraEnabled(cacheable=true)
    public static List<SObJectResult> getCurrentUser(Id userId ) {
        List<SObJectResult> sObjectResultList = new List<SObJectResult>();
        try{
            //List<String> emails = new List<String>();
            User userEmail = [SELECT Id, Email FROM User Where Id = :userId];
            String email = userEmail.Email;
            String query = 'Select Id, Name, Email FROM Contact WHERE Email = :email';
            for(sObject so : Database.Query(query)) {
                String fieldvalue = (String)so.get('Name');
                String fieldvalue2 = (String)so.get('Email');
                sObjectResultList.add(new SObjectResult(fieldvalue,fieldvalue2, so.Id, 'Internal'));
            }
        }
        catch(Exception ex){
            KCSExceptionHandler.logException(ex,'KCSGenericSearchController','Apex Controller');
        }
        return sObjectResultList;  
    }
    
    @AuraEnabled(cacheable=true)
    public static List<SObJectResult> getResultsOfRecords(Id recordIdFromParent) {
        List<SObJectResult> sObjectResultList = new List<SObJectResult>();
        String query;
        Map<string,String> rcdTypeMap = new Map<string,String>();
        List<String> excludeCompany;
        try{
            String sObjName = recordIdFromParent.getSObjectType().getDescribe().getName();
            if(sObjName == 'Account'){
                excludeCompany = new List<String>();
                excludeCompany = Label.KCS_Exclude_Company_For_Interaction.split(';');
            }
            
            if(sObjName == 'Opportunity')
                query = 'Select Id,Name,AccountId FROM Opportunity WHERE Id = :recordIdFromParent';  
            if(sObjName == 'Account')
                query = 'Select Id,Name FROM Account WHERE Id = :recordIdFromParent and ID NOT IN: excludeCompany';  
            if(sObjName == 'Contact'){
                query = 'Select Id,Name,Email,AccountId,RecordTypeId FROM Contact WHERE Id = :recordIdFromParent';
                for(RecordType rec :[SELECT Id, Name FROM RecordType WHERE SObjectType = 'Contact'])
                {
                    rcdTypeMap.put(rec.Id,rec.Name);
                }
            }
             if(sObjName == 'KCS_Fund_Product__c')
                query = 'Select Id,Name FROM KCS_Fund_Product__c WHERE Id = :recordIdFromParent'; 
            
            if(sObjName == 'Opportunity'){
                for(sObject so : Database.Query(query)) {
                    String fieldvalue = (String)so.get('Name');
                    Id fieldvalue2 = (String)so.get('AccountId');
                    sObjectResultList.add(new SObjectResult(fieldvalue,fieldvalue2, so.Id));
                }
                
            }else if(sObjName == 'Contact'){
                for(sObject so : Database.Query(query)) {
                    String fieldvalue = (String)so.get('Name');
                    String fieldvalue2 = (String)so.get('Email');
                    Id fieldvalue3 = (String)so.get('AccountId');
                    string rcdType = rcdTypeMap.get((String)so.get('RecordTypeId'));
                    String recType = rcdType == 'Internal Contact'? 'Internal':((rcdType=='External Contact' || rcdType=='CPG Contact')?'External':'' );
                        sObjectResultList.add(new SObjectResult(fieldvalue,fieldvalue2,fieldvalue3, so.Id,recType));
                }
                
            }else{
                for(sObject so : Database.Query(query)) {
                    system.debug('SO:'+so);
                    String fieldvalue = (String)so.get('Name');
                    sObjectResultList.add(new SObjectResult(fieldvalue, so.Id));
                }
            } 
        }
        catch(Exception ex){
            KCSExceptionHandler.logException(ex,'KCSGenericSearchController','Apex Controller');
        }
        return sObjectResultList;
    }
    
    @AuraEnabled(cacheable=false)
    public static String getObjectName(Id recordId) {
        return recordId != null?recordId.getSObjectType().getDescribe().getName():'';
    }
    
    // Retrieving Contact based on outlook Attendees 
    @AuraEnabled(cacheable=false)
    public static List<SObJectResult> getAttendees(String attList, String type) {
        List<Contact> cntList = new List<Contact>();
        List<String> emailList = new List<String>() ;
        List<SObJectResult> sObjectResultList = new List<SObJectResult>();
        List<KCSOutlookEventWrapper.Attendee> reqAtt = new List<KCSOutlookEventWrapper.Attendee>();
        List<KCSOutlookEventWrapper.Attendee> optAtt = new List<KCSOutlookEventWrapper.Attendee>();
        Map<string,String> rcdTypeMap = new Map<string,String>();
        try{
            for(RecordType rec :[SELECT Id, Name FROM RecordType WHERE SObjectType = 'Contact'])
            {
                rcdTypeMap.put(rec.Id,rec.Name);
            }
            if(attList != null){
                KCSOutlookEventWrapper evtWrpr = (KCSOutlookEventWrapper) JSON.deserialize(attList,KCSOutlookEventWrapper.class);
                reqAtt = evtWrpr.requiredAttendees;
                optAtt = evtWrpr.optionalAttendees;
                if(reqAtt != null){
                    for(KCSOutlookEventWrapper.Attendee att:reqAtt){
                        emailList.add(att.email);
                    }
                }
                
                if(optAtt != null){
                    for(KCSOutlookEventWrapper.Attendee att:optAtt){
                        emailList.add(att.email);
                    }
                }
            }
            if(!emailList.isEmpty()){
                if(type == 'Internal'){
                    cntList = [Select Id,Name,Email,AccountId,RecordTypeId From Contact Where Email IN :emailList and  RecordType.DeveloperName = 'Internal_Contact'];
                }else if(type == 'External'){
                    cntList = [Select Id,Name,Email,AccountId,RecordTypeId From Contact Where Email IN :emailList and  (RecordType.DeveloperName = 'External_Contact' or RecordType.DeveloperName = 'CPG_Contact' )];
                }
                
                for(sObject so : cntList) {
                    String fieldvalue = (String)so.get('Name');
                    String fieldvalue2 = (String)so.get('Email');
                    Id fieldvalue3 = (String)so.get('AccountId');
                    string rcdType = rcdTypeMap.get((String)so.get('RecordTypeId'));
                    String recType = rcdType == 'Internal Contact'? 'Internal':((rcdType=='External Contact' || rcdType=='CPG Contact')?'External':'' );
                        sObjectResultList.add(new SObjectResult(fieldvalue,fieldvalue2,fieldvalue3, so.Id,recType));
                }
            }
        }
        catch(Exception ex){
            KCSExceptionHandler.logException(ex,'KCSGenericSearchController','Apex Controller');
        }
        return sObjectResultList;
    }
    
     @AuraEnabled(cacheable=false)
    public static String getAttendeeType(String recordId) {
        Map<string,String> rcdTypeMap = new Map<string,String>();
        string rcdType;
        for(RecordType rec :[SELECT Id, Name FROM RecordType WHERE SObjectType = 'Contact'])
            {
                rcdTypeMap.put(rec.Id,rec.Name);
            }
        Contact cnt = [Select RecordTypeId from Contact Where Id = :recordId];
        if(cnt != null){
            rcdType = rcdTypeMap.get(cnt.RecordTypeId);
        }
        
        return (rcdType == 'Internal Contact'? 'Internal':((rcdType=='External Contact' || rcdType=='CPG Contact')?'External':'' ));
    }
    
     @AuraEnabled(cacheable=false)
    public static List<SObJectResult> getRelatedProduct(String opptyId) {
        String prdtId;
        List<SObJectResult> prdtWrapper = new List<SObJectResult>();
        prdtId = [Select Id,KCS_Product__c From Opportunity Where Id = :opptyId].KCS_Product__c;
        if(prdtId != ''){
          prdtWrapper = getResultsOfRecords(prdtId);
        }
        return prdtWrapper;
    }
    
     @AuraEnabled(cacheable=false)
    public static List<SObJectResult> getAccPrdtRelatedOpp(List<String> selectedAccId, List<String> selectedPrdtId, List<String> selectedRecId) {
      	List<SObJectResult> oppWrapper = new List<SObJectResult>();
        List<Opportunity> oppList = new List<Opportunity>();
        try {
            if(!selectedAccId.isEmpty() && !selectedPrdtId.isEmpty()){
                oppList = [Select id, Name from Opportunity Where AccountId IN :selectedAccId and KCS_Product__c In :selectedPrdtId and ID NOT IN: selectedRecId and IsClosed = false];
            }
            if(oppList.Size()>0){
                 for(Opportunity opp : oppList) {
                     oppWrapper.add(new SObjectResult(opp.Name,opp.Id));
                 }
            }
         }
        catch(Exception ex){
            KCSExceptionHandler.logException(ex,'KCSGenericSearchController','Apex Controller');
        }
        
        return oppWrapper;
    }
    
     @AuraEnabled(cacheable=false)
    public static List<SObJectResult> removeAccPrdtRelatedOpp(String removeId, List<String> selectedRecId) {
      	List<SObJectResult> oppWrapper = new List<SObJectResult>();
        List<Opportunity> oppList = new List<Opportunity>();
        try {
            if(removeId != ''){
                oppList = [Select id, Name from Opportunity Where (AccountId =:removeId or KCS_Product__c = :removeId) and ID IN: selectedRecId and IsClosed = false];
            }
            if(oppList.Size()>0){
                 for(Opportunity opp : oppList) {
                     oppWrapper.add(new SObjectResult(opp.Name,opp.Id));
                 }
            }
         }
        catch(Exception ex){
            KCSExceptionHandler.logException(ex,'KCSGenericSearchController','Apex Controller');
        }
        
        return oppWrapper;
    }
    
    
    
    public class SObjectResult {
        @AuraEnabled
        public String recName;
        @AuraEnabled
        public Id recId;
        @AuraEnabled
        public String recEmail;
        @AuraEnabled
        public Id objId;
        @AuraEnabled
        public String recType;
        @AuraEnabled
        public String subText;
        
        public SObJectResult(String recNameTemp,String recEmailTemp,Id recIdTemp) {
            recName = recNameTemp;
            recId = recIdTemp;
            recEmail = recEmailTemp;
        }
        
        public SObJectResult(Id recIdTemp,String recNameTemp,String subTextTemp) {
            recName = recNameTemp;
            recId = recIdTemp;
            subText = subTextTemp;
        }
        
        
        public SObJectResult(String recNameTemp,String recEmailTemp,Id recIdTemp,String recTypeTemp) {
            recName = recNameTemp;
            recId = recIdTemp;
            recEmail = recEmailTemp;
            recType = recTypeTemp;
        }
        
        public SObJectResult(String recNameTemp,String recEmailTemp,Id objIdTemp,Id recIdTemp,String recTypeTemp) {
            recName = recNameTemp;
            recEmail = recEmailTemp;
            recId = recIdTemp;
            objId = objIdTemp;
            recType = recTypeTemp;
        }
        public SObJectResult(String recNameTemp,Id objIdTemp,Id recIdTemp) {
            recName = recNameTemp;
            recId = recIdTemp;
            objId = objIdTemp;
        }
        public SObJectResult(String recNameTemp,Id recIdTemp) {
            recName = recNameTemp;
            recId = recIdTemp;
        }
        public SObJectResult() {
            
        }
    }
}