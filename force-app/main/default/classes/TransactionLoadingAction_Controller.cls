/*********************************************************************************************
 * @description       : Handler for the Contact Merge process.
 * 
 * TEs Class: TEST_TransactionLoadingAction_Controller
 * 
 * Modifications Log
 * Date         Modified by                               Modification
 * 2024-03-05   mahesh.dobariya@consultant.kkr.com   -    Plus-1620 - Added Tag Bulk Attribute to Contact in Init, createContactAttributes and emailSend
 * 2024-03-12   mahesh.dobariya@consultant.kkr.com   -    Plus-1835 Added Untag bulk Atrribute
 * 2024-03-14   mahesh.dobariya@consultant.kkr.com   -    Plus-1620 Report URl fixed
 * 2024-03-25   mahesh.dobariya@consultant.kkr.com   -    Plus-1871 Multiple Attribute groups functionality
 * 2024-04-22   mahesh.dobariya@consultant.kkr.com   -    Plus-1940 Parent and Grand Parent Group relationship
 * 2024-05-22   mahesh.dobariya@consultant.kkr.com   -    Plus-2092 Don't show Credit RM for Default Delear
 */

public class TransactionLoadingAction_Controller {

    public TransactionLoadingAction_Controller() {
        
    }

    @AuraEnabled
    public static Map<String,String> initialize() {
        Bulk_Action__c newBulkAction = new Bulk_Action__c();

        List<Transaction_Loader_Setting__mdt> lstSettings = new List<Transaction_Loader_Setting__mdt>();
        for (Transaction_Loader_Setting__mdt settings : [SELECT Id, Platform_Name__c, Platform_Id__c from Transaction_Loader_Setting__mdt order by Platform_Name__c]) {
            lstSettings.add(settings);
        }

        List<CT_PE__Fund__c> lstFunds = new List<CT_PE__Fund__c>();
        //for default load we are doing for Books
        for (CT_PE__Fund__c fund : [SELECT Id, Name from CT_PE__Fund__c where Display_Fund_on_Transaction_Loader__c includes ('Books') ORDER BY Name]) {
            lstFunds.add(fund);
        }
        
        //Transaction Type based on user Plus-1685,Plus-1620
        Id uId = userInfo.getUserId();
        Set<String> transactionTypes = new Set<String>{'Books'};
           
        List<PermissionSetAssignment> permissionSetList = [SELECT PermissionSet.Name FROM PermissionSetAssignment WHERE AssigneeId =:uId];
		Set<String> setPermissionsetName = new Set<String>();
        for(PermissionSetAssignment psa: permissionSetList){
            setPermissionsetName.add(psa.PermissionSet.Name);
        }
        Schema.DescribeFieldResult fieldResult = CT_PE__Fund__c.Display_Fund_on_Transaction_Loader__c.getDescribe();
        List<Schema.PicklistEntry> pickListValues = fieldResult.getPicklistValues();
        for(Schema.PicklistEntry plv:pickListValues){            
            if((plv.getLabel().trim() == 'Trades' && setPermissionsetName.contains('Transaction_Loader_Trades')) || plv.getLabel().trim() != 'Trades'){
                transactionTypes.add (plv.getLabel());
            }
        }
		if(setPermissionsetName.contains('Tag_Bulk_Attribute_to_Contacts')){transactionTypes.add ('Tag Bulk Attribute to Contact');}
        
        List<Attribute_Group__c> lstAttGroup = [Select id, name from Attribute_Group__c where (Display_On__c = 'Transaction Loader' and parent__c = null) order by Name ASC];
        

        // Callout
        Web_Service_Setting__mdt customSetting = [SELECT Id, Client_Id__c, Client_Secret__c, Grant_Type__c, Method__c, Scope__c, Auth_URL__c, Exec_URL__c
        FROM Web_Service_Setting__mdt WHERE MasterLabel = 'Transaction Loader' limit 1];

        // Instantiate a new http object
        Http h = new Http();

        // Instantiate a new HTTP request, specify the method (GET) as well as the endpoint
        HttpRequest req = new HttpRequest();
        req.setEndpoint(customSetting.Auth_URL__c);
        req.setMethod(customSetting.Method__c);

        String reqBody = 'grant_type=client_credentials&client_id='+customSetting.Client_Id__c+'&client_secret='+customSetting.Client_Secret__c;
        req.setBody(reqBody);

        // Send the request, and return a response
        String accessToken;
        if (!Test.isRunningTest()) {
            HttpResponse res = h.send(req);
            Map<String, Object> m = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            accessToken = String.valueOf(m.get('access_token'));
        }

        Map<String,String> response = new Map<String,String>();
        response.put('bulkAction', JSON.serialize(newBulkAction));
        response.put('lstSettings', JSON.serialize(lstSettings));
        response.put('lstFunds', JSON.serialize(lstFunds));
        response.put('lstTransactionType', JSON.serialize(transactionTypes));
        response.put('lstAttGroup', JSON.serialize(lstAttGroup));
        response.put('accessToken', JSON.serialize(accessToken));
        return response;
    }
    
    //Plus-1940
    @AuraEnabled
    public static Map<String, String> getAttributeType(String attGroupId){
        Map<String,String> response = new Map<String,String>();
        List<Contact_Attribute_Type__c> lstConAtt;
        List<Attribute_Group__c> lstAttGroup1 = [Select id, name from Attribute_Group__c where (Display_On__c = 'Transaction Loader') and parent__c  =: attGroupId order by Name ASC];

        if(lstAttGroup1.isEmpty()){
            lstConAtt = [SELECT id,Name FROM Contact_Attribute_Type__c where Active__c = true and Attribute_Group__c =: attGroupId order by Name ASC];
        }
        
        response.put('lstAttGroup',JSON.serialize(lstAttGroup1));
        response.put('lstConAtt',JSON.serialize(lstConAtt));
        return response;
    }
    
    //Plus-1685
    @AuraEnabled
    public static Map<String, String> createContactAttributes(List<Id> fileIds, Id conAttType, String contactAttributeAction) {
    	Map<String, String> response = new Map<String, String>();
        List<String> errorMessages = new List<String>();
        try{
            //Retrive uploaded CSV
            ContentVersion contentVersionObj = [ SELECT Id, VersionData FROM 
                                                ContentVersion WHERE 
                                                ContentDocumentId =: fileIds ];
            
            List<Contact> lstContacts = new List<Contact>();
            List<Contact_Attribute__c> lstConAttUpdateAction = new List<Contact_Attribute__c>();
            String fileData= contentVersionObj.VersionData.toString();
            string[] csvFileLines=fileData.split('\n');
            //Loop CSV
            for(Integer i=1;i<csvFileLines.size();i++){
                string[] csvRecordData = csvFileLines[i].split(',');
                Contact  con = new Contact();
                if(String.isNotBlank(csvRecordData[0]) && csvRecordData[0].length() > 1){ 
                    con.Id = (csvRecordData[0].trim());                }
                lstContacts.add(con);
            }
            //Retrive all the contact to check Contact ID is in Org or not, We have to show message to use Id is not available. 
            List<Contact> lstContactsId = [SELECT id FROM Contact where id in : lstContacts];
            for(Contact lstCon : lstContacts ){
                if(!lstContactsId.contains(lstCon)){
                    errorMessages.add('Not Valid Id: ' + String.valueOf(lstCon));
                }
            }    
            
            //Using multiple select and conditions because ethe requirement is drop the file of a single record is not valid
			//if errorMessages is empty means we have all the valid Ids
            if(errorMessages.isEmpty()){
                //Intially it was for tagging attribute now updated requirement is untagging too
                if(contactAttributeAction == 'Untag'){
                    //retrive exisiting COntact attribute
                    List<Contact_Attribute__c> lstConUpdateNotFound = [SELECT Id,Active__c FROM Contact_Attribute__c  where Contact__c in : lstContacts and Contact_Attribute_Type__c = :conAttType];
                    List<Contact_Attribute__c> lstConAttUpdate = new List<Contact_Attribute__c>();
                    if(lstConUpdateNotFound != null && (lstConUpdateNotFound.size() == lstContacts.size())){
                        for(Contact_Attribute__c conAttUpdateFalse : lstConUpdateNotFound){
                            conAttUpdateFalse.Active__c = false;
                            lstConAttUpdate.add(conAttUpdateFalse);
                        }
                        
                        //using savepoint because a single record fail, drop the entire file 
                        Savepoint spUpdate = Database.setSavepoint();
                        List<Database.SaveResult> lstConAttUpdateFinal = Database.update(lstConAttUpdate, false);
                        //list out all the errors like lookup record, restricted picklist 
                        for (Database.SaveResult sr1 : lstConAttUpdateFinal) {
                            if (!sr1.isSuccess()) {
                                errorMessages.add(sr1.getErrors()[0].getMessage());
                            }
                        }
                        if(!errorMessages.isEmpty() ){
                            Database.rollback(spUpdate);
                            response.put('Error', JSON.serialize(errorMessages));
                            emailSend('Error');
                            return response;
                        }else{
                            response.put('Success', JSON.serialize(lstConAttUpdateFinal));
                            emailSend('Success');
                            return response;
                        }
                        
                    }else{
                        //Show an error if give contact haven't contact attribute
                        List<Contact_Attribute__c> lstConUpdateNotFound1 = [SELECT Contact__c FROM Contact_Attribute__c  where Contact__c in : lstContacts and Contact_Attribute_Type__c = :conAttType];
                        List<String> conConAtt = new List<String>();
                        for(Contact_Attribute__c conAttUpdateFalse1 : lstConUpdateNotFound1){
                            conConAtt.add(conAttUpdateFalse1.Contact__c);
                        }
                        
                        for(Contact lstCon : lstContacts ){
                            if(!conConAtt.contains(String.valueOf(lstCon.Id))){
                                errorMessages.add('Not Valid Id: ' + String.valueOf(lstCon));
                            }
                        }
                        emailSend('Error');
                        response.put('Error', JSON.serialize(errorMessages));
                        return response;
                    }
                }else{
                    //Select contact where Contact_Id__c = null
                    List<Contact> lstContactsNull =  [SELECT id FROM Contact where id in : lstContacts and Contact_Id__c = null];
                    if(lstContactsNull.isEmpty() ){
                        //check for the record duplication and that is only possible by compositekey
                        List<Contact_Attribute_Type__c> lstConAttType = [SELECT Id,Name,Attribute_Id__c,Source__c FROM Contact_Attribute_Type__c  where id = : conAttType and Active__c = true limit 1];
                        Id lstConAttTypeId = lstConAttType[0].Id;
                        List<Contact_Attribute__c> lstConAttDuplicate = [Select id from Contact_Attribute__c where Active__c = true and Contact__c in :lstContacts and Contact_Attribute_Type__c = :lstConAttTypeId];
                        if(lstConAttDuplicate.isEmpty()){
                            
                            //check if record is there but it's not active then just update and make active
                            List<Contact_Attribute__c> lstConAttUpdate = [Select Id,Active__c,CompositeKey__c,Contact__c from Contact_Attribute__c where Active__c = false and Contact__c in :lstContacts and Contact_Attribute_Type__c = :lstConAttTypeId];
                            List<Contact_Attribute__c> lstConAttForUpdate = new List<Contact_Attribute__c>();
                            List<Id> lstConUpdate = new List<Id>();
                            for(Contact_Attribute__c ca : lstConAttUpdate){
                                Contact_Attribute__c caUpdate = new Contact_Attribute__c() ;
                                caUpdate.CompositeKey__c = ca.CompositeKey__c;
                                caUpdate.Active__c = true;
                                lstConAttForUpdate.add(caUpdate);
                                lstConUpdate.add(ca.Contact__c);
                            }
                            
                            //remove updated records and filter for Insert
                            List<Contact > lstCon =  [SELECT id,Contact_Id__c FROM Contact where (Id NOT in :lstConUpdate) AND (Id in :lstContacts)];
                            for(Contact con1 : lstCon){
                                Contact_Attribute__c ConAtt = new Contact_Attribute__c() ;
                                ConAtt.Name = (lstConAttType[0].Attribute_Id__c != null) ? con1.Contact_Id__c +'_'+ lstConAttType[0].Attribute_Id__c : con1.Contact_Id__c +'_'+lstConAttType[0].Id;
                                ConAtt.CompositeKey__c = (lstConAttType[0].Attribute_Id__c != null) ? (con1.Contact_Id__c +'_'+ lstConAttType[0].Attribute_Id__c) : (con1.Contact_Id__c +'_'+lstConAttType[0].Id);
                                //ConAtt.CompositeKey__c = con1.Contact_Id__c +'_'+ lstConAttType[0].Attribute_Id__c;
                                ConAtt.Contact__c = con1.Id;
                                ConAtt.Contact_Attribute_Type__c = lstConAttType[0].Id;
                                ConAtt.Active__c = true;
                                ConAtt.Source__c = lstConAttType[0].Source__c;
                                lstConAttForUpdate.add(ConAtt);
                            }
                            
                            //using savepoint because a single record fail, drop the entire file 
                            Savepoint sp = Database.setSavepoint(); 
                            Database.UpsertResult[] results = Database.upsert(lstConAttForUpdate, Contact_Attribute__c.CompositeKey__c);
        
                            for(Integer index = 0, size = results.size(); index < size; index++) {
                                if(!results[index].isSuccess()) {
                                    errorMessages.add('There is an issue: ' + results[index]);
                                }
                            }
                            
                            if(!errorMessages.isEmpty() ){
                                Database.rollback(sp);
                                response.put('Error', JSON.serialize(errorMessages));
                                emailSend('Error');
                                return response;
                            }else{
                                response.put('Success', JSON.serialize(lstConAttForUpdate));
                                emailSend('Success');
                                return response;
                            }
                        }else{
                            errorMessages.add('Duplicate Contact Attributes Found: '+ lstConAttDuplicate);
                            emailSend('Error');
                            response.put('Error', JSON.serialize(errorMessages));
                            return response;
                        }
                    }else{
                        errorMessages.add('Contact has null Contact Id : '+ lstContactsNull);
                        emailSend('Error');
                        response.put('Error', JSON.serialize(errorMessages));
                        return response;
                        }
                }
            }else{
                emailSend('Error');
                response.put('Error', JSON.serialize(errorMessages));
                return response;
            }
        }catch (Exception ex) {
            emailSend('Error');
            response.put('Error', JSON.serialize(ex.getMessage()));
            return response;
        }
    }

	//Plus-1685
    @AuraEnabled
    public static Map<String,String> createNewBulkAction(List<Id> fileIds, String bulkActionJSON, String asOfDateJSON) {
        Bulk_Action__c bulkAction = (Bulk_Action__c) System.JSON.deserialize(bulkActionJSON, Bulk_Action__c.class);
        Date bulkActionAsOfDate = (Date) System.JSON.deserialize(asOfDateJSON, Date.class);
        Map<String,String> response = new Map<String,String>();
        List<String> errorMessages = new List<String>();
        
        try{
        
            if (fileIds != null && fileIds.size() > 0) {
                bulkAction.Document_Id__c = fileIds[0];
                bulkAction.Content_Version_Id__c = [SELECT Id FROM ContentVersion WHERE ContentDocumentId =: fileIds[0]].Id;
                bulkAction.As_of_Date__c = bulkActionAsOfDate;
                bulkAction.RecordTypeId = Schema.SObjectType.Bulk_Action__c.getRecordTypeInfosByDeveloperName().get('Transaction_Loading').getRecordTypeId();
                if(bulkAction.Transaction_Type__c == 'Trades'){
                    bulkAction.Platform__c = null;
                    bulkAction.Fund__c = null;
                }
                insert bulkAction;
            }
            
            //Create trade with or without Advicer(FA)  Plus-1685
            if(bulkAction.Transaction_Type__c == 'Trades'){
                //Retrive valid Funds for Trades
                List<id> lstFunds = new List<id>();
                for (CT_PE__Fund__c fund : [SELECT Id from CT_PE__Fund__c where Display_Fund_on_Transaction_Loader__c includes ('Trades') ORDER BY Name]) {
                    lstFunds.add(fund.id);
                }
                
                //Plus-2092
                Set<Id> accDefaultDealer = (new Map<Id, Sobject>([SELECT Id FROM Account WHERE GWS_Account__c in ('Custodian','KKR & Affiliates','Offshore & Direct')])).keySet() ;
                
                //Retrive uploaded CSV
                ContentVersion contentVersionObj = [ SELECT Id, VersionData FROM 
                                                     ContentVersion WHERE 
                                                     ContentDocumentId =: fileIds ];
                list<Bulk_Action_Trades_Upload_Item__c> BATUIList=new list<Bulk_Action_Trades_Upload_Item__c>();
                String fileData= contentVersionObj.VersionData.toString();
                string[] csvFileLines=fileData.split('\n');
                //Loop CSV
                for(Integer i=1;i<csvFileLines.size();i++){
                    string[] csvRecordData = csvFileLines[i].split(',');
                    Bulk_Action_Trades_Upload_Item__c BATUI = new Bulk_Action_Trades_Upload_Item__c() ;
                    BATUI.Bulk_Action__c = bulkAction.Id;
                    
                    if(String.isNotBlank(csvRecordData[0]) || csvRecordData[0].length() > 1){ BATUI.Advisor__c = csvRecordData[0].trim();}
                    if((String.isNotBlank(csvRecordData[1]) || csvRecordData[1].length() > 1) && !accDefaultDealer.Contains(String.valueOf(csvRecordData[8].trim()))){ BATUI.Credit_RM__c = csvRecordData[1].trim(); BATUI.Credit_RM_Lookup__c = csvRecordData[1].trim();}
                    if(String.isNotBlank(csvRecordData[4]) || csvRecordData[4].length() > 1){
                        Date tradeDate = Date.parse(csvRecordData[4].trim());
                        String tradeDate1 = DateTime.newInstance(tradeDate.year(), tradeDate.month(), tradeDate.day()).format('yyyy-MM-dd');
                        BATUI.Trade_Date__c = Date.valueOf(tradeDate1);
                    }else{ BATUI.Trade_Date__c = Null;}
                    if(String.isNotBlank(csvRecordData[5]) || csvRecordData[5].length() > 1){
                        Date sysTradeDate = Date.parse(csvRecordData[5].trim());
                        String sysTradeDate1 = DateTime.newInstance(sysTradeDate.year(), sysTradeDate.month(), sysTradeDate.day()).format('yyyy-MM-dd');
                        BATUI.SystemGenerated_Trade_Date__c =  Date.valueOf(sysTradeDate1);
                    }else{BATUI.SystemGenerated_Trade_Date__c = Null;}
                    if((!String.isEmpty(csvRecordData[7].trim()) || !String.isBlank(csvRecordData[7].trim()))){
                        if(lstFunds.contains(csvRecordData[7].trim())){
                            BATUI.Fund_Product__c = csvRecordData[7].trim();
                        }else{ errorMessages.add('Fund Product is not valid: ' + csvRecordData[7].trim());   }
                    }else{ errorMessages.add('Fund Product is required.'); }
                    
                    BATUI.Amount__c = String.isNotBlank(csvRecordData[2].trim()) ? Decimal.valueOf(csvRecordData[2].trim()) : NULL;
                    BATUI.Number_of_Commitments__c = String.isNotBlank(csvRecordData[3].trim()) ? Decimal.valueOf(csvRecordData[3].trim()) : NULL;
                    //BATUI.Trade_Date__c = String.isNotBlank(csvRecordData[4].trim()) ? Date.valueOf(csvRecordData[4].trim()) : NULL;
                    //BATUI.SystemGenerated_Trade_Date__c = String.isNotBlank(csvRecordData[5].trim()) ? Date.valueOf(csvRecordData[5].trim()) : NULL;
                    BATUI.Trade_Type__c = String.isNotBlank(csvRecordData[6].trim()) ? csvRecordData[6].trim() : 'Sale';
                    
                    BATUI.Company_Platform__c = String.isNotBlank(csvRecordData[8].trim()) ? csvRecordData[8].trim() : NULL;
                    BATUI.Company_Platform_Lookup__c = String.isNotBlank(csvRecordData[8].trim()) ? csvRecordData[8].trim() : NULL;
                    BATUIList.add(BATUI);

                } 
                //Insert Bulk_Action_Trades_Upload_Item__c which we will use to Create Trade using batch job
                Savepoint sp = Database.setSavepoint(); 
                List<Database.Saveresult> insertResultsBATUIList = Database.insert(BATUIList, false);
                
                //list out all the errors like lookup record, restricted picklist 
                for (Database.SaveResult sr : insertResultsBATUIList) {
                    if (!sr.isSuccess()) {
                        errorMessages.add(sr.getErrors()[0].getMessage());
                    }
                }
				
                //If errorMesssages are not empty means there is issue so Rollback and throw error 
                if(!errorMessages.isEmpty() ){
                    Database.rollback(sp);
                    bulkAction.Status__c = 'Error';
                    bulkAction.Issues__c = (String.valueOf(errorMessages)).abbreviate(254);
                    update bulkAction;
                }else{
                    bulkAction.Status__c = 'Submitted';
                    update bulkAction;
                }  
            }
        } catch (Exception ex) {
            //Handle the error whoich not catch by Database.insert(), like Date format
            bulkAction.Status__c = 'Error';
            bulkAction.Issues__c = String.valueOf(ex.getMessage());
            update bulkAction;
        }
		response.put('bulkAction', JSON.serialize(bulkAction));
        return response;
    }

    @AuraEnabled
    public static Map<String,String> submitFile(String bulkActionJSON, String accessToken) {
        Bulk_Action__c bulkAction = (Bulk_Action__c) System.JSON.deserialize(bulkActionJSON, Bulk_Action__c.class);
        Map<String,String> response = new Map<String,String>();

        // Callout
        Web_Service_Setting__mdt customSetting = [SELECT Id, Client_Id__c, Client_Secret__c, Grant_Type__c, Method__c, Scope__c, Auth_URL__c, Exec_URL__c
        FROM Web_Service_Setting__mdt WHERE MasterLabel = 'Transaction Loader' limit 1];

        Map<String, String> params = new Map<String, String>();
        if (String.isNotBlank(bulkAction.Platform__c)) {
            Account platformCompany = [SELECT Id, CKA_Id__c from Account where Id = :bulkAction.Platform__c limit 1];
            params.put('company_id', platformCompany.CKA_Id__c);
        }
        params.put('as_of_date', String.valueOf(bulkAction.As_of_Date__c));
        params.put('type', bulkAction.Transaction_Type__c);
        //params.put('document_id', bulkAction.Document_Id__c);
        params.put('contentVersion_id', bulkAction.Content_Version_Id__c);
        params.put('batch_id', bulkAction.Id);

        if (String.isNotBlank(bulkAction.Fund__c)) {
            CT_PE__Fund__c fund = [SELECT Id, Appian_ID__c from CT_PE__Fund__c where Id = :bulkAction.Fund__c limit 1];
            params.put('product', fund.Appian_ID__c);
        }
        
        Http h = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(customSetting.Exec_URL__c);
        req.setMethod(customSetting.Method__c);
        req.setHeader('Authorization', 'Bearer ' + accessToken);
        req.setHeader('Content-Type', 'application/json');
        req.setBody(JSON.serialize(params));

        if (!Test.isRunningTest()) {
            HttpResponse res = h.send(req);
        }

        return response;
    }
    
    
	public static void emailSend(String status){
        
        List<user> userDetails = [select id, name, email from user where id  = : userInfo.getUserId()];
        List<Messaging.SingleEmailMessage> lstEmail = new List<Messaging.SingleEmailMessage>();
        OrgWideEmailAddress owea = [select id, Address, DisplayName from OrgWideEmailAddress where Address = 'transactionloaderadmin@kkr.com' limit 1];
        
        Messaging.SingleEmailMessage mail=new Messaging.SingleEmailMessage();
        mail.setToAddresses(new List<String> {userDetails[0].email});
        //mail.setCcAddresses(new List<String> {'alonso.rodriguez@consultant.kkr.com'});
        mail.setSaveAsActivity(false);
        String emailBody;
        if(status == 'Error'){
            mail.setSubject('Contact Attributes upload process failed!');
            emailBody = '<p>Dear ' + userDetails[0].name +',</p>'+
            '<p>Sorry your file is not uploaded.</p>'+
            '<p>To view the detailed status check on the same page where you uploaded the file.</p><p>If you have any questions or require additional assistance, please feel free to contact our team at cpgcentralsupport@kkr.com.</p>'+
            '<p>Best regards,</p>'+
            '<p>KKR CPGC+</p>'+
            '<p><br></p>';
        }else{
            // Get the report ID
            List <Report> reportList = [SELECT Id,DeveloperName FROM Report where DeveloperName = 'New_Contact_Attributes_Report_BWp'];
            String reportId = (String)reportList.get(0).get('Id');
            String baseURL = URL.getOrgDomainURL().toExternalForm();
            mail.setSubject('Contact Attributes upload process completed.');
            emailBody = '<p>Dear ' + userDetails[0].name +',</p>'+
                '<p>We are delighted to inform you that your file has been successfully processed.</p>'+
                '<p>To view the detailed status and obtain further information, please click on the following link: <a href="' + baseURL + '/lightning/r/Report/' + reportId + '/view?queryScope=userFolders" target="_blank"> Report </a></p>'+
                '<p>If you have any questions or require additional assistance, please feel free to contact our team at cpgcentralsupport@kkr.com.</p>'+
                '<p>Best regards,</p>'+
                '<p>KKR CPGC+</p>'+
                '<p><br></p>';
        }
        mail.setHtmlBody(emailBody);
        mail.setOrgWideEmailAddressId(owea.id);
        
        lstEmail.add(mail);
        List<Messaging.SendEmailResult> results = Messaging.SendEmail(lstEmail);
    }
}