/***********************************************************************
@Apex Class : RIO_CreateWIPermissionsController
@Author : Sridhar
@CreatedDate: 15 March 2024 
@Description: The controller class is used to create the permission 
              records
************************************************************************/
public with sharing class RIO_CreateWIPermissionsController {
    /*********************************************************
    @Method Name : CreatePermissionRecords
    @Author : Sridhar
    @CreatedDate: 15 March 2024
    @Description: The method is used to insert the permission 
                  Records
    *********************************************************/
    @AuraEnabled
    public static String CreatePermissionRecords(Id inquiryId){
        List<CT_PE__Permission__c> lstOfPermissions = new List<CT_PE__Permission__c>();
        List<CT_PE__Permission_Type__c> lstOfPermissionTypes = new List<CT_PE__Permission_Type__c>();
        List<Contact> lstOfContactToUpdate = new List<Contact>();
        List<String> errorMessages = new List<String>();
        List<String> contactErrorMessages = new List<String>();
        String message = 'Success';
        List<CT_PE__Permission__c> ctPermission = new List<CT_PE__Permission__c>();
       
        try{
            /***Fetching Wire Instructions permission type ****/
            for(CT_PE__Permission_Type__c permissionType:[SELECT Id,Name from CT_PE__Permission_Type__c WHERE Name ='Wire Instructions']){
                lstOfPermissionTypes.add(permissionType);
            }
            String contactid='';
			String contactname='';
			String contactemail='';
            boolean dontsendemail=false;
            Map<String,String> investorMap= new   Map<String,String>();	
            Map<id,set<id>> invfundidmap=new Map<id,set<id>>() ;
            if(inquiryId != null){  		   
                /***Fetching Inquiry Investor Funds related to the Inquiry ****/
                for(Inquiry_Investor_Fund__c inquiryInvFund:[SELECT Id,Inquiry__r.Contact.email,Inquiry__r.Prevent_Automated_Emails__c,Fund__c,Investment_Vehicle__c,Investment_Vehicle__r.CT_PE__Account__c,Inquiry__r.ContactId,Inquiry__c,Inquiry__r.Contact.name, Investment_Vehicle__r.name,Fund__r.name,
                    Inquiry__r.Phone__c from Inquiry_Investor_Fund__c WHERE Inquiry__c =: inquiryId]){
                   if(String.isblank(contactid)){
					  contactid= inquiryInvFund.Inquiry__r.ContactId;
				   }
                   if(inquiryInvFund.Inquiry__r.Prevent_Automated_Emails__c==true){
                     dontsendemail= inquiryInvFund.Inquiry__r.Prevent_Automated_Emails__c; 
                   }
				   if(String.isblank(contactname)){
					  contactname= inquiryInvFund.Inquiry__r.Contact.name;
				   }
				   if(String.isblank(contactemail)){
					  contactemail= inquiryInvFund.Inquiry__r.Contact.email;
				   }
				   String invsidname=inquiryInvFund.Investment_Vehicle__c +'_'+inquiryInvFund.Investment_Vehicle__r.name;	
                   String fundstrig='';				   
				   if(investorMap !=null && String.isnotblank(investorMap.get(invsidname))){
					   fundstrig= investorMap.get(invsidname);
					   fundstrig=fundstrig +' ,'+inquiryInvFund.Fund__r.name;					   
				   }else{
					  // investorMap= new   Map<String,String>();
					   fundstrig=inquiryInvFund.Fund__r.name;					   
				   }
				   investorMap.put(invsidname,fundstrig);
                        Set<id> fundids=null;				   
				   if(invfundidmap !=null && invfundidmap.get(inquiryInvFund.Investment_Vehicle__c)!=null){
					   fundids= invfundidmap.get(inquiryInvFund.Investment_Vehicle__c);
					   	fundids.add(inquiryInvFund.Fund__c);				   
				   }else{
					  // invfundidmap= new     Map<id,set<id>>();
					   fundids = new Set<id>() ;
                        fundids.add(inquiryInvFund.Fund__c);					   
				   }
				   invfundidmap.put(inquiryInvFund.Investment_Vehicle__c,fundids);
                    /***Creating an Instance of permission object ****/
                    CT_PE__Permission__c permissionObj = new CT_PE__Permission__c();
                    permissionObj.CT_PE__Contact__c = inquiryInvFund.Inquiry__r.ContactId;
                    permissionObj.CT_PE__Account_Vehicle__c =inquiryInvFund.Investment_Vehicle__c;
                    permissionObj.CT_PE_Fund_Vehicle__c= inquiryInvFund.Fund__c;
                    permissionObj.CT_PE__Status__c = 'Active';
                    permissionObj.Created_Source__c='Wire Role Inquiry Permission';
                    permissionObj.CT_PE__Account__c = inquiryInvFund.Investment_Vehicle__r.CT_PE__Account__c;
                    if(!lstOfPermissionTypes.isEmpty()){
                        permissionObj.CT_PE__Permission_Type__c = lstOfPermissionTypes[0].Id;
                    }
                    /***Adding permissions to a list ****/
                    lstOfPermissions.add(permissionObj);     
                }
                /***Fetching Inquiry record ****/
                for(Case inquiryObj:[SELECT Id,ContactId,Phone__c from Case Where Id =:inquiryId ]){
                    if(inquiryObj.ContactId != null && inquiryObj.Phone__c != null){
                        Contact contObj = new Contact(Id =inquiryObj.ContactId);
                        contObj.Phone = inquiryObj.Phone__c;
                        lstOfContactToUpdate.add(contObj);
                    }
                }
            }
            System.debug('lstOfPermissions===>'+lstOfPermissions);
            if(!lstOfPermissions.isEmpty()){
                /*** Insert permissions ***/
                Boolean isRecordsFailed = false;
                List<Id> exitingIds = new List<Id>();
                Database.SaveResult[] srList = Database.insert(lstOfPermissions, false);
                for(Database.SaveResult sr : srList){                    
                    if(!sr.isSuccess()){
                        String errorVal = sr.getErrors()[0].getMessage() ;
                        errorMessages.add(errorVal);
                        if( errorVal.contains('id:') ){
                        	String[] str2 = errorVal.split('id:');                                                     
                         	exitingIds.add(Id.valueOf(str2[1].trim()));
                    	}
                    }
                }
                System.debug('exitingIds===>'+exitingIds);
                if(!errorMessages.isEmpty()){
                    if(errorMessages.size() == lstOfPermissions.size()){
                        message = errorMessages[0];
                        if( message != 'Success'){ 
            				KKRLogger.log('RIO_CreateWIPermissionsController', KKRLogger.Level.ERROR, 'CT_PE__Permission__c', exitingIds, message, null, null,'Error_Log','RIO','Method Name-CreatePermissionRecords',null,null,null,null,'Apex Controller');
         				}
                    }
                }
                 System.debug('yes*******'+dontsendemail);
                if(!dontsendemail){
                    System.debug('yes*******');
					sendemails(contactid,  contactname, contactemail, investorMap,invfundidmap);
                }
               // System.debug('$$$$$$$$$$$$$$$'+json);
                // RIO_MarketingcloudWirecall mccall=new RIO_MarketingcloudWirecall();
				//mccall.eventAPI(  json);
				//Database.executeBatch(new RIO_MarketingCloudWireCallBatch(json));
				//fileUploadAPI.processLogWrapperList(); //To log the API Responses to the KKR Logger
            }
            if(!lstOfContactToUpdate.isEmpty()){
                List<Id> errorIdsList = new List<Id>();
                Database.SaveResult[] srList = Database.update(lstOfContactToUpdate,false);
                for(Database.SaveResult sr : srList){
                    if(!sr.isSuccess()){    
                        contactErrorMessages.add(sr.getErrors()[0].getMessage());                        
                    }
                    errorIdsList.add(sr.getId());
                }
                if(!contactErrorMessages.isEmpty() && lstOfPermissions.isEmpty() && errorMessages.isEmpty()){
                    message = contactErrorMessages[0];                    
                    if( message != 'Success' ){       
                        KKRLogger.log('RIO_CreateWIPermissionsController', KKRLogger.Level.ERROR, 'Contact', errorIdsList, message, null, null,'Error_Log','RIO','Method Name-CreatePermissionRecords',null,null,null,null,'Apex Controller');
                    }
                }
            }
            system.debug('@@@lstOfContactToUpdate:'+lstOfContactToUpdate);
            if(lstOfPermissions.isEmpty() && contactErrorMessages.isEmpty() && !lstOfContactToUpdate.isEmpty()){
                message = 'Contact Updated';
            }            
            if(lstOfContactToUpdate.isEmpty() && lstOfPermissions.isEmpty() && contactErrorMessages.isEmpty() && errorMessages.isEmpty()){
                message = 'No update or insert';
            }
            system.debug('@@@message:'+message);
			
        }catch(Exception e){ 
             
            if(!errorMessages.isEmpty()){
                message = errorMessages[0];
            }else if(!contactErrorMessages.isEmpty()){
                 message = contactErrorMessages[0];
            }else{
                   message = e.getMessage();
           }
            KKRLogger KKL=New KKRLogger();           
            KKL.log('RIO_CreateWIPermissionsController',e,'Error_Log','RIO','Method Name-CreatePermissionRecords','Apex Controller');    		
        }
        return message;
    }
  public static void sendemails(String contactid, String contactname,String email,Map<String,String> 
                                   investorMap,Map<id,set<id>> invfundidmap) {
        String jsonReq= '';
      System.debug('*********investorMap::::::::::'+investorMap);
      System.debug('*********invfundidmap::::::::::'+invfundidmap);
      System.debug('contactid=====>'+contactid+'contactname====>'+contactname+'email====>'+email);
      try{
		 
				String request;
                  MC_Event_Key__mdt mcmdt = MC_Event_Key__mdt.getInstance('MC_Inquiry_Wire_Role');
          system.debug('****'+mcmdt.MC_Event_Definition_Key__c);
                
             system.debug('***111*'+mcmdt.MC_Event_Definition_Key__c); 
				                        
                    List<Members> memberslst=null;
					MAp<id,string> contactidemail= null;
					MAp<id,string> contactidname= null;
          RequestJson request1=null;
                    for(String key : investorMap.keySet()){
                        memberslst=new List<Members>();
                        	 request1=new RequestJson();	
           request1.EventDefinitionKey= mcmdt.MC_Event_Definition_Key__c;

                        String funds = investorMap.get(key); 
						contactidemail = new MAp<id,string>();
						contactidname=  new MAp<id,string>();
						String investorname='';
						string invId = '';
                        System.debug('*********key::::::::::'+key);
						List<String> parts =key.split('_');
                           System.debug('*********parts:::	:::::::'+parts);
                               System.debug('*********parts::::::::::'+parts.size());
						invId= parts[parts.size()-2];
                        investorname= parts[parts.size()-1];   
                        
                        System.debug('invId===============>'+invId);
                        System.debug('value===============>'+invfundidmap.get(invId) );
                        
						for(CT_PE__Permission__c permissions : [SELECT 
                               CT_PE__Contact__r.email, CT_PE__Contact__r.name
                               FROM CT_PE__Permission__c 
                               WHERE  CT_PE__Contact__r.RIO_Contact__c = true 
                                      AND CT_PE__Account_Vehicle__c = :invId 
                                      AND CT_PE_Fund_Vehicle__c IN:invfundidmap.get(invId) 
                                      					AND
							   			((CT_PE__Contact__r.PCMS_Contact_Type__c='Client' 
                                          AND CT_PE__Alert_Status__c='Active' 
                                          AND  CT_PE__Permission_Type__r.name='Capital Calls/Distributions')
                                         	OR ( CT_PE__Permission_Type__r.name='Wire Instructions'))
                               							AND 
                                                CT_PE__Status__c = 'Active' LIMIT 65001]){
                                                    
								   contactidname.put(permissions.CT_PE__Contact__c,permissions.CT_PE__Contact__r.name);
								   contactidemail.put(permissions.CT_PE__Contact__c,permissions.CT_PE__Contact__r.email);
							   }
						Members mem1=new  Members();
                        set<String> uniqueset = new set<String>();
						mem1.contactKey=contactid;
						Data data1=new Data();
						data1.Email_Address=email;
						data1.InvestorName=investorname;
						data1.Funds=funds;
						data1.SF_Contact_ID=contactid;
						data1.Version='Contact';
						data1.Contact=contactname;
                        uniqueset.add(email+investorname+funds);
                        mem1.data=data1;
						Members mem= null;
						memberslst.add(mem1);
						Data data=null;
                        
                        System.debug('*********contactidemail::::::::::'+contactidemail);
                                     System.debug('*********contactidname::::::::::'+contactidname);
						for(String key1 : contactidemail.keySet()){
                            String uniqueKey='';
							if(!key1.equals(contactid)){
								uniqueKey=contactidemail.get(key1)+investorname+funds;
                                 System.debug('*********uniqueKey::::::::::'+uniqueKey);
								if(!uniqueset.contains(uniqueKey)){
                                     System.debug('*********Inside::::::::::'+contactidname);
								uniqueset.add(uniqueKey);
								mem=new  Members();
								mem.contactKey=key1;
								data=new Data();
								data.Email_Address=contactidemail.get(key1);
								data.InvestorName=investorname;
								data.Funds=funds;
								data.SF_Contact_ID=key1;
								data.Version='Investor';
								data.Contact=contactname;
                                    //contactidname.get(key1);
                                mem.data=data;
								memberslst.add(mem);
							}
                        }
						}
						request1.members=memberslst;
                        //System.debug('###########'+members);
                        jsonReq= String.valueof(JSON.serialize(request1));
                        //System.debug('###########'+request1);
                        System.debug('###########1111111'+jsonReq);
                        Database.executeBatch(new RIO_MarketingCloudWireCallBatch(jsonReq));
                    } 
					
                     
                   
		}
        catch(Exception e){
            system.debug('exception==============>'+e.getMessage()+e.getLinenumber());
                KKRLogger log = new KKRLogger();
               // log.Log('PlatformEventAPI.eventAPI',e,'API','Thrive Integration','Exception From LXP_ThriveRestApiCalloutQueueable.execute Method');
        }
      
    }
    public class  Data {        
         public string Email_Address;
         public string SF_Contact_ID;
         public string InvestorName;
         public string Funds;
         public string Version;
		 public string contact;
    }
    public class RequestJson{
		// public string ContactKey;
		 public string EventDefinitionKey;
		 public  List<Members> members ;
    }
    public class Members{
		 public string ContactKey;
		// public string EventDefinitionKey;
		 public  Data data ;
    }
}