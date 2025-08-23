@isTest(seeAllData = false)
public class TEST_Trigger_History_Handler {
    public static testMethod void Test_UserAudit() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator'];
        List<User> testUsers = new List<User>();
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


    public static testMethod void Test_UserGroupingsAudit() {
        Group g = new Group(Name = 'Test PG ', DeveloperName = 'Grouping_Test_PG_1');
        insert g;

        Grouping__c grouping = new Grouping__c(Name = g.Name, Public_Group_Id__c = g.Id);
        insert grouping;

        User_Grouping__c userGrouping = new User_Grouping__c();

        insert userGrouping;
        update userGrouping;
        delete userGrouping;
    }

    public static testMethod void Test_UserPublicGroupException_Trigger() {
        User_Public_Group_Exception__c userPublicGroupException = new User_Public_Group_Exception__c(Public_Group_Name__c='testGroup');

        insert userPublicGroupException;
        update userPublicGroupException;
        delete userPublicGroupException;
    }
}