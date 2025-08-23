/*********************************************************************************************
 * @description       : Purpose for this rest API is to make Generaric API which useful to all rest call. Any new requirement come, developer need to create new class and related constructor and add there if/elseif conditions passing from the rest call 
 * @created by Mahesh Dbariya  Mahesh.Dobariya@consultant.kkr.com    Plus-1662    03-13-2024
 * 
 * Test Class: test class GenericRestResourceTest
 * Modifications Log
 * Date         Modified by                               Modification
 * 03-20-2024   mahesh.dobariya@consultant.kkr.com   -    Plus-1662 - AEM user get Email verification with contact id and in response they get contact id, test class GenericRestResourceTest
 * 04-15-2024   mahesh.dobariya@consultant.kkr.com   -    Plus-1922 - AEM user send Contact Id and get PWP Email
 * 10-23-2024   mahesh.dobariya@consultant.kkr.com   -    Plus-2575 - Removed CPG_Type__c becase business want CPG_Type__c =  Null too and updated Contact Sharing rule too
 */


@RestResource(urlMapping='/GenericRestResource/*')
global with sharing class GenericRestResource {

    
  @HttpGet
    global static void doGet() {
        //response variable use this every time for response
        Blob responseJSONcontactVerify;
        //Based on expected response assign value to it, response varible is type blob so it always send deault 200
        Integer statusCode;
        
        try{
            RestResponse res = RestContext.response;
            String errorBadRequest = '[{"message": "Input parameter is not valid", "errorCode": "BAD_REQUEST"}]';
            String errorNullValue = '[{"message": "Input value is not valid", "errorCode": "INVALID_USER"}]';
            
            //START Plus-1662,Plus-1922
            String leadSource = RestContext.request.params.get('leadSource');  
            Id conId;
            String contactEmail;
            if(RestContext.request.params.get('contactIdentifier') != null && RestContext.request.params.get('contactIdentifier') instanceof Id){
                conId = RestContext.request.params.get('contactIdentifier'); //Plus-1922
            }else{
                contactEmail = RestContext.request.params.get('contactIdentifier');   //plus-1662
            }
            //END Plus-1662,Plus-1922
            
            
            
            if(contactEmail != null && leadSource == 'contactVerify'){
                
                //plus-1662
                getContactId responseJSON = new getContactId(contactEmail);
                if(!String.isBlank(String.valueOf(responseJSON.id))){
                    statusCode = 200;
                	responseJSONcontactVerify = Blob.valueOf(JSON.serialize(responseJSON));
                }else{
                    statusCode = 401;
                	responseJSONcontactVerify = Blob.valueOf(errorNullValue);
                }
                
            }else if(conId != null && leadSource == 'contactVerify'){
                //Plus-1922
                getContactEmail responseJSON = new getContactEmail(conId);
                if(!String.isBlank(String.valueOf(responseJSON.id))){
                    statusCode = 200;
                	responseJSONcontactVerify = Blob.valueOf(JSON.serialize(responseJSON));
                }else{
                    statusCode = 401;
                	responseJSONcontactVerify = Blob.valueOf(errorNullValue);
                }
            }
            else{
                //Set Bad_Request Response
                statusCode = 400;
                responseJSONcontactVerify = Blob.valueOf(errorBadRequest);
            }
            
            //Set Success Response
            res.addHeader('Content-Type', 'application/json');
            res.statusCode = statusCode;
            res.responseBody = responseJSONcontactVerify;
            
        } catch(Exception e) {
            //Any exception
            RestResponse res1 = RestContext.response;
            res1.addHeader('Content-Type', 'application/json');
            res1.statusCode = 401;
            res1.responseBody = Blob.valueOf(JSON.serialize(e.getMessage()));
        }
    }

    //speciall for plus-1662 this for AEM user send an email inrequest and get contact id
    global class getContactId {
        global String id {get;set;}
        //constructor
        global getContactId(String contactEmail) {
            //these filters controlling by sharing settings too
            List<String> salesChannels = new List<String>{'IBD', 'RIA', 'Wirehouse','LatAm', 'Canada', 'EMEA Home Office', 'APAC Home Office'};
            
            //106218 is Private  Wealth
            List<String> cpgcInstitutionType = new List<String>{'106218'};
                
            if(contactEmail != null ){
                for(Contact con:[SELECT Id FROM Contact WHERE  Account.CPGC_Institution_Type__c in :cpgcInstitutionType and Account.GWS_Account__c in :salesChannels and 
                                 (email = :contactEmail or CT_PE__Email_2__c = :contactEmail or CT_PE__Email_3__c= :contactEmail or CT_PE__Email_4__c = :contactEmail ) limit 1]){
                                     
                    if(con.Id != null) {this.id = con.Id;}
                }
            }
            
        }
    }
    
    
    //speciall for plus-1922 this for AEM user send a contact id inrequest and get PWP Email
    global class getContactEmail {
        global String id {get;set;}
        //constructor
        global getContactEmail(Id conId) {
            //these filters controlling by sharing settings too
            //Company filter
            List<String> salesChannels = new List<String>{'IBD', 'RIA', 'Wirehouse','LatAm', 'Canada', 'EMEA Home Office', 'APAC Home Office'};
            
            //106218 is Private  Wealth
            List<String> cpgcInstitutionType = new List<String>{'106218'};
                
            if(conId != null ){
                for(Contact lstConEmail:[SELECT CT_PE__Email_3__c FROM Contact WHERE  
                                          Account.CPGC_Institution_Type__c in :cpgcInstitutionType and Account.GWS_Account__c in :salesChannels and (id = :conId ) limit 1]){
                    if(lstConEmail.CT_PE__Email_3__c != null) {this.id = lstConEmail.CT_PE__Email_3__c;}
                }
            }
            
        }
    }
}