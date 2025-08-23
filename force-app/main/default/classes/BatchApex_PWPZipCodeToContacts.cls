/**
* @author          : Seeta Nallamothu (KKR)
* @createdDate     : 02-01-2022
* @lastModified    : 02-02-2023
* @testClass       : PWPWealthfirmZipcodeBatchTest
* @description     : Queries Contacts which are Type FA Contact and Mailing Zip code exists and RM does not exist on the records.
*                    A Record map is created with all PWP Zipcode mappings.Four fields are updated in Contact record when a matching Zipcode is found with Composite key
*@lastModified     : Mahesh Dobariya: Plus-1523, Changes related to IBD - 01/23/2024
**/
@JsonAccess(serializable='always' deserializable='always')
global with sharing class BatchApex_PWPZipCodeToContacts extends CT_PE.BatchApex_Base_Job {
    
    global override Database.QueryLocator start(Database.BatchableContext BC) {
        
        initialize();
        if(log == null) {
            log = new CT_PE.EventLogger('BatchApex_PWPZipCodeToContacts', 'Batch Apex');
            statistics = new BatchApex_Statistics();
            statistics.StartTime = Datetime.now();
            log.addMessage('Starting to run the PWP Zipcode Mapping - Job started at ' + statistics.StartTime);
        }
        log.addMessage('Job Id: '+ bc.getJobId());
        
        return Database.getQueryLocator([SELECT Id, Generalist_RM__c, MailingPostalCode, RecordType.Name,
                                         Territory__c, Division__c, PWP_Focus_Coverage__c, CPG_Type__c, Account.CKA_ID__c, Account.GWS_Account__c
                                         FROM Contact WHERE RecordType.DeveloperName = 'FA_Contact'
                                         AND Generalist_RM__c = NULL AND MailingPostalCode != NULL AND ((Account.Territory__C != '107865' 
                                         AND Account.Territory__C != 'US PWP - RIA') AND (Account.GWS_Account__c IN ( 'Wirehouse' , 'IBD')))]);        
    }
    
    global override void execute(Database.BatchableContext info, List<SObject> scope) {
        
        List<Contact> contacts = (List<Contact>) scope;
        List<String> postalCodes = new List<String>();
        Map<String, PWP_National_Sales_by_Coverage__c> postalCodeToSalesByCoverage = new Map<String, PWP_National_Sales_by_Coverage__c>();
        List<Contact> contactsToUpdate = new List<Contact>();
        
        for(Contact con: contacts) {
            postalCodes.add(con.MailingPostalCode +'_'+'IBD');
            postalCodes.add(con.MailingPostalCode +'_'+ con.account?.CKA_ID__c);
            postalCodes.add(con.MailingPostalCode);
        }

        List<PWP_National_Sales_by_Coverage__c> PWPSalesByCoverage = [SELECT Id,Name, Company__r.CKA_ID__C, Company__r.Territory__C,
                                                                    PWP_RM__c,PWP_RM__r.Name,PWP_Territory__c,
                                                                    PWP_Region__c,PWP_Postal_Code__c,PWP_Auto_Number__c
                                                                    FROM PWP_National_Sales_by_Coverage__c WHERE
                                                                    PWP_Postal_Code__c IN :postalCodes];

        for(PWP_National_Sales_by_Coverage__c sbc: PWPSalesByCoverage) {
            postalCodeToSalesByCoverage.put(sbc.PWP_Postal_Code__c, sbc);
        }
        
        for(Contact c : contacts) {
            if( !String.isBlank(c.MailingPostalCode)) { 
                String key = null;
                //narrowdown by adding IBD first
                if(c.account !=null && c.account.CKA_ID__C !=null) {
                    key = c.MailingPostalCode +'_'+ c.account.CKA_ID__C;
                }
                
                if(c.account !=null && c.account.GWS_Account__c == 'IBD' && !postalCodeToSalesByCoverage.containsKey(key)) {
                    key = c.MailingPostalCode +'_'+'IBD';
                }
                if (c.account !=null && c.account.GWS_Account__c != 'IBD' && !postalCodeToSalesByCoverage.containsKey(key)){
                    key = null;
                }
                if(!String.isBlank(key) && postalCodeToSalesByCoverage.containsKey(key)) {
                    PWP_National_Sales_by_Coverage__c pwp = postalCodeToSalesByCoverage.get(key);
                    c.Generalist_RM__c = pwp.PWP_RM__r.Id;
                    c.Territory__c = pwp.PWP_Territory__c;
                    c.Division__c = pwp.PWP_Region__c;
                    contactsToUpdate.add(c);
                } else if(postalCodeToSalesByCoverage.containsKey(c.MailingPostalCode) && key == null) {
                    PWP_National_Sales_by_Coverage__c pwp = postalCodeToSalesByCoverage.get(c.MailingPostalCode);
                    c.Generalist_RM__c = pwp.PWP_RM__r.Id;
                    c.Territory__c = pwp.PWP_Territory__c;
                    c.Division__c = pwp.PWP_Region__c;
                    contactsToUpdate.add(c);
                }
                
                c.CPG_Type__c = 'Financial Advisor';
            }
        }
        
        if(!contactsToUpdate.isEmpty()) {
            Database.update(contactsToUpdate, false);
        }
    }
    
    
    global override void finish(Database.BatchableContext BC) {
        try {
            statistics.EndTime = Datetime.now();
        } catch (Exception e) {
            log.addError('Exception: ' + e.getMessage() + ' [ line ' + e.getLineNumber()  + ' ]\r\n', 'Alert', 'BatchApex_PWPZipCodeToContacts', 'finish');
        } finally {
            //log.addMessage('Contacts Updated, Contacts Updated : [ ' + statistics.UpdatedRecords + ' ]');
            log.addMessage('Finished job at ' + statistics.EndTime);
            log.writeLog();
            runNextInSequence();
        }
    }
}