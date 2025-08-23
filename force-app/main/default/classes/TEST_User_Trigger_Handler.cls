@isTest(seeAllData = false)
public class TEST_User_Trigger_Handler {
    public static testMethod void Test_UserAudit() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator'];
        User testUser = new User(
                TimeZoneSidKey='America/New_York', LocaleSidKey='en_US', EmailEncodingKey='ISO-8859-1',
                LanguageLocaleKey='en_US', ProfileId=p.Id, User_Visibility__c = 'Private',
                FirstName='AmericasFN', LastName='AmericasLN', Office_Region__c = 'Americas',
                Username='americas_1234567890@test.com', Email='americas@test.com', Alias='murican',
                CommunityNickname='americas'
        );
        insert testUser;

        Test.startTest();
        testUser.FirstName = 'Test';
        update testUser;
        Test.stopTest();

        system.assertEquals('Test', [select Id, New_Value__c from User_History__c order by CreatedDate desc limit 1].New_Value__c);
    }
}