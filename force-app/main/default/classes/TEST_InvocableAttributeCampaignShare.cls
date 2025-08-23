/****************************************************************
* @Author Anand Vijayakumar (anand.vijayakumar@investorflow.com)
* @date 2023-03-01
* @group Test Class for InvocableAttributeCampaignShare
* @description shares campaigns to users, if necessary
****************************************************************/

@IsTest(IsParallel=false)
public without sharing class TEST_InvocableAttributeCampaignShare {

    @TestSetup
    public static void testData() {

        UserRole userRoleClientService = [SELECT Id, Name FROM UserRole WHERE DeveloperName = 'Client_Services'];
        Profile ClientServiceProfile = [SELECT Id FROM Profile WHERE Name = 'Private Wealth'];

        User ClientServicesUser = new User(
                Username = 'client.services@kkr.com.invalid',
                LastName = 'Services',
                FirstName = 'Client',
                Title = 'Member',
                Email = 'client.services.dev@kkr.com.invalid',
                EmailPreferencesAutoBcc = true,
                EmailPreferencesAutoBccStayInTouch = false,
                EmailPreferencesStayInTouchReminder = true,
                Alias = 'cserv19',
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

        User ClientServicesUser2 = new User(
                Username = 'client.services2@kkr.com.invalid',
                LastName = 'Services 2',
                FirstName = 'Client 2',
                Title = 'Member',
                Email = 'client.services2.dev@kkr.com.invalid',
                EmailPreferencesAutoBcc = true,
                EmailPreferencesAutoBccStayInTouch = false,
                EmailPreferencesStayInTouchReminder = true,
                Alias = 'cserv20',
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
                Current_Employee__c = false
        );
        insert new List<User>{ClientServicesUser, ClientServicesUser2};

        System.runAs(ClientServicesUser) {
            Id ckaAccountRT = [SELECT Id FROM RecordType WHERE SobjectType = 'Account' AND DeveloperName = 'CKA' LIMIT 1].Id;
            Account acc = new Account(
                    Name = 'Test Account',
                    RecordTypeId = ckaAccountRT
            );
            Account acc2 = new Account(
                    Name = 'ttttttttTest Account 2',
                    RecordTypeId = ckaAccountRT
            );
            insert new List<Account>{acc, acc2};

            Id internalContactRT = [SELECT Id FROM RecordType WHERE SobjectType = 'Contact' AND DeveloperName = 'Internal_Contact' LIMIT 1].Id;
            Contact con = new Contact(
                    FirstName = 'Client Services',
                    LastName = 'User Contact',
                    AccountId = acc.Id,
                    CT_PE__Employee_User__c = ClientServicesUser.Id,
                    RecordTypeId = internalContactRT
            );
            insert con;
            Contact con2 = new Contact(
                    FirstName = 'Client Services 2',
                    LastName = 'User Contact 2',
                    AccountId = acc.Id,
                    CT_PE__Employee_User__c = ClientServicesUser2.Id,
                    PWP_Hybrid_Internal__c = con.Id,
                    RecordTypeId = internalContactRT
            );
            insert con2;
            con.PWP_Hybrid_Internal__c = con2.Id;
            update con;

            Attribute_Group__c ag = new Attribute_Group__c(
                    Name = 'Test AG'
            );
            insert ag;
            Id catRTId = [SELECT Id FROM RecordType WHERE SobjectType = 'Contact_Attribute_Type__c' AND DeveloperName = 'User_Defined' LIMIT 1].Id;
            Contact_Attribute_Type__c contactAttributeType = new Contact_Attribute_Type__c(
                    Name = 'Test contactAttributeType',
                    Attribute_Id__c = 1234123123,
                    Active__c = true,
                    RecordTypeId = catRTId,
                    Source__c = 'CPG',
                    Attribute_Group__c = ag.Id

            );
            insert contactAttributeType;
            Contact_Attribute__c contactAttribute = new Contact_Attribute__c(
                    Name = 'Test Attribute 123',
                    CompositeKey__c = '1234_1231231123',
                    Contact__c = con.Id,
                    Contact_Attribute_Type__c = contactAttributeType.Id,
                    CreatedById	 = ClientServicesUser.Id
            );
            insert contactAttribute;
        }
    }

    @IsTest
    public static void testCampaignShare () {

        List<String> aliases = new List<String>{'cserv19'};
        InvocableAttributeCampaignShare.ActionRequest ar = new InvocableAttributeCampaignShare.ActionRequest();
        Contact_Attribute__c ca = [SELECT Id, Contact_Attribute_Type__c, Contact_Attribute_Type__r.Related_Campaign__c FROM Contact_Attribute__c WHERE CompositeKey__c = '1234_1231231123'];
        Map<Id, User> mapUsers = new Map<Id, User>([SELECT Id FROM User WHERE Alias IN: aliases]);
        ar.flowRecord = ca;
        ar.userIdsForShare = new List<Id>(mapUsers.keySet());

        Campaign campaign = [SELECT Id, Related_Attribute__c, Related_Attribute__r.Name, Quarter__c, Year__c, Template_Type__c, Document_Type_3__c FROM Campaign WHERE Related_Attribute__r.Name = 'Test contactAttributeType' LIMIT 1];

        Test.startTest();
            List<InvocableAttributeCampaignShare.ActionResponse> results = InvocableAttributeCampaignShare.campaignShare(new List<InvocableAttributeCampaignShare.ActionRequest>{ar});
        Test.stopTest();

        //Tests to determine error, no updates made
        Assert.isNull(campaign.Document_Type_3__c, 'Document_Type_3__c is null.');
        Assert.isNull(campaign.Quarter__c, 'Quarter__c is null.');
        Assert.isNull(campaign.Template_Type__c, 'Template_Type__c is null.');

    }

}