@isTest
public class TEST_BatchApex_DealSurvey_SendEmail_Job {
    static testmethod void validatePortfolioSurvey(){
        Id conId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('External_Contact').getRecordTypeId();
        system.debug('System.Label.Survey_Status_Email_Recipients: ' + System.Label.Survey_Status_Email_Recipients);
        String targetEmail = CT_UI.Common_Type.convertDelimitedStringToTrimmedList(System.Label.Survey_Status_Email_Recipients, ';')[0];
        Contact testContact = new Contact(FirstName = 'test', LastName = 'Contact', RecordTypeId = conId, CT_PE__Employee_User__c = UserInfo.getUserId(), Email=targetEmail, Disable_Sandbox_Email_Override__c=true);
        insert testContact;
        Id crtId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Company').getRecordTypeId();
        Account testAccount = new Account(Name = 'test Account', RecordTypeId = crtId);
        insert testAccount;
        KKR_Office__c office = new KKR_Office__c(Name = 'London', Office_Region__c = 'EMEA', Office_Code__c = '10');
        insert office;
        Id rtId = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByDeveloperName().get('Europe').getRecordTypeId();
        CT_PE__Project__c dealNew = new CT_PE__Project__c(

                Deal_Stage__c = 'Portfolio', LTM_Cash_Flow_Low__c = 100, TLo__c = 100,
                EqLo__c = 100, Klo__c = 100, CT_PE__TEV__c = 100,
                CT_PE__EBITDA__c = 100, CT_PE__Revenue__c = 100, Regenerate_Entitlements__c = true,
                RecordTypeId = rtId, CT_PE__Account__c = testAccount.Id,
                Industry_Team__c = 'Healthcare', Primary_Office__c = office.Id,
                CT_PE__Sector__c = 'Other', Survey_Status__c='Pending'
        );
        insert dealNew;

        Deal_Hour_History__c dealHourHistory = new Deal_Hour_History__c(Deal__c=dealNew.Id, Total_Hours__c=50, Date__c=System.today());
        insert dealHourHistory;

        Test.startTest();
        BatchApex_Deal_Survey_Send_Email_Job c = new BatchApex_Deal_Survey_Send_Email_Job();
        Database.executeBatch(c);
        Test.stopTest();

        List <CT_PE__Project__c> sentSurvey = [SELECT id FROM CT_PE__Project__c WHERE RecordType.Name = 'Europe' AND Deal_Stage__c = 'Portfolio' AND Survey_Status__c = 'Sent'];
        System.debug('Deal List Size, Survey Modified Size == '+ sentSurvey.size());
        System.assertEquals(1, sentSurvey.size());
    }
}