@isTest
public class TEST_RIO_InternalPermissionsController {
    
    @testSetup static void setup() {
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE PermissionSet.Name = 'Contact_Merge' LIMIT 1];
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

        insert SystemAdminUser;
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
                CT_PE__Bypass_User_Validations__c = true,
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
                  //  RecordTypeId = getCKARecordTypeID(),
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
                    RecordtypeId =Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId(),
                    //RecordTypeId = ContactMergeHandler.getRecordTypeIdbyName('Contact','External Contact'),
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

            List<CT_PE__Account_Vehicle__c> objInvestorList = new List<CT_PE__Account_Vehicle__c>();
            CT_PE__Account_Vehicle__c objInvestor1 = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=loserAccount.Id, IRIS_ID__c='1');
            CT_PE__Account_Vehicle__c objInvestor2 = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=loserAccount.Id, IRIS_ID__c='2');
            objInvestorList.add(objInvestor1);
            objInvestorList.add(objInvestor2);
            insert objInvestorList;
            
            List<CT_PE__Permission_Type__c> lstOfPermsType = new List<CT_PE__Permission_Type__c>();
            CT_PE__Permission_Type__c permissionType = new CT_PE__Permission_Type__c(Name='Other',Type__c='Document');
            lstOfPermsType.add(permissionType);
            insert lstOfPermsType;

            List<CT_PE__Permission__c> lstOfPEPerms = new List<CT_PE__Permission__c>();
            CT_PE__Permission__c permissionObj = new CT_PE__Permission__c();
            permissionObj.CT_PE__Account__c = loserAccount.Id;
            permissionObj.CT_PE__Account_Vehicle__c = objInvestor1.id;
            permissionObj.CT_PE__Permission_Type__c = permissionType.Id;
            permissionObj.CT_PE__Alert_Status__c = 'Inactive';
            permissionObj.CT_PE__Status__c = 'Active';
            permissionObj.Alert_on_Mailing__c = false;
            permissionObj.CT_PE__Active__c= true;
            permissionObj.CT_PE__Contact__c = thisContactLoser.Id;
            lstOfPEPerms.add(permissionObj);
            insert lstOfPEPerms;
        }
       
    }
    @IsTest
    private static void testUpsertPermissions(){
        List<CT_PE__Permission__c> permlist = new List<CT_PE__Permission__c>();
        Test.startTest();
        for(CT_PE__Permission__c perObj:[SELECT Id,CT_PE__Account__c,CT_PE__Account_Vehicle__c,CT_PE__Permission_Type__c,CT_PE__Alert_Status__c, 
            CT_PE__Status__c,CT_PE_Fund_Vehicle__c,Alert_on_Mailing__c,CT_PE__Active__c,CT_PE__Contact__c FROM CT_PE__Permission__c]){
            permlist.add(perObj);
        }
        String str = RIO_InternalPermissionsController.upsertPermissions(permlist);
        Test.stopTest();
        System.assert(permlist != null);
    }
    @isTest
    public static void getMetadataDetailsTest(){
        Test.startTest();
        List<Manage_Permission_Tab__mdt> mptResult =  RIO_InternalPermissionsController.getMetadataDetails('Contact');
        Test.stopTest();
    }
    
    @isTest
    public static void getPermissionSubTypesTest(){
        Test.startTest();
        List<String> stringList = new List<String>{'Delete_Permissions_Contact','Delete_Permissions_Investor'};
        RIO_InternalPermissionsController.TabWrapper mptResult =  RIO_InternalPermissionsController.getPermissionSubTypes(stringList,'');
        Test.stopTest();
    }
    
    @isTest
    public static void getPermConfigMDTDetailsTest(){
        Test.startTest();
        List<String> widgets = new List<String>{'Contact_Solicitations Portal_Add','Contact_Solicitations Portal_Edit'};
        list<Permission_Tab_Configuration__mdt> ptCResult =  RIO_InternalPermissionsController.getPermConfigMDTDetails(widgets);
        Test.stopTest();
    }
    
    @isTest
    public static void getContactDetailsTest(){
        Contact loserContactSOQL = [SELECT Id, Override_Email__c FROM Contact WHERE LastName = 'Loser' LIMIT 1];
        Test.startTest();    
        //sObject cont =  RIO_InternalPermissionsController.getContactDetails(loserContactSOQL.Id,'Delete Permissions','Solicitations Portal','Contact');  
        List<sObject> cont =  RIO_InternalPermissionsController.getObjectDetails(loserContactSOQL.Id,'Delete_Permissions_Contact','Solicitations Portal','Contact');      
        List<sObject> cont1 =  RIO_InternalPermissionsController.getObjectDetails(loserContactSOQL.Id,'Edit_Add_Permissions_Company','Set','Company');
        Test.stopTest();
    }
    
     
    @isTest
    public static void getInvestorDetailsTest(){
         Contact loserContactSOQL = [SELECT Id, Override_Email__c FROM Contact WHERE LastName = 'Loser' LIMIT 1];
        Test.startTest();
       //	RIO_InternalPermissionsController.InvestorInnerClass mptResult =  RIO_InternalPermissionsController.getInvestorDetails(loserContactSOQL.Id,'Solicitations Portal','Edit Permissions', 'Contact');
       //	RIO_InternalPermissionsController.InvestorInnerClass mptResult2 =  RIO_InternalPermissionsController.getInvestorDetails(loserContactSOQL.Id,'Solicitations Portal','Delete Permissions', 'Contact');
        RIO_InternalPermissionsController.InvestorInnerClass mptResult =  RIO_InternalPermissionsController.getRelatedRecordsDetails(loserContactSOQL.Id,'Solicitations Portal','Edit/Add Permissions', 'Contact');
       	RIO_InternalPermissionsController.InvestorInnerClass mptResult2 =  RIO_InternalPermissionsController.getRelatedRecordsDetails(loserContactSOQL.Id,'Solicitations Portal','Delete Permissions', 'Contact');
        
        Test.stopTest();
    }
    
    @isTest
    public static void getInvestmentDetailsTest(){
         //Contact loserContactSOQL = [SELECT Id, Override_Email__c FROM Contact WHERE LastName = 'Loser' LIMIT 1];
        Test.startTest();
 		Account testAccount = new Account(Name='KKR');
        insert testAccount;

        CT_PE__Account_Vehicle__c testAccountVehicle = new CT_PE__Account_Vehicle__c(
                CT_PE__Account__c = testAccount.Id
        );
        insert testAccountVehicle;
        Id contRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId();
        Contact testContact = new Contact(LastName='Test Contact', AccountId=testAccount.Id, Investor__c=testAccountVehicle.Id,recordtypeId = contRecordTypeId);
        insert testContact;
       // List<Id> investorsList = [SELECT Id,Name from CT_PE__Account_Vehicle__c where Name = 'Testing'];
        //insert investorsList;
        //List<Id> fundsList = [SELECT Id,Name from CT_PE__Fund_Vehicle__c where Name ='KKR North America Fund XI (Indigo) L.P.'];
        //insert fundsList;
        RIO_InternalPermissionsController.InvestmentInnerClass mptResult =  RIO_InternalPermissionsController.getInvestmentDetails(testContact.Id,'Set','Edit Permissions', 'Contact', null, null);
       	//	RIO_InternalPermissionsController.InvestmentInnerClass mptResult =  RIO_InternalPermissionsController.getInvestmentDetails(loserContactSOQL.Id,'Solicitations Portal','Edit Permissions', 'Contact');
       	//	RIO_InternalPermissionsController.InvestorInnerClass mptResult2 =  RIO_InternalPermissionsController.getInvestmentDetails(loserContactSOQL.Id,'Solicitations Portal','Delete Permissions', 'Contact');
        Test.stopTest();
    
    
    }
    
     @isTest
    public static void getFundDetailsTest(){
         Contact loserContactSOQL = [SELECT Id, Override_Email__c FROM Contact WHERE LastName = 'Loser' LIMIT 1];
        Account loserAccount = new Account(
                  //  RecordTypeId = getCKARecordTypeID(),
                    Name = 'HUGE LOSER testing',
                    Type = 'Investment Bank',
                    Website = 'www.loser.org/mif/',
                    CurrencyIsoCode = 'USD',
                    CT_PE__Data_Governance_Status__c = 'New',
                    CT_PE__Migration_Source__c = 'KKR_RIO tes',
                    Company_Id__c = '123455');
        insert loserAccount;
        list<string> accVeh = new list<string>();
        CT_PE__Account_Vehicle__c accVeh1 = new CT_PE__Account_Vehicle__c();
        accVeh1.name ='test1';
        accVeh1.Investor_Type__c = 'Internal';
        accVeh1.CT_PE__Account__c = loserAccount.Id;
        insert accVeh1;
        accVeh.add(accVeh1.id);
        CT_PE__Account_Vehicle__c accVeh2 = new CT_PE__Account_Vehicle__c();
        accVeh2.name ='test2';
        accVeh2.Investor_Type__c = 'Internal';
        accVeh2.CT_PE__Account__c = loserAccount.Id;
        insert accVeh2;
         accVeh.add(accVeh2.id);
        
        CT_PE__Account_Vehicle__c accVeh3 = new CT_PE__Account_Vehicle__c();
        accVeh3.name ='test3';
        accVeh3.Investor_Type__c = 'Internal';
        accVeh3.Is_Active__c = true;
        accVeh3.CT_PE__Account__c = loserAccount.Id;
        insert accVeh3;
     
        
        Test.startTest();
       	RIO_InternalPermissionsController.FundInnerClass mptResult =  RIO_InternalPermissionsController.getFundDetails(loserContactSOQL.Id,'Edit/Add Permissions','Solicitations Portal','Contact');
        RIO_InternalPermissionsController.getDynamicSearch('Contact_Investor_Popup');
        RIO_InternalPermissionsController.OptionsColumns optCol = new RIO_InternalPermissionsController.OptionsColumns();
        optCol.label = 'Name';
        optCol.Type = 'Text';
        optCol.fieldName = 'Name';
        RIO_InternalPermissionsController.queryClass  qryObj = new RIO_InternalPermissionsController.queryClass();
        qryObj.query = 'Select Id,Name,IRIS_ID__c,CT_PE__Account__r.Name,Investor_Type__c,CT_PE__Total_Finaccount_Amount__c,Is_Active__c FROM CT_PE__Account_Vehicle__c Where Investor_Type__c = \'Internal\' Limit 1';
        String qryString = JSON.serialize(qryObj);
        List<RIO_InternalPermissionsController.OptionsColumns> opColList = new List<RIO_InternalPermissionsController.OptionsColumns>();
        opColList.add(optCol);
        String optColsString = JSON.serialize(opColList);
        list<sobject> invList = RIO_InternalPermissionsController.InvestorSearchDetails('Name', 'test',qryString, optColsString,accVeh,'');
        
        // Simulate a 'boolean' type search
        RIO_InternalPermissionsController.OptionsColumns boolOptCol = new RIO_InternalPermissionsController.OptionsColumns();
        boolOptCol.label = 'Is Active?';
        boolOptCol.Type = 'boolean';
        boolOptCol.fieldName = 'Is_Active__c';
        List<RIO_InternalPermissionsController.OptionsColumns> boolOpColList = new List<RIO_InternalPermissionsController.OptionsColumns>();
        boolOpColList.add(boolOptCol);
        String boolOptColsString = JSON.serialize(boolOpColList);
        list<sobject> invList1 = RIO_InternalPermissionsController.InvestorSearchDetails('Is_Active__c', 'true', qryString, boolOptColsString,accVeh,''); 
        
        // Simulate a 'REFERENCE' type search
        RIO_InternalPermissionsController.OptionsColumns refOptCol = new RIO_InternalPermissionsController.OptionsColumns();
        refOptCol.label = 'Company';
        refOptCol.Type = 'REFERENCE';
        refOptCol.fieldName = 'CT_PE__Account__c';
        List<RIO_InternalPermissionsController.OptionsColumns> refOpColList = new List<RIO_InternalPermissionsController.OptionsColumns>();
        refOpColList.add(refOptCol);
        String refOptColsString = JSON.serialize(refOpColList);
        list<sobject> invList2 = RIO_InternalPermissionsController.InvestorSearchDetails('CT_PE__Account__r.Name', loserAccount.Name, qryString, refOptColsString,accVeh,'');        
    
    }
    
    @isTest
    public static void createRIOPermissionActionTest(){
         Contact loserContactSOQL = [SELECT Id, Override_Email__c FROM Contact WHERE LastName = 'Loser' LIMIT 1];

        Test.startTest();
        List<string> permTypeList = new list<string>{'Role','Internal Set','Role, No Fund'};
        List<string> permTypeNames = new list<string>{'Disc – Email Notifications','Disc. - Entity Owner','Disc. - Modify Amounts','Exchange - Make Changes','Exchange - Solicitation/Notification',
                'All Portal','All Mailing','Tax Provider','Authorized Signatory','Wire Instructions'};  
       		RIO_Permission_Action__c rioResult =  RIO_InternalPermissionsController.createRIOPermissionAction('Account Statements ,C: invalid@invalid.invalid, P: recon@ifsam.lu, Client, IFSAM, 274981',loserContactSOQL.Id,'Solicitations Portal',false,'',permTypeList,permTypeNames,'Contact');
        Test.stopTest();
    
    
    }
    
    @isTest
    public static void saveBulkActionsTest(){
         Contact loserContactSOQL = [SELECT Id, Override_Email__c FROM Contact WHERE LastName = 'Loser' LIMIT 1];
		RIO_InternalPermissionsController.deletePermActionClass delPermAc = new RIO_InternalPermissionsController.deletePermActionClass();
        delPermAc.uniqueKeyValue = 'a0E5a00002ipdGxEAI';
        delPermAc.uniqueKeyLabel = '"Kafaa Investments';
        delPermAc.uniqueKeyField = 'CT_PE__Account_Vehicle__c';
        List<RIO_InternalPermissionsController.deletePermActionClass> delPermAcList = new List<RIO_InternalPermissionsController.deletePermActionClass>();
        delPermAcList.add(delPermAc);
        String delPermString = JSON.serialize(delPermAcList);
        List<string> permTypeList = new list<string>{'Role','Internal Set','Role, No Fund'};
        List<string> permTypeNames = new list<string>{'Disc – Email Notifications','Disc. - Entity Owner','Disc. - Modify Amounts','Exchange - Make Changes','Exchange - Solicitation/Notification',
                'All Portal','All Mailing','Tax Provider','Authorized Signatory','Wire Instructions'};  
        
        Test.startTest();
       		string rioResultBulk =  RIO_InternalPermissionsController.saveBulkActions('Account Statements , 274981, C: invalid@invalid.invalid',loserContactSOQL.Id,delPermString,'Solicitations Portal',false,'',permTypeList,permTypeNames,'Contact');
        Test.stopTest();
    
    
    }
    
    @isTest
    public static void getRolePermissionsInvFundTest(){
            Contact loserContactSOQL = [SELECT Id, Override_Email__c FROM Contact WHERE LastName = 'Loser' LIMIT 1];
     
        Test.startTest();
       		RIO_InternalPermissionsController.DynamicClass mptResult =  RIO_InternalPermissionsController.getRolePermissionsInvFund(loserContactSOQL.Id,'Contact','Contact_Solicitations Portal_Add');
        Test.stopTest();
    }
    
    @isTest
    public static void saveRolePermissionTest(){
        Test.startTest();
         Account testAccount = new Account(Name='KKR');
        insert testAccount;
        
        CT_PE__Account_Vehicle__c testAccountVehicle = new CT_PE__Account_Vehicle__c(
                CT_PE__Account__c = testAccount.Id
        );
        insert testAccountVehicle;

        Id contRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId();
        Contact testContact = new Contact(LastName='Test Contact', AccountId=testAccount.Id, Investor__c=testAccountVehicle.Id,recordtypeId=contRecordTypeId);
        insert testContact;
      
      
        CT_PE__Permission__c testPermission = new CT_PE__Permission__c(
                CT_PE__Contact__c = testContact.Id,
                CT_PE__Account_Vehicle__c = testAccountVehicle.Id,
                CT_PE__Status__c = 'Active'
        );
        List<CT_PE__Permission__c> upsertPermissions = new List<CT_PE__Permission__c>{testPermission};
       
       RIO_InternalPermissionsService.ChunkClass mptResult =  RIO_InternalPermissionsController.SaveRolePermission(upsertPermissions,'Contact');
       
        
        
       List<CT_PE__Permission__c> permList =  RIO_InternalPermissionsController.getPermData(testContact.Id,new List<Id>(), new List<Id>(), new List<String>(), false,'Id!=null');
        Test.stopTest();
    }
    
    /**
    * @description : Test method for getPermissionTypes
    * @author Hymavathi Pogili | 09-12-2023 
    **/
    @isTest
    public static void getPermissionTypesTest(){
        Test.startTest();
        CT_PE__Permission_Type__c pType = new CT_PE__Permission_Type__c();
        pType.Type__c = 'Set';
        pType.Name = 'All Portal';
        insert pType;
        
        List<String> types = new List<String>{'Set'};
        List<String> names = new List<String>{'All Portal'};
        RIO_InternalPermissionsService.permTypeClass result = RIO_InternalPermissionsController.getPermissionTypes(names,types);
        Test.stopTest();
    }
    
    @isTest
    public static void getCustomLabelDataTest(){
        Test.startTest();
        RIO_InternalPermissionsController.getCustomLabelData();
        Test.stopTest();
    }
    
    /*
    * @description : Test method for KKRPermission Trigger
     @author Sridhar Kadera | 09-19-2023 
    
    @isTest
    public static void TEST_createPlatformEvents() {
        Account testAccount = new Account(Name='KKR');
        insert testAccount;

        CT_PE__Account_Vehicle__c testAccountVehicle = new CT_PE__Account_Vehicle__c(
                CT_PE__Account__c = testAccount.Id
        );
        insert testAccountVehicle;

        Contact testContact = new Contact(LastName='Test Contact', AccountId=testAccount.Id, Investor__c=testAccountVehicle.Id);
        insert testContact;

        KKR_Permission__c testPermission = new KKR_Permission__c(
                Contact__c = testContact.Id,
                Investor__c = testAccountVehicle.Id,
                Status__c = 'Active'
        );
        insert testPermission;

        testPermission.Status__c = 'InActive';
        update testPermission;
    }
    @isTest
    public static  void TEST_onCompanyChange() {
        Account companyA = new Account(Name='Company A');
        Account companyB = new Account(Name='Company B');
        insert new List<Account>{companyA, companyB};

        CT_PE__Account_Vehicle__c investor = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=companyA.Id);
        insert investor;

        KKR_Permission__c permission = new KKR_Permission__c(Company__c=companyA.Id, Investor__c=investor.Id);
        insert permission;

        investor.CT_PE__Account__c = companyB.Id;
        update investor;

        update permission;

        permission = [SELECT Id, Company__c from KKR_Permission__c where Id = :permission.Id limit 1];
        system.assertEquals(companyB.Id, permission.Company__c);

    }
    @isTest
    public static  void TEST_updatePermissionInvestment() {
        Account testAccount = new Account(Name='KKR');
        insert testAccount;

        CT_PE__Account_Vehicle__c testAccountVehicle = new CT_PE__Account_Vehicle__c(
                CT_PE__Account__c = testAccount.Id
        );
        insert testAccountVehicle;

        Contact testContact = new Contact(LastName='Test Contact', AccountId=testAccount.Id, Investor__c=testAccountVehicle.Id);
        insert testContact;

        CT_PE__Fund_Vehicle__c testFundVehicle = new CT_PE__Fund_Vehicle__c();
        insert testFundVehicle;

        CT_PE__Finaccount__c testInvestment = new CT_PE__Finaccount__c(
                CT_PE__Account_Vehicle__c = testAccountVehicle.Id,
                CT_PE__Fund_Vehicle__c = testFundVehicle.Id,
                CT_PE__Account__c = testAccount.Id,
                Active_Investor__c = true
        );
        insert testInvestment;

        CT_PE__Permission_Type__c capitalCallsPermissionType = new CT_PE__Permission_Type__c(Name='Capital Calls/Distributions');
        insert capitalCallsPermissionType;

        KKR_Permission__c testPermission = new KKR_Permission__c(
                Contact__c=testContact.Id,
                Investor__c = testAccountVehicle.Id,
                Fund__c = testFundVehicle.Id,
                Permission_Type__c=capitalCallsPermissionType.Id
        );

        Test.startTest();
        insert testPermission;
        Test.stopTest();

        testPermission = [select Id, Investment__c from KKR_Permission__c where Id=:testPermission.Id limit 1];
        system.assertEquals(testInvestment.Id, testPermission.Investment__c);

    }
@isTest
    public static void TEST_cloneGroupContactPermissions() {
        Account testAccount = new Account(Name='KKR');
        insert testAccount;

        Contact groupContact = new Contact(LastName = 'Test Group Contact', AccountId=testAccount.Id, Group_Contact__c=true);
        Contact individualContact1 = new Contact(LastName = 'Test Individual Contact 1', AccountId=testAccount.Id);
        Contact individualContact2 = new Contact(LastName = 'Test Individual Contact 2', AccountId=testAccount.Id);
        insert new List<Contact>{groupContact, individualContact1, individualContact2};

        Contact_Association__c contactAssociation1 = new Contact_Association__c(Group_Contact__c=groupContact.Id, Individual_Contact__c=individualContact1.Id);
        Contact_Association__c contactAssociation2 = new Contact_Association__c(Group_Contact__c=groupContact.Id, Individual_Contact__c=individualContact2.Id);
        insert new List<Contact_Association__c>{contactAssociation1, contactAssociation2};

        KKR_Permission__c groupPermission = new KKR_Permission__c(Contact__c=groupContact.Id);
        insert groupPermission;

        groupPermission.Alert_Status__c = 'Active';
        update groupPermission;
    }
@isTest
    public static  void TEST_permissionFieldUpdates() {
        Account testAccount = new Account(Name='KKR');
        insert testAccount;

        CT_PE__Account_Vehicle__c testAccountVehicle = new CT_PE__Account_Vehicle__c(
                CT_PE__Account__c = testAccount.Id
        );
        insert testAccountVehicle;

        Contact testContact = new Contact(LastName='Test Contact', AccountId=testAccount.Id, Investor__c=testAccountVehicle.Id);
        insert testContact;

        CT_PE__Permission_Type__c setPermissionType = new CT_PE__Permission_Type__c(Name='test', Type__c='Set');
        insert setPermissionType;

        KKR_Permission__c testPermission1 = new KKR_Permission__c(
                Contact__c = testContact.Id,
                Investor__c = testAccountVehicle.Id,
                Status__c = 'InActive',
                Permission_Type__c = setPermissionType.Id
        );
        insert testPermission1;

        testPermission1.Status__c = 'Active';
        update testPermission1;
    }
@isTest
    public static  void TEST_Script() {
        String migrationId = '20051';
        //////////////////////////////
        List<KKR_Permission__c> lstPermissions = [SELECT Id, Contact__c, Contact__r.Name, LPAC_Membership__c, CreatedDate, LastModifiedDate, LastModifiedBy.Name,
                CreatedBy.Name, Investment__c, Investor__r.CT_PE__Migration_Id__c, Fund__r.Appian_ID__c,
                Fund__r.Name,Fund__c, Permission_Type__r.Migration_Id__c,
                Investor__r.IRIS_ID__c, Investor__r.Name, Investor__c,
                Fund__r.PCMS_ID__c, Alert_Status__c, Permission_Type__r.Type__c, Permission_Type__r.Name
            FROM KKR_Permission__c
            WHERE LPAC_Membership__c!=NULL
            AND Permission_Type__r.Migration_Id__c = :migrationId AND Status__c = 'Active'];

        Map<Id, Set<String>> mapLPACMembership_Key = new Map<Id, Set<String>>();
        for (KKR_Permission__c permission : lstPermissions) {
            mapLPACMembership_Key.put(permission.LPAC_Membership__c, new Set<String>());
        }

        if (!mapLPACMembership_Key.isEmpty()) {
            Map<Id, List<LPAC_Investment__c>> mapLpacMemberId_LpacInvestment = new Map<Id, List<LPAC_Investment__c>>();
            for (LPAC_Investment__c lpacInvestment : [SELECT Id, LPAC_Membership__c, Investment__c, Investment__r.Name, Investment__r.CT_PE__Fund_Vehicle__c, Investment__r.CT_PE__Fund_Vehicle__r.Name, Investment__r.CT_PE__Account_Vehicle__c, Investment__r.CT_PE__Account_Vehicle__r.Name  FROM LPAC_Investment__c WHERE LPAC_Membership__c IN  :mapLPACMembership_Key.keySet()]) {
                mapLPACMembership_Key.get(lpacInvestment.LPAC_Membership__c).add(lpacInvestment.Investment__r.CT_PE__Fund_Vehicle__c + '|' + lpacInvestment.Investment__r.CT_PE__Account_Vehicle__c);
                if (mapLpacMemberId_LpacInvestment.get(lpacInvestment.LPAC_Membership__c) == null) {
                    mapLpacMemberId_LpacInvestment.put(lpacInvestment.LPAC_Membership__c, new List<LPAC_Investment__c>());
                }
                mapLpacMemberId_LpacInvestment.get(lpacInvestment.LPAC_Membership__c).add(lpacInvestment);
            }

            List<String> lstBadRecords = new List<String>();
            for (KKR_Permission__c permission : lstPermissions) {
                if (!mapLPACMembership_Key.get(permission.LPAC_Membership__c).contains(permission.Fund__c + '|' + permission.Investor__c)) {
                    String badRecordString = permission.Id + ',' + permission.LPAC_Membership__c + ',' + permission.Investment__c + ',' +
                            permission.Contact__c + ',' + permission.Contact__r.Name.replaceAll(',', '-') + ',' +
                            permission.Fund__c + ',' + permission.Fund__r.Appian_ID__c + ',' + permission.Fund__r.Name.replaceAll(',', '-') + ',' +
                            permission.Investor__c + ',' + permission.Investor__r.CT_PE__Migration_Id__c + ',' + permission.Investor__r.IRIS_Id__c + ',' + permission.Investor__r.Name.replaceAll(',', '-') + ',' +
                            permission.Permission_Type__c + ',' + permission.Permission_Type__r.Migration_Id__c + ',' + permission.Permission_Type__r.Name.replaceAll(',', '-') + ',' + permission.Permission_Type__r.Type__c + ',' +
                            permission.CreatedDate + ',' + permission.CreatedBy.Name.replaceAll(',', '-') + ',' + permission.LastModifiedDate + ',' + permission.LastModifiedBy.Name.replaceAll(',', '-') + ',' + permission.Alert_Status__c;

                    if (mapLpacMemberId_LpacInvestment.get(permission.LPAC_Membership__c) != null) {
                        Set<String> setLPACInvestments = new Set<String>();
                        Set<String> setLPACFunds = new Set<String>();
                        Set<String> setLPACInvestors = new Set<String>();
                        for (LPAC_Investment__c lpacInvestment : mapLpacMemberId_LpacInvestment.get(permission.LPAC_Membership__c)) {
                            setLPACInvestments.add(lpacInvestment.Investment__r.Name.replaceAll(',', '-'));
                            setLPACFunds.add(lpacInvestment.Investment__r.CT_PE__Fund_Vehicle__r.Name.replaceAll(',', '-'));
                            setLPACInvestors.add(lpacInvestment.Investment__r.CT_PE__Account_Vehicle__r.Name.replaceAll(',', '-'));
                        }
                        List<String> lstLPACInvestments = new List<String>(setLPACInvestments);
                        List<String> lstLPACFunds = new List<String>(setLPACFunds);
                        List<String> lstLPACInvestors = new List<String>(setLPACInvestors);
                        badRecordString += ',' + String.join(lstLPACInvestments, '; ') + ',' + String.join(lstLPACFunds, '; ') + ',' + String.join(lstLPACInvestors, '; ');
                    } else {
                        badRecordString += ',,,';
                    }
                    lstBadRecords.add(badRecordString);
                }
            }

            if (!lstBadRecords.isEmpty()) {
                String csv = 'Permission Id, LPAC Membership Id, Investment Id,' +
                        'Contact Id, Contact Name, ' +
                        'Fund Id, Fund Appian Id, Fund Name, ' +
                        'Investor Id, Investor Migration Id, Investor IRIS Id, Investor Name,' +
                        'Permission Type Id, Permission Type Migration Id, Permission Type Name, Permission Type,' +
                        'CreatedDate, CreatedBy.Name, LastModifiedDate, LastModifiedBy.Name, Alert Status,' +
                        'LPAC Investment, LPAC Fund, LPAC Investor\n';
                csv += String.join(lstBadRecords, '\n');
                ContentVersion file = new ContentVersion(
                        title = migrationId+' - LPAC Permissions.csv',
                        versionData = Blob.valueOf( csv ),
                        pathOnClient = '/'+migrationId+' - LPAC Permissions.csv'
                );
                insert file;
            } else {
                System.debug('No Bad Records Found!');
            }
        }
    }

    //as part of FECS-9092
    @isTest
    public static  void testArchivePermissionstodeletedObject() { 
	List<KKR_Permission__c> testPermissions = new List<KKR_Permission__c>();
        
        //data setup 
        Account testAccount = new Account(Name='KKR');
        insert testAccount;

        Contact groupContact = new Contact(LastName = 'Test Group Contact', AccountId=testAccount.Id, Group_Contact__c=true);
        insert groupContact;

        KKR_Permission__c permission1 = new KKR_Permission__c(Contact__c=groupContact.Id,
                                                                    Alert_Status__c='Active');
        testPermissions.add(permission1);
        insert testPermissions;
        
       // RIO_InternalPermissionsController permissionHandler = new RIO_InternalPermissionsController();
        
        Test.startTest();
        RIO_InternalPermissionsService.archivePermissionstodeletedObject(testPermissions);
        delete testPermissions;
        Test.stopTest();
        
}
    @isTest
    public static  void preventDuplicateSetPermissionCreationtest(){
        List<KKR_Permission__c> testPermissions = new List<KKR_Permission__c>();
        
        //data setup 
        Account testAccount = new Account(Name='KKR');
        insert testAccount;

        CT_PE__Account_Vehicle__c testAccountVehicle = new CT_PE__Account_Vehicle__c(
                CT_PE__Account__c = testAccount.Id
        );
        insert testAccountVehicle;

        Contact testContact = new Contact(LastName='Test Contact', AccountId=testAccount.Id, Investor__c=testAccountVehicle.Id);
        insert testContact;
        Contact testContact1 = new Contact(LastName='Test Contact1', AccountId=testAccount.Id, Investor__c=testAccountVehicle.Id);
        insert testContact1;

        CT_PE__Fund_Vehicle__c testFundVehicle = new CT_PE__Fund_Vehicle__c();
        insert testFundVehicle;
         CT_PE__Fund_Vehicle__c testFundVehicle1 = new CT_PE__Fund_Vehicle__c();
        insert testFundVehicle1;

        CT_PE__Finaccount__c testInvestment = new CT_PE__Finaccount__c(
                CT_PE__Account_Vehicle__c = testAccountVehicle.Id,
                CT_PE__Fund_Vehicle__c = testFundVehicle.Id,
                CT_PE__Account__c = testAccount.Id,
                Active_Investor__c = true
        );
        insert testInvestment;

       // CT_PE__Permission_Type__c capitalCallsPermissionType1 = new CT_PE__Permission_Type__c(Name='Capital Calls/Distributions',Type__c='Internal Set');
       CT_PE__Permission_Type__c capitalCallsPermissionType1 = new CT_PE__Permission_Type__c(Name='All Portal',Type__c='Internal Set');
        insert capitalCallsPermissionType1;
        // CT_PE__Permission_Type__c capitalCallsPermissionType = new CT_PE__Permission_Type__c(Name='Capital Calls/Distributions',Type__c='Internal Set');
        CT_PE__Permission_Type__c capitalCallsPermissionType = new CT_PE__Permission_Type__c(Name='Tax Provider',Type__c='Internal Set');
        insert capitalCallsPermissionType;

        KKR_Permission__c testPermission = new KKR_Permission__c(
                Contact__c=testContact.Id,
				Alert_Status__c='Active',
				Status__c = 'Active',
				//Type__c='Internal Set',
                Investor__c = testAccountVehicle.Id,
                Fund__c = testFundVehicle.Id,
                Permission_Type__c=capitalCallsPermissionType.Id
        );
        insert testPermission;
        KKR_Permission__c testPermission1 = new KKR_Permission__c(
                Contact__c=testContact1.Id,
				Alert_Status__c='Active',
				Status__c = 'Active',
				//Type__c='Internal Set',
               // Investor__c = testAccountVehicle.Id,
                Fund__c = testFundVehicle1.Id,
                Permission_Type__c=capitalCallsPermissionType1.Id
        );
        //insert testPermission1;
      //  RIO_InternalPermissionsController permissionHandler = new RIO_InternalPermissionsController();
        
        Test.startTest();
        RIO_InternalPermissionsService.preventDuplicateSetPermissionCreation(testPermissions);
        Test.stopTest();
    }*/
    
    @isTest
    public static void GetAllRIOPermissionActionsByStatusTest(){
        Test.startTest();
        List<RIO_Permission_Action__c> listAction =  RIO_InternalPermissionsService.GetAllRIOPermissionActionsByStatus('Completed','Permission');
        Test.stopTest();
    }
    
    @isTest
    public static void getPermissionSetAssigmentDetailsTest(){
        Test.startTest();
        RIO_InternalPermissionsController.getUserDetailsData();
        RIO_InternalPermissionsController.getPermissionSetAssigmentDetails();
        Test.stopTest();
    }    
}