@RestResource(urlMapping='/perseusContactUpdate/*')
global with sharing class RIO_PerseusContactUpdateAPI {
    private static Map<String, Id> mapAccountRecordTypeName_Id;
    private static Map<String, Id> mapContactRecordTypeName_Id;
    private static Map<String, Id> mapRelationshipRecordTypeName_Id;
    public class PostRequestBody
    {
        public string secondaryPhone;     
    }

    public class ResponseBody
    {
        public string salesforceId;
    }

    @HttpPost
    global static void CreateUpdateChangeRequest()
    {
        RestRequest request = RestContext.request;
        
        String rioID = request.requestURI.substring(
            request.requestURI.lastIndexOf('/')+1);
        	System.debug('rioID=====>'+rioID);
            if(!String.isnotblank(rioID )){
                RestContext.response.responseBody = Blob.valueof('RIO Contact ID is Mandatory');
                RestContext.response.statusCode = 500;
                return;
            }
            system.debug('request: ' + request.requestBody.toString());
            PostRequestBody requestBody = (PostRequestBody)JSON.deserialize(request.requestBody.toString(),PostRequestBody.class);
            if(!String.isnotblank(requestBody.secondaryPhone)){
             RestContext.response.responseBody = Blob.valueof('Request SecondaryPhone Number is empty');
                RestContext.response.statusCode = 500;
                return;
            
            }
         List<Contact> foundContacts =  [SELECT id,Contact_Id__c,
                MobilePhone
                 FROM Contact WHERE Contact_Id__c = : rioID
                                LIMIT 1];
          

        if(foundContacts.isEmpty())
        {
            RestContext.response.responseBody = Blob.valueof('No Salesforce Contact found for RIO Contact ID: '+rioID);
            RestContext.response.statusCode = 500;
            return;
        }

        else
        {
            Contact foundContact = foundContacts[0];
            if(String.isnotblank(requestBody.secondaryPhone)){
                foundContact.MobilePhone=requestBody.secondaryPhone;
            }
            update foundContact;
            ResponseBody res = new ResponseBody();
          //  res.cPGContactId =  foundContact.CPGContactID__c;
            res.salesforceId = foundContact.Contact_Id__c;

            RestContext.response.responseBody = Blob.valueof(JSON.serialize(res));

        }
        
    }
}