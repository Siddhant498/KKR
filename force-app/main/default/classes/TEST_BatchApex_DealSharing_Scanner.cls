/**
 * Created by duytran on 2019-06-05.
 */
@isTest(seeAllData = false)
public class TEST_BatchApex_DealSharing_Scanner {
    @testSetup static void setup() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User'];
        List<User> testUsers = new List<User>();
        testUsers.add(new User(
            TimeZoneSidKey='America/New_York', LocaleSidKey='en_US', EmailEncodingKey='ISO-8859-1',
            LanguageLocaleKey='en_US', ProfileId=p.Id, User_Visibility__c = 'Private',
            FirstName='AmericasFN', LastName='AmericasLN', Office_Region__c = 'Americas',
            Username='americas_1234567890@test.com', Email='americas@kkr.com', Alias='murican',
            CommunityNickname='americas'
        ));
        testUsers.add(new User(
            TimeZoneSidKey='Asia/Shanghai', LocaleSidKey='en_US', EmailEncodingKey='ISO-8859-1',
            LanguageLocaleKey='en_US', ProfileId=p.Id, User_Visibility__c = 'Private',
            FirstName='AsiaFN', LastName='AsiaLN', Office_Region__c = 'Asia',
            Username='asia_1234567890@test.com', Email='asia@kkr.com', Alias='asia',
            CommunityNickname='asia'
        ));
        testUsers.add(new User(
            TimeZoneSidKey='GMT', LocaleSidKey='en_US', EmailEncodingKey='ISO-8859-1',
            LanguageLocaleKey='en_US', ProfileId=p.Id, User_Visibility__c = 'Private',
            FirstName='EmeaFN', LastName='EmeaLN', Office_Region__c = 'EMEA',
            Username='emea_1234567890@test.com', Email='ema@kkr.com', Alias='emea',
            CommunityNickname='emea'
        ));
        insert testUsers;

        CT_PE__Project__c testDeal = new CT_PE__Project__c(
            Name = 'Test Deal',
            RecordTypeId = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Private Equity').getRecordTypeId()
        );
        insert testDeal;

        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        List<Contact> testContacts = new List<Contact>();
        List<CT_PE__Project__Share> testSharings = new List<CT_PE__Project__Share>();
        for (User u : testUSers) {
            testContacts.add(new Contact(
                FirstName = 'Contact', LastName = u.Name + '', AccountId = testAccount.Id, CT_PE__Employee_User__c = u.Id
            ));

            testSharings.add(new CT_PE__Project__Share(
                ParentId = testDeal.Id,
                UserOrGroupId = u.Id,
                AccessLevel = 'Edit',
                RowCause = Schema.CT_PE__Project__Share.RowCause.Deal_Team_Member__c
            ));
        }
        insert testContacts;
        insert testSharings;

        CT_PE__Project_Team_Member__c testDTM = new CT_PE__Project_Team_Member__c(
            CT_PE__Team_Member__c = testContacts[0].Id,
            CT_PE__Project__c = testDeal.Id
        );
        insert testDTM;

        delete testSharings[0];
    }

    @isTest
    static void batchApex() {
        Test.startTest();
        BatchApex_DealSharing_Scanner report = new BatchApex_DealSharing_Scanner();
        database.executebatch(report, 200);
        Test.stopTest();

        List<CT_PE__Project__Share> resultSharings = [
            SELECT Id, UserOrGroupId, ParentId FROM CT_PE__Project__Share
            WHERE RowCause = :Schema.CT_PE__Project__Share.RowCause.Deal_Team_Member__c
        ];
        System.debug('Number of sharings: ' + resultSharings.size());
        System.assertEquals(1, resultSharings.size());
    }

    @isTest
    static void batchSchedule() {
        Test.startTest();
        BatchSchedule_DealSharing_Scanner reportJob = new BatchSchedule_DealSharing_Scanner();
        reportJob.setCronEXP('0 0 18 ? * FRI *');
        reportJob.getCronEXP();
        reportJob.getJobName();
        reportJob.execute(null);
        System.assertEquals('0 0 18 ? * FRI *', reportJob.getCronEXP());
        Test.stopTest();
    }
}