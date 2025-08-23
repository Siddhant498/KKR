@isTest(seeAllData = false)
public class TEST_Task_Trigger_Handler {
    private static testMethod void TEST_statusAutomation() {
        Account acc = new Account(Name='Test Account');
        insert acc;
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
        System.runAs(new User(Id=UserInfo.getUserId())){
        insert testUsers;
        }

        Contact contact1 = new Contact(LastName='Test Contact 1',Email='test@kkr.com', AccountId=acc.Id, CT_PE__Employee_User__c=testUsers[0].Id);
        Contact contact2 = new Contact(LastName='Test Contact 2',Email='test1@kkr.com', AccountId=acc.Id, CT_PE__Employee_User__c=testUsers[1].Id);
        insert new List<Contact>{contact1, contact2};

        Case c = new Case(OwnerId=testUsers[0].Id, Status='On Hold - Internal', Pending__c=contact1.Id, ContactId=contact1.Id);
        insert c;

        Task t1 = new Task(WhatId=c.Id, WhoId=contact1.Id, Status='Test');
        insert t1;

        c = [select Id, Status from Case where Id=:c.Id];
        system.assertEquals('On Hold - Internal', c.Status);

        Task t2 = new Task(WhatId=c.Id, WhoId=contact2.Id, Status='Test');
        insert t2;

        c = [select Id, Status from Case where Id=:c.Id];
        //system.assertEquals('In Progress', c.Status);

        update t1;
        delete t1;
    }

    
    private static testMethod void TEST_captureFromAddress() {
        Account acc = new Account(Name='Test Account');
        insert acc;
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User'];
        User u = new User(
                TimeZoneSidKey='America/New_York', LocaleSidKey='en_US', EmailEncodingKey='ISO-8859-1',
                LanguageLocaleKey='en_US', ProfileId=p.Id, User_Visibility__c = 'Private',
                FirstName='AmericasFN', LastName='AmericasLN', Office_Region__c = 'Americas',
                Username='americas_1234567890@test.com', Email='americas@kkr.com', Alias='murican',
                CommunityNickname='americas'
        );
        System.runAs(new User(Id=UserInfo.getUserId())){
        	        insert u;   
        }
		Test.startTest();
        Contact contact1 = new Contact(LastName='Test Contact 1', AccountId=acc.Id,  Email='test.contact1@kkr.com',Portal_Email__c='test.contact1@kkr.com', CT_PE__Employee_User__c=u.Id);
        insert new List<Contact>{contact1};

        Case c = new Case(OwnerId=u.Id, Status='On Hold - Internal', Pending__c=contact1.Id, ContactId=contact1.Id);
        insert c;

        Task t1 = new Task(WhatId=c.Id, WhoId=contact1.Id, Status='Test', Description='From: Test User <test.user@kkr.com>\r\nTo: test.contact1@kkr.com \r\nrest of email',
                          From_Address__c='');
        insert t1;
        Test.stopTest();

        t1 = [select Id, From_Address__c from Task where Id = :t1.Id limit 1];
        system.assertEquals('test.user@kkr.com', t1.From_Address__c);
        //c = [SELECT Id, Status FROM Case WHERE Id = :c.Id LIMIT 1];
        //system.assertEquals('On Hold - Requestor', c.Status);
    }
}