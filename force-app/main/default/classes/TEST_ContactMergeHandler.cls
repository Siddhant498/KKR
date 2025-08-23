/**
 * @description       :
 * @author            : william.hawkins@cloudtheoryinc.com
 * @group             :
 * @last modified on  : 2023-01-16
 * @last modified by  : william.hawkins@cloudtheoryinc.com
 * Modifications Log
 * Ver   Date         Author                               Modification
 * 1.0   2020-11-23   william.hawkins@cloudtheoryinc.com   Initial Version
 * 1.1   2023-01-17   anand.vijayakumar@investorflow.com   Updated code coverage for CPGC Contact merge -- see User story 222.
**/

@IsTest
public class TEST_ContactMergeHandler {

    private static String getCKARecordTypeID() {
        return [SELECT Id FROM RecordType WHERE SobjectType = 'Account' AND Name = 'CKA' LIMIT 1].Id;
    }
    
    /**
    * @description
    * @author william.hawkins@cloudtheoryinc.com | 2020-11-23
    **/
    @IsTest
    private static void Test_ContactMergeHandler() {

        Profile SystemAdminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator'];
        UserRole userRole = [SELECT Id, Name FROM UserRole WHERE DeveloperName = 'Client_Services'];
        User SystemAdminUser = new User(
                Username = 'ctadmin@kkr.com.invalid',
                LastName = 'Admin',
                FirstName = 'CT',
                Email = 'ctadmin@kkr.com.invalid',
                EmailPreferencesAutoBcc = false,
                EmailPreferencesAutoBccStayInTouch = false,
                EmailPreferencesStayInTouchReminder = true,
                Alias = 'wde',
                IsActive = true,
                TimeZoneSidKey = 'Europe/London',
                UserRoleId = userRole.Id,
                LocaleSidKey = 'en_US',
                ReceivesInfoEmails = true,
                ReceivesAdminInfoEmails = true,
                EmailEncodingKey = 'ISO-8859-1',
                DefaultCurrencyIsoCode = 'USD',
                CurrencyIsoCode = 'USD',
                ProfileId = SystemAdminProfile.Id,
                LanguageLocaleKey = 'en_US',
                UserPermissionsMarketingUser = false,
                UserPermissionsOfflineUser = false,
                UserPermissionsAvantgoUser = false,
                UserPermissionsCallCenterAutoLogin = false,
                UserPermissionsSFContentUser = true,
                UserPermissionsInteractionUser = false,
                UserPermissionsSupportUser = false,
                ForecastEnabled = false,
                DigestFrequency = 'D',
                DefaultGroupNotificationFrequency = 'N',
                CT_PE__Bypass_User_Validations__c = false,
                Office_Code__c = '27',
                Superuser__c = false,
                Regenerate_Entitlement_Membership__c = false,
                Employee_Id__c = 'ewfwefweffwe',
                Current_Employee__c = false,
                HRDM_Id__c = 'XYZ',
                Is_PE__c = false,
                No_UEM_Access__c = false);
//
        insert SystemAdminUser;
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE PermissionSet.Name = 'Contact_Merge' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment(PermissionSetId = ps.Id, AssigneeId = SystemAdminUser.Id);
        insert psa;

        UserRole userroleClientService = [SELECT Id, Name FROM UserRole WHERE DeveloperName = 'Client_Services'];
        Profile ClientServiceProfile = [SELECT Id FROM Profile WHERE Name = 'Client Services'];
        User ClientServicesUser = new User(
                Username = 'client.services@kkr.com.invalid',
                LastName = 'Services',
                FirstName = 'Client',
                Title = 'Member',
                Email = 'client.services.dev@kkr.com.invalid',
                EmailPreferencesAutoBcc = true,
                EmailPreferencesAutoBccStayInTouch = false,
                EmailPreferencesStayInTouchReminder = true,
                Alias = 'cserv',
                IsActive = true,
                TimeZoneSidKey = 'America/New_York',
                UserRoleId = userroleClientService.Id,
                LocaleSidKey = 'en_US',
                ReceivesInfoEmails = true,
                ReceivesAdminInfoEmails = true,
                EmailEncodingKey = 'ISO-8859-1',
                DefaultCurrencyIsoCode = 'USD',
                CurrencyIsoCode = 'USD',
                ProfileId = ClientServiceProfile.Id,
                LanguageLocaleKey = 'en_US',
                UserPermissionsMarketingUser = true,
                UserPermissionsOfflineUser = false,
                UserPermissionsAvantgoUser = false,
                UserPermissionsCallCenterAutoLogin = false,
                UserPermissionsSFContentUser = true,
                UserPermissionsInteractionUser = false,
                UserPermissionsSupportUser = false,
                ForecastEnabled = false,
                UserPreferencesActivityRemindersPopup = true,
                UserPreferencesEventRemindersCheckboxDefault = true,
                UserPreferencesTaskRemindersCheckboxDefault = true,
                UserPreferencesReminderSoundOff = false,
                UserPreferencesDisableAllFeedsEmail = false,
                UserPreferencesDisableFollowersEmail = false,
                UserPreferencesDisableProfilePostEmail = false,
                UserPreferencesDisableChangeCommentEmail = false,
                UserPreferencesDisableLaterCommentEmail = false,
                UserPreferencesDisProfPostCommentEmail = false,
                UserPreferencesContentNoEmail = true,
                UserPreferencesContentEmailAsAndWhen = true,
                UserPreferencesApexPagesDeveloperMode = false,
                UserPreferencesHideCSNGetChatterMobileTask = false,
                UserPreferencesDisableMentionsPostEmail = false,
                UserPreferencesDisMentionsCommentEmail = false,
                UserPreferencesHideCSNDesktopTask = false,
                UserPreferencesHideChatterOnboardingSplash = false,
                UserPreferencesHideSecondChatterOnboardingSplash = false,
                UserPreferencesDisCommentAfterLikeEmail = false,
                UserPreferencesDisableLikeEmail = true,
                UserPreferencesSortFeedByComment = true,
                UserPreferencesDisableMessageEmail = false,
                UserPreferencesDisableBookmarkEmail = false,
                UserPreferencesDisableSharePostEmail = false,
                UserPreferencesEnableAutoSubForFeeds = false,
                UserPreferencesDisableFileShareNotificationsForApi = false,
                UserPreferencesShowTitleToExternalUsers = true,
                UserPreferencesShowManagerToExternalUsers = false,
                UserPreferencesShowEmailToExternalUsers = false,
                UserPreferencesShowWorkPhoneToExternalUsers = false,
                UserPreferencesShowMobilePhoneToExternalUsers = false,
                UserPreferencesShowFaxToExternalUsers = false,
                UserPreferencesShowStreetAddressToExternalUsers = false,
                UserPreferencesShowCityToExternalUsers = false,
                UserPreferencesShowStateToExternalUsers = false,
                UserPreferencesShowPostalCodeToExternalUsers = false,
                UserPreferencesShowCountryToExternalUsers = false,
                UserPreferencesShowProfilePicToGuestUsers = false,
                UserPreferencesShowTitleToGuestUsers = false,
                UserPreferencesShowCityToGuestUsers = false,
                UserPreferencesShowStateToGuestUsers = false,
                UserPreferencesShowPostalCodeToGuestUsers = false,
                UserPreferencesShowCountryToGuestUsers = false,
                UserPreferencesHideS1BrowserUI = false,
                UserPreferencesDisableEndorsementEmail = false,
                UserPreferencesPathAssistantCollapsed = false,
                UserPreferencesCacheDiagnostics = false,
                UserPreferencesShowEmailToGuestUsers = false,
                UserPreferencesShowManagerToGuestUsers = false,
                UserPreferencesShowWorkPhoneToGuestUsers = false,
                UserPreferencesShowMobilePhoneToGuestUsers = false,
                UserPreferencesShowFaxToGuestUsers = false,
                UserPreferencesShowStreetAddressToGuestUsers = false,
                UserPreferencesLightningExperiencePreferred = true,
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
                Current_Employee__c = false);
        insert ClientServicesUser;
        PermissionSetAssignment psa1 = new PermissionSetAssignment(PermissionSetId = ps.Id, AssigneeId = ClientServicesUser.Id);
        insert psa1;

        System.runAs(ClientServicesUser) {
            Account loserAccount = new Account(
                    RecordTypeId = getCKARecordTypeID(),
                    Name = 'HUGE LOSER',
                    Type = 'Investment Bank',
                    Website = 'www.loser.org/mif/',
                    CurrencyIsoCode = 'USD',
                    CT_PE__Data_Governance_Status__c = 'New',
                    CT_PE__Migration_Source__c = 'KKR_RIO',
                    Company_Id__c = '12345');
            insert loserAccount;
            //is rio contact
            Contact thisContactLoser = new Contact(
                    RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','External Contact'),
                    CT_PE__Employee_User__c = ClientServicesUser.Id,
                    Portal_Username__c = 'CoolWill',
                    Contact_Id__c = '8842894',
                    AccountId = loserAccount.Id,
                    LastName = 'Loser',
                    FirstName = 'Mc',
                    Email = 'loser@invalid.invalid',
                    Coverage_Team__c = 'CT Admin',
                    Override_Email__c = 'loser@loser.invalid',
                    Title_SearchLayout__c = 'RIO Contact'
            );

            insert thisContactLoser;
            Contact loserContactSOQL = [SELECT Id, Override_Email__c FROM Contact WHERE Id =: thisContactLoser.Id LIMIT 1];
        }

        System.runAs(SystemAdminUser) {
            Account thisAccount = new Account(
                    RecordTypeId = getCKARecordTypeID(),
                    Name = 'SPQR',
                    Type = 'Investment Bank',
                    Website = 'www.spqr.org/mif/',
                    CurrencyIsoCode = 'USD',
                    CT_PE__Data_Governance_Status__c = 'New',
                    CT_PE__Migration_Source__c = 'KKR_RIO',
                    Company_Id__c = '14197');
            insert thisAccount;

            //is a rio contact
            Contact thisContactWinner = new Contact(
                    RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','External Contact'),
                    CT_PE__Employee_User__c = SystemAdminUser.Id,
                    Portal_Username__c = 'CoolWinner',
                    Contact_Id__c = '8842892',
                    AccountId = thisAccount.Id,
                    LastName = 'Merge',
                    FirstName = 'Mc',
                    Email = 'thisContactWinner@invalid.invalid',
                    Coverage_Team__c = 'CT Admin',
                    Override_Email__c = 'thisContactWinner@invalid.invalid',
                    Title_SearchLayout__c = 'RIO Contact'
            );
            Contact thisContactOther = new Contact(
                    RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','External Contact'),
                    AccountId = thisAccount.Id,
                    LastName = 'Other',
                    FirstName = 'Mc',
                    Email = 'thisContactOther@invalid.invalid',
                    CPGContactID__c = 211212,
                    Contact_Id__c = '12121212',
                    Coverage_Team__c = 'CT Admin',
                    Override_Email__c = 'thisContactOther@invalid.invalid',
                    Title_SearchLayout__c = 'RIO Contact'
            );
            
            Contact thisContact1 = new Contact(
                    RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','External Contact'),
                    AccountId = thisAccount.Id,
                    LastName = 'Other1',
                    FirstName = 'Mc1',
                    Email = 'thisContact1@invalid.invalid',
                    CPGContactID__c = 2112121,
                    Contact_Id__c = '121212121',
                    Coverage_Team__c = 'CT Admin',
                    Override_Email__c = 'thisContact1@invalid.invalid',
                    Title_SearchLayout__c = 'RIO Contact'
            );
            
            Contact thisContact2 = new Contact(
                    RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','External Contact'),
                    AccountId = thisAccount.Id,
                    LastName = 'Other2',
                    FirstName = 'Mc2',
                    Email = 'thisContact2@invalid.invalid',
                    CPGContactID__c = 2112122,
                    Contact_Id__c = '121212122',
                    Coverage_Team__c = 'CT Admin',
                    Override_Email__c = 'thisContact2@invalid.invalid',
                    Title_SearchLayout__c = 'RIO Contact'
            );
            
            insert new List<Contact>{thisContactWinner, thisContactOther, thisContact1, thisContact2};

            Contact loserContactSOQL = [SELECT Id, Override_Email__c, Contact_Id__c FROM Contact WHERE Contact_Id__c = '8842894' LIMIT 1];
            Attribute_Group__c attributeGroup = new Attribute_Group__c(
                    Name = 'General Test'
            );
            insert attributeGroup;
            Contact_Attribute_Type__c contactAttributeType = new Contact_Attribute_Type__c(
                    Name = 'Test Type',
                    Source__c = 'CPG',
                    Attribute_Group__c = attributeGroup.Id
            );
            insert contactAttributeType;
            Contact_Attribute_Type__c contactAttributeType1 = new Contact_Attribute_Type__c(
                    Name = 'Test Type1',
                    Source__c = 'RIO',
                    Attribute_Group__c = attributeGroup.Id
            );
            insert contactAttributeType1;
            Contact_Attribute__c contactAttribute1 = new Contact_Attribute__c(
                    CompositeKey__c = thisContactWinner.Contact_Id__c,
                    Name = 'Global Report',
                    Contact__c = thisContactWinner.Id,
                    Contact_Attribute_Type__c = contactAttributeType.Id
            );
            Contact_Attribute__c contactAttribute2 = new Contact_Attribute__c(
                    CompositeKey__c = loserContactSOQL.Contact_Id__c,
                    Name = 'Local Report',
                    Contact__c = loserContactSOQL.Id,
                    Contact_Attribute_Type__c = contactAttributeType1.Id
            );
            Contact_Attribute__c contactAttribute3 = new Contact_Attribute__c(
                    CompositeKey__c = thisContact1.Contact_Id__c,
                    Name = 'Local Report1',
                    Contact__c = thisContact1.Id,
                    Contact_Attribute_Type__c = contactAttributeType1.Id
            );
            Contact_Attribute__c contactAttribute4 = new Contact_Attribute__c(
                    CompositeKey__c = thisContact2.Contact_Id__c,
                    Name = 'Local Report2',
                    Contact__c = thisContact2.Id,
                    Contact_Attribute_Type__c = contactAttributeType1.Id
            );
            insert new List<Contact_Attribute__c>{contactAttribute1, contactAttribute2, contactAttribute3, contactAttribute4};

            List<Contact_Merge_Request__c> ContactMergeRequestList = new List<Contact_Merge_Request__c>();
            Contact_Merge_Request__c newContactMerge = new Contact_Merge_Request__c();
            newContactMerge.Approval_Status__c = 'Approve';
            newContactMerge.Requestor__c = thisContactOther.Id;
            newContactMerge.Survivor_Contact__c = thisContactWinner.Id;
            newContactMerge.Subsumed_Contact__c = loserContactSOQL.Id;
            
            Contact_Merge_Request__c newContactMerge1 = new Contact_Merge_Request__c();
            newContactMerge1.Approval_Status__c = 'Approve';
            newContactMerge1.Requestor__c = thisContactOther.Id;
            newContactMerge1.Survivor_Contact__c = thisContact1.Id;
            newContactMerge1.Subsumed_Contact__c = thisContact2.Id;
            insert newContactMerge1;
            
            Contact_Merge_Request__c newContactMerge2 = new Contact_Merge_Request__c();
            newContactMerge2.Approval_Status__c = 'Approve';
            newContactMerge2.Requestor__c = thisContactOther.Id;
            newContactMerge2.Survivor_Contact__c = thisContact1.Id;
            newContactMerge2.Subsumed_Contact__c = thisContact1.Id;
            try{
              insert newContactMerge2;
            }
            catch(AuraHandledException e){
                 system.assertEquals(e.getMessage().contains('Script'), true);                
            }
            catch(DmlException de){
                system.assertEquals(de.getMessage().contains('Insert failed'), true);
            }
            
            ContactMergeRequestList.add(newContactMerge);
            Test.startTest();
            System.debug(newContactMerge);
            MergeContactController.mergeContacts(ContactMergeRequestList);
            MergeContactController.getContactDetails(thisContactWinner.Id);
            MergeContactController.getUserContact(ClientServicesUser.Id);
            Test.stopTest();

            Assert.areEqual(0, [SELECT Id FROM Contact WHERE Contact_Id__c = '8842894'].size(), 'Contact was merged away');
            Assert.areEqual(3, [SELECT Id FROM Contact_Attribute__c].size(), 'One contact attribute remaining');

        }
    }

    /**
    * @description
    * @author william.hawkins@cloudtheoryinc.com | 2020-11-23
    **/
    @IsTest
    private static void Test_ContactMergeHandlerBEFOREINSERT() {

        Profile SystemAdminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator'];
        UserRole userRole = [SELECT Id, Name FROM UserRole WHERE DeveloperName = 'Client_Services'];
        User SystemAdminUser = new User(
                Username = 'ctadmin@kkr.com.invalid',
                LastName = 'Admin',
                FirstName = 'CT',
                Email = 'ctadmin@kkr.com.invalid',
                Alias = 'wde',
                IsActive = true,
                TimeZoneSidKey = 'Europe/London',
                UserRoleId = userRole.Id,
                LocaleSidKey = 'en_US',
                ReceivesInfoEmails = true,
                ReceivesAdminInfoEmails = true,
                EmailEncodingKey = 'ISO-8859-1',
                DefaultCurrencyIsoCode = 'USD',
                CurrencyIsoCode = 'USD',
                ProfileId = SystemAdminProfile.Id,
                LanguageLocaleKey = 'en_US',
                ForecastEnabled = false,
                DigestFrequency = 'D',
                DefaultGroupNotificationFrequency = 'N',
                CT_PE__Bypass_User_Validations__c = false,
                Office_Code__c = '27',
                Superuser__c = false,
                Regenerate_Entitlement_Membership__c = false,
                Employee_Id__c = 'ewfwefweffwe',
                Current_Employee__c = false,
                HRDM_Id__c = 'XYZ',
                Is_PE__c = false,
                No_UEM_Access__c = false);

        insert SystemAdminUser;

        UserRole userRoleClientService = [SELECT Id, Name FROM UserRole WHERE DeveloperName = 'Client_Services'];
        Profile ClientServiceProfile = [SELECT Id FROM Profile WHERE Name = 'Client Services'];
        User ClientServicesUser = new User(
                Username = 'client.services@kkr.com.invalid',
                LastName = 'Services',
                FirstName = 'Client',
                Title = 'Member',
                Email = 'client.services.dev@kkr.com.invalid',
                EmailPreferencesAutoBcc = true,
                EmailPreferencesAutoBccStayInTouch = false,
                EmailPreferencesStayInTouchReminder = true,
                Alias = 'cserv',
                IsActive = true,
                TimeZoneSidKey = 'America/New_York',
                UserRoleId = userRoleClientService.Id,
                LocaleSidKey = 'en_US',
                ReceivesInfoEmails = true,
                ReceivesAdminInfoEmails = true,
                EmailEncodingKey = 'ISO-8859-1',
                DefaultCurrencyIsoCode = 'USD',
                CurrencyIsoCode = 'USD',
                ProfileId = ClientServiceProfile.Id,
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
                Current_Employee__c = false);
        insert ClientServicesUser;
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE PermissionSet.Name = 'Contact_Merge' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment(PermissionSetId = ps.Id, AssigneeId = ClientServicesUser.Id);
        insert psa;

        System.runAs(ClientServicesUser) {
            Account loserAccount = new Account(
                    RecordTypeId = getCKARecordTypeID(),
                    Name = 'HUGE LOSER',
                    Type = 'Investment Bank',
                    Website = 'www.loser.org/mif/',
                    CurrencyIsoCode = 'USD',
                    CT_PE__Data_Governance_Status__c = 'New',
                    CT_PE__Migration_Source__c = 'KKR_RIO',
                    Company_Id__c = '12345');
            insert loserAccount;
            Contact thisContactLoser = new Contact(
                    AccountId = loserAccount.Id,
                    LastName = 'Loser',
                    FirstName = 'Mc',
                    Email = 'loser@invalid.invalid',
                    Contact_Id__c = '11056288',
                    Coverage_Team__c = 'CT Admin',
                    Override_Email__c = 'loser@loser.invalid',
                    Web_Access__c = false,
                    Title_SearchLayout__c = 'RIO Contact');
            Contact thisContactLoser2 = thisContactLoser.clone();
            thisContactLoser2.Contact_Id__c = '1105628';
            Contact thisContactLoser3 = thisContactLoser.clone();
            thisContactLoser3.Contact_Id__c = '110562888';
            insert new List<Contact> {thisContactLoser, thisContactLoser2, thisContactLoser3};
            Contact loserContactSOQL = [SELECT Id, Override_Email__c FROM Contact WHERE Contact_Id__c LIKE '110562%' LIMIT 1];
            System.debug(loserContactSOQL);
        }

        System.runAs(SystemAdminUser) {
            Account thisAccount = new Account(
                    RecordTypeId = getCKARecordTypeID(),
                    Name = 'SPQR',
                    Type = 'Investment Bank',
                    Website = 'www.spqr.org/mif/',
                    CurrencyIsoCode = 'USD',
                    CT_PE__Data_Governance_Status__c = 'New',
                    CT_PE__Migration_Source__c = 'KKR_RIO',
                    Company_Id__c = '14197');
            insert thisAccount;

            List<Contact> ContactList = new List<Contact>();
            Contact thisContactWinner = new Contact(
                    AccountId = thisAccount.Id,
                    LastName = 'Merge',
                    FirstName = 'Mc',
                    Email = 'invalid@invalid.invalid',
                    CPGContactID__c = 2221,
                    Contact_Id__c = '110562',
                    Coverage_Team__c = 'CT Admin',
                    Override_Email__c = 'invalid@invalid.invalid',
                    Web_Access__c = false,
                    Title_SearchLayout__c = 'RIO Contact');
            Contact thisContactOther = new Contact(
                    AccountId = thisAccount.Id,
                    LastName = 'Other',
                    FirstName = 'Mc',
                    Email = 'other@invalid.invalid',
                    CPGContactID__c = 211212,
                    Contact_Id__c = '12121212',
                    Coverage_Team__c = 'CT Admin',
                    Override_Email__c = '212@invalid.invalid',
                    Web_Access__c = false,
                    Title_SearchLayout__c = 'RIO Contact');
            ContactList.add(thisContactWinner);
            ContactList.add(thisContactOther);
            insert ContactList;
            System.debug([SELECT Id, Override_Email__c FROM Contact]);

            List<Contact> loserContacts = [SELECT Id, Override_Email__c FROM Contact WHERE Contact_Id__c LIKE '110562%' AND Id != :thisContactWinner.Id];
            Set<Contact> contactsToTest = new Set<Contact>();
            for(Contact currentContact : loserContacts) {
                contactsToTest.add(currentContact);
            }
            List<Contact_Merge_Request__c> ContactMergeRequestList = new List<Contact_Merge_Request__c>();
            for(Contact loserContactSOQL : contactsToTest) {
                Contact_Merge_Request__c newContactMerge = new Contact_Merge_Request__c();
                newContactMerge.Approval_Status__c = 'Approve';
                newContactMerge.Requestor__c = thisContactOther.Id;
                newContactMerge.Survivor_Contact__c = thisContactWinner.Id;
                newContactMerge.Subsumed_Contact__c = loserContactSOQL.Id;
                ContactMergeRequestList.add(newContactMerge);
            }
            Test.startTest();
            MergeContactController.mergeContacts(ContactMergeRequestList);
            MergeContactController.getContactDetails(thisContactWinner.Id);
            MergeContactController.getUserContact(ClientServicesUser.Id);
            Test.stopTest();
            System.assertEquals(1, [SELECT Id FROM Contact WHERE Contact_Id__c = '11056288'].size());
        }
    }
    /**
    * @description
    * @author william.hawkins@cloudtheoryinc.com | 2021-01-05
    **/
    @IsTest
    private static void Test_ContactMergeRequestUpdateApproved() {

        Profile SystemAdminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator'];
        UserRole userrole = [SELECT Id, Name FROM UserRole WHERE DeveloperName = 'Client_Services'];
        User SystemAdminUser = new User(
                Username = 'ctadmin@kkr.com.invalid',
                LastName = 'Admin',
                FirstName = 'CT',
                Email = 'ctadmin@kkr.com.invalid',
                Alias = 'wde',
                IsActive = true,
                TimeZoneSidKey = 'Europe/London',
                UserRoleId = userRole.Id,
                LocaleSidKey = 'en_US',
                ReceivesInfoEmails = true,
                ReceivesAdminInfoEmails = true,
                EmailEncodingKey = 'ISO-8859-1',
                DefaultCurrencyIsoCode = 'USD',
                CurrencyIsoCode = 'USD',
                ProfileId = SystemAdminProfile.Id,
                LanguageLocaleKey = 'en_US',
                ForecastEnabled = false,
                DigestFrequency = 'D',
                DefaultGroupNotificationFrequency = 'N',
                CT_PE__Bypass_User_Validations__c = false,
                Office_Code__c = '27',
                Superuser__c = false,
                Regenerate_Entitlement_Membership__c = false,
                Employee_Id__c = 'ewfwefweffwe',
                Current_Employee__c = false,
                HRDM_Id__c = 'XYZ',
                Is_PE__c = false,
                No_UEM_Access__c = false);

        insert SystemAdminUser;
        UserRole userroleClientService = [SELECT Id, Name FROM UserRole WHERE DeveloperName = 'Client_Services'];
        Profile ClientServiceProfile = [SELECT Id FROM Profile WHERE Name = 'Client Services'];
        User ClientServicesUser = new User(
                Username = 'client.services@kkr.com.invalid',
                LastName = 'Services',
                FirstName = 'Client',
                Title = 'Member',
                Email = 'client.services.dev@kkr.com.invalid',
                Alias = 'cserv',
                IsActive = true,
                TimeZoneSidKey = 'America/New_York',
                UserRoleId = userroleClientService.Id,
                LocaleSidKey = 'en_US',
                ReceivesInfoEmails = true,
                ReceivesAdminInfoEmails = true,
                EmailEncodingKey = 'ISO-8859-1',
                DefaultCurrencyIsoCode = 'USD',
                CurrencyIsoCode = 'USD',
                ProfileId = ClientServiceProfile.Id,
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
                Current_Employee__c = false);
        insert ClientServicesUser;

        System.runAs(ClientServicesUser) {
            Account loserAccount = new Account(
                    RecordTypeId = getCKARecordTypeID(),
                    Name = 'HUGE LOSER',
                    Type = 'Investment Bank',
                    Website = 'www.loser.org/mif/',
                    CurrencyIsoCode = 'USD',
                    CT_PE__Data_Governance_Status__c = 'New',
                    CT_PE__Migration_Source__c = 'KKR_RIO',
                    Company_Id__c = '12345');
            insert loserAccount;
            Contact thisContactLoser = new Contact(
                    RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','External Contact'),
                    CT_PE__Employee_User__c = ClientServicesUser.Id,
                    Portal_Username__c = 'CoolWill',
                    Contact_Id__c = '8842894',
                    AccountId = loserAccount.Id,
                    LastName = 'Loser',
                    FirstName = 'Mc',
                    Email = 'loser@invalid.invalid',
                    Coverage_Team__c = 'CT Admin',
                    Override_Email__c = 'loser@loser.invalid',
                    Title_SearchLayout__c = 'RIO Contact');

            insert thisContactLoser;
            Contact loserContactSOQL = [SELECT Id, Override_Email__c FROM Contact WHERE Id = :thisContactLoser.Id LIMIT 1];
            System.debug(loserContactSOQL);
        }

        System.runAs(SystemAdminUser) {
            Account thisAccount = new Account(
                    RecordTypeId = getCKARecordTypeID(),
                    Name = 'SPQR',
                    Type = 'Investment Bank',
                    Website = 'www.spqr.org/mif/',
                    CurrencyIsoCode = 'USD',
                    CT_PE__Data_Governance_Status__c = 'New',
                    CT_PE__Migration_Source__c = 'KKR_RIO',
                    Company_Id__c = '14197');
            insert thisAccount;

            List<Contact> ContactList = new List<Contact>();
            Contact thisContactWinner = new Contact(
                    RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','External Contact'),
                    CT_PE__Employee_User__c = SystemAdminUser.Id,
                    Portal_Username__c = 'CoolWinner',
                    Contact_Id__c = '8842892',
                    AccountId = thisAccount.Id,
                    LastName = 'Merge',
                    FirstName = 'Mc',
                    Email = 'invalid@invalid.invalid',
                    Coverage_Team__c = 'CT Admin',
                    Override_Email__c = 'invalid@invalid.invalid',
                    Title_SearchLayout__c = 'RIO Contact');
            Contact thisContactOther = new Contact(
                    RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','External Contact'),
                    AccountId = thisAccount.Id,
                    LastName = 'Other',
                    FirstName = 'Mc',
                    Email = 'other@invalid.invalid',
                    CPGContactID__c = 211212,
                    Contact_Id__c = '12121212',
                    Coverage_Team__c = 'CT Admin',
                    Override_Email__c = '212@invalid.invalid',
                    Title_SearchLayout__c = 'RIO Contact');
            ContactList.add(thisContactWinner);
            ContactList.add(thisContactOther);
            insert ContactList;
            System.debug([SELECT Id, Override_Email__c FROM Contact]);

            Contact loserContactSOQL = [SELECT Id, Override_Email__c FROM Contact WHERE Portal_Username__c = 'CoolWill' LIMIT 1];

            Contact_Merge_Request__c newContactMerge = new Contact_Merge_Request__c();
            newContactMerge.Approval_Status__c = 'Pending';
            newContactMerge.Requestor__c = thisContactOther.Id;
            newContactMerge.Survivor_Contact__c = thisContactWinner.Id;
            newContactMerge.Subsumed_Contact__c = loserContactSOQL.Id;
            insert newContactMerge;

            Test.startTest();
                newContactMerge.Approval_Status__c = 'Reject';
                update newContactMerge;
            Test.stopTest();

            System.assertEquals(1, [SELECT Id FROM Contact_Merge_Request__c WHERE Requestor__c =: thisContactOther.Id].size());

        }


    }
    /**
     * @description
     * @author william.hawkins@cloudtheoryinc.com | 2021-01-05
     **/
    @IsTest
    private static void Test_ContactMergeIntegrationPRE() {
            Account loserAccount = new Account(
                    RecordTypeId = getCKARecordTypeID(),
                    Name = 'HUGE LOSER',
                    Type = 'Investment Bank',
                    Website = 'www.loser.org/mif/',
                    CurrencyIsoCode = 'USD',
                    CT_PE__Data_Governance_Status__c = 'New',
                    CT_PE__Migration_Source__c = 'KKR_RIO',
                    Company_Id__c = '12345');
            insert loserAccount;
            Contact thisContactLoser = new Contact(
                    RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','External Contact'),
                    Portal_Username__c = 'CoolWill',
                    Contact_Id__c = '8842894',
                    AccountId = loserAccount.Id,
                    LastName = 'Loser',
                    FirstName = 'Mc',
                    Email = 'loser@invalid.invalid',
                    Coverage_Team__c = 'CT Admin',
                    Override_Email__c = 'loser@loser.invalid',
                    Title_SearchLayout__c = 'RIO Contact');
            insert thisContactLoser;
            Contact loserContactSOQL = [SELECT Id, RecordTypeId FROM Contact WHERE Id = :thisContactLoser.Id LIMIT 1];
            System.debug(loserContactSOQL);

            Account thisAccount = new Account(
                    RecordTypeId = getCKARecordTypeID(),
                    Name = 'SPQR',
                    Type = 'Investment Bank',
                    Website = 'www.spqr.org/mif/',
                    CurrencyIsoCode = 'USD',
                    CT_PE__Data_Governance_Status__c = 'New',
                    CT_PE__Migration_Source__c = 'KKR_RIO',
                    Company_Id__c = '14197');
            insert thisAccount;

            List<Contact> ContactList = new List<Contact>();
            Contact thisContactWinner = new Contact(
                    RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','CPG Contact'),
                    Portal_Username__c = 'CoolWinner',
                    Contact_Id__c = '8842892',
                    AccountId = thisAccount.Id,
                    LastName = 'Merge',
                    FirstName = 'Mc',
                    Email = 'invalid@invalid.invalid',
                    Coverage_Team__c = 'CT Admin',
                    Override_Email__c = 'invalid@invalid.invalid',
                    Title_SearchLayout__c = 'RIO Contact');
            Contact thisContactOther = new Contact(
                    RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','CPG Contact'),
                    AccountId = thisAccount.Id,
                    LastName = 'Other',
                    FirstName = 'Mc',
                    Email = 'other@invalid.invalid',
                    CPGContactID__c = 211212,
                    Contact_Id__c = '12121212',
                    Coverage_Team__c = 'CT Admin',
                    Override_Email__c = '212@invalid.invalid',
                    Title_SearchLayout__c = 'RIO Contact');
            ContactList.add(thisContactWinner);
            ContactList.add(thisContactOther);
            insert ContactList;
            System.debug([SELECT Id, Override_Email__c FROM Contact]);

            Test.startTest();
                Contact_Merge_Request__c newContactMerge = new Contact_Merge_Request__c();
                newContactMerge.Approval_Status__c = 'Pending';
                newContactMerge.Requestor__c = thisContactOther.Id;
                newContactMerge.Survivor_Contact__c = thisContactWinner.Id;
                newContactMerge.Subsumed_Contact__c = thisContactLoser.Id;
            newContactMerge.Originating_App__c = 'CPGC+';
                insert newContactMerge;
            Contact_Merge_Request__c newContactMerge1 = new Contact_Merge_Request__c();
                newContactMerge1.Approval_Status__c = 'Pending';
                newContactMerge1.Requestor__c = thisContactOther.Id;
                newContactMerge1.Survivor_Contact__c = thisContactWinner.Id;
                newContactMerge1.Subsumed_Contact__c = thisContactWinner.Id;
            	newContactMerge1.Originating_App__c = 'CPGC+';
        	try {
                insert newContactMerge1;
            }
            catch(Exception e) {
                
            }
            Test.stopTest();
            System.debug([SELECT Id, Name, Contact_Id__c FROM Contact]);

            System.assertEquals(1, [SELECT Id FROM Contact WHERE Contact_Id__c = '8842892'].size());
    }
    /**
     * @description
     * @author william.hawkins@cloudtheoryinc.com | 2021-01-05
     **/
    @IsTest
    private static void Test_ContactMergeIntegrationApproved() {
        Account loserAccount = new Account(
                RecordTypeId = getCKARecordTypeID(),
                Name = 'HUGE LOSER',
                Type = 'Investment Bank',
                Website = 'www.loser.org/mif/',
                CurrencyIsoCode = 'USD',
                CT_PE__Data_Governance_Status__c = 'New',
                CT_PE__Migration_Source__c = 'KKR_RIO',
                Company_Id__c = '12345');
        insert loserAccount;
        Contact thisContactLoser = new Contact(
                RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','CPG Contact'),
                Portal_Username__c = 'CoolWill',
                Contact_Id__c = '8842894',
                AccountId = loserAccount.Id,
                LastName = 'Loser',
                FirstName = 'Mc',
                Email = 'loser@invalid.invalid',
                Coverage_Team__c = 'CT Admin',
                Override_Email__c = 'loser@loser.invalid',
                Title_SearchLayout__c = 'RIO Contact');

        insert thisContactLoser;
        Contact loserContactSOQL = [SELECT Id, RecordTypeId FROM Contact WHERE Id =:thisContactLoser.Id LIMIT 1];
        System.debug(loserContactSOQL);


        Account thisAccount = new Account(
                RecordTypeId = getCKARecordTypeID(),
                Name = 'SPQR',
                Type = 'Investment Bank',
                Website = 'www.spqr.org/mif/',
                CurrencyIsoCode = 'USD',
                CT_PE__Data_Governance_Status__c = 'New',
                CT_PE__Migration_Source__c = 'KKR_RIO',
                Company_Id__c = '14197');
        insert thisAccount;

        List<Contact> ContactList = new List<Contact>();
        Contact thisContactWinner = new Contact(
                RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','External Contact'),
                Portal_Username__c = 'CoolWinner',
                Contact_Id__c = '8842892',
                AccountId = thisAccount.Id,
                LastName = 'Merge',
                FirstName = 'Mc',
                Email = 'invalid@invalid.invalid',
                Coverage_Team__c = 'CT Admin',
                Override_Email__c = 'invalid@invalid.invalid',
                Title_SearchLayout__c = 'RIO Contact');
        Contact thisContactOther = new Contact(
                RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','CPG Contact'),
                AccountId = thisAccount.Id,
                LastName = 'Other',
                FirstName = 'Mc',
                Email = 'other@invalid.invalid',
                CPGContactID__c = 211212,
                Contact_Id__c = '12121212',
                Coverage_Team__c = 'CT Admin',
                Override_Email__c = '212@invalid.invalid',
                Title_SearchLayout__c = 'RIO Contact');
        ContactList.add(thisContactWinner);
        ContactList.add(thisContactOther);
        insert ContactList;
        System.debug([SELECT Id, Override_Email__c FROM Contact]);

        Test.startTest();
        Contact_Merge_Request__c newContactMerge = new Contact_Merge_Request__c();
        newContactMerge.Approval_Status__c = 'Pending';
        newContactMerge.Requestor__c = thisContactOther.Id;
        newContactMerge.Survivor_Contact__c = thisContactWinner.Id;
        newContactMerge.Subsumed_Contact__c = thisContactLoser.Id;
        insert newContactMerge;
        Test.stopTest();
        System.debug([SELECT Id, Name FROM Contact]);

        System.assertEquals(1, [SELECT Id FROM Contact WHERE Contact_Id__c = '8842894'].size());
    }

    /**
     * @description
     * @author william.hawkins@cloudtheoryinc.com | 2021-01-05
     **/
    @IsTest
    private static void Test_ContactMergeIntegrationCPG() {
        Account loserAccount = new Account(
                RecordTypeId = getCKARecordTypeID(),
                Name = 'HUGE LOSER',
                Type = 'Investment Bank',
                Website = 'www.loser.org/mif/',
                CurrencyIsoCode = 'USD',
                CT_PE__Data_Governance_Status__c = 'New',
                CT_PE__Migration_Source__c = 'KKR_RIO',
                Company_Id__c = '12345');
        insert loserAccount;
        Contact thisContactLoser = new Contact(
                RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','CPG Contact'),
                Portal_Username__c = 'CoolWill',
                Contact_Id__c = '8842894',
                AccountId = loserAccount.Id,
                LastName = 'Loser',
                FirstName = 'Mc',
                Email = 'loser@invalid.invalid',
                Coverage_Team__c = 'CT Admin',
                Override_Email__c = 'loser@loser.invalid',
                Title_SearchLayout__c = 'RIO Contact');

        insert thisContactLoser;
        Contact loserContactSOQL = [SELECT Id, RecordTypeId FROM Contact WHERE Id =: thisContactLoser.Id LIMIT 1];
        System.debug(loserContactSOQL);


        Account thisAccount = new Account(
                RecordTypeId = getCKARecordTypeID(),
                Name = 'SPQR',
                Type = 'Investment Bank',
                Website = 'www.spqr.org/mif/',
                CurrencyIsoCode = 'USD',
                CT_PE__Data_Governance_Status__c = 'New',
                CT_PE__Migration_Source__c = 'KKR_RIO',
                Company_Id__c = '14197');
        insert thisAccount;

        List<Contact> ContactList = new List<Contact>();
        Contact thisContactWinner = new Contact(
                RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','CPG Contact'),
                Portal_Username__c = 'CoolWinner',
                Contact_Id__c = '8842892',
                AccountId = thisAccount.Id,
                LastName = 'Merge',
                FirstName = 'Mc',
                Email = 'invalid@invalid.invalid',
                Coverage_Team__c = 'CT Admin',
                Override_Email__c = 'invalid@invalid.invalid',
                Title_SearchLayout__c = 'RIO Contact');
        Contact thisContactOther = new Contact(
                RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','CPG Contact'),
                AccountId = thisAccount.Id,
                LastName = 'Other',
                FirstName = 'Mc',
                Email = 'other@invalid.invalid',
                CPGContactID__c = 211212,
                Contact_Id__c = '12121212',
                Coverage_Team__c = 'CT Admin',
                Override_Email__c = '212@invalid.invalid',
                Title_SearchLayout__c = 'RIO Contact');
        ContactList.add(thisContactWinner);
        ContactList.add(thisContactOther);
        insert ContactList;
        System.debug([SELECT Id, Override_Email__c FROM Contact]);

        Test.startTest();
        Contact_Merge_Request__c newContactMerge = new Contact_Merge_Request__c();
        newContactMerge.Approval_Status__c = 'Pending';
        newContactMerge.Requestor__c = thisContactOther.Id;
        newContactMerge.Survivor_Contact__c = thisContactWinner.Id;
        newContactMerge.Subsumed_Contact__c = thisContactLoser.Id;
        insert newContactMerge;
        Test.stopTest();
        System.debug([SELECT Id, Name FROM Contact]);

        System.assertEquals(1, [SELECT Id FROM Contact WHERE Contact_Id__c = '8842894'].size());
    }

    //test null behavior
    @IsTest
    static void testNullAndWinner() {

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
                        Name = 'HUGE LOSER',
                        Type = 'Investment Bank',
                        Website = 'www.loser.org/mif/',
                        CurrencyIsoCode = 'USD',
                        CT_PE__Data_Governance_Status__c = 'New',
                        CT_PE__Migration_Source__c = 'KKR_RIO',
                        Company_Id__c = '12345'
                );

                Account secondAccount = new Account(
                        RecordTypeId = getCKARecordTypeID(),
                        Name = 'SPQR',
                        Type = 'Investment Bank',
                        Website = 'www.spqr.org/mif/',
                        CurrencyIsoCode = 'USD',
                        CT_PE__Data_Governance_Status__c = 'New',
                        CT_PE__Migration_Source__c = 'KKR_RIO',
                        Company_Id__c = '141917'
                );

                Account thirdAccount = new Account(
                        RecordTypeId = getCKARecordTypeID(),
                        Name = 'SPQR2',
                        Type = 'Investment Bank2',
                        Website = 'www.spqr.org/mif/',
                        CurrencyIsoCode = 'USD',
                        CT_PE__Data_Governance_Status__c = 'New',
                        CT_PE__Migration_Source__c = 'KKR_RIO',
                        Company_Id__c = '1419170'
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
                MergeContactController.mergeContacts(new List<Contact_Merge_Request__c> {newMerge});

                Contact rioContact = new Contact(
                        RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','FA Contact'),
                        Contact_Id__c = '8842892123',
                        AccountId = acc.Id,
                        LastName = 'Rio',
                        FirstName = 'Contact',
                        Email = 'rioContact1@invalid.invalid',
                        Portal_Email__c = 'rioContact1@invalid.invalid',
                        Web_Access__c = false,
                      RIO_Override__c = true,
                      Archived__c = false,
                      Deleted__c = false
                );

                Contact externalContact = new Contact(
                        RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','FA Contact'),
                        AccountId = acc.Id,
                        LastName = 'Other',
                        FirstName = 'Mc',
                        Email = 'externalContact1@invalid.invalid',
                        CPGContactID__c = 211212123,
                        Contact_Id__c = '12121212123',
                        CT_PE__Email_2__c = 'externalContact1@invalid.invalid',
                        Personal_Email__c = 'externalContact1@invalid.invalid',
                        CT_PE__Email_3__c = 'externalContact1@invalid.invalid',
                        CT_PE__Email_4__c = 'externalContact1@invalid.invalid',
                        CT_PE__Office__c = office.Id,
                        Data_Link2__DDL_RepID__c = 'testingmergeEx',
                        //CRD__c = 'testingmergeEx',
                        Data_Link2__DDL_FirmID__c = 'datalink2',
                        Portal_Email__c = 'externalContact1@kkr.com.invalid',
                        Portal_Username__c = 'externalContact1@kkr.com.invalid',
                        Wealth_Team__c = wt.Id,
                        DoNotCall = true,
                        HasOptedOutOfEmail = true,
                        Grade__c = 'A',
                        MailingCity = 'Newark',
                        MailingCountry = 'United States',
                        MailingStreet = '49 Washington St',
                        MailingState = 'New Jersey',
                        MailingPostalCode = '07102',
                        Web_Access__c = false,
                      RIO_Override__c = true,
                      Archived__c = false,
                      Deleted__c = false
                );

                Contact faContact1 = new Contact(
                        RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','FA Contact'),
                        Contact_Id__c = '88428921231',
                        AccountId = thirdAccount.Id,
                        LastName = 'FA',
                        FirstName = 'Contact1',
                        Email = 'faContact1@invalid.invalid',
                        Portal_Email__c = 'faContact1@invalid.invalid',
                        Web_Access__c = false
                );

                Contact faContact2 = new Contact(
                        RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','External Contact'),
                        AccountId = secondAccount.Id,
                        LastName = 'FA',
                        FirstName = 'Contact 2',
                        Email = 'faContact2@invalid.invalid',
                        CPGContactID__c = 2112121231,
                        Contact_Id__c = '121212121231',
                        CT_PE__Email_2__c = 'faContact2@invalid.invalid',
                        Personal_Email__c = 'faContact2@invalid.invalid',
                        CT_PE__Email_3__c = 'faContact2@invalid.invalid',
                        CT_PE__Email_4__c = 'faContact2@invalid.invalid',
                        CT_PE__Office__c = office.Id,
                        Data_Link2__DDL_RepID__c = 'testingmerge',
                        //CRD__c = 'testingmergeFA2',
                        Data_Link2__DDL_FirmID__c = 'datalink2',
                        Portal_Email__c = 'faContact2@kkr.com.invalid',
                        Portal_Username__c = 'faContact2@kkr.com.invalid',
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

                system.debug(externalContact);

                insert new List<Contact> {
                        externalContact, rioContact, faContact1, faContact2
                };

                AccountContactRelation relation2 = new AccountContactRelation(
                        AccountId = acc.Id,
                        ContactId = faContact2.Id
                );
                insert relation2;

                Contact_Merge_Request__c secondMerge = new Contact_Merge_Request__c(
                        Approval_Status__c = 'Approve',
                        Survivor_Contact__c = rioContact.Id,
                        Subsumed_Contact__c = externalContact.Id,
                        Requestor__c = thisContactWinner.Id,
                        Convert_to_FA_Contact__c = true
                );

                Contact_Merge_Request__c thirdMerge = new Contact_Merge_Request__c(
                        Approval_Status__c = 'Approve',
                        Survivor_Contact__c = faContact1.Id,
                        Subsumed_Contact__c = faContact2.Id,
                        Requestor__c = externalContact.Id
                );

                insert thirdMerge;
                insert secondMerge;

                Contact faContact3 = new Contact(
                        RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','FA Contact'),
                        Contact_Id__c = '884289212311',
                        AccountId = thirdAccount.Id,
                        LastName = 'FA',
                        FirstName = 'Contact3',
                        Email = 'invalid@invalid.invalid1',
                        Web_Access__c = false
                );
                insert faContact3;

                Contact mergeWinner = ContactMergeHandler.determineWinner(externalContact, rioContact, secondMerge);
                Contact secondWinner = ContactMergeHandler.determineWinner(faContact1, faContact2, secondMerge);
                Contact thirdWinner = ContactMergeHandler.determineWinner(thisContactWinner, externalContact, secondMerge);
                Contact fourthWinner = ContactMergeHandler.determineWinner(thisContactWinner, externalContact, secondMerge);
                Contact fifthWinner = ContactMergeHandler.determineWinner(faContact1, faContact3, secondMerge);

                Test.stopTest();

                //values not transferred
                Assert.areEqual(thisContactWinner.CT_PE__Email_2__c, null, 'null');
                Assert.areEqual(thisContactWinner.Personal_Email__c, null, 'null');
                Assert.areEqual(thisContactWinner.CT_PE__Email_3__c, null, 'null');
                Assert.areEqual(thisContactWinner.CT_PE__Email_4__c, null, 'null');
                Assert.areEqual(thisContactWinner.CT_PE__Office__c, null, 'null');
                Assert.areEqual(thisContactWinner.Data_Link2__DDL_RepID__c, null, 'null');
                Assert.areEqual(thisContactWinner.CRD__c, null, 'null');
                Assert.areEqual(thisContactWinner.Data_Link2__DDL_FirmID__c, null, 'null');
                Assert.areEqual(thisContactWinner.Portal_Email__c, null, 'null');
                Assert.areEqual(thisContactWinner.Portal_Username__c, null, 'null');
                Assert.areEqual(thisContactWinner.Wealth_Team__c, null, 'null');
                Assert.areEqual(thisContactWinner.DoNotCall, false, 'false');
                Assert.areEqual(thisContactWinner.HasOptedOutOfEmail, false, 'false');
                Assert.areEqual(thisContactWinner.Grade__c, null, 'null');
                Assert.areEqual(thisContactWinner.MailingCity, null, 'null');
                Assert.areEqual(thisContactWinner.MailingCountry, null, 'null');
                Assert.areEqual(thisContactWinner.MailingStreet, null, 'null');
                Assert.areEqual(thisContactWinner.MailingState, null, 'null');
                Assert.areEqual(thisContactWinner.MailingPostalCode, null, 'null');

        }
    }

    //test MergeController.sendMergeRequestEmail
    @IsTest
    static void testCPGEmailSend() {

        Account thisAccount = new Account(
                RecordTypeId = getCKARecordTypeID(),
                Name = 'SPQR',
                Type = 'Investment Bank',
                Website = 'www.spqr.org/mif/',
                CurrencyIsoCode = 'USD',
                CT_PE__Data_Governance_Status__c = 'New',
                CT_PE__Migration_Source__c = 'KKR_RIO',
                Company_Id__c = '14197'
        );
        insert thisAccount;

        List<Contact> ContactList = new List<Contact>();

        //is a rio contact
        Contact thisContactWinner = new Contact(
                RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','FA Contact'),
                Portal_Username__c = 'CoolWinner',
                Contact_Id__c = '884289277',
                AccountId = thisAccount.Id,
                LastName = 'Mergenull',
                FirstName = 'Mc',
                Email = 'invalid@invalid.invalid',
                Override_Email__c = 'invalid@invalid.invalid',
                Title_SearchLayout__c = 'RIO Contact');
        Contact thisContactOther = new Contact(
                RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','External Contact'),
                AccountId = thisAccount.Id,
                LastName = 'Other',
                FirstName = 'Mc',
                Email = 'other@invalid.invalid',
                CPGContactID__c = 21121212,
                Contact_Id__c = '12121212asd',
                Override_Email__c = '212123@invalid.invalid',
                Title_SearchLayout__c = 'RIO Contact');
        ContactList.add(thisContactWinner);
        ContactList.add(thisContactOther);
        insert ContactList;

        Test.startTest();
        MergeContactController.sendMergeRequestEmail(thisContactWinner.Id, thisContactOther.Id);
        Test.stopTest();

        EmailMessage message = [SELECT Id, ToAddress FROM EmailMessage WHERE ToAddress =: UserInfo.getUserEmail() LIMIT 1];
        Assert.areEqual(UserInfo.getUserEmail(), message.ToAddress, '1 email sent to running user');
    }
}