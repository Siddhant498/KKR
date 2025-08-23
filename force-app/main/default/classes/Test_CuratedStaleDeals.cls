@isTest(SeeAllData=TRUE)
public class Test_CuratedStaleDeals {
    static testMethod void test() {
		/**
        Profile Profile1 = [SELECT Id FROM Profile WHERE Name = 'System Administrator'];

        Account testAccount = new Account(
            Name = 'test Account', RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Company').getRecordTypeId()
        );
        insert testAccount;

        List<Contact> contactList = new List<Contact>();
        Contact extestContact = new Contact(
            RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId(),
            Current_Employee__c = true, AccountId = testAccount.Id, Status_Workday__c = 'Terminated', 
            FirstName='InactiveFN', LastName='InactiveLN', Email='inactivetestUser@test.kkr.com'
        );
        contactList.add(extestContact);
        Contact testContact = new Contact(
            RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId(),
            Current_Employee__c = true, AccountId = testAccount.Id, Status_Workday__c = 'Active', 
            FirstName='TestFN', LastName='TestLN', Email='testUser@test.kkr.com'
        );
        contactList.add(testContact);
        insert contactList;

        Id rtId = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Private Equity').getRecordTypeId();
        List<CT_PE__Project__c> dealList = new List<CT_PE__Project__c>();
        dealList.add(new CT_PE__Project__c(
                Name = 'Test Deal 1', CT_PE__Status__c = 'Portfolio', BU__c = 'AMPE',
                CS__c = 'Include', CT_PE__Description__c = 'Test Description', LTM_Cash_Flow_Low__c = 100,
                TLo__c = 100, EqLo__c = 100, Deal_Size_Low__c = 100, Klo__c = 100, CT_PE__TEV__c = 100,
                CT_PE__EBITDA__c = 100, CT_PE__Revenue__c = 100, Weekly_Update_Date__c = Date.today().addDays(-40),
                RecordTypeId = rtId, CT_PE__Account__c = testAccount.Id, DC__c = extestContact.Id,
                Industry_Team__c = 'Healthcare', CT_PE__Sector__c='Auto'
        ));
        dealList.add(new CT_PE__Project__c(
                Name = 'Test Deal 2', CT_PE__Status__c = 'Portfolio', BU__c = 'AMPE',
                CS__c = 'Include', CT_PE__Description__c = 'Test Description', LTM_Cash_Flow_Low__c = 100,
                TLo__c = 100, EqLo__c = 100, Deal_Size_Low__c = 100, Klo__c = 100, CT_PE__TEV__c = 100,
                CT_PE__EBITDA__c = 100, CT_PE__Revenue__c = 100, Weekly_Update_Date__c = Date.today().addDays(-40),
                RecordTypeId = rtId, CT_PE__Account__c = testAccount.Id, DC__c = testContact.Id,
                Industry_Team__c = 'Healthcare', CT_PE__Sector__c='Auto'
        ));
        insert dealList;

        Link__c testlink = new Link__c();
        testlink.Name='Curated_Stale_Deals_Report';
        testlink.URL__c = '/apex/APXTConga4__Conga_Composer?SolMgr=1&serverUrl={!API.Partner_Server_URL_370}&Id=a1L1H000004Bll9UAC&QueryId=[CSD]a1F1H000006xrO5UAI%3Fpv0%3DPLACEHOLDER&CongaEmailTemplateId=a1E1H00000Cz6jsUAB';
        insert testlink;

        REST_CuratedStaleDeals csd = new REST_CuratedStaleDeals();
        SchedulableContext sc;
        csd.execute(sc);
        system.assertNotEquals(testContact, null);
        **/
        
        //test job
        Test.startTest();
        String CRON_EXP = '0 0 0 3 9 ? 2022';
        String jobId = System.schedule('REST_CuratedStaleDeals', CRON_EXP, new REST_CuratedStaleDeals());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP,ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        System.assertEquals('2022-09-03 00:00:00', String.valueOf(ct.NextFireTime));
        
        //force run class
        REST_CuratedStaleDeals.sendEmailifNecessary();
        Test.stopTest();
    }
}