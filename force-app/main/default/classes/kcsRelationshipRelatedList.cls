/**
 * @description     This apex class handles KKR Relationship data to display in related list.
 * @author          Ness Digital Engineering.
 * @CreatedDate     April 10, 2025
 * @UserStory       KS1-3612 
 */
public with sharing class kcsRelationshipRelatedList {
    
    /**
	* @description To retrive the KKR Relationship records	
	* @param sobjectId 
	*/
    @AuraEnabled
    public static list<KKR_Relationship__c> getRelationshipRecords(String sobjectId){
        Id contactRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Mailing_Only_Contact').getRecordTypeId();
		String whereClause = sobjectId.startsWith('001') 
    							? ' WHERE KCS_Company__c = :sobjectId AND KCS_Client_Contact__r.RecordTypeId != :contactRecordTypeId' 
    							: ' WHERE KCS_Client_Contact__c = :sobjectId';
 		String query = 'SELECT Id,Name,KCS_Company__c,KCS_Company__r.Name,KCS_Client_Contact__c,KCS_Client_Contact__r.RecordTypeId,KCS_Client_Contact__r.Name,KKR_Contact__c,KKR_Contact__r.Name,KCS_Relationship_Type__c,KCS_Title__c,KCS_Notes__c from KKR_Relationship__c' + whereClause + ' WITH SECURITY_ENFORCED';
		return Database.query(query);
    }
    
}