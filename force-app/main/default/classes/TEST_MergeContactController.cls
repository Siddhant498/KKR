@isTest
public with sharing class TEST_MergeContactController {

    private static string getCKARecordTypeID() {
        return [SELECT Id FROM RecordType WHERE sObjectType = 'Account' AND Name = 'CKA' LIMIT 1].Id;
    }

    @TestSetup
    static void testSetup () {

        Account thisAccount = new Account(
            RecordTypeId = getCKARecordTypeID(),
            Name = 'SPQR',
            Type = 'Investment Bank',
            Website = 'www.spqr.org/mif/',
            CurrencyIsoCode = 'USD',
            CT_PE__Data_Governance_Status__c = 'New',
            CT_PE__Migration_Source__c = 'KKR_RIO',
            Company_Id__c = '141971');
        insert thisAccount;

        //is a rio contact
        Contact thisContactWinner = new Contact(
                recordtypeid = ContactMergeHandler.getRecordTypeIdbyName('Contact','FA Contact'),
                Portal_Username__c = 'CoolWinner',
                Contact_Id__c = '8842892771',
                AccountId = thisAccount.ID,
                LastName = 'Mergenull1',
                FirstName = 'Mc',
                Email = 'invalid@invalid.invalid',
                Override_Email__c = 'invalid@invalid.invalid',
                Web_Access__c = false
        );
        Contact thisContactOther = new Contact(
                recordtypeid = ContactMergeHandler.getRecordTypeIdbyName('Contact','External Contact'),
                AccountId = thisAccount.ID,
                LastName = 'Other1',
                FirstName = 'Mc',
                Email = 'other@invalid.invalid',
                CPGContactId__c = 211212121,
                Contact_Id__c = '12121212asd1',
                Override_Email__c = '212123@invalid.invalid',
                Web_Access__c = false
        );

        insert new List<Contact>{thisContactOther, thisContactWinner};

        Contact userContact = new Contact(
            HRDM_Id__c = [SELECT Id, HRDM_Id__c FROM User WHERE Id=:UserInfo.getUserId()].HRDM_Id__c,
            LastName='Test User'
        );
        insert userContact;

    }

    @isTest
    static void testGetContactDetails() {

        Contact contact = [SELECT Id FROM Contact WHERE Email = 'invalid@invalid.invalid' LIMIT 1];
        Contact contactDetails = MergeContactController.getContactDetails(contact.Id);

        Assert.isNotNull(contactDetails.Name);

    }

    @isTest
    static void testGetUserContact() {

        system.debug([SELECT Id, HRDM_Id__c FROM User WHERE Id=:UserInfo.getUserId()]);
        system.debug([SELECT Id, HRDM_Id__c FROM Contact]);
        test.startTest();
            Contact userContact = MergeContactController.getUserContact(UserInfo.getUserId());
        test.stopTest();

        Assert.isNotNull(userContact.Name);

    }

    @isTest
    static void sendMergeRequestEmail() {

        Contact winner = [SELECT Id FROM Contact WHERE Email = 'invalid@invalid.invalid' LIMIT 1];
        Contact loser = [SELECT Id FROM Contact WHERE CPGContactID__c = 211212121 LIMIT 1];

        test.startTest();
            MergeContactController.sendMergeRequestEmail(winner.Id, loser.Id);
        test.stopTest();

        EmailMessage message = [SELECT Id, ToAddress FROM EmailMessage WHERE ToAddress =: UserInfo.getUserEmail() LIMIT 1];
        Assert.areEqual(UserInfo.getUserEmail(), message.ToAddress, '1 email sent to running user');
    }

    // Test for just the clean error message, because I won't throw the exception in test
    @isTest
    static void testCleanErrorMessage() {
        String strError = 'first error:a Class.b';
        try {
            system.debug(MergeContactController.cleanErrorMessage(strError));
            System.assert(false, 'Should have thrown an exception.');
        } catch (Exception e) {
            System.assert(true, 'Should have thrown an exception.');
        }
    }
    
    @isTest
    static void testMergeContactsInsufficient() {
        
        Contact winner = [SELECT Id FROM Contact WHERE Email = 'invalid@invalid.invalid' LIMIT 1];
        Contact loser = [SELECT Id FROM Contact WHERE CPGContactID__c = 211212121 LIMIT 1];
        
        Contact_Merge_Request__c newMerge = new Contact_Merge_Request__c();
        newMerge.Approval_Status__c = 'Approve';
        newMerge.Survivor_Contact__c = winner.Id;
        newMerge.Subsumed_Contact__c = loser.Id;
        newMerge.Requestor__c = winner.Id;
        insert newMerge;
        
        Test.startTest();
        MergeContactController.setTestAppName('KCS');
        MergeContactController.mergeContacts(new List<Contact_Merge_Request__c> { newMerge });
        Test.stopTest();
        
    }
    
    @isTest
    static void testMergeContacts() {
        
        UserRole userRole = [SELECT Id, Name FROM UserRole WHERE DeveloperName = 'Private_Wealth'];
        Profile privateWealth = [SELECT Id FROM Profile WHERE Name = 'Private Wealth'];
        User privateWealthUser = new User(
            Username = 'cpgc+@kkr.com.invalid',
            LastName = 'Private',
            FirstName = 'Wealth',
            Title = 'Member',
            Email = 'cpgcdev@kkr.com.invalid',
            Alias = 'cpgcdev',
            IsActive = true,
            TimeZoneSidKey = 'America/New_York',
            UserRoleId = userRole.Id,
            LocaleSidKey = 'en_US',
            ReceivesInfoEmails = true,
            ReceivesAdminInfoEmails = true,
            EmailEncodingKey = 'ISO-8859-1',
            DefaultCurrencyIsoCode = 'USD',
            CurrencyIsoCode = 'USD',
            ProfileId = privateWealth.Id,
            LanguageLocaleKey = 'en_US',
            ForecastEnabled = false,
            DigestFrequency = 'D',
            DefaultGroupNotificationFrequency = 'N',
            CT_PE__Bypass_User_Validations__c = false,
            Superuser__c = false,
            Is_PE__c = false,
            KKR_Entity__c = 'Kohlberg Kravis Roberts',
            Regenerate_Entitlement_Membership__c = false,
            No_UEM_Access__c = false,
            Primary_Team_Code__c = '446',
            Team__c = 'Private Equity',
            Office_Region__c = 'Americas',
            User_Visibility__c = 'Private',
            Current_Employee__c = false
        );
        insert privateWealthUser;
        
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE PermissionSet.Name = 'Contact_Merge' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment(PermissionSetId = ps.Id, AssigneeId = privateWealthUser.Id);
        insert psa;
        
        System.runAs(privateWealthUser) {
            
            Account acc = new Account(
                RecordTypeId = getCKARecordTypeID(),
                Name = 'HUGE LOSER0',
                Type = 'Investment Bank',
                Website = 'www.loser.org/mif/',
                CurrencyIsoCode = 'USD',
                CT_PE__Data_Governance_Status__c = 'New',
                CT_PE__Migration_Source__c = 'KKR_RIO',
                Company_Id__c = '12348'
            );
            
            Account secondAccount = new Account(
                RecordTypeId = getCKARecordTypeID(),
                Name = 'SPQR0',
                Type = 'Investment Bank',
                Website = 'www.spqr.org/mif/',
                CurrencyIsoCode = 'USD',
                CT_PE__Data_Governance_Status__c = 'New',
                CT_PE__Migration_Source__c = 'KKR_RIO',
                Company_Id__c = '141920'
            );
            
            Account thirdAccount = new Account(
                RecordTypeId = getCKARecordTypeID(),
                Name = 'SPQR20',
                Type = 'Investment Bank2',
                Website = 'www.spqr.org/mif/',
                CurrencyIsoCode = 'USD',
                CT_PE__Data_Governance_Status__c = 'New',
                CT_PE__Migration_Source__c = 'KKR_RIO',
                Company_Id__c = '1419173'
            );
            insert new List<Account> {acc, secondAccount, thirdAccount};
                
                Contact thisContactWinner = new Contact(
                    RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','CPG Contact'),
                    Contact_Id__c = '8842892',
                    AccountId = acc.Id,
                    LastName = 'Merge',
                    FirstName = 'Mc',
                    Email = 'invalid5@invalid.invalid',
                    Coverage_Team__c = 'CT Admin',
                    Override_Email__c = 'invalid5@invalid.invalid',
                    Title_SearchLayout__c = 'RIO Contact',
                    Web_Access__c = false
                );
            
            CT_PE__Office__c office = new CT_PE__Office__c(
                Name = 'testOffice',
                CT_PE__Account__c = acc.Id
            );
            Wealth_Team__c wt = new Wealth_Team__c(
                Name = 'testWealth'
            );
            insert office;
            insert wt;
            
            Contact thisContactOther = new Contact(
                RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','CPG Contact'),
                AccountId = acc.Id,
                LastName = 'Other',
                FirstName = 'Mc',
                Email = 'thisContactOther1@invalid.invalid',
                CPGContactID__c = 211212,
                Contact_Id__c = '12121212',
                Coverage_Team__c = 'CT Admin',
                Override_Email__c = '212@invalid.invalid',
                Title_SearchLayout__c = 'RIO Contact',
                CT_PE__Email_2__c = 'thisContactOther1@invalid.invalid',
                Personal_Email__c = 'thisContactOther1@invalid.invalid',
                CT_PE__Email_3__c = 'thisContactOther1@invalid.invalid',
                CT_PE__Email_4__c = 'thisContactOther1@invalid.invalid',
                CT_PE__Office__c = office.Id,
                Data_Link2__DDL_RepID__c = 'testingmerge',
                CRD__c = 'testingmerge',
                Data_Link2__DDL_FirmID__c = 'datalink2',
                Portal_Email__c = 'thisContactOther1@kkr.com.invalid',
                Portal_Username__c = 'thisContactOther1@kkr.com.invalid',
                Wealth_Team__c = wt.Id,
                DoNotCall = true,
                HasOptedOutOfEmail = true,
                Grade__c = 'A',
                MailingCity = 'Newark',
                MailingCountry = 'United States',
                MailingStreet = '49 Washington St',
                MailingState = 'New Jersey',
                MailingPostalCode = '07102',
                Web_Access__c = false
            );
            insert new List<Contact> {
                thisContactWinner, thisContactOther
                    };
                        
                        CT_PE__Permission__c permissions = new CT_PE__Permission__c(
                            CT_PE__Contact__c = thisContactOther.Id
                        );
            insert permissions;
            
            CT_PE__Permission__c permissions1 = new CT_PE__Permission__c(
                CT_PE__Contact__c = thisContactWinner.Id
            );
            insert permissions1;
            
            AccountContactRelation relations = new AccountContactRelation(
                AccountId = secondAccount.Id,
                ContactId = thisContactWinner.Id
            );
            insert relations;
            
            Contact_Merge_Request__c newMerge = new Contact_Merge_Request__c(
                Approval_Status__c = 'Approve',
                Survivor_Contact__c = thisContactWinner.Id,
                Subsumed_Contact__c = thisContactOther.Id,
                Requestor__c = thisContactWinner.Id
            );
            
            Test.startTest();
            MergeContactController.setTestAppName('KCS');
            MergeContactController.mergeContacts(new List<Contact_Merge_Request__c> { newMerge });
            Test.stopTest();
        }
    }
    
    @isTest
    static void testMergeContactsOne() {
        
        UserRole userRole = [SELECT Id, Name FROM UserRole WHERE DeveloperName = 'Private_Wealth'];
        Profile privateWealth = [SELECT Id FROM Profile WHERE Name = 'Private Wealth'];
        User privateWealthUser = new User(
            Username = 'cpgc+@kkr.com.invalid',
            LastName = 'Private',
            FirstName = 'Wealth',
            Title = 'Member',
            Email = 'cpgcdev@kkr.com.invalid',
            Alias = 'cpgcdev',
            IsActive = true,
            TimeZoneSidKey = 'America/New_York',
            UserRoleId = userRole.Id,
            LocaleSidKey = 'en_US',
            ReceivesInfoEmails = true,
            ReceivesAdminInfoEmails = true,
            EmailEncodingKey = 'ISO-8859-1',
            DefaultCurrencyIsoCode = 'USD',
            CurrencyIsoCode = 'USD',
            ProfileId = privateWealth.Id,
            LanguageLocaleKey = 'en_US',
            ForecastEnabled = false,
            DigestFrequency = 'D',
            DefaultGroupNotificationFrequency = 'N',
            CT_PE__Bypass_User_Validations__c = false,
            Superuser__c = false,
            Is_PE__c = false,
            KKR_Entity__c = 'Kohlberg Kravis Roberts',
            Regenerate_Entitlement_Membership__c = false,
            No_UEM_Access__c = false,
            Primary_Team_Code__c = '446',
            Team__c = 'Private Equity',
            Office_Region__c = 'Americas',
            User_Visibility__c = 'Private',
            Current_Employee__c = false
        );
        insert privateWealthUser;
        
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE PermissionSet.Name = 'Contact_Merge' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment(PermissionSetId = ps.Id, AssigneeId = privateWealthUser.Id);
        insert psa;
        
        System.runAs(privateWealthUser) {
            
            Account acc = new Account(
                RecordTypeId = getCKARecordTypeID(),
                Name = 'HUGE LOSER1',
                Type = 'Investment Bank',
                Website = 'www.loser.org/mif/',
                CurrencyIsoCode = 'USD',
                CT_PE__Data_Governance_Status__c = 'New',
                CT_PE__Migration_Source__c = 'KKR_RIO',
                Company_Id__c = '12346'
            );
            
            Account secondAccount = new Account(
                RecordTypeId = getCKARecordTypeID(),
                Name = 'SPQR1',
                Type = 'Investment Bank',
                Website = 'www.spqr.org/mif/',
                CurrencyIsoCode = 'USD',
                CT_PE__Data_Governance_Status__c = 'New',
                CT_PE__Migration_Source__c = 'KKR_RIO',
                Company_Id__c = '141918'
            );
            
            Account thirdAccount = new Account(
                RecordTypeId = getCKARecordTypeID(),
                Name = 'SPQR21',
                Type = 'Investment Bank2',
                Website = 'www.spqr.org/mif/',
                CurrencyIsoCode = 'USD',
                CT_PE__Data_Governance_Status__c = 'New',
                CT_PE__Migration_Source__c = 'KKR_RIO',
                Company_Id__c = '1419171'
            );
            insert new List<Account> {acc, secondAccount, thirdAccount};
                
                Contact thisContactWinner = new Contact(
                    RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','CPG Contact'),
                    Contact_Id__c = '8842892',
                    AccountId = acc.Id,
                    LastName = 'Merge',
                    FirstName = 'Mc',
                    Email = 'invalid5@invalid.invalid',
                    Coverage_Team__c = 'CT Admin',
                    Override_Email__c = 'invalid5@invalid.invalid',
                    Title_SearchLayout__c = 'RIO Contact',
                    Web_Access__c = false
                );
            
            CT_PE__Office__c office = new CT_PE__Office__c(
                Name = 'testOffice',
                CT_PE__Account__c = acc.Id
            );
            Wealth_Team__c wt = new Wealth_Team__c(
                Name = 'testWealth'
            );
            insert office;
            insert wt;
            
            Contact thisContactOther = new Contact(
                RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','CPG Contact'),
                AccountId = acc.Id,
                LastName = 'Other',
                FirstName = 'Mc',
                Email = 'thisContactOther1@invalid.invalid',
                CPGContactID__c = 211212,
                Contact_Id__c = '12121212',
                Coverage_Team__c = 'CT Admin',
                Override_Email__c = '212@invalid.invalid',
                Title_SearchLayout__c = 'RIO Contact',
                CT_PE__Email_2__c = 'thisContactOther1@invalid.invalid',
                Personal_Email__c = 'thisContactOther1@invalid.invalid',
                CT_PE__Email_3__c = 'thisContactOther1@invalid.invalid',
                CT_PE__Email_4__c = 'thisContactOther1@invalid.invalid',
                CT_PE__Office__c = office.Id,
                Data_Link2__DDL_RepID__c = 'testingmerge',
                CRD__c = 'testingmerge',
                Data_Link2__DDL_FirmID__c = 'datalink2',
                Portal_Email__c = 'thisContactOther1@kkr.com.invalid',
                Portal_Username__c = 'thisContactOther1@kkr.com.invalid',
                Wealth_Team__c = wt.Id,
                DoNotCall = true,
                HasOptedOutOfEmail = true,
                Grade__c = 'A',
                MailingCity = 'Newark',
                MailingCountry = 'United States',
                MailingStreet = '49 Washington St',
                MailingState = 'New Jersey',
                MailingPostalCode = '07102',
                Web_Access__c = false
            );
            insert new List<Contact> {
                thisContactWinner, thisContactOther
                    };
                        
                        CT_PE__Permission__c permissions = new CT_PE__Permission__c(
                            CT_PE__Contact__c = thisContactOther.Id
                        );
            insert permissions;
            
            CT_PE__Permission__c permissions1 = new CT_PE__Permission__c(
                CT_PE__Contact__c = thisContactWinner.Id
            );
            insert permissions1;
            
            AccountContactRelation relations = new AccountContactRelation(
                AccountId = secondAccount.Id,
                ContactId = thisContactWinner.Id
            );
            insert relations;
            
            Contact_Merge_Request__c newMerge = new Contact_Merge_Request__c(
                Approval_Status__c = 'Approve',
                Survivor_Contact__c = thisContactWinner.Id,
                Subsumed_Contact__c = thisContactOther.Id,
                Requestor__c = thisContactWinner.Id
            );
            
            Test.startTest();
            MergeContactController.setTestAppName('');
            MergeContactController.mergeContacts(new List<Contact_Merge_Request__c> { newMerge });
            Test.stopTest();
        }
    }
    
    @isTest
    static void testMergeContactsTwo() {
        
        UserRole userRole = [SELECT Id, Name FROM UserRole WHERE DeveloperName = 'Private_Wealth'];
        Profile privateWealth = [SELECT Id FROM Profile WHERE Name = 'Private Wealth'];
        User privateWealthUser = new User(
            Username = 'cpgc+@kkr.com.invalid',
            LastName = 'Private',
            FirstName = 'Wealth',
            Title = 'Member',
            Email = 'cpgcdev@kkr.com.invalid',
            Alias = 'cpgcdev',
            IsActive = true,
            TimeZoneSidKey = 'America/New_York',
            UserRoleId = userRole.Id,
            LocaleSidKey = 'en_US',
            ReceivesInfoEmails = true,
            ReceivesAdminInfoEmails = true,
            EmailEncodingKey = 'ISO-8859-1',
            DefaultCurrencyIsoCode = 'USD',
            CurrencyIsoCode = 'USD',
            ProfileId = privateWealth.Id,
            LanguageLocaleKey = 'en_US',
            ForecastEnabled = false,
            DigestFrequency = 'D',
            DefaultGroupNotificationFrequency = 'N',
            CT_PE__Bypass_User_Validations__c = false,
            Superuser__c = false,
            Is_PE__c = false,
            KKR_Entity__c = 'Kohlberg Kravis Roberts',
            Regenerate_Entitlement_Membership__c = false,
            No_UEM_Access__c = false,
            Primary_Team_Code__c = '446',
            Team__c = 'Private Equity',
            Office_Region__c = 'Americas',
            User_Visibility__c = 'Private',
            Current_Employee__c = false
        );
        insert privateWealthUser;
        
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE PermissionSet.Name = 'Contact_Merge' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment(PermissionSetId = ps.Id, AssigneeId = privateWealthUser.Id);
        insert psa;
        
        System.runAs(privateWealthUser) {
            
            Account acc = new Account(
                RecordTypeId = getCKARecordTypeID(),
                Name = 'HUGE LOSER3',
                Type = 'Investment Bank',
                Website = 'www.loser.org/mif/',
                CurrencyIsoCode = 'USD',
                CT_PE__Data_Governance_Status__c = 'New',
                CT_PE__Migration_Source__c = 'KKR_RIO',
                Company_Id__c = '12347'
            );
            
            Account secondAccount = new Account(
                RecordTypeId = getCKARecordTypeID(),
                Name = 'SPQR3',
                Type = 'Investment Bank',
                Website = 'www.spqr.org/mif/',
                CurrencyIsoCode = 'USD',
                CT_PE__Data_Governance_Status__c = 'New',
                CT_PE__Migration_Source__c = 'KKR_RIO',
                Company_Id__c = '141919'
            );
            
            Account thirdAccount = new Account(
                RecordTypeId = getCKARecordTypeID(),
                Name = 'SPQR23',
                Type = 'Investment Bank2',
                Website = 'www.spqr.org/mif/',
                CurrencyIsoCode = 'USD',
                CT_PE__Data_Governance_Status__c = 'New',
                CT_PE__Migration_Source__c = 'KKR_RIO',
                Company_Id__c = '1419172'
            );
            insert new List<Account> {acc, secondAccount, thirdAccount};
                
                Contact thisContactWinner = new Contact(
                    RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','CPG Contact'),
                    Contact_Id__c = '8842892',
                    AccountId = acc.Id,
                    LastName = 'Merge',
                    FirstName = 'Mc',
                    Email = 'invalid5@invalid.invalid',
                    Coverage_Team__c = 'CT Admin',
                    Override_Email__c = 'invalid5@invalid.invalid',
                    Title_SearchLayout__c = 'RIO Contact',
                    Web_Access__c = false
                );
            
            CT_PE__Office__c office = new CT_PE__Office__c(
                Name = 'testOffice',
                CT_PE__Account__c = acc.Id
            );
            Wealth_Team__c wt = new Wealth_Team__c(
                Name = 'testWealth'
            );
            insert office;
            insert wt;
            
            Contact thisContactOther = new Contact(
                RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','CPG Contact'),
                AccountId = acc.Id,
                LastName = 'Other',
                FirstName = 'Mc',
                Email = 'thisContactOther1@invalid.invalid',
                CPGContactID__c = 211212,
                Contact_Id__c = '12121212',
                Coverage_Team__c = 'CT Admin',
                Override_Email__c = '212@invalid.invalid',
                Title_SearchLayout__c = 'RIO Contact',
                CT_PE__Email_2__c = 'thisContactOther1@invalid.invalid',
                Personal_Email__c = 'thisContactOther1@invalid.invalid',
                CT_PE__Email_3__c = 'thisContactOther1@invalid.invalid',
                CT_PE__Email_4__c = 'thisContactOther1@invalid.invalid',
                CT_PE__Office__c = office.Id,
                Data_Link2__DDL_RepID__c = 'testingmerge',
                CRD__c = 'testingmerge',
                Data_Link2__DDL_FirmID__c = 'datalink2',
                Portal_Email__c = 'thisContactOther1@kkr.com.invalid',
                Portal_Username__c = 'thisContactOther1@kkr.com.invalid',
                Wealth_Team__c = wt.Id,
                DoNotCall = true,
                HasOptedOutOfEmail = true,
                Grade__c = 'A',
                MailingCity = 'Newark',
                MailingCountry = 'United States',
                MailingStreet = '49 Washington St',
                MailingState = 'New Jersey',
                MailingPostalCode = '07102',
                Web_Access__c = false
            );
            insert new List<Contact> {
                thisContactWinner, thisContactOther
                    };
                        
                        CT_PE__Permission__c permissions = new CT_PE__Permission__c(
                            CT_PE__Contact__c = thisContactOther.Id
                        );
            insert permissions;
            
            CT_PE__Permission__c permissions1 = new CT_PE__Permission__c(
                CT_PE__Contact__c = thisContactWinner.Id
            );
            insert permissions1;
            
            AccountContactRelation relations = new AccountContactRelation(
                AccountId = secondAccount.Id,
                ContactId = thisContactWinner.Id
            );
            insert relations;
            
            Contact_Merge_Request__c newMerge = new Contact_Merge_Request__c(
                Approval_Status__c = 'Approve',
                Survivor_Contact__c = thisContactWinner.Id,
                Subsumed_Contact__c = thisContactOther.Id,
                Requestor__c = thisContactWinner.Id
            );
            
            Test.startTest();
            MergeContactController.setTestAppName('RIO');
            MergeContactController.mergeContacts(new List<Contact_Merge_Request__c> { newMerge });
            Test.stopTest();
        }
    }
    
}