global without sharing class ExternalObjectIntegration {
    @AuraEnabled
    public static List<Account__x> getRecordsForSearchComponent(String name,String website,String billingCountry){
        System.debug('Name: '+ name + ' Website: '+ website + ' BC: '+ billingCountry);
        try{
            return ExternalObjectIntegration.findExternalRecords(name,website,billingCountry,'LIKE','Company');
        }catch(Exception ex){
            System.debug('Error message: '+ ex.getMessage() + ' '+ ex.getLineNumber());
        }
        return null;
    }

    @AuraEnabled
    public static Account__x searchForExternalRecords(String name, String website, String billingCountry, Id recordId){
        String returnValue;
        Account__x externalObjectToReturn = null;
        List<Account> accountsToCallout = new List<Account>();
        List<Account__x> externalObjectRecords = new List<Account__x>();
        try{
            externalObjectRecords = ExternalObjectIntegration.findExternalRecords(name,website,billingCountry,'=','Company');
            if(externalObjectRecords.size()>=1){
                Account accountToUpdate = new Account();
                accountToUpdate.Id = recordId;
                accountToUpdate.NGT_Company__c = externalObjectRecords[0].ExternalId;
                accountsToCallout.add(accountToUpdate);
                externalObjectToReturn = externalObjectRecords[0];
                String jsonBody = ExternalObjectIntegration.jsonGeneratorForAccount(accountsToCallout);
                ExternalObjectIntegration.compositeCalloutToExternalSource(jsonBody);
                
                Database.SaveResult result = Database.update(accountToUpdate,false);
                if(result.isSuccess()){
                    returnValue = 'SUCCESS';
                }else{
                    for(Database.Error err: result.getErrors()){
                        returnValue = err.getStatusCode() + ': ' + err.getMessage();
                    }
                }
                System.debug('Return Value inside searchForExternalRecords: '+ returnValue);
            }
        }catch(Exception ex){
            System.debug('Error message: '+ ex.getMessage() + ' '+ ex.getLineNumber());
        }
        System.debug('NGT Records while automatic save: '+ externalObjectRecords);
        return externalObjectToReturn;
    }

    public static List<Account__x> findExternalRecords(String nameAcc, String website, String billingCountryAcc, String operator, String recordType){
        String name = nameAcc.replace('\'','');
        String billingCountry = billingCountryAcc.replace('\'','');
        if(!recordType.equalsignorecase('company')){
            return null;
        }
        String url = operator.equalsIgnoreCase('LIKE')?getLikelyMatchWebsite(website):getExactMatchWebsite(website);
        String accountName = operator.equalsIgnoreCase('LIKE')?getLikelyMatchValue(name):name;
        String headquarter = operator.equalsIgnoreCase('LIKE')?getLikelyMatchValue(billingCountry):billingCountry;
        System.debug('Website: '+ url);
        String websiteQuery;
        String nameHqQuery;
        String nameQuery;
        String strEsc;
        String query = 'SELECT Id,ExternalId, Name__c, Website__c, BillingCountry__c,Description_Shadow_c__c,Priority_c__c,Industry__c,Sub_Industry_c__c,BillingCity__c,KKR_Primary_Owner_c__c,Check_In_Date_c__c,Last_Interaction_Date_c__c, CT_PE_Website_Domain_Match_Name_c__c FROM Account__x where RT_Name__c = :recordType ';
        if(operator.equalsIgnoreCase('LIKE')){
            List<Account__x> extAccountsToReturn = new List<Account__x>();
            Map<Id,Account__x> mapExtAccounts = new Map<Id,Account__x>();
            if(String.isNotEmpty(website)){
                websiteQuery = query + ' AND CT_PE_Website_Domain_Match_Name_c__c ' + operator + ':url ORDER BY CT_PE_Website_Domain_Match_Name_c__c ASC LIMIT 20';
                strEsc = String.escapeSingleQuotes(websiteQuery);
                System.debug('Query: '+ strEsc);
                mapExtAccounts.putAll((List<Account__x>)ExternalObjectQuery.records(Database.query(strEsc)));
            }

            if(String.isNotEmpty(name) && String.isNotEmpty(billingCountry)){
                nameHqQuery = query + ' AND Name__c ' + operator + ':accountName AND BillingCountry__c '+ operator + ':headquarter AND RT_Name__c = :recordType ORDER BY Name__c ASC LIMIT 20';
                strEsc = String.escapeSingleQuotes(nameHqQuery);
                System.debug('Query: '+ strEsc);
                mapExtAccounts.putAll((List<Account__x>)ExternalObjectQuery.records(Database.query(strEsc)));
            }

            if(String.isNotEmpty(name)){
                nameQuery = query + ' AND Name__c ' + operator + ':accountName AND RT_Name__c = :recordType ORDER BY Name__c ASC LIMIT 20';
                strEsc = String.escapeSingleQuotes(nameQuery);
                System.debug('Query for LIKE operator: '+ strEsc);
                mapExtAccounts.putAll((List<Account__x>)ExternalObjectQuery.records(Database.query(strEsc)));
            }
            extAccountsToReturn = mapExtAccounts.values();
            return extAccountsToReturn;
        }else{
            if(String.isNotEmpty(website)){
                query += ' AND CT_PE_Website_Domain_Match_Name_c__c ' + operator + ':url AND RT_Name__c = :recordType ORDER BY CT_PE_Website_Domain_Match_Name_c__c ASC LIMIT 20';
                // query += 'WHERE Website__c ' + operator + ':url ORDER BY Website__c ASC LIMIT 20';
            }else if(String.isNotEmpty(name) && String.isNotEmpty(billingCountry)){
                query += ' AND Name__c ' + operator + ':accountName AND BillingCountry__c '+ operator + ':headquarter AND RT_Name__c = :recordType ORDER BY Name__c ASC LIMIT 20';
            }else if(String.isNotEmpty(name)){
                query += ' AND Name__c ' + operator + ':accountName AND RT_Name__c = :recordType ORDER BY Name__c ASC LIMIT 20';
            }
            strEsc = String.escapeSingleQuotes(query);
            System.debug('Query: '+ query);
            return (List<Account__x>)ExternalObjectQuery.records(Database.query(strEsc));
        }
    }
    
    public static map<Id,Account__x> getAccountWithWebsite(List<Account> lstAcc){
        String recordTypeName = 'Company';
        map<Id,Account__x> mapExternalAcc = new map<Id,Account__x>();
        map<String,Id> mapAccWeb = new map<String,Id>();
        for(Account objAcc : lstAcc){
            if(String.isNotEmpty(objAcc.CT_PE__Website_Domain_Match_Name__c)){
                mapAccWeb.put(getExactMatchWebsite(objAcc.CT_PE__Website_Domain_Match_Name__c),objAcc.id);
            }
        }
        
        System.debug('mapAccWeb: '+ mapAccWeb);
        
        if(!mapAccWeb.isEmpty()){
            System.debug('Searching inside mapAccWeb');
            System.debug('mapAccWeb.keySet(): '+ mapAccWeb.keySet());
            for(Account__x objX: [SELECT Id,ExternalId,CT_PE_Website_Domain_Match_Name_c__c FROM Account__x WHERE RT_Name__c =:recordTypeName AND CT_PE_Website_Domain_Match_Name_c__c IN:mapAccWeb.keySet()]){
                System.debug('objX: ' + objX);
                if(mapAccWeb.containsKey(objX.CT_PE_Website_Domain_Match_Name_c__c)){
                    mapExternalAcc.put(mapAccWeb.get(objX.CT_PE_Website_Domain_Match_Name_c__c),objX);
                }
            }
        }
        return mapExternalAcc;
    }
    
    public static map<Id,Account__x> getAccountWithNameAndCountry(List<Account> lstAcc){
        String strEsc;
        String recordTypeName = 'Company';
        map<Id,Account__x> mapExternalAcc = new map<Id,Account__x>();
        map<String,Id> mapAccWeb = new map<String,Id>();
        String query = 'SELECT Id,ExternalId,Name__c,BillingCountry__c,CT_PE_Website_Domain_Match_Name_c__c from Account__x where RT_Name__c =:recordTypeName AND (';
        for(Account objAcc : lstAcc){
            String name = objAcc.Name;
            String hqCountry = objAcc.HQ_Country__c;
            if(string.isNotEmpty(name) && string.isNotEmpty(hqCountry)){
                mapAccWeb.put(getExactMatchWebsite(name+':'+hqCountry),objAcc.id);
                query += ' (Name__c =:name AND BillingCountry__c=:hqCountry) OR' ;
            }
        }
        System.debug('MapAccWeb: '+ mapAccWeb);
        query = query.removeEnd('OR') + ')';

        System.debug('Query inside getAccountWithNameAndCountry: '+ query);
        strEsc = String.escapeSingleQuotes(query);
        
        if(!mapAccWeb.isEmpty()){
            for(Account__x objX: Database.query(strEsc)){
                if(mapAccWeb.containsKey(objX.Name__c+':'+objX.BillingCountry__c)){
                    mapExternalAcc.put(mapAccWeb.get(objX.Name__c+':'+objX.BillingCountry__c),objX);
                }
            }
        }
        return mapExternalAcc;
    }
    
    public static map<Id,Account__x> getAccountWithName(List<Account> lstAcc){
        String recordTypeName = 'Company';
        map<Id,Account__x> mapExternalAcc = new map<Id,Account__x>();
        map<String,Id> mapAccWeb = new map<String,Id>();
        for(Account objAcc : lstAcc){
            if(string.isNotEmpty(objAcc.Name)){
                mapAccWeb.put(getExactMatchWebsite(objAcc.Name),objAcc.id);
            }
        }
        
        if(!mapAccWeb.isEmpty()){
            for(Account__x objX: [SELECT Id,ExternalId,Name__c,BillingCountry__c,CT_PE_Website_Domain_Match_Name_c__c FROM Account__x WHERE RT_Name__c =:recordTypeName AND Name__c IN:mapAccWeb.keySet()]){
                if(mapAccWeb.containsKey(objX.Name__c)){
                    mapExternalAcc.put(mapAccWeb.get(objX.Name__c),objX);
                }
            }
        }
        return mapExternalAcc;
    }

    public static map<Id,Account> getNGTAccountWithWebsite(List<Account__x> lstExtAcc){
        String recordTypeName = 'Company';
        // map<Id,Account__x> mapExternalAcc = new map<Id,Account__x>();
        map<Id,Account> mapAccount = new map<Id,Account>();
        map<String,Id> mapAccWeb = new map<String,Id>();
        for(Account__x objExtAcc : lstExtAcc){
            if(string.isNotEmpty(objExtAcc.CT_PE_Website_Domain_Match_Name_c__c)){
                mapAccWeb.put(getExactMatchWebsite(objExtAcc.CT_PE_Website_Domain_Match_Name_c__c),objExtAcc.Id);
            }
        }

        System.debug('MapAccWeb inside getNGTAccountWithWebsite: '+ mapAccWeb);
        
        if(!mapAccWeb.isEmpty()){
            for(Account acc: [SELECT Id,NGT_Company__c,Name,CT_PE__Website_Domain_Match_Name__c,HQ_Country__c,billingcountry,EXT_Unlink__c FROM Account WHERE RecordType.Name =:recordTypeName AND NGT_Company__c=null AND EXT_Unlink__c = false AND CT_PE__Website_Domain_Match_Name__c IN:mapAccWeb.keySet()]){
                System.debug('Org Name: '+acc.Name);
                if(mapAccWeb.containsKey(acc.CT_PE__Website_Domain_Match_Name__c)){
                    mapAccount.put(mapAccWeb.get(acc.CT_PE__Website_Domain_Match_Name__c),acc);
                }
            }
        }

        System.debug('MapAccount inside getNGTAccountWithWebsite: '+mapAccount);
        return mapAccount;
    }

    public static map<Id,Account> getNGTAccountWithNameAndCountry(List<Account__x> lstExtAcc){
        String recordTypeName = 'Company';
        String strEsc;
        map<Id,Account> mapAccount = new map<Id,Account>();
        map<String,Id> mapAccWeb = new map<String,Id>();
        String query = 'SELECT Id,NGT_Company__c,Name,CT_PE__Website_Domain_Match_Name__c,HQ_Country__c,billingcountry FROM Account WHERE RecordType.Name =:recordTypeName AND NGT_Company__c=null AND EXT_Unlink__c = false AND (';
        for(Account__x objExtAcc : lstExtAcc){
            String name = objExtAcc.Name__c;
            System.debug('Name inside getNGTAccountWithN&C: '+ name);
            String billingCountry = objExtAcc.BillingCountry__c;
            if(string.isNotEmpty(name) && string.isNotEmpty(billingCountry)){
                mapAccWeb.put(getExactMatchWebsite(name+':'+billingCountry),objExtAcc.Id);
                query += ' (Name =:name AND HQ_Country__c=:billingCountry) OR' ;
            }
        }
        
        query = query.removeEnd('OR') + ')';

        System.debug('MapAccWeb inside getNGTAccountWithNameAndCountry: '+ mapAccWeb);
        strEsc = String.escapeSingleQuotes(query);
        if(!mapAccWeb.isEmpty()){
            for(Account acc: Database.query(strEsc)){
                if(mapAccWeb.containsKey(acc.Name+':'+acc.HQ_Country__c)){
                    mapAccount.put(mapAccWeb.get(acc.Name+':'+acc.HQ_Country__c),acc);
                }
            }
        }

        System.debug('MapAccount inside getNGTAccountWithNameAndCountry: '+mapAccount);
        return mapAccount;
    }

    public static map<Id,Account> getNGTAccountWithName(List<Account__x> lstExtAcc){
        String recordTypeName = 'Company';
        map<Id,Account> mapAccount = new map<Id,Account>();
        map<String,Id> mapAccWeb = new map<String,Id>();
        for(Account__x objExtAcc : lstExtAcc){
            System.debug('Name inside getNGTAccountWithN&C: '+ objExtAcc.Name__c);
            if(string.isNotEmpty(objExtAcc.Name__c)){
                mapAccWeb.put(getExactMatchWebsite(objExtAcc.Name__c),objExtAcc.Id);
            }
        }

        System.debug('MapAccWeb inside getNGTAccountWithName: '+ mapAccWeb);
        
        if(!mapAccWeb.isEmpty()){
            for(Account acc: [SELECT Id, Name, CT_PE__Website_Domain_Match_Name__c,HQ_Country__c FROM Account WHERE RecordType.Name =:recordTypeName AND NGT_Company__c=null AND EXT_Unlink__c = false AND Name IN:mapAccWeb.keySet()]){
                if(mapAccWeb.containsKey(acc.Name)){
                    mapAccount.put(mapAccWeb.get(acc.Name),acc);
                }
            }
        }
        System.debug('MapAccount inside getNGTAccountWithName: '+mapAccount);
        return mapAccount;
    }

    @AuraEnabled
    public static String unlinkExternalRecord(Id recordId){
        String returnValue;
        try {
            Account acc = [
                SELECT Id,NGT_Company__c 
                FROM Account 
                WHERE Id=:recordId
            ];
            
            if(acc!=null){
                acc.NGT_Company__c = null;
                acc.EXT_Unlink__c = true;
                Database.SaveResult result = Database.update(acc,false);
                if(result.isSuccess()){
                    returnValue = 'SUCCESS';
                }else{
                    for(Database.Error err: result.getErrors()){
                        returnValue = err.getStatusCode() + ': ' + err.getMessage();
                    }
                }
            }
        }catch(Exception e) {
            returnValue='FAILED';
            throw new AuraHandledException(e.getMessage());
        }
        return returnValue;
    }

    @AuraEnabled
    public static String updateExternalRecord(Id externalId, Id recordId){
        String returnValue;
        try {
            Account acc = [
                SELECT Id,NGT_Company__c 
                FROM Account 
                WHERE Id=:recordId
            ];
            if(acc!=null){
                acc.NGT_Company__c = externalId;
                Database.SaveResult result = Database.update(acc,false);
                if(result.isSuccess()){
                    returnValue = 'SUCCESS';
                }else{
                    for(Database.Error err: result.getErrors()){
                        returnValue = err.getStatusCode() + ': ' + err.getMessage();
                    }
                }
            }
        } catch (Exception e) {
            returnValue='FAILED';
            throw new AuraHandledException(e.getMessage());
        }
        return returnValue;
    }

    @AuraEnabled
    public static Account__x getTheNewExternalRecordInfo(Id externalId){
        Account__x externalRecord;
        try {
            externalRecord = [
                SELECT Id,ExternalId, Name__c, Website__c, BillingCountry__c,Description_Shadow_c__c,Priority_c__c,Industry__c,Sub_Industry_c__c,BillingCity__c,KKR_Primary_Owner_c__c,Check_In_Date_c__c,Last_Interaction_Date_c__c 
                FROM Account__x 
                WHERE Id=:externalId];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return externalRecord;
    }
    
    @AuraEnabled
    public static Account__x getExternalObjectInfo (Id externalId){
        Account__x externalRecord;
        try{
            if(externalId!=null){
                externalRecord = [
                    SELECT Id,ExternalId, Name__c, Website__c, BillingCountry__c,Description_Shadow_c__c,Priority_c__c,Industry__c,Sub_Industry_c__c,BillingCity__c,KKR_Primary_Owner_c__c,Check_In_Date_c__c,Last_Interaction_Date_c__c 
                    FROM Account__x 
                    WHERE ExternalId=:externalId
                ];
            }
        }catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return externalRecord;
    }
    
    public static String getLikelyMatchWebsite(String value){
        String res = value.replaceFirst('^(https?://)?(www\\.)?','').split('/')[0];
        String urlValue = '%'+res+'%';
        return urlValue;
    }
    public static String getExactMatchWebsite(String value){
        String res = value.replaceFirst('^(https?://)?(www\\.)?','').split('/')[0];
        return res;
    }

    public static String getLikelyMatchValue(String value){
        String currentValue = '%'+value+'%';
        return currentValue;
    }

    public static string jsonGeneratorForAccount(List<Account> listAccount){
        List<map<String, Object>> accountlstData = new List<map<String, Object>>();
        map<String, Object> accountDataMap;
        
        for(Account objAcc : listAccount){
            accountDataMap = new map<String, Object>();
            accountDataMap.put('attributes',new map<String, Object>{'type' => 'Account'});
            accountDataMap.put('Id',objAcc.NGT_Company__c);
            accountDataMap.put('Polaris_Company__c',objAcc.id);
            
            accountlstData.add(accountDataMap);
        }
       
        Map<String, Object> finalJsonMap = new Map<String, Object>();
        
        finalJsonMap.put('allOrNone', false);
        finalJsonMap.put('records', accountlstData);
        
        return JSON.serialize(finalJsonMap);
    }
    
    @AuraEnabled
    public static void compositeCalloutToExternalSource(string body){
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:NGT_Named_Credentials/services/data/v56.0/composite/sobjects');
        req.setMethod('PATCH');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(body);
        Http http = new Http();
        HTTPResponse res = http.send(req);
        system.debug('res.getBody()--'+res.getBody());
        if(res.getStatusCode()==200){
            //perform action to save success and error report
            System.debug('Response Body: ' + res.getBody());
            System.debug('Status Code: '+ res.getStatusCode());
        }else{
            System.debug('Error happened:');
            System.debug('Response Body: ' + res.getBody());
            System.debug('Status Code: '+ res.getStatusCode());
        }
    }
}