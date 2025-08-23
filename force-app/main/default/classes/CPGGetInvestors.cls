@RestResource(urlMapping='/CPGInvestors/*')
global with sharing class CPGGetInvestors
{
    public class GetResponse
    {        
        public Set<string> investorIds; 
        public string lastPermId;
    }
    @HttpGet
    global static void getInvestorsByContactId()
    {
        RestRequest req = RestContext.request;
        String contactId = req.params.get('id');
        String lastPermId = req.params.get('perm');
        List<Contact> foundContacts = [SELECT
                                Contact_Id__c,
								Id
                                FROM Contact
                                WHERE Contact_Id__c = : contactId
                                LIMIT 1];
        
        if(foundContacts.isEmpty() || string.IsEmpty(contactId))
        {
            RestContext.response.responseBody = Blob.valueof('No Salesforce Contact found for RIO ID: '+contactId);
            RestContext.response.statusCode = 500;
            return;
        }       
        else
        {
            Contact foundContact = foundContacts[0];    
            
            List<CT_PE__Permission__c> permissions = [SELECT Id,
                           CT_PE_Fund_Vehicle__r.Appian_Id__c,
                           CT_PE__Permission_Type__r.Migration_Id__c,
                           CT_PE__Account_Vehicle__r.IRIS_ID__c,
                           CT_PE_Fund_Vehicle__r.PCMS_Id__c
                           FROM CT_PE__Permission__c 
                           WHERE  CT_PE__Contact__r.Contact_Id__c = :foundContact.Contact_Id__c AND
                           CT_PE__Status__c = 'Active' and Id > :lastPermId
                           ORDER BY Id ASC
                           LIMIT 49999];
         	
            //Convert List of Objects to strings
            //Set used to store unique values (substitue for SELECT DISTINCT)
            Set<string> strInvestorIds = new Set<string>();    
            string newLastPerm = null;
            for(CT_PE__Permission__c permission: permissions)
            {
                strInvestorIds.add(string.valueOf(permission.CT_PE__Account_Vehicle__r.IRIS_ID__c));
                newLastPerm = permission.Id;
            }
            
            if(permissions.size() < 49999)
                newLastPerm = null;
            
            GetResponse myResult = new GetResponse();
            myResult.investorIds = strInvestorIds;
            myResult.lastPermId = newLastPerm;
            RestContext.response.responseBody = Blob.valueOf(JSON.serialize(myResult));
    	}        
    }
}