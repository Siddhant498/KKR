@RestResource(urlMapping='/CPGContacts/*')
global with sharing class CPGGetContact
{
    public class GetResponseObj 
    {        
        public GetContactResponse contact;
    }
    
    public class GetContactResponse
    {
        public string contactId;
        public string cPGCompanyId;
        public string cpgAccountId;
        public decimal cPGContactId;
        public string employeeId;
        public string hRDMId;
        public string rmId;
        public string rioOverride;
        public string pwpContactType;
        public string salutation;        
        public string name;
        public string firstName;
        public string nickname;
        public string middleName;
        public string lastName;
        public string suffix;
        public string portalUsername;
        public string email;
        public boolean useWindowsID;
        public boolean webAccess;
        public boolean internalAccess;
        public string title;
        public string department;
        //Company ID
        public string companyID;
        //Contact Type Id

        public Boolean isRioContact;
        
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
        //public string primaryDeptFloor;
        public string primaryCountryID;
        public string secondaryAddress1;
        public string secondaryAddress2;
        public string secondaryAddress3;
        public string secondaryCity;
        public string secondaryState;
        public string secondaryZip;
        //public string secondaryDeptFloor;
        public string secondaryCountryID;
        /**public string associatedContact1Address1;
        public string associatedContact1Address2;
        public string associatedContact1Address3;
        public string associatedContact1City;
        public string associatedContact1State;
        public string associatedContact1Zip;
        public string associatedContact1DeptFloor;
        public string associatedContact1CountryID;
        public string associatedContact2Address1;
        public string associatedContact2Address2;
        public string associatedContact2Address3;
        public string associatedContact2City;
        public string associatedContact2State;
        public string associatedContact2Zip;
        public string associatedContact2DeptFloor;
        public string associatedContact2CountryID;   **/ 
        // Hard Copy Mailing Alert
        // Fax Mailing Alert
        // Phone Call Mailing Alert
        
        public string businessArea;
        public datetime welcomeemailsent;
        public string citizenship;
        public string committees;
        public string costCenter;
        public string countryTeams;
        public string entity;
        public string functionalArea;
        public string industry;
        public string industryRollUp;
        public string industry1;
        public string industry2;
        public string industry3;
        public string jobGroup;
        public string jobTitle;
        public string sfContactID;
        public string profitCenter;
        public string status;
        public string statusCategory;
        public string titleGroup;
        public boolean archived;
        public boolean currentEmployee;
        public boolean deleted;
        public boolean oplAccess;
        public boolean excludeFromCPG;
        public boolean x2FAExempt;
        
        public Set<string> investorIds; 
        public List<PermissionObj> permissions;
        
        public string lastModifiedUser;
        public string createdByUser;
        public string recordType;
        public boolean maxPermExceeded;
        public boolean hasExternalInvestors;
        
        public string contactType;
        public string contactSubType;
        
    }
    private class ErrorObj
    {
        public string msg;
        public string description;
        public string salesforceId;
    }
      
    
    private class MailingAddressObj
    {
        public string city;
        public string country;
        public string geocodeAccuracy;
        public double latitude;
        public double longitude;
        public string postalCode;
        public string state;
        public string addressLine1;
        public string addressLine2;
        public string addressLine3;
    }
  private class ImpliPerm
    {
        public string Permissiontypename;
        public string MigrationID;
        public String MailingAlertsEnabled;
    }
    
    private class PermissionObj
    {
        public string FundId;
        public string InvestorId;
        public string PermissionId;
        public boolean MailingAlertsEnabled;
    }
    
    @HttpGet
    @ReadOnly   
    webservice static void getContactById()
    {     
        RestRequest request = RestContext.request;
        String rioID = request.requestURI.substring(
            request.requestURI.lastIndexOf('/')+1);
         
        List<Contact> foundContacts = [SELECT id,
                                Archived__c,Welcome_Email_Sent_Time__c,Current_Employee__c,
                                Business_Area__c,
                                Citizenship__c,
                                Committees__c,
                                //Contact_ID_Numeric__c,
                                Contact_Id__c,
                                Personal_Email__c,
                                Cost_Center__c,
                                Country_Team__c,
                                CPGContactID__c,
                                Deleted__c,
                                Email,
                                Employee_Id__c,
                                Entity__c,
                                Functional_Area__c,
                                HRDM_Id__c,
                                Industry__c,
                                Industry_Roll_up__c,
                                Industry_Team__c,
                                Industry_2__c,
                                Industry_3__c,
                                RecordTypeId,
                                RecordType.Name,
                                Discretionary_Website_Access__c,
                                Job_Group__c,
                                Job_Title__c,
                                FirstName,
                                LastName,
                                Name,
                                CT_PE__Middle_Name__c,
                                CT_PE__Nickname__c,
                                Portal_Email__c,
                                Portal_Username__c,
                                Profit_Center__c,
                                Status__c,
                                Status_Category__c,
                                Suffix__c,
                                Title_Group__c,
                                Use_Windows_ID__c,
                                Web_Access__c,
                                Salutation,
                                Title,
                                Department,
                                Phone,
                                MobilePhone,
                                Fax,
                                Account.Company_Id__c,
                                Account.CKA_ID__c,
                                MailingAddress,
                                OtherAddress,
                                LastModifiedBy.HRDM_Id__c,
                                CreatedBy.HRDM_Id__c,
                                OPL_Access__c,
                                PCMS_Contact_Type__c,
                                Contact_Sub_Type__c,
                                Exclude_From_CPG__c,
                                X2FA_Exempt__c,
                                RIO_Override__c,
                                CPG_Type__c,
                                AccountId,
                                Generalist_RM__r.hrdm_id__c,
                                RIO_Contact__c
                                FROM Contact
                                WHERE Contact_Id__c = : rioID
                                LIMIT 1];

        if(foundContacts.isEmpty())
        {
            RestContext.response.responseBody = Blob.valueof('No Salesforce Contact found for RIO ID: '+rioID);
            RestContext.response.statusCode = 500;
            return;
        }

        else
        {
            Contact foundContact = foundContacts[0];
            //Load Response Object
            GetContactResponse contactResponse = new GetContactResponse();
            contactResponse.sfContactID = foundContact.id;
            contactResponse.contactId = foundContact.Contact_Id__c;
            contactResponse.companyID = foundContact.Account.CKA_ID__c;
            contactResponse.cPGCompanyID = foundContact.Account.Company_Id__c;
            contactResponse.cPGContactId = foundContact.CPGContactId__c;
            contactResponse.employeeId = foundContact.Employee_Id__c;
            contactResponse.hRDMId = foundContact.HRDM_Id__c;
            contactResponse.salutation = foundContact.Salutation;
            contactResponse.name = foundContact.Name;
            contactResponse.firstName = foundContact.FirstName;
            contactResponse.nickName = foundContact.CT_PE__Nickname__c;
            contactResponse.middleName = foundContact.CT_PE__Middle_Name__c;
            contactResponse.lastName = foundContact.LastName;
            contactResponse.suffix = foundContact.Suffix__c;
            contactResponse.portalUsername = foundContact.Portal_Username__c;
            contactResponse.email = foundContact.Portal_Email__c;
            contactResponse.useWindowsID = foundContact.Use_Windows_ID__c;
            contactResponse.webAccess = foundContact.Web_Access__c;
            contactResponse.internalAccess = foundContact.Discretionary_Website_Access__c;
            contactResponse.currentEmployee = foundContact.Current_Employee__c;
            contactResponse.title = foundContact.Title;
            contactResponse.department = foundContact.Department;
            contactResponse.correspondenceEmail = foundContact.Email;
            contactResponse.workPhone = foundContact.Phone;
            contactResponse.mobilePhone = foundContact.MobilePhone;
            contactResponse.fax = foundContact.Fax;
            contactResponse.businessArea = foundContact.Business_Area__c;
            contactResponse.citizenship = foundContact.Citizenship__c;
            contactResponse.committees = foundContact.Committees__c;
            contactResponse.costCenter = foundContact.Cost_Center__c;
            contactResponse.countryTeams = foundContact.Country_Team__c;
            contactResponse.entity = foundContact.Entity__c;
            contactResponse.functionalArea = foundContact.Functional_Area__c;
            contactResponse.industry = foundContact.Industry__c;
            contactResponse.industryRollUp = foundContact.Industry_Roll_up__c;
            contactResponse.industry1 = foundContact.Industry_Team__c;
            contactResponse.industry2 = foundContact.Industry_2__c;
            contactResponse.industry3 = foundContact.Industry_3__c;
            contactResponse.jobGroup = foundContact.Job_Group__c;
            contactResponse.jobTitle = foundContact.Job_Title__c;
            contactResponse.profitCenter = foundContact.Profit_Center__c;
            contactResponse.status = foundContact.Status__c;
            contactResponse.statusCategory = foundContact.Status_Category__c;
            contactResponse.titleGroup = foundContact.Title_Group__c;
            contactResponse.archived = foundContact.Archived__c;
            contactResponse.deleted = foundContact.Deleted__c;
            contactResponse.lastModifiedUser = foundContact.LastModifiedBy.HRDM_Id__c; 
            contactResponse.createdByUser = foundContact.CreatedBy.HRDM_Id__c; 
            contactResponse.recordType = foundContact.RecordType.Name; 
            contactResponse.oplAccess = foundContact.OPL_Access__c;
            contactResponse.maxPermExceeded = false;   
            contactResponse.hasExternalInvestors = false;   
            contactResponse.contactType = foundContact.PCMS_Contact_Type__c;
            contactResponse.contactSubType = foundContact.Contact_Sub_Type__c;
            contactResponse.excludeFromCPG = foundContact.Exclude_From_CPG__c;
            contactResponse.x2FAExempt = foundContact.X2FA_Exempt__c;
            contactResponse.rioOverride = String.valueOf(foundContact.RIO_Override__c);
            contactResponse.pwpContactType = foundContact.CPG_Type__c;
            contactResponse.cpgAccountId = foundContact.AccountId;
            contactResponse.rmId = foundContact.Generalist_RM__r.HRDM_Id__c;
            contactResponse.isRioContact = foundContact.RIO_Contact__c;
            contactResponse.welcomeemailsent=foundContact.Welcome_Email_Sent_Time__c;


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
            
            if(foundContact.OtherAddress != null)
            {
                contactResponse.secondaryCity = foundContact.OtherAddress.getCity();
                contactResponse.secondaryCountryID = foundContact.OtherAddress.getCountry();
                contactResponse.secondaryZip = foundContact.OtherAddress.getPostalCode();
                contactResponse.secondaryState = foundContact.OtherAddress.getState();
                String streetAddress = foundContact.OtherAddress.getStreet();
                if(String.isNotEmpty(streetAddress))
                {
                    List<String> addressLines = streetAddress.split('\n');
                    
                    if(addressLines.size() > 0 && String.isNotBlank(addressLines[0]))
                        contactResponse.secondaryAddress1 = addressLines[0];
                    if(addressLines.size() > 1 && String.isNotBlank(addressLines[1]))
                        contactResponse.secondaryAddress2 = addressLines[1];
                    if(addressLines.size() > 2 && String.isNotBlank(addressLines[2]))
                        contactResponse.secondaryAddress3 = addressLines[2];                                         
                }            
            }      
             
            
            List<CT_PE__Permission__c> permissions = new List<CT_PE__Permission__c>();
            List<CT_PE__Permission__c> invPerms = new List<CT_PE__Permission__c>();
      Map<String ,List<ImpliPerm>> impperm=new Map<String ,List<ImpliPerm>>();
                Map<String,String> permsetstrint=new Map<String,String>();
            List<ImpliPerm> imppermlst= null;
            System.debug('***PROddep***');
            if(foundContact.Contact_Id__c != null) {
                
        for (implicit_Permission__c implicitPerm : [SELECT  Inherited_Permission_Type__r.name,Parent_Permission_Type__r.name,
                                                                            Inherited_Permission_Type__r.type__c,
                                                                            Inherited_Permission_Type__r.Migration_Id__c,
                                                                            Alert_Status__c
                                                                    from implicit_Permission__c
                                                                    where Parent_Permission_Type__r.type__c in( 'set','Internal Set','Structured Set')]){  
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
                               LIMIT 65001];
                invPerms = [SELECT Id
                               FROM CT_PE__Permission__c 
                               WHERE  CT_PE__Contact__r.Contact_Id__c = :foundContact.Contact_Id__c AND
                               CT_PE__Status__c = 'Active' AND CT_PE__Account_Vehicle__c <> NULL 
                               AND CT_PE__Account_Vehicle__r.Investor_Type__c NOT IN ('GP','Balance Sheet','Internal','KKR Entity')
                               LIMIT 1];
                if(permissions.size() > 65000)
                    contactResponse.maxPermExceeded = true;         
                if(invPerms.size() == 1)
                    contactResponse.hasExternalInvestors = true;
            }
      
         
            //Convert List of Objects to strings
            //Set used to store unique values (substitue for SELECT DISTINCT)
            //
            if(!contactResponse.maxPermExceeded)            {
                Boolean setPermExists = false;
                CT_PE__Permission__c setPermRec = New CT_PE__Permission__c();
                Set<string> strInvestorIds = new Set<string>();             
                List<PermissionObj> permResponse = new List<PermissionObj>();
                Map<String ,PermissionObj> mapp=new Map<String ,PermissionObj>();
                 for(CT_PE__Permission__c permission: permissions)
                {
                //setPermExists = false;
                String pkey= '';
                      strInvestorIds.add(string.valueOf(permission.CT_PE__Account_Vehicle__r.IRIS_ID__c));
                    if (permission.CT_PE__Permission_Type__r.Type__c != 'set' && permission.CT_PE__Permission_Type__r.Type__c != 'Internal Set' && permission.CT_PE__Permission_Type__r.Type__c != 'Structured Set'){   
                        pkey= permission.CT_PE__Account_Vehicle__r.IRIS_ID__c+'|'+permission.CT_PE_Fund_Vehicle__r.PCMS_Id__c+'|'+permission.CT_PE__Permission_Type__r.Migration_Id__c;
                        //+'|'+(permission.CT_PE__Alert_Status__c == 'Active' ? true : false);
                        
                        if(mapp.containsKey(pkey)) {
                            PermissionObj newPermission = new PermissionObj();                            
                            newPermission =mapp.get(pkey);
                            System.debug('newPermission@@@'+ permission.CT_PE__Alert_Status__c);
                            if(newPermission.MailingAlertsEnabled == false && permission.CT_PE__Alert_Status__c == 'Active' ){                            
                                newPermission.MailingAlertsEnabled = true;
                                //mapp.put(pkey,newPermission);
                            }
                        }
                        else {                            
                            PermissionObj newPermission = new PermissionObj();                        
                            newPermission.InvestorId = permission.CT_PE__Account_Vehicle__r.IRIS_ID__c;
                            newPermission.FundId = permission.CT_PE_Fund_Vehicle__r.PCMS_Id__c;
                            newPermission.PermissionId = permission.CT_PE__Permission_Type__r.Migration_Id__c;
                            newPermission.MailingAlertsEnabled = (permission.CT_PE__Alert_Status__c == 'Active' ? true : false);  
                            System.debug('Inside If:::'+newPermission);                      
                            permResponse.Add(newPermission);
                            mapp.put(pkey,newPermission);                              
                       }
                    }else{  
                         setPermRec = permission;
                                                   
                         for (ImpliPerm implicitPerm :impperm.get(permission.CT_PE__Permission_Type__r.name)){  
                            pkey= setPermRec.CT_PE__Account_Vehicle__r.IRIS_ID__c+'|'+setPermRec.CT_PE_Fund_Vehicle__r.PCMS_Id__c+'|'+implicitPerm.MigrationID;
                            //+'|'+(implicitPerm.MailingAlertsEnabled == 'Active' ? true : false);
                            if(mapp.get(pkey) !=null){
                            PermissionObj newPermission = new PermissionObj();                            
                                newPermission =mapp.get(pkey);
                                if(newPermission.MailingAlertsEnabled == false && permission.CT_PE__Alert_Status__c == 'Active' 
                                    && permission.CT_PE__Permission_Type__r.name == 'Reporting & PortCo Documents') {
                                        newPermission.MailingAlertsEnabled = true;                               
                                }
                                else if(newPermission.MailingAlertsEnabled == False && implicitPerm.MailingAlertsEnabled == 'Active' ){
                                    newPermission.MailingAlertsEnabled = true;
                                    System.debug('Inside 2nd if:::'+newPermission);
                                    //permResponse.Add(newPermission);
                                    mapp.put(pkey,newPermission);
                                    
                                }
                            }else{
                           
                            PermissionObj newPermission = new PermissionObj();
                                newPermission.InvestorId = setPermRec.CT_PE__Account_Vehicle__r.IRIS_ID__c;
                                newPermission.FundId = setPermRec.CT_PE_Fund_Vehicle__r.PCMS_Id__c;
                                newPermission.PermissionId = implicitPerm.MigrationID;
                                if(permission.CT_PE__Permission_Type__r.name == 'Reporting & PortCo Documents') {
                                    newPermission.MailingAlertsEnabled = (permission.CT_PE__Alert_Status__c == 'Active' ? true : false); 
                                } 
                                else {
                                    newPermission.MailingAlertsEnabled = (implicitPerm.MailingAlertsEnabled == 'Active' ? true : false);
                                }
                                 System.debug('Inside else:::'+implicitPerm.MigrationID);
                                permResponse.Add(newPermission);  
                                mapp.put(pkey,newPermission);                         
                            }
                            
                            //System.debug('permResponse:::'+permResponse);
                            
                       
                         }
                  /**  System.debug('@@@SetExists' +setPermExists);
                    System.debug('@@@setPermRec' +setPermRec);
                          setPermRec = permission;
                          System.debug('MAp@@' +impperm.get(permission.CT_PE__Permission_Type__r.name)); 
                          for (ImpliPerm implicitPerm :impperm.get(permission.CT_PE__Permission_Type__r.name)){  
                          String permissionidstr=setPermRec.CT_PE__Account_Vehicle__r.IRIS_ID__c+setPermRec.CT_PE_Fund_Vehicle__r.PCMS_Id__c+implicitPerm.MigrationID;
                           
                         if(setPermExists == true && permsetstrint.get(permissionidstr)!= null ){
                             if(permission.CT_PE__Permission_Type__r.name == 'PWP Signatory' && implicitPerm.Permissiontypename == 'Authorized Signatory'){
                             // Authorized Signatory
                                 PermissionObj newPermission = new PermissionObj();  
                                 System.debug('PWPSugnatory@@');                     
                                newPermission.InvestorId = setPermRec.CT_PE__Account_Vehicle__r.IRIS_ID__c;
                                newPermission.FundId = setPermRec.CT_PE_Fund_Vehicle__r.PCMS_Id__c;
                                newPermission.PermissionId = implicitPerm.MigrationID;
                                newPermission.MailingAlertsEnabled = (implicitPerm.MailingAlertsEnabled == 'Active' ? true : false);                         
                                permResponse.Add(newPermission);
                             }
                             if(permission.CT_PE__Permission_Type__r.name == 'PWP Wirehouse' && implicitPerm.Permissiontypename == 'FATCA'){
                             // Authorized Signatory
                             System.debug('PWPSWirehouse@@'); 
                                 PermissionObj newPermission = new PermissionObj();                        
                                newPermission.InvestorId = setPermRec.CT_PE__Account_Vehicle__r.IRIS_ID__c;
                                newPermission.FundId = setPermRec.CT_PE_Fund_Vehicle__r.PCMS_Id__c;
                                newPermission.PermissionId = implicitPerm.MigrationID;
                                newPermission.MailingAlertsEnabled = (implicitPerm.MailingAlertsEnabled == 'Active' ? true : false);                         
                                permResponse.Add(newPermission);
                             }
                              
                         //      FATCA
                            } else { 
                            System.debug('PWPInterestedParty@@');                      
                                PermissionObj newPermission = new PermissionObj();                        
                                newPermission.InvestorId = setPermRec.CT_PE__Account_Vehicle__r.IRIS_ID__c;
                                newPermission.FundId = setPermRec.CT_PE_Fund_Vehicle__r.PCMS_Id__c;
                                newPermission.PermissionId = implicitPerm.MigrationID;
                                newPermission.MailingAlertsEnabled = (implicitPerm.MailingAlertsEnabled == 'Active' ? true : false);                         
                                permResponse.Add(newPermission);
                                permsetstrint.put(permissionidstr,permissionidstr);
                            }                                                                        
                       
                            
                        
                        }
                         setPermExists = true;**/
                         
                    }
                }
                
              /**  if (setPermExists){
                    
                    for (implicit_Permission__c implicitPerm : [SELECT  Inherited_Permission_Type__r.name,
                                                                        Inherited_Permission_Type__r.type__c,
                                                                        Inherited_Permission_Type__r.Migration_Id__c,
                                                                        Alert_Status__c
                                                                from implicit_Permission__c
                                                                where Parent_Permission_Type__r.type__c = 'set']){
                        
                        PermissionObj newPermission = new PermissionObj();
                        
                        newPermission.InvestorId = setPermRec.CT_PE__Account_Vehicle__r.IRIS_ID__c;
                        newPermission.FundId = setPermRec.CT_PE_Fund_Vehicle__r.PCMS_Id__c;
                        newPermission.PermissionId = implicitPerm.Inherited_Permission_Type__r.Migration_Id__c;
                        newPermission.MailingAlertsEnabled = (implicitPerm.Alert_Status__c == 'Active' ? true : false);
                         
                        permResponse.Add(newPermission);
                        }
                }**/
                
                System.debug('permissions@@@ :::'+permResponse);
                contactResponse.investorIds = strInvestorIds;
                contactResponse.permissions = permResponse;
                System.debug('permissions :::'+permResponse);
            }
            
            
            GetResponseObj myResult = new GetResponseObj();
            myResult.contact = contactResponse;
            
            //Populate response body with Contact object
            RestContext.response.responseBody = Blob.valueOf(JSON.serialize(myResult));
        }
    }   
    
    
}