/*****************************************************************************************************
* Class Name        : TEST_ImpactedContactList
* Description       : This is a ImpactedContactList class.
* Author            : Hymavathi Pogili
* Created Date      : 02/13/2023
* User Story        : FECS-5781
* Change History    :
* DATE(MM-DD-YYYY)      NAME                DESCRIPTION
* 
*******************************************************************************************************/
@isTest(SeeAllData=true)
public class TEST_ImpactedContactList {
    
    public static testMethod void myGreatTest() {
        id recId;
        Impacted_Contacts__c Icon = new Impacted_Contacts__c (Name = 'TestingRecord12345', Contact_ID__c = '0031H00001tareiQAA');
        insert Icon;
        recId = Icon.Contact_ID__c;
        ImpactedContactList.getImpactedContactList(recId);
        ImpactedContactList.getRelatedConChangeReq(recId);
    }

}