/*****************************************************************************************************
* Class Name		: ImpactedContactList
* Description   	: This is a ImpactedContactList class.
* Author        	: Hymavathi Pogili
* Created Date  	: 02/13/2023
* User Story    	: FECS-5781
* Change History 	:
* DATE(MM-DD-YYYY)   	NAME                DESCRIPTION
* 
*******************************************************************************************************/
public with sharing class ImpactedContactList {
	@AuraEnabled(cacheable=true)  
	public static boolean getImpactedContactList(id recId ) {

    String currUserProId = String.valueOf(UserInfo.getProfileId());
    List<String> kcsProfiles = (System.Label.KCS_Profile_Ids).split(',');
    List<Impacted_Contacts__c> cusList = [SELECT Id, Name,Contact_ID__c from Impacted_Contacts__c where Contact_ID__c =:recId];
        Boolean Value=false;
        if(!cusList.isEmpty() && !kcsProfiles.contains(currUserProId)){
        	Value=true;  
        }            
        return Value;
	}

    @AuraEnabled(cacheable=true)  
    public static boolean getRelatedConChangeReq(Id recId ) {

    String currUserProId = String.valueOf(UserInfo.getProfileId());
    List<String> kcsProfiles = (System.Label.KCS_Profile_Ids).split(',');
    

    List<Contact_Change_Request__c> ccrList = [SELECT Id, Status__c, Contact__c, RequestType__c
                                                FROM Contact_Change_Request__c 
                                                WHERE Contact__c =:recId AND RequestType__c = 'Archive'
                                                AND Contact__r.RecordType.Name = 'External Contact' 
                                                AND Contact__r.RIO_Contact__c = true
                                                AND Status__c = 'Pending' limit 1];
        if(!ccrList.isEmpty() && kcsProfiles.contains(currUserProId)){
            return true;  
        } 
        else {
            return false;
        }

     }
}