@isTest(seeAllData = false)
public class TEST_BatchApex_WeeklyCheckinReport {

    @testSetup
    static void setup() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User'];
        User sysAdmin = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];

        // Query OrgWideEmailAddress instead of inserting it
        OrgWideEmailAddress owea;
        List<OrgWideEmailAddress> oweaList = [SELECT Id, Address FROM OrgWideEmailAddress WHERE Address = 'noreply@kkr.com.invalid' LIMIT 1];
        if (!oweaList.isEmpty()) {
            owea = oweaList[0];
        } else {
            // Use a fallback existing OrgWideEmailAddress if not found
            oweaList = [SELECT Id, Address FROM OrgWideEmailAddress LIMIT 1];
            if (!oweaList.isEmpty()) {
                owea = oweaList[0];
            } else {
                // If no OrgWideEmailAddress exists, skip tests
                Test.stopTest();
                System.assert(false, 'No OrgWideEmailAddress found. Please configure one in the org.');
            }
        }

        // Insert Users (Setup Object)
        List<User> testUsers;
        System.runAs(sysAdmin) {
            testUsers = new List<User>{
                new User(
                    TimeZoneSidKey = 'America/New_York', LocaleSidKey = 'en_US', EmailEncodingKey = 'ISO-8859-1',
                    LanguageLocaleKey = 'en_US', ProfileId = p.Id, User_Visibility__c = 'Private',
                    FirstName = 'AmericasFN', LastName = 'AmericasLN', Office_Region__c = 'Americas',
                    Username = 'americas_1234567890@kkr.com.invalid', Email = 'americas@kkr.com.invalid', Alias = 'murican',
                    CommunityNickname = 'americas'
                ),
                new User(
                    TimeZoneSidKey = 'Asia/Shanghai', LocaleSidKey = 'en_US', EmailEncodingKey = 'ISO-8859-1',
                    LanguageLocaleKey = 'en_US', ProfileId = p.Id, User_Visibility__c = 'Private',
                    FirstName = 'AsiaFN', LastName = 'AsiaLN', Office_Region__c = 'Asia',
                    Username = 'asia_1234567890@kkr.com.invalid', Email = 'asia@kkr.com.invalid', Alias = 'asia',
                    CommunityNickname = 'asia'
                ),
                new User(
                    TimeZoneSidKey = 'GMT', LocaleSidKey = 'en_US', EmailEncodingKey = 'ISO-8859-1',
                    LanguageLocaleKey = 'en_US', ProfileId = p.Id, User_Visibility__c = 'Private',
                    FirstName = 'EmeaFN', LastName = 'EmeaLN', Office_Region__c = 'EMEA',
                    Username = 'emea_1234567890@kkr.com.invalid', Email = 'emea@kkr.com.invalid', Alias = 'emea',
                    CommunityNickname = 'emea'
                )
            };
            insert testUsers;
        }

        // Insert Accounts (Non-Setup Object)
        List<Account> testAccounts = new List<Account>();
        for (User u : testUsers) {
            for (Integer i = 1; i <= 3; i++) {
                testAccounts.add(new Account(
                    Name = u.FirstName + ' Account ' + i,
                    Check_In_Owner__c = u.Id,
                    Check_In_Note__c = 'Test Check-in Note ' + i,
                    Check_In_Date__c = Date.today()
                ));
            }
        }
        insert testAccounts;

        // Insert Contacts (Non-Setup Object)
        List<Contact> testContacts = new List<Contact>();
        for (User u : testUsers) {
            for (Integer i = 1; i <= 3; i++) {
                testContacts.add(new Contact(
                    LastName = u.FirstName + ' Contact ' + i,
                    Check_In_Owner__c = u.Id,
                    Check_In_Note__c = 'Test Check-in Note ' + i,
                    Check_In_Date__c = Date.today()
                ));
            }
        }
        insert testContacts;
    }

    @isTest
    static void sendEmail_Americas() {
        List<OrgWideEmailAddress> oweaList = [SELECT Address FROM OrgWideEmailAddress WHERE Address = 'noreply@kkr.com.invalid' LIMIT 1];
        if (oweaList.isEmpty()) {
            oweaList = [SELECT Address FROM OrgWideEmailAddress LIMIT 1];
        }
        if (oweaList.isEmpty()) {
            System.assert(false, 'No OrgWideEmailAddress found.');
            return;
        }
        OrgWideEmailAddress owea = oweaList[0];

        Test.startTest();
        BatchApex_WeeklyCheckinReport report = new BatchApex_WeeklyCheckinReport();
        report.setOfficeRegion('Americas');
        report.setOrgEmailAddress(owea.Address);
        Database.executeBatch(report, 200);
        Test.stopTest();

        List<CT_PE__System_Event_Log__c> logs = [SELECT Id, CT_PE__Source_Name__c FROM CT_PE__System_Event_Log__c];
        System.assert(!logs.isEmpty(), 'Log should be created.');
        System.assertEquals('BatchApex_WeeklyCheckinReport', logs[0].CT_PE__Source_Name__c);
    }

    @isTest
    static void sendEmail_Asia() {
        List<OrgWideEmailAddress> oweaList = [SELECT Address FROM OrgWideEmailAddress WHERE Address = 'noreply@kkr.com.invalid' LIMIT 1];
        if (oweaList.isEmpty()) {
            oweaList = [SELECT Address FROM OrgWideEmailAddress LIMIT 1];
        }
        if (oweaList.isEmpty()) {
            System.assert(false, 'No OrgWideEmailAddress found.');
            return;
        }
        OrgWideEmailAddress owea = oweaList[0];

        Test.startTest();
        BatchApex_WeeklyCheckinReport report = new BatchApex_WeeklyCheckinReport();
        report.setOfficeRegion('Asia');
        report.setOrgEmailAddress(owea.Address);
        Database.executeBatch(report, 200);
        Test.stopTest();

        List<CT_PE__System_Event_Log__c> logs = [SELECT Id, CT_PE__Source_Name__c FROM CT_PE__System_Event_Log__c];
        System.assert(!logs.isEmpty(), 'Log should be created.');
        System.assertEquals('BatchApex_WeeklyCheckinReport', logs[0].CT_PE__Source_Name__c);
    }

    @isTest
    static void sendEmail_EMEA() {
        List<OrgWideEmailAddress> oweaList = [SELECT Address FROM OrgWideEmailAddress WHERE Address = 'noreply@kkr.com.invalid' LIMIT 1];
        if (oweaList.isEmpty()) {
            oweaList = [SELECT Address FROM OrgWideEmailAddress LIMIT 1];
        }
        if (oweaList.isEmpty()) {
            System.assert(false, 'No OrgWideEmailAddress found.');
            return;
        }
        OrgWideEmailAddress owea = oweaList[0];

        Test.startTest();
        BatchApex_WeeklyCheckinReport report = new BatchApex_WeeklyCheckinReport();
        report.setOfficeRegion('EMEA');
        report.setOrgEmailAddress(owea.Address);
        report.setTestUserEmail('test@kkr.com.invalid');
        report.setOnlyOneEmailSend(true);
        Database.executeBatch(report, 200);
        Test.stopTest();

        List<CT_PE__System_Event_Log__c> logs = [SELECT Id, CT_PE__Source_Name__c FROM CT_PE__System_Event_Log__c];
        System.assert(!logs.isEmpty(), 'Log should be created.');
        System.assertEquals('BatchApex_WeeklyCheckinReport', logs[0].CT_PE__Source_Name__c);
    }

    @isTest
    static void batchSchedule() {
        List<OrgWideEmailAddress> oweaList = [SELECT Address FROM OrgWideEmailAddress WHERE Address = 'noreply@kkr.com.invalid' LIMIT 1];
        if (oweaList.isEmpty()) {
            oweaList = [SELECT Address FROM OrgWideEmailAddress LIMIT 1];
        }
        if (oweaList.isEmpty()) {
            System.assert(false, 'No OrgWideEmailAddress found.');
            return;
        }
        OrgWideEmailAddress owea = oweaList[0];

        Test.startTest();
        BatchSchedule_WeeklyCheckinReport americas = new BatchSchedule_WeeklyCheckinReport('Americas', owea.Address);
        americas.execute(null);

        BatchSchedule_WeeklyCheckinReport asia = new BatchSchedule_WeeklyCheckinReport('Asia', owea.Address);
        asia.execute(null);

        BatchSchedule_WeeklyCheckinReport emea = new BatchSchedule_WeeklyCheckinReport('EMEA', owea.Address);
        emea.execute(null);
        Test.stopTest();

        System.assertEquals('0 0 9 ? * MON', americas.getCronEXP());
        System.assertEquals('Weekly Check-ins Americas', americas.getJobName());
    }
}