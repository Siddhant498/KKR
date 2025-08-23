@RestResource(urlMapping='/getcontact/*')
global with sharing class ContactAPI
{
    public class GetResponseObj 
    {        
        public GetContactResponse contact;
    }
  public class GetPerseusResponseObj 
    {        
        public GetPersContactResponse contact;
    }
    
    public class GetContactResponse
    {
        public string contactId;
        public string sfId;
        public decimal cPGContactId;
        public boolean x2FAExempt;
        public string employeeId;
        public string contactType;
        public string contactSubType;
        public string salutation;
        public string name;
        public string firstName;       
        public string suffix; 
        public boolean maxPermExceeded;
        public string middleName;
        public string lastName;
        public string portalUsername;
        public string email;
        public string title;   
         public boolean currentEmployee;
        public string department;
        public string correspondenceEmail;
        public string workPhone;
        public string mobilePhone;
        public string fax;
        public string primaryAddress1;
        public string primaryAddress2;
        public string primaryAddress3;
        public string primaryCity;
        public string primaryState;
        public string primaryZip;
        public string primaryDeptFloor;
        public string primaryCountryID;
        public string recordType;
        public string companyID;
        public string cPGCompanyID;
        public string companyName;
        public boolean archived;
        public boolean deleted;
        public boolean useWindowsID;
        public boolean webAccess;
        public boolean internalAccess;       
        public List<ContactAttribute> attributes; 
        public List<PermissionObj> permissions;   
public List<SetPermissions> setPermissions;         
       
    }
    private class PermissionObj
    {
        public string fId;
        public string invId;
        public string permId;
        public boolean isMailAlert;
    }
	private class SetPermissions{
        
            public string fId;
			public string invId;
			public string permId;
        }
   public class GetPersContactResponse
    {
        public string contactId;
        public string sfId;
        public decimal cPGContactId;
         public boolean currentEmployee;
        public boolean x2FAExempt;
        public string employeeId;
        public string contactType;
        public string contactSubType;
        public string salutation;
        public string name;
        public string firstName;       
        public string suffix;       
        public string middleName;
        public string lastName;
        public string portalUsername;
        public string title;        
        public string department;
        public string correspondenceEmail;
        public string workPhone;
        public string mobilePhone;
        public string fax;
        public string primaryAddress1;
        public string primaryAddress2;
        public string primaryAddress3;
        public string primaryCity;
        public string primaryState;
        public string primaryZip;
        public string primaryDeptFloor;
        public string primaryCountryID;
        public string recordType;
        public string companyID;
        public string cPGCompanyID;
        public string companyName;
        public boolean archived;
        public boolean deleted;
        public boolean useWindowsID;
        public boolean webAccess;
        public boolean internalAccess;       
        public List<Invroleper> invrolepers;  
		public List<ChangeRequests> changeRequestsres; 
    }
    private class ErrorObj
    {
        public string msg;
        public string description;
        public string salesforceId;
    }
     private class ChangeRequests
    {
        public string newFirstName;
        public string newLastName;
        public string newEmail;
    }
    
   private class ContactAttribute
    {
        public string attributeType;
        public integer attributeId;
        
    }
  public class Invroleper
    {
       public boolean  capcall;
       public boolean wireIns;
       public boolean authSig;
       public string invid;
       public string fundId;
    }
	 private class ImpliPerm
    {
        public string Permissiontypename;
        public string MigrationID;
        public String MailingAlertsEnabled;
    }
   
    @HttpGet
    @ReadOnly
    webservice static void getContactById()
    {     
        RestRequest request = RestContext.request;        
        String rioID = request.requestURI.substring(
            request.requestURI.lastIndexOf('/')+1);
        System.debug('&&&&&&&&&&&&&'+rioID);
        if(String.isBlank(rioID))   {
                RestContext.response.responseBody = Blob.valueof('Please provide RIO ID');
                RestContext.response.statusCode = 500;
                return;
        }
         
        List<Contact> foundContacts = [  SELECT    id,Archived__c, Contact_Id__c, Account.Name,Personal_Email__c, CPGContactID__c, Deleted__c, Email, Employee_Id__c,
                                         RecordTypeId, RecordType.Name, Discretionary_Website_Access__c, FirstName, LastName, Name, CT_PE__Middle_Name__c, CT_PE__Nickname__c, 
                                         Portal_Email__c, Portal_Username__c, Suffix__c, Use_Windows_ID__c, Web_Access__c, Salutation, Title, Department, Phone, MobilePhone, Fax, 
                                         Account.Company_Id__c,Current_Employee__c, Account.CKA_ID__c, MailingAddress,  PCMS_Contact_Type__c, Contact_Sub_Type__c,  X2FA_Exempt__c  FROM Contact
                                         WHERE Contact_Id__c = : rioID LIMIT 1];

        if(foundContacts.isEmpty())
        {
            RestContext.response.responseBody = Blob.valueof('No Salesforce Contact found for RIO ID: '+rioID);
            RestContext.response.statusCode = 500;
            return;
        } else  {
            Contact foundContact = foundContacts[0];
            if(foundContact.Contact_Id__c != null){
				System.debug('**UserInfo.getUserId()*'+String.valueOf(UserInfo.getUserId()));
				System.debug('*Id.valueOf(system.Label.Portal_user_ID)**'+system.Label.Portal_user_ID);
					
			    if(String.valueOf(UserInfo.getUserId()).equals(system.Label.Portal_user_ID) || Test.isRunningTest()){              
					GetContactResponse contactResponse = new GetContactResponse(); 					
					contactResponse = setPortalContactinfo(foundContact,contactResponse);
					contactResponse = setPortalAttributeinfo(foundContact,contactResponse);
					String param2Var = request.params.get('permissions');
					System.debug('*param2Var**********'+param2Var);
					if(String.isnotblank(param2Var) && param2Var =='true'){             
						contactResponse = setPortalPermissions(foundContact,contactResponse);
					}
					RestResponse res = RestContext.response;
					res.addHeader('Content-Type', 'application/json');
					res.responseBody = Blob.valueOf(JSON.serialize(contactResponse));
				 }
                
                if(!String.valueOf(UserInfo.getUserId()).equals(system.Label.Portal_user_ID)){
					GetPersContactResponse contactResponse = new GetPersContactResponse(); 
					contactResponse = setPerseusContactinfo(foundContact,contactResponse);
					contactResponse = setPerseusPermissioninfo(foundContact,contactResponse);
                    contactResponse = setchangerequest(foundContact,contactResponse);
					RestResponse res = RestContext.response;
					res.addHeader('Content-Type', 'application/json');
					res.responseBody = Blob.valueOf(JSON.serialize(contactResponse));
				 }
         }  
         }        
          
        }
		
                 
   Public static GetPersContactResponse setchangerequest(Contact foundContact,GetPersContactResponse contactResponse){          
             List<Contact_Change_Request__c> crs = new List<Contact_Change_Request__c>();
          
            if(foundContact.Contact_Id__c != null)
            {
                //Find Permissions          
                crs = [SELECT Id,Contact__c,Contact__r.Name,Requestor__c,Requestor__r.Name,PreviousFirstName__c,NewFirstName__c,ApprovalFirstName__c,PreviousLastName__c,NewLastName__c,ApprovalLastName__c,PCU_Notation__c,
				NewEmail__c,ApprovalEmail__c FROM Contact_Change_Request__c WHERE RequestType__c = 'Approval' 
                       AND Status__c = 'Pending' and Contact__r.Contact_Id__c= :foundContact.Contact_Id__c];
				if(!crs.isempty()){
					List<ChangeRequests> crResponse = new List<ChangeRequests>();
					for(Contact_Change_Request__c cr:crs){
						ChangeRequests cro=new ChangeRequests();
						cro.newFirstName = cr.NewFirstName__c;
						cro.newLastName = cr.NewLastName__c;
						cro.newEmail = cr.NewEmail__c;
						crResponse.add(cro);
					}
					contactResponse.changeRequestsres = crResponse;
                }        
              
            }
       return contactResponse;
   }
                
   Public static GetContactResponse setPortalPermissions(Contact foundContact,GetContactResponse contactResponse){          
             List<CT_PE__Permission__c> permissions = new List<CT_PE__Permission__c>();
          //  List<CT_PE__Permission__c> invPerms = new List<CT_PE__Permission__c>();
            Map<String ,List<ImpliPerm>> impperm=new Map<String ,List<ImpliPerm>>();
                Map<String,String> permsetstrint=new Map<String,String>();
            List<ImpliPerm> imppermlst= null;
		  for (implicit_Permission__c implicitPerm : [SELECT  Inherited_Permission_Type__r.name,Parent_Permission_Type__r.name,
                                                                            Inherited_Permission_Type__r.type__c,
                                                                            Inherited_Permission_Type__r.Migration_Id__c,
                                                                            Alert_Status__c
                                                                    from implicit_Permission__c
                                                                    where  Parent_Permission_Type__r.name in( 'Reporting & PortCo Documents')]){  
          ImpliPerm impperm1=new   ImpliPerm();
          impperm1.Permissiontypename=implicitPerm.Inherited_Permission_Type__r.name;
          impperm1.MigrationID=implicitPerm.Inherited_Permission_Type__r.Migration_Id__c;
          impperm1.MailingAlertsEnabled=implicitPerm.Alert_Status__c;
          if(impperm!= null && impperm.get(implicitPerm.Parent_Permission_Type__r.name) !=null ){
                imppermlst= impperm.get(implicitPerm.Parent_Permission_Type__r.name);
           } else{
                     imppermlst= new  List<ImpliPerm>();
                    
        }
                     imppermlst.add(impperm1);
          impperm.put(implicitPerm.Parent_Permission_Type__r.name,imppermlst);
                                  
                                  }
          contactResponse.maxPermExceeded = false;
            if(foundContact.Contact_Id__c != null)
            {
                //Find Permissions          
                permissions = [SELECT 
                               CT_PE__Account_Vehicle__r.CT_PE__Migration_Id__c,
                               CT_PE_Fund_Vehicle__r.Appian_Id__c,
                               CT_PE__Permission_Type__r.Migration_Id__c,
                               CT_PE__Account_Vehicle__r.IRIS_ID__c,
                               CT_PE_Fund_Vehicle__r.PCMS_Id__c,
                               CT_PE__Alert_Status__c,
                               CT_PE__Permission_Type__r.Type__c,
                               CT_PE__Permission_Type__r.name
                               FROM CT_PE__Permission__c 
                               WHERE  CT_PE__Contact__r.Contact_Id__c = :foundContact.Contact_Id__c AND
                               CT_PE__Status__c = 'Active'
                               LIMIT 80001];
            
                if(permissions.size() > 80000)
                    contactResponse.maxPermExceeded = true;         
              
            }
         
            if(!contactResponse.maxPermExceeded)            {
                Boolean setPermExists = false;
                CT_PE__Permission__c setPermRec = New CT_PE__Permission__c();
                Set<string> strInvestorIds = new Set<string>();             
                List<PermissionObj> permResponse = new List<PermissionObj>();
                List<SetPermissions> setpermlist = new List<SetPermissions>();
                 for(CT_PE__Permission__c permission: permissions)
                {
                setPermExists = false;
                      strInvestorIds.add(string.valueOf(permission.CT_PE__Account_Vehicle__r.IRIS_ID__c));
                    if (permission.CT_PE__Permission_Type__r.Type__c != 'set'){                      
                        PermissionObj newPermission = new PermissionObj();                        
                        newPermission.invId = permission.CT_PE__Account_Vehicle__r.IRIS_ID__c;
                        newPermission.fId = permission.CT_PE_Fund_Vehicle__r.PCMS_Id__c;
                        newPermission.permId = permission.CT_PE__Permission_Type__r.Migration_Id__c;
                        newPermission.isMailAlert = (permission.CT_PE__Alert_Status__c == 'Active' ? true : false);                        
                        permResponse.Add(newPermission);
                    }else if(permission.CT_PE__Permission_Type__r.name == 'Reporting & PortCo Documents'){
                        setPermRec = permission;                       
                        for (ImpliPerm implicitPerm  :impperm.get(permission.CT_PE__Permission_Type__r.name)){  
                            PermissionObj newPermission = new PermissionObj();
                            newPermission.invId = setPermRec.CT_PE__Account_Vehicle__r.IRIS_ID__c;
                            newPermission.fId = setPermRec.CT_PE_Fund_Vehicle__r.PCMS_Id__c;
                            newPermission.permId = implicitPerm.MigrationID;
                            newPermission.isMailAlert = (setPermRec.CT_PE__Alert_Status__c == 'Active' ? true : false);
                            permResponse.Add(newPermission);
                           
                           
                          /*** if(setPermExists == false){                      
                                PermissionObj newPermission = new PermissionObj();                        
                                newPermission.invId = setPermRec.CT_PE__Account_Vehicle__r.IRIS_ID__c;
                                newPermission.fId = setPermRec.CT_PE_Fund_Vehicle__r.PCMS_Id__c;
                                newPermission.permId = implicitPerm.Inherited_Permission_Type__r.Migration_Id__c;
                                newPermission.isMailAlert = (implicitPerm.Alert_Status__c == 'Active' ? true : false);                         
                                permResponse.Add(newPermission);
                            }
                             else{
                             if(permission.CT_PE__Permission_Type__r.name == 'PWP Signatory' && implicitPerm.Inherited_Permission_Type__r.name == 'Authorized Signatory'){
                             // Authorized Signatory
                                 PermissionObj newPermission = new PermissionObj();                        
                                newPermission.invId = setPermRec.CT_PE__Account_Vehicle__r.IRIS_ID__c;
                                newPermission.fId = setPermRec.CT_PE_Fund_Vehicle__r.PCMS_Id__c;
                                newPermission.permId = implicitPerm.Inherited_Permission_Type__r.Migration_Id__c;
                                newPermission.isMailAlert = (implicitPerm.Alert_Status__c == 'Active' ? true : false);                         
                                permResponse.Add(newPermission);
                             }
                             if(permission.CT_PE__Permission_Type__r.name == 'PWP Wirehouse' && implicitPerm.Inherited_Permission_Type__r.name == 'FATCA'){
                             // Authorized Signatory
                                 PermissionObj newPermission = new PermissionObj();                        
                                newPermission.invId = setPermRec.CT_PE__Account_Vehicle__r.IRIS_ID__c;
                                newPermission.fId = setPermRec.CT_PE_Fund_Vehicle__r.PCMS_Id__c;
                                newPermission.permId = implicitPerm.Inherited_Permission_Type__r.Migration_Id__c;
                                newPermission.isMailAlert = (implicitPerm.Alert_Status__c == 'Active' ? true : false);                         
                                permResponse.Add(newPermission);
                             }
                              
                            }**/
                       }
                         setPermExists = true;
                    }
					else if(permission.CT_PE__Permission_Type__r.Type__c == 'set' && permission.CT_PE__Permission_Type__r.name.contains('PWP')){
							SetPermissions setperm = new SetPermissions();
							setperm.invId = permission.CT_PE__Account_Vehicle__r.IRIS_ID__c;
							setperm.fId = permission.CT_PE_Fund_Vehicle__r.PCMS_Id__c;
							setperm.permId = permission.CT_PE__Permission_Type__r.Migration_Id__c;
                        	setpermlist.add(setperm);
                        
					   }
                }
                
            
                 contactResponse.permissions = permResponse;
				 contactResponse.setPermissions=setpermlist;
            }           
            
            return contactResponse;
         }
         
         Public static GetContactResponse setPortalAttributeinfo(Contact foundContact,GetContactResponse contactResponse){          
            List<Contact_Attribute__c> attributeList = new List<Contact_Attribute__c>();                                             
                //Find Attributes          
                attributeList = [select id,Contact_Attribute_Type__r.Attribute_Id__c ,Contact__r.Contact_Id__c,Name,Contact_Attribute_Type__r.name,CompositeKey__c  from Contact_Attribute__c  where  Active__c=true
                and Contact__r.Contact_Id__c = :foundContact.Contact_Id__c ];              
                List<ContactAttribute> attributeResponse = new List<ContactAttribute>();
                for(Contact_Attribute__c attributeRec: attributeList)
                {
                         ContactAttribute attribute = new ContactAttribute();                        
                        attribute.attributeType = attributeRec.Contact_Attribute_Type__r.name;
                        attribute.attributeId = Integer.valueOf(attributeRec.Contact_Attribute_Type__r.Attribute_Id__c ) ;                                              
                        attributeResponse.Add(attribute); 
                }             
            contactResponse.attributes = attributeResponse;             
            
            return contactResponse;
         }
         
        Public static GetPersContactResponse setPerseusPermissioninfo(Contact foundContact,GetPersContactResponse contactResponse){
              List<CT_PE__Permission__c> permissions = new List<CT_PE__Permission__c>();
            List<CT_PE__Permission__c> invPerms = new List<CT_PE__Permission__c>();                                             
                //Find Permissions          
                permissions = [SELECT 
                               CT_PE__Account_Vehicle__r.CT_PE__Migration_Id__c,
                               CT_PE_Fund_Vehicle__r.Appian_Id__c,
                               CT_PE__Permission_Type__r.Migration_Id__c,
                               CT_PE__Account_Vehicle__r.IRIS_ID__c,
                               CT_PE_Fund_Vehicle__r.PCMS_Id__c,
                               CT_PE__Alert_Status__c,
                               CT_PE__Permission_Type__r.Type__c,CT_PE__Permission_Type__r.name 
                               FROM CT_PE__Permission__c 
                               WHERE  CT_PE__Contact__r.Contact_Id__c = :foundContact.Contact_Id__c AND
                               CT_PE__Status__c = 'Active' 
                               and CT_PE__Permission_Type__r.name in ('Wire Instructions','Authorized Signatory',
                               'Capital Calls/Distributions','PWP Signatory') 
                               ];
                invPerms = [SELECT Id
                               FROM CT_PE__Permission__c 
                               WHERE  CT_PE__Contact__r.Contact_Id__c = :foundContact.Contact_Id__c AND
                               CT_PE__Status__c = 'Active' AND CT_PE__Account_Vehicle__c <> NULL 
                               AND CT_PE__Account_Vehicle__r.Investor_Type__c NOT IN ('GP','Balance Sheet','Internal','KKR Entity')
                               LIMIT 1];
                   
               
                       
            List<Invroleper> permResponse = new List<Invroleper>();            
            Map<String,Invroleper> funpermset=new Map<String,Invroleper>();
            for(CT_PE__Permission__c permission: permissions)
                {
                   String funinve='';
                   Invroleper newPermission=null;
                   funinve=permission.CT_PE__Account_Vehicle__r.IRIS_ID__c+'_'+permission.CT_PE_Fund_Vehicle__r.PCMS_Id__c+'_'+
                                permission.CT_PE__Permission_Type__r.Migration_Id__c;
                                if(funpermset.get(funinve)!=null){
                                    newPermission=funpermset.get(funinve);
                                }else{
                                    newPermission=new Invroleper();
                                    newPermission.invid= permission.CT_PE__Account_Vehicle__r.IRIS_ID__c;
                                    newPermission.FundId = permission.CT_PE_Fund_Vehicle__r.PCMS_Id__c;
                                }
                                if(permission.CT_PE__Permission_Type__r.name == 'Capital Calls/Distributions'){
                                     newPermission.capcall = true  ;
                                }else {
                                    newPermission.capcall = false;
                                }
                                if(permission.CT_PE__Permission_Type__r.name == 'PWP Signatory' || permission.CT_PE__Permission_Type__r.name == 'Authorized Signatory'){
                                     newPermission.authSig = true ; 
                                }else {
                                    newPermission.authSig = false;
                                }
                                if(permission.CT_PE__Permission_Type__r.name == 'Wire Instructions'){
                                     newPermission.wireIns = true  ;
                                }else{
                                     newPermission.wireIns = false;
                                }
                                funpermset.put(funinve,newPermission);
                }              
                
            for (String key : funpermset.keySet()) {                                
                permResponse.Add(funpermset.get(key));
            }
            contactResponse.invrolepers= permResponse;
           
                return contactResponse;       
        }         
         
      Public static GetContactResponse setPortalContactinfo(Contact foundContact,GetContactResponse contactResponse){
         contactResponse.contactId = foundContact.Contact_Id__c;
            contactResponse.sfId=foundContact.id;            
            contactResponse.companyID = foundContact.Account.CKA_ID__c;
            contactResponse.companyName = foundContact.Account.Name;
            contactResponse.cPGCompanyID = foundContact.Account.Company_Id__c;
            contactResponse.cPGContactId = foundContact.CPGContactId__c;
            contactResponse.employeeId = foundContact.Employee_Id__c;
            contactResponse.salutation = foundContact.Salutation;
            contactResponse.name = foundContact.Name;
            contactResponse.firstName = foundContact.FirstName;
            contactResponse.middleName = foundContact.CT_PE__Middle_Name__c;
            contactResponse.lastName = foundContact.LastName;
            contactResponse.suffix = foundContact.Suffix__c;            
            contactResponse.portalUsername = foundContact.Portal_Username__c;
            contactResponse.email = foundContact.Portal_Email__c;  
            contactResponse.useWindowsID = foundContact.Use_Windows_ID__c;
            contactResponse.webAccess = foundContact.Web_Access__c;
            contactResponse.internalAccess = foundContact.Discretionary_Website_Access__c;
            contactResponse.title = foundContact.Title;
            contactResponse.currentEmployee = foundContact.Current_Employee__c;
            contactResponse.department = foundContact.Department;
            contactResponse.correspondenceEmail = foundContact.Email;
            contactResponse.workPhone = foundContact.Phone;
            contactResponse.mobilePhone = foundContact.MobilePhone;
            contactResponse.fax = foundContact.Fax;
            contactResponse.recordType = foundContact.RecordType.Name; 
            contactResponse.archived = foundContact.Archived__c;
            contactResponse.deleted = foundContact.Deleted__c;
            contactResponse.contactType = foundContact.PCMS_Contact_Type__c;
            contactResponse.contactSubType = foundContact.Contact_Sub_Type__c;
            contactResponse.x2FAExempt = foundContact.X2FA_Exempt__c;
             if(foundContact.MailingAddress != null) 
            {
                contactResponse.primaryCity = foundContact.MailingAddress.getCity();
                contactResponse.primaryCountryID = foundContact.MailingAddress.getCountry();
                contactResponse.primaryZip = foundContact.MailingAddress.getPostalCode();
                contactResponse.primaryState = foundContact.MailingAddress.getState();
                String streetAddress = foundContact.MailingAddress.getStreet();
                if(String.isNotEmpty(streetAddress))
                {
                    List<String> addressLines = streetAddress.split('\n');
                    
                    if(addressLines.size() > 0 && String.isNotBlank(addressLines[0]))
                        contactResponse.primaryAddress1 = addressLines[0];
                    if(addressLines.size() > 1 && String.isNotBlank(addressLines[1]))
                        contactResponse.primaryAddress2 = addressLines[1];
                    if(addressLines.size() > 2 && String.isNotBlank(addressLines[2]))
                        contactResponse.primaryAddress3 = addressLines[2];                                         
                }            
            }  
        return contactResponse;
      }
     Public static GetPersContactResponse  setPerseusContactinfo(Contact foundContact,GetPersContactResponse contactResponse){
         contactResponse.contactId = foundContact.Contact_Id__c;
            contactResponse.sfId=foundContact.id;            
            contactResponse.companyID = foundContact.Account.CKA_ID__c;
            contactResponse.companyName = foundContact.Account.Name;
            contactResponse.cPGCompanyID = foundContact.Account.Company_Id__c;
            contactResponse.cPGContactId = foundContact.CPGContactId__c;
            contactResponse.employeeId = foundContact.Employee_Id__c;
            contactResponse.salutation = foundContact.Salutation;
            contactResponse.name = foundContact.Name;
            contactResponse.firstName = foundContact.FirstName;
            contactResponse.middleName = foundContact.CT_PE__Middle_Name__c;
            contactResponse.lastName = foundContact.LastName;
            contactResponse.suffix = foundContact.Suffix__c;  
            contactResponse.currentEmployee = foundContact.Current_Employee__c;
            contactResponse.portalUsername = foundContact.Portal_Username__c;
            contactResponse.useWindowsID = foundContact.Use_Windows_ID__c;
            contactResponse.webAccess = foundContact.Web_Access__c;
            contactResponse.internalAccess = foundContact.Discretionary_Website_Access__c;
            contactResponse.title = foundContact.Title;
            contactResponse.department = foundContact.Department;
            contactResponse.correspondenceEmail = foundContact.Email;
            contactResponse.workPhone = foundContact.Phone;
            contactResponse.mobilePhone = foundContact.MobilePhone;
            contactResponse.fax = foundContact.Fax;
            contactResponse.recordType = foundContact.RecordType.Name; 
            contactResponse.archived = foundContact.Archived__c;
            contactResponse.deleted = foundContact.Deleted__c;
            contactResponse.contactType = foundContact.PCMS_Contact_Type__c;
            contactResponse.contactSubType = foundContact.Contact_Sub_Type__c;
            contactResponse.x2FAExempt = foundContact.X2FA_Exempt__c;
             if(foundContact.MailingAddress != null) 
            {
                contactResponse.primaryCity = foundContact.MailingAddress.getCity();
                contactResponse.primaryCountryID = foundContact.MailingAddress.getCountry();
                contactResponse.primaryZip = foundContact.MailingAddress.getPostalCode();
                contactResponse.primaryState = foundContact.MailingAddress.getState();
                String streetAddress = foundContact.MailingAddress.getStreet();
                if(String.isNotEmpty(streetAddress))
                {
                    List<String> addressLines = streetAddress.split('\n');
                    
                    if(addressLines.size() > 0 && String.isNotBlank(addressLines[0]))
                        contactResponse.primaryAddress1 = addressLines[0];
                    if(addressLines.size() > 1 && String.isNotBlank(addressLines[1]))
                        contactResponse.primaryAddress2 = addressLines[1];
                    if(addressLines.size() > 2 && String.isNotBlank(addressLines[2]))
                        contactResponse.primaryAddress3 = addressLines[2];                                         
                }            
            }  
        return contactResponse;     
      }
}