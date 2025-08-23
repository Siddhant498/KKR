@RestResource(urlMapping='/CPGContactChangeRequests/*')

global with sharing class CPGChangeRequests {

    private static Map<String, Id> mapAccountRecordTypeName_Id;
    private static Map<String, Id> mapContactRecordTypeName_Id;
    private static Map<String, Id> mapRelationshipRecordTypeName_Id;

    public static string UnknownCKAID() {
        return [SELECT Id FROM Account WHERE Name = 'Unknown Company' AND RecordType.Name = 'CKA'].Id;
    }

    public class PostRequestBody
    {
        public string addressLine1;
        public string addressLine2;
        public string addressLine3;
        public string cellPhone;
        public string city;
        public string countryCode;
        public decimal cPGContactID;
        public boolean deleted;
        public string department;
        public string fax;
        public string first_MI;
        public string last_Name;
        public string middleName;
        public string mr_Ms;
        public string nickname;
        public string phone;
        public string pwpContactType;
        public string requestorID;
        public String rm;
        public string salesforceID;
        public string state;
        public string suffix;
        public string title;
        public string zip;
        public PostRequestCompany[] companies;

        //Email fields
        public String email;
        public String email2;
        public String email3;
        public String email4;
        public Boolean hardBounce3 = false;
    }

    public class PostRequestCompany
    {
        public string companyName;
        public string cPGCompanyID;
        public string cPGInstitutionType;
        public string clientClassification;
        public string[] coverage;
        //public string isFA;
        public string isPrimary;
        public string registeredCountry;
        public string website;
        public string description;
    }

    public class ResponseBody
    {
        public string salesforceId;
        public decimal cPGContactId;
    }

    @HttpPost
    global static void CreateUpdateChangeRequest()
    {
        populateRecordTypeMap();
        RestRequest request = RestContext.request;
        system.debug('request: ' + request.requestBody.toString());
        PostRequestBody requestBody = (PostRequestBody)JSON.deserialize(request.requestBody.toString(),PostRequestBody.class);

        string concatAddress = '';
        if(String.isNotBlank(requestBody.AddressLine1))
            concatAddress = requestBody.AddressLine1;
        concatAddress += '\n';
        if(String.isNotBlank(requestBody.AddressLine2))
            concatAddress += requestBody.AddressLine2;
        concatAddress += '\n';
        if(String.isNotBlank(requestBody.AddressLine3))
            concatAddress += requestBody.AddressLine3;
        //User requestorUser = GetRequestor(requestBody.requestorID);

        Boolean isFA = false;
        if(String.isNotBlank(requestBody.pwpContactType)) {
            isFA = true;
        }

        string parsedEmail = parseEmail(requestBody.Email);
        string parsedEmail2 = parseEmail(requestBody.Email2);
        string parsedEmail3 = parseEmail(requestBody.Email3);
        string parsedEmail4 = parseEmail(requestBody.email4);

        Contact foundCPGContact;
        Contact rmContact;
        for (Contact c : [SELECT MailingStreet,
                MobilePhone,
                MailingCity,
                RecordType.Name,
                RecordTypeId,
                MailingCountry,
                CPGContactID__c,
                Contact_Id__c,
                CPG_Type__c,
                //Contact_ID_Numeric__c,\

                Deleted__c,
                Department,
                Portal_Email__c,
                Fax,
                FirstName,
                LastName,
                CT_PE__Middle_Name__c,
                Salutation,
                CT_PE__Nickname__c,
                Phone,
                Suffix__c,
                Id,
                MailingState,
                Title,
                MailingPostalCode,
                AccountId,
                RIO_Contact__c,
                HRDM_Id__c,
                Generalist_RM__c,
                Has_Hard_Bounced_3__c, //Email 3 cutover - Plus-693
                Email,
                CT_PE__Email_2__c,
                CT_PE__Email_3__c,
                CT_PE__Email_4__c,
                LastModifiedById FROM Contact WHERE CPGContactID__c =: requestBody.cPGContactID OR (HRDM_Id__c =: requestBody.rm and HRDM_Id__c != null)]) {
            if (c.CPGContactId__c == requestBody.cPGContactID) {
                foundCPGContact = c;
            } else if (c.HRDM_Id__c == requestBody.rm) {
                rmContact = c;
            }
        }


        //Try to find existing Contact with RIO ID provided or CPG ID             
        if(foundCPGContact != null)
        {
            //Update
            Contact foundContact = foundCPGContact;
            if(foundContact.MailingStreet != concatAddress)
                foundContact.MailingStreet = concatAddress;
            if(foundContact.MobilePhone != requestBody.CellPhone)
                foundContact.MobilePhone = requestBody.CellPhone;
            if(foundContact.MailingCity != requestBody.City)
                foundContact.MailingCity = requestBody.City;
            if(foundContact.MailingCountry != requestBody.CountryCode)
                foundContact.MailingCountry = requestBody.CountryCode;
            if(foundContact.Deleted__c != requestBody.Deleted)
                foundContact.Deleted__c = requestBody.Deleted;
            if(foundContact.Department != requestBody.Department)
                foundContact.Department = requestBody.Department;
            if(foundContact.Fax != requestBody.Fax)
                foundContact.Fax = requestBody.Fax;
            if(foundContact.CT_PE__Middle_Name__c != requestBody.MiddleName)
                foundContact.CT_PE__Middle_Name__c = requestBody.MiddleName;
            if(foundContact.Salutation != requestBody.Mr_Ms)
                foundContact.Salutation = requestBody.Mr_Ms;
            if(foundContact.CT_PE__Nickname__c != requestBody.Nickname)
                foundContact.CT_PE__Nickname__c = requestBody.Nickname;
            if(foundContact.Phone != requestBody.Phone)
                foundContact.Phone = requestBody.Phone;
            if(foundContact.MailingState != requestBody.State)
                foundContact.MailingState = requestBody.State;
            if(foundContact.Title != requestBody.Title)
                foundContact.Title = requestBody.Title;
            if(foundContact.MailingPostalCode != requestBody.ZIP)
                foundContact.MailingPostalCode = requestBody.ZIP;
            if(foundContact.Suffix__c != requestBody.suffix)
                foundContact.Suffix__c = requestBody.suffix;
            if (foundContact.CPG_Type__c != requestBody.pwpContactType)
                foundContact.CPG_Type__c = requestBody.pwpContactType;
            if (foundContact.email != parsedEmail) //Email 3 - PLUS-693
                foundContact.email = parsedEmail;
            if (foundContact.CT_PE__Email_2__c != parsedEmail2) //Email 3 - PLUS-693
                foundContact.CT_PE__Email_2__c = parsedEmail2;
            if (foundContact.CT_PE__Email_3__c != parsedEmail3) //Email 3 - PLUS-693
                foundContact.CT_PE__Email_3__c = parsedEmail3;
            if (foundContact.CT_PE__Email_4__c != parsedEmail4) //Email 3 - PLUS-693
                foundContact.CT_PE__Email_4__c = parsedEmail4;
            //if (foundContact.Has_Hard_Bounced_3__c != requestBody.hardBounce3)
            //    foundContact.Has_Hard_Bounced_3__c = requestBody.hardBounce3;
            if (rmContact != null && foundContact.Generalist_RM__c != rmContact.Id) {
                foundContact.Generalist_RM__c = rmContact.Id;
            } else {
                //KCG 09/14/22 Removed per Zhang, was causing field to be null when not present on payload.
                //foundContact.Generalist_RM__c = null;
            }

            /*if(requestorUser != null)
foundContact.LastModifiedById = requestorUser.Id;*/


            if (requestBody.companies != null) {
                if(!AssignOtherCompanyInfo(requestBody.companies, foundContact, isFA))
                {
                    RestContext.response.statusCode = 500;
                    RestContext.response.responseBody = Blob.valueof('Company assignment failed.');
                    return;
                }
            }

            Boolean isCPG = true;
            if (requestBody.companies != null && !requestBody.companies.isEmpty()) {
                for (PostRequestCompany companyInfo : requestBody.companies) {
                    if (companyInfo.isPrimary != null && companyInfo.isPrimary.equalsIgnoreCase('1') && isFA) {
                        isCPG = false;
                    }
                }
            }

            //if (foundContact.RecordTypeId != mapContactRecordTypeName_Id.get('External_Contact') && foundContact.RecordTypeId != mapContactRecordTypeName_Id.get('Internal_Contact')) {
            if (foundContact.RecordTypeId != mapContactRecordTypeName_Id.get('Internal_Contact')) {
                if (foundContact.RecordTypeId != mapContactRecordTypeName_Id.get('External_Contact') && isCPG) {
                    List<CT_PE__Permission__c> contactPermissions = [SELECT Id FROM CT_PE__Permission__c WHERE CT_PE__Contact__c  =:foundContact.ID LIMIT 1];
                    if (contactPermissions != NULL && contactPermissions.Size() >0){
                        foundContact.RecordTypeId = mapContactRecordTypeName_Id.get('External_Contact');
                    }else{
                        foundContact.RecordTypeId = mapContactRecordTypeName_Id.get('CPG_Contact');
                    }
                } else {
                    if (foundContact.RecordTypeId == mapContactRecordTypeName_Id.get('External_Contact') && foundContact.RIO_Contact__c && isFA) {
                        foundContact.RIO_Override__c = true;
                    }
                    if (isFA){
                        foundContact.RecordTypeId = mapContactRecordTypeName_Id.get('FA_Contact');
                    }
                }
            }
            //CPG Contact, automatically update these fields
            if(!foundContact.RIO_Contact__c)
            {
                if(foundContact.FirstName != requestBody.First_MI)
                    foundContact.FirstName = requestBody.First_MI;
                if(foundContact.LastName != requestBody.Last_Name)
                    foundContact.LastName = requestBody.Last_Name;
                if(foundContact.Portal_Email__c != parsedEmail)
                    foundContact.Portal_Email__c = parsedEmail;
                if(foundContact.Email != parsedEmail)
                    foundContact.Email = parsedEmail;
                //if (foundContact.CT_PE__Email_2__c != parsedEmail2) //PLUS-693
                //    foundContact.CT_PE__Email_2__c = parsedEmail2;
                if (foundContact.CT_PE__Email_3__c != parsedEmail)
                    foundContact.CT_PE__Email_3__c = parsedEmail;
                //if (foundContact.CT_PE__Email_4__c != parsedEmail4) //PLUS-693
                //    foundContact.CT_PE__Email_4__c = parsedEmail4;
                //if (foundContact.Has_Hard_Bounced_3__c != requestBody.hardBounce3)
                //    foundContact.Has_Hard_Bounced_3__c = requestBody.hardBounce3;
            }

            //Need to Create Change Object
            else
            {
                Contact_Change_Request__c approvalRequest = new Contact_Change_Request__c();

                approvalRequest.Contact__c = foundContact.Id;
                approvalRequest.RequestorID__c = requestBody.RequestorID;

                //Set Request Type to approval and N/A for deletion
                approvalRequest.RequestType__c = 'Approval';
                approvalRequest.ApprovalDelete__c = 'N/A';

                User foundUser = GetRequestor(requestBody.RequestorID);
                if(foundUser != null)
                {
                    approvalRequest.Requestor__c = foundUser.Id;
                }
                else
                {
                    RestContext.response.responseBody = Blob.valueof('No Requested User found for Requestor ID: '+requestBody.RequestorID);
                    RestContext.response.statusCode = 500;
                    return;
                }

                approvalRequest.PreviousEmail__c = foundContact.Portal_Email__c;
                approvalRequest.PreviousFirstName__c = foundContact.FirstName;
                approvalRequest.PreviousLastName__c = foundContact.LastName;
                approvalRequest.NewEmail__c = parsedEmail;
                approvalRequest.NewFirstName__c = requestBody.First_MI;
                approvalRequest.NewLastName__c = requestBody.Last_Name;

                if(foundContact.FirstName == requestBody.First_MI)
                    approvalRequest.ApprovalFirstName__c = 'N/A';
                if(foundContact.LastName == requestBody.Last_Name)
                    approvalRequest.ApprovalLastName__c = 'N/A';
                if(foundContact.Portal_Email__c == parsedEmail)
                    approvalRequest.ApprovalEmail__c = 'N/A';

                insert approvalRequest;
            }

            system.debug(foundContact);
            update foundContact;

            createRelationships(requestBody.companies, foundContact);

            ResponseBody res = new ResponseBody();
            res.cPGContactId =  foundContact.CPGContactID__c;
            res.salesforceId = foundContact.Contact_Id__c;

            RestContext.response.responseBody = Blob.valueof(JSON.serialize(res));

        }
        else
        {
            Contact newContact = new Contact();
            newContact.MailingStreet = concatAddress;
            newContact.MobilePhone = requestBody.CellPhone;
            newContact.MailingCity = requestBody.City;
            //Record Type is "CPG Contact"
            newContact.MailingCountry = requestBody.CountryCode;
            newContact.CPGContactId__c = requestBody.CPGContactID;
            newContact.Deleted__c = requestBody.Deleted;
            newContact.Department = requestBody.Department;
            newContact.Fax = requestBody.Fax;
            newContact.FirstName = requestBody.First_MI;
            newContact.LastName = requestBody.Last_Name;
            newContact.CT_PE__Middle_Name__c = requestBody.MiddleName;
            newContact.Salutation = requestBody.Mr_Ms;
            newContact.CT_PE__Nickname__c = requestBody.Nickname;
            newContact.Phone = requestBody.Phone;
            newContact.Suffix__c = requestBody.suffix;
            newContact.CPG_Type__c = requestBody.pwpContactType;
            newContact.Portal_Email__c = parsedEmail;
            newContact.Email = parsedEmail;
            newContact.CT_PE__Email_2__c = parsedEmail2;
            newContact.CT_PE__Email_3__c = parsedEmail3;
            newContact.CT_PE__Email_4__c = parsedEmail4;
            //newContact.Has_Hard_Bounced_3__c = requestBody.hardBounce3;


            if (rmContact != null)
                newContact.Generalist_RM__c = rmContact.Id;

            if (requestBody.companies != null) {
                if(!AssignOtherCompanyInfo(requestBody.companies, newContact, isFA))
                {
                    RestContext.response.statusCode = 500;
                    RestContext.response.responseBody = Blob.valueof('Company assignment failed.');
                    return;
                }
            }

            Boolean isCPG = true;
            if (requestBody.companies != null && !requestBody.companies.isEmpty()) {
                for (PostRequestCompany companyInfo : requestBody.companies) {
                    if (companyInfo.isPrimary != null && companyInfo.isPrimary.equalsIgnoreCase('1') && isFA) {
                        isCPG = false;
                    }
                }
            }

            if (isCPG || requestBody.pwpContactType == 'Home Office') {
                newContact.RecordTypeId = mapContactRecordTypeName_Id.get('CPG_Contact');
            } else {
                newContact.RecordTypeId = mapContactRecordTypeName_Id.get('FA_Contact');
            }

            newContact.MailingState = requestBody.State;
            newContact.Title = requestBody.Title;
            newContact.MailingPostalCode = requestBody.ZIP;

            Database.DMLOptions insertDML = new Database.DMLOptions();
            insertDML.DuplicateRuleHeader.AllowSave = true;
            Database.SaveResult sr = Database.insert(newContact, insertDML);
            if (sr.isSuccess()) {
                System.debug('Successfully created contact.');
            } else {
                for (Database.Error err : sr.getErrors()) {
                    throw new DmlException(err.getMessage());
                }
            }
            system.debug(sr.getErrors());
            system.debug(sr.getId());

            createRelationships(requestBody.companies, newContact);

            List<Contact> responseContact = [SELECT CPGContactId__c, Contact_Id__c FROM Contact WHERE CPGContactId__c =:requestBody.cPGContactID];
            ResponseBody res = new ResponseBody();
            if(responseContact != null && !responseContact.isEmpty())
            {
                Contact foundContact = responseContact[0];
                res.cPGContactId =  foundContact.CPGContactId__c;
                res.salesforceId = foundContact.Contact_Id__c;
            }
            RestContext.response.responseBody = Blob.valueof(JSON.serialize(res));
        }
    }

    public class DeleteRequestBody
    {
        public string reason;
        public string requestorID;
        public string action;
    }

    @HttpDelete
    global static void DeleteChangeRequest()
    {
        populateRecordTypeMap();
        RestRequest request = RestContext.request;
        String cpgID = request.requestURI.substring(
                request.requestURI.lastIndexOf('/')+1);

        DeleteRequestBody requestBody = (DeleteRequestBody)JSON.deserializeStrict(request.requestBody.toString(),DeleteRequestBody.class);

        if(!String.isBlank(cpgID))
        {
            //Find Contact to Delete
            List<Contact> foundContacts = [SELECT Id, Archived__c, Deleted__c, Contact_Id__c, CPGContactID__c, RecordType.Name
            FROM Contact
            WHERE CPGContactID__c = : decimal.valueOf(cpgID)];

            if(foundContacts.isEmpty())
            {
                RestContext.response.responseBody = Blob.valueof('No Salesforce Contact found for RIO ID: '+ cpgID);
                RestContext.response.statusCode = 500;
                return;
            }
            else
            {
                Contact foundContact = foundContacts[0];
                switch on requestBody.action
                {
                    when 'delete'
                    {
                        //Approval Queue for RIO Contact
                        if(foundContact.RecordTypeId == mapContactRecordTypeName_Id.get('External_Contact'))
                        {
                            Contact_Change_Request__c deleteRequest = new Contact_Change_Request__c();
                            //Find Requestor
                            User foundUser = GetRequestor(requestBody.RequestorID);
                            if(foundUser != null)
                            {
                                deleteRequest.Requestor__c = foundUser.Id;
                                deleteRequest.RequestorID__c = requestBody.RequestorID;
                            }
                            else
                            {
                                RestContext.response.responseBody = Blob.valueof('No Requested User found for Requestor ID: '+requestBody.RequestorID);
                                RestContext.response.statusCode = 500;
                                return;
                            }
                            deleteRequest.ApprovalFirstName__c = 'N/A';
                            deleteRequest.ApprovalLastName__c = 'N/A';
                            deleteRequest.ApprovalEmail__c = 'N/A';
                            deleteRequest.RequestType__c = 'Delete';
                            deleteRequest.Contact__c = foundContact.Id;
                            deleteRequest.Deletion_Reason__c = requestBody.Reason;

                            insert deleteRequest;
                        }

                        //Automatic update for CPG Contact
                        else
                        {
                            delete foundContact;
                        }
                    }

                    when 'archive'
                    {
                        //Should only be evaluated for CPG Contacts
                        if(foundContact.RecordTypeId == mapContactRecordTypeName_Id.get('CPG_Contact') || foundContact.RecordTypeId == mapContactRecordTypeName_Id.get('FA_Contact'))
                        {
                            foundContact.Archived__c = true;
                            update foundContact;
                        }
                    }
                    when 'unarchive'
                    {
                        //Should only be evaluated for CPG Contacts
                        if(foundContact.RecordTypeId == mapContactRecordTypeName_Id.get('CPG_Contact') || foundContact.RecordTypeId == mapContactRecordTypeName_Id.get('FA_Contact'))
                        {
                            foundContact.Archived__c = false;
                            update foundContact;
                        }
                    }
                }
                ResponseBody res = new ResponseBody();
                res.cPGContactId =  foundContact.CPGContactID__c;
                res.salesforceId = foundContact.Contact_Id__c;
                RestContext.response.responseBody = Blob.valueof(JSON.serialize(res));
            }

        }
    }

    public class PutRequestBody
    {
        public string salesforceID;
        public string cPGContactID;
    }
    /*
@HttpPut
global static void ReviveContact()
{
RestRequest request = RestContext.request;
String rioID = request.requestURI.substring(
request.requestURI.lastIndexOf('/')+1);        

if(!String.isBlank(rioID))
{
List<Contact> foundContacts = [SELECT Id, Archived__c, RecordType.Name, Contact_Id__c,CPGContactID__c
FROM Contact
WHERE Contact_Id__c =: rioID];
if(foundContacts.isEmpty())
{
RestContext.response.responseBody = Blob.valueof('No Salesforce Contact found for RIO ID: '+rioID);
RestContext.response.statusCode = 500;
return;
}
else
{
Contact foundContact = foundContacts[0];
if(foundContact.RecordTypeId == CPGRecordTypeID)
{
foundContact.Archived__c = false;
update foundContact;

ResponseBody res = new ResponseBody();
res.cPGContactId =  foundContact.CPGContactID__c;
res.salesforceId = foundContact.Contact_Id__c;
RestContext.response.responseBody = Blob.valueof(JSON.serialize(res));
}
else
{
RestContext.response.responseBody = Blob.valueof('Cannot revive "External Contact" with RIO ID: '+rioID);
RestContext.response.statusCode = 500;
return;
}
}            
}
}*/

    public class PatchRequestBody
    {
        public string salesforceID;
        public string cPGContactID;


    }

    @HttpPatch
    global static void MapIDs()
    {
        RestRequest request = RestContext.request;
        PatchRequestBody requestBody = (PatchRequestBody)JSON.deserializeStrict(request.requestBody.toString(),PatchRequestBody.class);

        List<Contact> foundCPGContact;
        if(!String.IsEmpty(requestBody.salesforceID))
        {
            foundCPGContact = [SELECT
                    CPGContactID__c,
                    Contact_Id__c
            FROM Contact
            WHERE Contact_Id__c =: requestBody.salesforceID] ;
        }

        if(foundCPGContact != null && !foundCPGContact.isEmpty())
        {
            //Update
            Contact foundContact = foundCPGContact[0];
            foundContact.CPGContactID__c = Decimal.valueOf(requestBody.cPGContactID);

            update foundContact;

            ResponseBody res = new ResponseBody();
            res.cPGContactId =  foundContact.CPGContactID__c;
            res.salesforceId = foundContact.Contact_Id__c;

            RestContext.response.responseBody = Blob.valueof(JSON.serialize(res));
            return;
        }
        else
        {
            RestContext.response.statusCode = 500;
            RestContext.response.responseBody = Blob.valueof('No RIO Contact found for Salesforce ID: ' + requestBody.salesforceID);
            return;
        }
    }

    public static User GetRequestor(string HRDMID)
    {
        List<User> foundUsers = [SELECT Id FROM User WHERE HRDM_Id__c = : HRDMID];
        if(!foundUsers.isEmpty())
            return foundUsers[0];
        return null;
    }

    /*public static boolean AssignCompanyInfo(PostRequestCompany companyInfo, Contact contact, Boolean isFA)
{
populateRecordTypeMap();
//Primary Company ID Lookup           
//If none exists, create the new company
if(companyInfo != null)
{
if(String.isNotBlank(companyInfo.cPGCompanyID))
{
List<Account> foundCompany = [SELECT Id FROM Account WHERE Company_Id__c =: companyInfo.cPGCompanyID];            
if(foundCompany.isEmpty())
{
Account newCompany = new Account();

newCompany.Name = companyInfo.companyName;
newCompany.Company_Id__c = companyInfo.cPGCompanyID;
newCompany.Registered_Country__c = companyInfo.registeredCountry;
newCompany.Website = companyInfo.website;
newCompany.Description = companyInfo.description;

if (companyInfo.isFA == '1') {
newCompany.RecordTypeId = mapAccountRecordTypeName_Id.get('FA');
} else {
newCompany.RecordTypeId = mapAccountRecordTypeName_Id.get('CKA');
isFA = false;
}

//Placeholder for CPG Institution Type
//Placeholder for Client Classification
Database.DMLOptions insertDML = new Database.DMLOptions(); 
insertDML.DuplicateRuleHeader.AllowSave = true; 
Database.SaveResult sr = Database.insert(newCompany, insertDML);

contact.AccountId = newCompany.Id;


// Create Coverage
List<CT_PE__Coverage__c> lstCoveragesToInsert = new List<CT_PE__Coverage__c>();
Map<String, Contact> mapHRDM_Contact = new Map<String, Contact>();
for (Contact c : [select Id, HRDM_Id__c from Contact where HRDM_Id__c in :companyInfo.coverage]) {
mapHRDM_Contact.put(c.HRDM_Id__c, c);
}
for (String sCoverageValue : companyInfo.coverage) {
if (mapHRDM_Contact.get(sCoverageValue) != null) {
CT_PE__Coverage__c newCoverage = new CT_PE__Coverage__c(
CT_PE__Account__c = newCompany.Id,
CT_PE__Employee__c = mapHRDM_Contact.get(sCoverageValue).Id,
RIO_Role__c = 'Relationship Manager'
);
lstCoveragesToInsert.add(newCoverage);
}
}

insert lstCoveragesToInsert;
}
else
contact.AccountId = foundCompany[0].Id;
}
return true;
}
else
{
contact.AccountId = UnknownCKAID();
return true;        
}
}*/

    public static boolean AssignOtherCompanyInfo(List<PostRequestCompany> lstCompanyInfo, Contact contact, Boolean isFA)
    {
        populateRecordTypeMap();
        if (lstCompanyInfo != null) {
            Set<String> setCPGCompanyIds = new Set<String>();
            for (PostRequestCompany companyInfo : lstCompanyInfo) {
                if(String.isNotBlank(companyInfo.cPGCompanyID)) {
                    setCPGCompanyIds.add(companyInfo.cPGCompanyID);
                }
            }

            Map<String, Account> mapCPGCompanyId_FoundAccount = new Map<String, Account>();
            Account dummyCompany;
            for (Account foundCompany : [SELECT Id, Name, Company_Id__c, Registered_Country__c, Website, Description FROM Account WHERE Company_Id__c IN :setCPGCompanyIds or (Name='Unknown Company' AND RecordType.Name = 'CKA')]) {
                if (setCPGCompanyIds.contains(foundCompany.Company_Id__c)) {
                    mapCPGCompanyId_FoundAccount.put(foundCompany.Company_Id__c, foundCompany);
                }
                if (foundCompany.Name.equalsIgnoreCase('Unknown Company')) {
                    dummyCompany = foundCompany;
                }
            }

            if (dummyCompany == null) {
                system.debug('No company named \'Unknown Company\' found.  Please create.');
            }

            List<Account> lstCompaniesToUpsert = new List<Account>();
            List<String> lstCoverageValues = new List<String>();
            Account primaryAccount;
            for (PostRequestCompany companyInfo : lstCompanyInfo) {
                system.debug('companyInfo.cPGCompanyID: ' + companyInfo.cPGCompanyID);
                if (String.isNotBlank(companyInfo.cPGCompanyID)) {
                    Account newCompany = mapCPGCompanyId_FoundAccount.get(companyInfo.cPGCompanyID);
                    if (newCompany == null) {
                        newCompany = new Account();
                    }
                    if (String.isBlank(companyInfo.cPGCompanyID)){
                        newCompany.Name = companyInfo.companyName;
                        newCompany.Company_Id__c = companyInfo.cPGCompanyID;
                        newCompany.Registered_Country__c = companyInfo.registeredCountry;
                        newCompany.Website = companyInfo.website;
                        newCompany.Description = companyInfo.description;
                        newCompany.RecordTypeId = mapAccountRecordTypeName_Id.get('CKA');
                    }
                    system.debug(companyInfo.isPrimary);
                    if (companyInfo.isPrimary != null && companyInfo.isPrimary.equalsIgnoreCase('1')) {
                        primaryAccount = newCompany;
                    }
                    if(String.isBlank(companyInfo.cPGCompanyID)){
                        lstCompaniesToUpsert.add(newCompany);
                    }
                    if (companyInfo.coverage != null) {
                        lstCoverageValues.addAll(companyInfo.coverage);
                    }
                }
            }
            if (lstCompaniesToUpsert.size () > 0) {
                upsert lstCompaniesToUpsert;
            }


            // Create Coverage
            Set<Id> setAccountIds = new Set<Id>();
            Map<String, Id> mapCompanyId_AccountId = new Map<String, Id>();
            for (Account newCompany : lstCompaniesToUpsert) {
                setAccountIds.add(newCompany.Id);
                mapCompanyId_AccountId.put(newCompany.Company_Id__c, newCompany.Id);
            }

            Map<String, Id> mapHRDM_ContactId = new Map<String, Id>();
            for (Contact c : [select Id, HRDM_Id__c from Contact where HRDM_Id__c in :lstCoverageValues]) {
                mapHRDM_ContactId.put(c.HRDM_Id__c, c.Id);
            }


            Map<String, CT_PE__Coverage__c> mapCoverages = new Map<String, CT_PE__Coverage__c>();
            for (CT_PE__Coverage__c coverage : [select Id, CT_PE__Account__c, CT_PE__Employee__c from CT_PE__Coverage__c where CT_PE__Account__c in :mapCompanyId_AccountId.values()]) {
                mapCoverages.put(coverage.CT_PE__Account__c + '|' + coverage.CT_PE__Employee__c, coverage);
            }


            List<CT_PE__Coverage__c> lstCoveragesToUpsert = new List<CT_PE__Coverage__c>();
            for (PostRequestCompany companyInfo : lstCompanyInfo) {
                if (companyInfo.coverage != null) {
                    for (String sCoverageValue : companyInfo.coverage) {
                        if (mapHRDM_ContactId.get(sCoverageValue) != null) {
                            Id newCompanyId = mapCompanyId_AccountId.get(companyInfo.cPGCompanyID);
                            if (newCompanyId != null) {
                                CT_PE__Coverage__c newCoverage = mapCoverages.get(newCompanyId + '|' + mapHRDM_ContactId.get(sCoverageValue));
                                if (newCoverage == null) {
                                    newCoverage = new CT_PE__Coverage__c();
                                }
                                newCoverage.CT_PE__Account__c = newCompanyId;
                                newCoverage.CT_PE__Employee__c = mapHRDM_ContactId.get(sCoverageValue);
                                newCoverage.RIO_Role__c = 'Relationship Manager';
                                newCoverage.Coverage_Role__c = 'Generalist RM';
                                lstCoveragesToUpsert.add(newCoverage);
                            }
                        }
                    }
                }
            }

            system.debug('lstCoveragesToUpsert: ' + lstCoveragesToUpsert);
            if (lstCoveragesToUpsert.size() > 0) {
                upsert lstCoveragesToUpsert;
            }

            Set<String> setGoodCoverages = new Set<String>();
            List<CT_PE__Coverage__c> lstCoveragesToDelete = new List<CT_PE__Coverage__c>();
            for (CT_PE__Coverage__c coverage : lstCoveragesToUpsert) {
                setGoodCoverages.add(coverage.CT_PE__Account__c + '|' + coverage.CT_PE__Employee__c);
            }

            for (String key : mapCoverages.keySet()) {
                if (!setGoodCoverages.contains(key)) {
                    lstCoveragesToDelete.add(mapCoverages.get(key));
                }
            }

            if (lstCoveragesToDelete.size() > 0) {
                delete lstCoveragesToDelete;
            }

            if (primaryAccount != null && primaryAccount.Id != null) {
                contact.AccountId = primaryAccount.Id;
            } else {
                contact.AccountId = dummyCompany.Id;
            }
        } else {
            contact.AccountId = UnknownCKAID();
            return true;
        }
        return true;
    }

    public static void createRelationships(List<PostRequestCompany> lstCompanyInfo, Contact contact) {
        system.debug('contact: ' + contact);
        if (lstCompanyInfo != null) {
            Set<String> setCPGCompanyIds = new Set<String>();
            Set<Id> setAccountIds = new Set<Id>();
            for (PostRequestCompany companyInfo : lstCompanyInfo) {
                if(String.isNotBlank(companyInfo.cPGCompanyID)) {
                    setCPGCompanyIds.add(companyInfo.cPGCompanyID);
                }
            }

            Map<String, Account> mapCPGCompanyId_FoundAccount = new Map<String, Account>();
            for (Account foundCompany : [SELECT Id, Name, Company_Id__c, Registered_Country__c, Website, Description FROM Account WHERE Company_Id__c IN :setCPGCompanyIds]) {
                mapCPGCompanyId_FoundAccount.put(foundCompany.Company_Id__c, foundCompany);
                setAccountIds.add(foundCompany.Id);
            }

            Map<String, CT_PE__Relationship__c> mapOldRelationships = new Map<String, CT_PE__Relationship__c>();
            Set<String> setNewRelationships = new Set<String>();
            List<CT_PE__Relationship__c> lstFoundRelationships = [SELECT Id, CT_PE__Contact__c, CT_PE__Related_Account__c, CT_PE__Role_Contact__c FROM CT_PE__Relationship__c WHERE CT_PE__Contact__c = :contact.Id];
            for (CT_PE__Relationship__c foundRelationship : lstFoundRelationships) {
                mapOldRelationships.put(contact.Id + '|' + foundRelationship.CT_PE__Related_Account__c, foundRelationship);
            }

            List<CT_PE__Relationship__c> lstNewRelationshipsToUpsert = new List<CT_PE__Relationship__c>();
            for (PostRequestCompany companyInfo : lstCompanyInfo) {
                if (String.isNotBlank(companyInfo.cPGCompanyID)) {
                    system.debug('setCreatedRelationships: ' + setNewRelationships);

                    if (mapCPGCompanyId_FoundAccount.get(companyInfo.cPGCompanyID) != null) {
                        if (setNewRelationships.add(contact.Id + '|' + mapCPGCompanyId_FoundAccount.get(companyInfo.cPGCompanyID).Id) &&
                                !mapOldRelationships.containsKey(contact.Id + '|' + mapCPGCompanyId_FoundAccount.get(companyInfo.cPGCompanyID).Id)) {
                            CT_PE__Relationship__c newRelationship = new CT_PE__Relationship__c(
                                    RecordTypeId = mapRelationshipRecordTypeName_Id.get('Account_to_Contact_Relationship'),
                                    CT_PE__Contact__c = contact.Id,
                                    CT_PE__Related_Account__c = mapCPGCompanyId_FoundAccount.get(companyInfo.cPGCompanyID).Id,
                                    CT_PE__Role_Contact__c = companyInfo.isPrimary=='1'?'Primary':'Secondary'
                            );
                            lstNewRelationshipsToUpsert.add(newRelationship);
                        } else if (mapOldRelationships.containsKey(contact.Id + '|' + mapCPGCompanyId_FoundAccount.get(companyInfo.cPGCompanyID).Id)) {
                            CT_PE__Relationship__c updatedRelationship = mapOldRelationships.get(contact.Id + '|' + mapCPGCompanyId_FoundAccount.get(companyInfo.cPGCompanyID).Id);
                            if (companyInfo.isPrimary=='1' && updatedRelationship.CT_PE__Role_Contact__c != 'Primary') {
                                updatedRelationship.CT_PE__Role_Contact__c = 'Primary';
                                lstNewRelationshipsToUpsert.add(updatedRelationship);
                            } else if (companyInfo.isPrimary!='1' && updatedRelationship.CT_PE__Role_Contact__c != 'Secondary') {
                                updatedRelationship.CT_PE__Role_Contact__c = 'Secondary';
                                lstNewRelationshipsToUpsert.add(updatedRelationship);
                            }
                        }
                    }
                }
            }

            if (lstNewRelationshipsToUpsert.size() > 0) {
                system.debug('lstNewRelationshipsToUpsert: ' + lstNewRelationshipsToUpsert);
                upsert lstNewRelationshipsToUpsert;
            }

            List<CT_PE__Relationship__c> lstRelationshipsToDelete = new List<CT_PE__Relationship__c>();
            system.debug('lstFoundRelationships: ' + lstFoundRelationships);
            system.debug('setNewRelationships: ' + setNewRelationships);
            for (CT_PE__Relationship__c foundRelationship : lstFoundRelationships) {
                if (!setNewRelationships.contains(contact.Id + '|' + foundRelationship.CT_PE__Related_Account__c)) {
                    lstRelationshipsToDelete.add(foundRelationship);
                }
            }

            system.debug('lstRelationshipsToDelete: ' + lstRelationshipsToDelete);
            if (lstRelationshipsToDelete.size() > 0) {
                delete lstRelationshipsToDelete;
            }
        }
    }

    public static string parseEmail(String email) {

        if(String.isEmpty(email))
            return null;

        String emailRegex = '^[a-zA-Z0-9._|\\\\%#~`\'=?&/$^*!}{+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$'; // source: http://www.regular-expressions.info/email.html
        Pattern MyPattern = Pattern.compile(emailRegex);
        Matcher MyMatcher = MyPattern.matcher(email);

        if (!MyMatcher.matches())
            return '';
        return email;
    }

    private static void populateRecordTypeMap() {
        if (mapAccountRecordTypeName_Id == null || mapContactRecordTypeName_Id == null) {
            mapAccountRecordTypeName_Id = new Map<String, Id>();
            mapContactRecordTypeName_Id = new Map<String, Id>();
            mapRelationshipRecordTypeName_Id = new Map<String, Id>();

            for (RecordType rt :  [SELECT Id, DeveloperName, SObjectType FROM RecordType WHERE SObjectType = 'Contact' or SobjectType = 'Account' or SObjectType = 'CT_PE__Relationship__c']) {
                if (rt.SObjectType == 'Contact') {
                    mapContactRecordTypeName_Id.put(rt.DeveloperName, rt.Id);
                } else if (rt.SObjectType == 'Account') {
                    mapAccountRecordTypeName_Id.put(rt.DeveloperName, rt.Id);
                } else if (rt.SObjectType == 'CT_PE__Relationship__c') {
                    mapRelationshipRecordTypeName_Id.put(rt.DeveloperName, rt.Id);
                }
            }
        }
    }
}