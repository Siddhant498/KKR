public with sharing class InteractionMeetingNoteHelper {
    @AuraEnabled
    public static CT_PE_Activity_Note_c__x queryRecords(Id recordId){
        System.debug('Record Id: '+ recordId);
        CT_PE_Activity_Note_c__x record;
        try {
            List<sObject> records = ExternalObjectQuery.records([SELECT Id, Author_Name_c__c, Author_Email__c,Note__c,CT_PE_Plaintext_c__c,CT_PE_Original_Email_Body_c__c,CT_PE_Activity_c__c,CT_PE_Activity_c__r.Id,CT_PE_Activity_c__r.Name__c,Created_By__c,CreatedDate__c,Last_Modified_By__c,LastModifiedDate__c 
            FROM CT_PE_Activity_Note_c__x 
            WHERE Id=:recordId]);
            record = (CT_PE_Activity_Note_c__x)records[0];
            return record;
        } catch (Exception e) {
            System.debug('Error occured: '+ e.getMessage() + ' ' + e.getCause() + ' ' + e.getLineNumber());
            throw new AuraHandledException(e.getMessage() + ' ' + e.getCause() + ' ' + e.getLineNumber());
        }
    }
}