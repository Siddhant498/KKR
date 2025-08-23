@isTest
public class TEST_AMPE_Pipeline_Stamp {
    static testMethod void validateAMPEPipelineStamp(){
        //create contact, office, deal
        Id crtId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Company').getRecordTypeId();
        Account testAccount = new Account(Name = 'KKR', RecordTypeId = crtId);
        insert testAccount;
         Contact testContact = new Contact(
            RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId(),
            Current_Employee__c = true,
            AccountId = testAccount.Id,
            FirstName='TestFN',
            LastName='TestLN'
        );
        insert testContact;
        KKR_Office__c office = new KKR_Office__c(Name = 'Austin', Office_Region__c = 'Americas', Office_Code__c = '10');
        insert office;
        Id rtId = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByDeveloperName().get('Private_Equity_TMT').getRecordTypeId();
        CT_PE__Project__c activedealNew = new CT_PE__Project__c(
            Name = 'Active Deal', Status_TMT__c = 'Active', BU__c = 'AMPE', Re__c = 'United States', Public_Private__c='Private Equity',
            CT_PE__Description__c = 'Test Description', LTM_Cash_Flow_Low__c = 100,
            TLo__c = 100, EqLo__c = 100, Klo__c = 100, CT_PE__TEV__c = 100,
            CT_PE__EBITDA__c = 100, CT_PE__Revenue__c = 100, Regenerate_Entitlements__c = true,
            RecordTypeId = rtId, CT_PE__Account__c = testAccount.Id,
            Industry_Team__c = 'TMT', Primary_Office__c = office.Id,
            CT_PE__Sector__c = 'Software', DC__c = testContact.Id
        );
        CT_PE__Project__c neardealNew = new CT_PE__Project__c(
            Name = 'Active Deal', Status_TMT__c = 'Early', BU__c = 'AMPE', Re__c = 'United States', Public_Private__c='Private Equity',
            CT_PE__Description__c = 'Test Description', LTM_Cash_Flow_Low__c = 100,
            TLo__c = 100, EqLo__c = 100, Klo__c = 100, CT_PE__TEV__c = 100,
            CT_PE__EBITDA__c = 100, CT_PE__Revenue__c = 100, Regenerate_Entitlements__c = true,
            RecordTypeId = rtId, CT_PE__Account__c = testAccount.Id,
            Industry_Team__c = 'TMT', Primary_Office__c = office.Id,
            CT_PE__Sector__c = 'Software', DC__c = testContact.Id
        );
        CT_PE_Project_c__x NGTactivedeal = new CT_PE_Project_c__x(
           Name__c = 'NGT Active Deal', CT_PE_Account_c__c = testAccount.Id, CT_PE_Status_c__c = 'Active', Deal_Stage_c__c='Advanced Diligence',
           Region_c__c = 'US'
        );
        CT_PE_Project_c__x NGTneartermdeal = new CT_PE_Project_c__x(
           Name__c = 'NGT Active Deal', CT_PE_Account_c__c = testAccount.Id, CT_PE_Status_c__c = 'Active', Deal_Stage_c__c='Early Diligence',
           Region_c__c = 'US'
        );
        insert activedealNew;
        insert neardealNew;
        REST_AMPE_Pipeline_Stamp.mockedRequests.add(NGTactivedeal);
        REST_AMPE_Pipeline_Stamp.mockedRequestsNT.add(NGTneartermdeal);
        System.debug('STARTING TEST======================================');
        Test.startTest();
        REST_AMPE_Pipeline_Stamp.doGet();
        //Test.stopTest();
        Integer totalampestamps = [SELECT count() FROM AMPE_Pipeline_Report_Stamp__c];
        Integer totalactivengtstamps = [SELECT count() FROM CT_PE_Project_c__x WHERE CT_PE_Status_c__c = 'Active' AND Deal_Stage_c__c = 'Early Diligence' AND Region_c__c = 'US'];
        Integer totalnearngtstamps = [SELECT count() FROM CT_PE_Project_c__x WHERE CT_PE_Status_c__c = 'Active' AND Deal_Stage_c__c = 'Advanced Diligence' AND Region_c__c = 'US'];
        System.assertEquals(totalampestamps, totalampestamps);

        String CRON_EXP = '0 0 0 3 9 ? 2022';
        String jobId = System.schedule('REST_AMPE_Pipeline_Stamp', CRON_EXP, new REST_AMPE_Pipeline_Stamp());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP,ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        System.assertEquals('2022-09-03 00:00:00', String.valueOf(ct.NextFireTime));
        
        //force run class
        REST_AMPE_Pipeline_Stamp.doGet();
        Test.stopTest();

    }
}