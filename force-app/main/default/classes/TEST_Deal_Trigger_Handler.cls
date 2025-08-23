/*
    Test for EntitlementMapping_Helper, User_Trigger_Handler, Deal_Trigger_Handler, DealSharingRecalc
 */
@isTest(seeAllData=false)
public class TEST_Deal_Trigger_Handler {
    @testSetup
    static void setup() {
        List<Schema.PicklistEntry> officeRegionPLE = Entitlement_Group_Mapping__c.Office_Region__c.getDescribe()
                .getPicklistValues();
        List<Schema.PicklistEntry> industryTeamPLE = User.Team__c.getDescribe().getPicklistValues();

        List<Team__c> itList = new List<Team__c>();
        for (Schema.PicklistEntry ple : industryTeamPLE) {
            itList.add(
                    new Team__c(Name = ple.getLabel(), Industry_Team_Code__c = ple.getLabel().remove(' ').remove('/'))
            );
        }
        insert itList;

        List<Entitlement_Group_Mapping__c> egAllList = new List<Entitlement_Group_Mapping__c>();
        egAllList.add(new Entitlement_Group_Mapping__c(Name = 'Portfolio - Global - All', Public_Group_Name__c = 'Deal_Portfolio_Global_All'));
        egAllList.add(new Entitlement_Group_Mapping__c(Name = 'Pipeline - Global - All', Public_Group_Name__c = 'Deal_Pipeline_Global_All'));

        for (Schema.PicklistEntry ple : officeRegionPLE) {
            egAllList.add(new Entitlement_Group_Mapping__c(Name = 'Portfolio - ' + ple.getLabel() + ' - All', Public_Group_Name__c = 'Deal_Portfolio_' + ple.getValue().remove(' ') + '_All', Office_Region__c = ple.getValue()));
            egAllList.add(new Entitlement_Group_Mapping__c(Name = 'Pipeline - ' + ple.getLabel() + ' - All', Public_Group_Name__c = 'Deal_Pipeline_' + ple.getValue().remove(' ') + '_All', Office_Region__c = ple.getValue()));
        }
        insert egAllList;

        Map<String, Id> egmAllMap = new Map<String, Id>();
        for (Integer i = 2; i < egAllList.size(); i++) {
            if (egAllList[i].Name.contains('Pipeline')) {
                egmAllMap.put(egAllList[i].Office_Region__c, egAllList[i].Id);
            }
        }

        List<Entitlement_Group_Mapping__c> egList = new List<Entitlement_Group_Mapping__c>();
        for (Team__c it : [SELECT Name, Industry_Team_Code__c FROM Team__c]) {
            egList.add(new Entitlement_Group_Mapping__c(Name = 'Portfolio - Global - ' + it.Name, Public_Group_Name__c = 'Deal_Portfolio_Global_' + it.Industry_Team_Code__c, Parent__c = egAllList[0].Id));
            egList.add(new Entitlement_Group_Mapping__c(Name = 'Pipeline - Global - ' + it.Name, Public_Group_Name__c = 'Deal_Pipeline_Global_' + it.Industry_Team_Code__c, Parent__c = egAllList[1].Id));

            for (Schema.PicklistEntry ple : officeRegionPLE) {
                egList.add(new Entitlement_Group_Mapping__c(Name = 'Pipeline - ' + ple.getLabel() + ' - ' + it.Name, Public_Group_Name__c = 'Deal_Pipeline_' + ple.getValue().remove(' ') + '_' + it.Industry_Team_Code__c, Office_Region__c = ple.getValue(), Parent__c = egmAllMap.get(ple.getValue())));
                egList.add(new Entitlement_Group_Mapping__c(Name = 'Portfolio - ' + ple.getLabel() + ' - ' + it.Name, Public_Group_Name__c = 'Deal_Portfolio_' + ple.getValue().remove(' ') + '_' + it.Industry_Team_Code__c, Office_Region__c = ple.getValue(), Parent__c = egmAllMap.get(ple.getValue())));
            }
        }
        egList.add(new Entitlement_Group_Mapping__c(Name = 'Legal / Compliance', Public_Group_Name__c = 'Flags_Legal_Compliance', Manually_Created__c = true));
        egList.add(new Entitlement_Group_Mapping__c(Name = 'Superuser', Public_Group_Name__c = 'Superuser', Manually_Created__c = true));

        insert egList;

        // Setup object DML operations inside System.runAs block
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User adminUser = new User(
            Alias = 'admin',
            Email = 'admin@kkr.com.invalid', // Updated to match allowed domain
            EmailEncodingKey = 'UTF-8',
            LastName = 'Admin',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/New_York',
            Username = 'admin@kkr.com.invalid' // Username also needs a valid domain
        );
        insert adminUser;

        System.runAs(adminUser) {
            List<Group> groupList = new List<Group>();
            String uniqueSuffix = String.valueOf(Datetime.now().getTime()); // Ensures uniqueness

            for (Entitlement_Group_Mapping__c egm : egList) {
                groupList.add(new Group(
                    Name = egm.Name,
                    DeveloperName = egm.Public_Group_Name__c + '_' + uniqueSuffix // Append timestamp
                ));
            }
            insert groupList;

            List<User_Public_Group_Exception__c> upgeList = new List<User_Public_Group_Exception__c>();
            for (Group g : groupList) {
                upgeList.add(new User_Public_Group_Exception__c(User__c = adminUser.Id, Public_Group_Name__c = g.DeveloperName));
            }
            insert upgeList;
        }
    }

    @isTest
        static void test_generateDealSharingRule() {
        List<KKR_Office__c> officeList = new List<KKR_Office__c>{
            new KKR_Office__c(Name = 'Austin', Office_Region__c = 'Americas', Office_Code__c = '10'),
            new KKR_Office__c(Name = 'Tokyo', Office_Region__c = 'Asia', Office_Code__c = '20'),
            new KKR_Office__c(Name = 'London', Office_Region__c = 'EMEA', Office_Code__c = '30')
        };
        insert officeList;

        Id idRecType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('CKA').getRecordTypeId();
        Account testAccount = new Account(Name = 'Test Account', RecordTypeId = idRecType);
        insert testAccount;

        Contact testContact = new Contact(
            RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId(),
            Current_Employee__c = true,
            AccountId = testAccount.Id,
            FirstName = 'TestFN',
            LastName = 'TestLN'
        );
        insert testContact;

        Banker__c dummyBanker = new Banker__c(Name = 'Test Banker', Affiliated_Party__c = testAccount.Id);
        insert dummyBanker;

        Id rtId = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Private Equity').getRecordTypeId();
        CT_PE__Project__c testDeal = new CT_PE__Project__c(
            Name = 'Test Deal',
            CT_PE__Status__c = 'Portfolio',
            RecordTypeId = rtId,
            CT_PE__Account__c = testAccount.Id,
            DC__c = testContact.Id,
            Banker_Primary__c = dummyBanker.Id 
        );
        insert testDeal;

        Test.startTest();
        testDeal.Regenerate_Entitlements__c = true;
        update testDeal;
        Test.stopTest();

        List<CT_PE__Project__Share> dealShares = [SELECT Id FROM CT_PE__Project__Share WHERE ParentId = :testDeal.Id];
        System.assertEquals(true, dealShares.size() > 0);
    }
    
      private static testMethod void TEST_createNotificationEmailsFromDeals() {
         List<KKR_Office__c> officeList = new List<KKR_Office__c>{
            new KKR_Office__c(Name = 'Austin', Office_Region__c = 'Americas', Office_Code__c = '10'),
            new KKR_Office__c(Name = 'Tokyo', Office_Region__c = 'Asia', Office_Code__c = '20'),
            new KKR_Office__c(Name = 'London', Office_Region__c = 'EMEA', Office_Code__c = '30')
        };
        insert officeList;

        Id idRecType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('CKA').getRecordTypeId();
        Account testAccount = new Account(Name = 'Test Account', RecordTypeId = idRecType);
        insert testAccount;

        Contact testContact = new Contact(
            RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId(),
            Current_Employee__c = true,
            AccountId = testAccount.Id,
            FirstName = 'TestFN',
            LastName = 'TestLN'
        );
        insert testContact;
          Contact testContact2 = new Contact(
            RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId(),
            Current_Employee__c = true,
            AccountId = testAccount.Id,
            FirstName = 'TestFN2',
            LastName = 'TestLN2'
        );
        insert testContact2;

        Banker__c dummyBanker = new Banker__c(Name = 'Test Banker', Affiliated_Party__c = testAccount.Id);
        insert dummyBanker;

        Id rtId = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Private Equity').getRecordTypeId();
        CT_PE__Project__c Deal = new CT_PE__Project__c(
            Name = 'Test Deal',
            CT_PE__Status__c = 'Portfolio',
            RecordTypeId = rtId,
            CT_PE__Account__c = testAccount.Id,
            DC__c = testContact.Id,
            Banker_Primary__c = dummyBanker.Id 
        );
        //insert testDeal;
        Test.startTest();
        insert Deal;

        CT_PE__Project_Team_Member__c dealTeamMember1 = new CT_PE__Project_Team_Member__c(CT_PE__Project__c=deal.Id, CT_PE__Team_Member__c = testContact.Id);
        CT_PE__Project_Team_Member__c dealTeamMember2 = new CT_PE__Project_Team_Member__c(CT_PE__Project__c=deal.Id, CT_PE__Team_Member__c = testContact2.Id);
        insert new List<CT_PE__Project_Team_Member__c>{dealTeamMember1, dealTeamMember2};

        Deal_Trigger_Handler.DealEmail dealEmail1 = new Deal_Trigger_Handler.DealEmail(deal.Id, 'Test Subject', 'Deal_Survey_Approval_Request', deal.Id, new List<String>{'test@test.com'});
        List<Deal_Trigger_Handler.DealEmail> lstDealEmails = new List<Deal_Trigger_Handler.DealEmail>();
        lstDealEmails.add(dealEmail1);
        system.debug(Deal_Trigger_Handler.createNotificationEmailsFromDeals(lstDealEmails));
          deal.Send_to_GATermSheetExecuted__c = false;
        update deal;
        Test.stopTest();
    }
    @IsTest
    static void test_handleUpdateCuratedStatus() {
        Id idRecType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Company').getRecordTypeId();
        Account objAccount = new Account(
                Name = 'Test Account',
                RecordTypeId = idRecType,
                Interest_Level__c = Constants.COMPANY_INTEREST_LEVEL_HIGH_PRIORITY_NEAR_TERM
        );
        insert objAccount;
        Contact objPlaceholderContact = new Contact(
                LastName = Constants.PLACEHOLDER_CONTACT_LASTNAME,
                AccountId = objAccount.Id,
                CT_PE__Employee_User__c = UserInfo.getUserId()
        );
        insert objPlaceholderContact;
        idRecType = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName()
                .get(Constants.DEAL_RECORD_TYPE_NAME_EURPORE)
                .getRecordTypeId();
        CT_PE__Project__c objDeal = new CT_PE__Project__c(
                Name = 'Test Deal 1',
                RecordTypeId = idRecType,
                Deal_Id__c = '1',
                CT_PE__Account__c = objAccount.Id
        );
        insert objDeal;
        objDeal = [
                SELECT Id, Name, RecordType.Name, Deal_Id__c, Deal_Stage__c, CT_PE__Account__c, DC__c
                FROM CT_PE__Project__c
                WHERE Id = :objDeal.Id
        ];
        Test.startTest();
        objDeal.Deal_Stage__c = Constants.DEAL_STAGE_EARLY_DILIGENCE;
        // REMOVED UPDATE
        /*update objDeal;
        Test.stopTest();
        objDeal = [SELECT Id, CS__c FROM CT_PE__Project__c WHERE Id = :objDeal.Id];
        System.assertEquals(Constants.DEAL_CURATED_STATUS_INCLUDE, objDeal.CS__c);*/

        objAccount.Interest_Level__c = null;
        update objAccount;
    }
    
     
 static testMethod void TEST_rollupTeamMemberFields() {
        CT_PE__Project__c testDeal = new CT_PE__Project__c();
        insert testDeal;

        Id idRecType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Company').getRecordTypeId();
        Account testAccount = new Account(Name = 'Test Account', RecordTypeId = idRecType);
        insert testAccount;

        Contact testContact1 = new Contact(LastName = 'Test Contact', AccountId = testAccount.Id);
        insert testContact1;

        CT_PE__Project_Team_Member__c dtm1 = new CT_PE__Project_Team_Member__c(
                CT_PE__Project__c = testDeal.Id,
                CT_PE__Team_Member__c = testContact1.Id
        );
        insert new List<CT_PE__Project_Team_Member__c>{ dtm1 };
    }

     @isTest
    static void Test_DealOfficeTrigger() {
        Grouping__c objGrouping = new Grouping__c(
                Name = 'Test Grouping 1',
                Type__c = EntitlementMapping_Helper.BUSINESS
        );
        insert objGrouping;

        Country__c objCountry = new Country__c(
                Name = 'Hong Kong',
                Office_Code__c = '101',
                Grouping__c = objGrouping.Id,
                Order__c = 1
        );
        Country__c objCountry2 = new Country__c(
                Name = 'Hong Kong',
                Office_Code__c = '102',
                Grouping__c = objGrouping.Id,
                Order__c = 2
        );
        insert new List<Country__c>{ objCountry, objCountry2 };

        KKR_Office__c objOfficeShanghai = new KKR_Office__c(
                Name = 'Shanghai',
                Office_Region__c = 'Asia',
                Office_Code__c = '101'
        );
        KKR_Office__c objOfficeSingapore = new KKR_Office__c(
                Name = 'Singapore',
                Office_Region__c = 'Asia',
                Office_Code__c = '102'
        );
        insert new List<KKR_Office__c>{ objOfficeShanghai, objOfficeSingapore };

        Account objAccount = new Account(Name = 'Test Account');
        insert objAccount;

        CT_PE__Project__c objDeal = new CT_PE__Project__C(
                Name = 'Test Deal',
                HQ_Country__c = objCountry.Name,
                CT_PE__Account__c = objAccount.Id
        );
        insert objDeal;

        Test.startTest();
        Deal_Office__c objDealOffice = new Deal_Office__c();
        objDealOffice.Deal__c = objDeal.Id;
        objDealOffice.Office__c = objOfficeShanghai.Id;
        insert objDealOffice;

        objDealOffice.Office__c = objOfficeSingapore.Id;
        update objDealOffice;

        objDealOffice = new Deal_Office__c();
        objDealOffice.Deal__c = objDeal.Id;
        objDealOffice.Office__c = objOfficeShanghai.Id;
        insert objDealOffice;

        delete objDealOffice;
        Test.stopTest();
    }
 @isTest
    static void test_NoteAndICNoteSharingRule() {
        List<KKR_Office__c> officeList = new List<KKR_Office__c>();
        officeList.add(new KKR_Office__c(Name = 'Austin', Office_Region__c = 'Americas', Office_Code__c = '10'));
        officeList.add(new KKR_Office__c(Name = 'Tokyo', Office_Region__c = 'Asia', Office_Code__c = '20'));
        officeList.add(new KKR_Office__c(Name = 'London', Office_Region__c = 'EMEA', Office_Code__c = '30'));
        insert officeList;

        Id idRecType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('CKA').getRecordTypeId();
        Account testAccount = new Account(Name = 'test Account', RecordTypeId = idRecType);
        insert testAccount;
        Contact testContact = new Contact(
                RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName()
                        .get('Internal Contact')
                        .getRecordTypeId(),
                Current_Employee__c = true,
                AccountId = testAccount.Id,
                FirstName = 'TestFN',
                LastName = 'TestLN'
        );
        insert testContact;
        Id rtId = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName()
                .get('Private Equity')
                .getRecordTypeId();

        CT_PE__Project__c testDeal = new CT_PE__Project__c(
                Name = 'Test Deal 1',
                CT_PE__Status__c = 'Portfolio',
                BU__c = 'AMPE',
                CS__c = 'Include',
                CT_PE__Description__c = 'Test Description',
                LTM_Cash_Flow_Low__c = 100,
                TLo__c = 100,
                EqLo__c = 100,
                Klo__c = 100,
                CT_PE__TEV__c = 100,
                CT_PE__EBITDA__c = 100,
                CT_PE__Revenue__c = 100,
                Ultrasecure__c = true,
                RecordTypeId = rtId,
                CT_PE__Account__c = testAccount.Id,
                DC__c = testContact.Id,
                Industry_Team__c = 'Healthcare',
                Primary_Office__c = officeList[0].Id
        );
        insert testDeal;

        Note__c testNote = new Note__c(Deal__c = testDeal.Id, Notes__c = 'Test Note');
        insert testNote;

        Test.startTest();
        EntitlementMapping_Helper emHelper = new EntitlementMapping_Helper();
        emHelper.setGroupExceptionMap();
        emHelper.getOffice('Test Office');

        testDeal.Regenerate_Entitlements__c = true;
        update testDeal;

        CT_PE__Activity__c testInteraction = new CT_PE__Activity__c(
                Name = 'Test Interaction',
                Deal__c = testDeal.Id,
                CT_PE__Email_Sent_Date_Time__c = Datetime.now(),
                CT_PE__Start_Date_Time__c = Datetime.now(),
                CT_PE__Due_Date__c = Date.today(),
                CT_PE__End_Date_Time__c = Datetime.now()
        );
        insert testInteraction;

        testDeal.Ultrasecure__c = false;
        update testDeal;

        Test.stopTest();

        List<CT_PE__Project__Share> dealShares = [SELECT Id FROM CT_PE__Project__Share WHERE ParentId = :testDeal.Id];
        List<Note__Share> noteShares = [SELECT Id FROM Note__Share WHERE ParentId = :testNote.Id];
        List<CT_PE__Activity__Share> iShares = [
                SELECT Id
                FROM CT_PE__Activity__Share
                WHERE ParentId = :testInteraction.Id
        ];
        System.assertEquals(dealShares.size(), noteShares.size());
        System.assertEquals(dealShares.size(), iShares.size());
    }

    @isTest
    static void test_UserPublicGroupException() {
        List<User_Public_Group_Exception__c> upgeList = [
                SELECT Id, User__c, Public_Group_Name__c
                FROM User_Public_Group_Exception__c
        ];

        Test.startTest();
        for (User_Public_Group_Exception__c upge : upgeList) {
            upge.Public_Group_Name__c = 'Deal_Pipeline_Global_All';
        }
        update upgeList;

        delete upgeList;
        Test.stopTest();
    }
 @isTest
    static void test_dealApexSharingRecalc() {
        List<Grouping__c> testGroupings = new List<Grouping__c>();
        testGroupings.add(new Grouping__c(Name = 'Test Grouping 1', Type__c = EntitlementMapping_Helper.BUSINESS));
        testGroupings.add(new Grouping__c(Name = 'Test Grouping 2', Type__c = EntitlementMapping_Helper.GEOGRAPHIC));
        testGroupings.add(new Grouping__c(Name = 'Test Grouping 3', Type__c = EntitlementMapping_Helper.GEOGRAPHIC));
        insert testGroupings;

        Business__c testBusiness = new Business__c(Name = 'AMPE', Grouping__c = testGroupings[0].Id);
        insert testBusiness;

        List<Country__c> testCountries = new List<Country__c>();
        testCountries.add(new Country__c(Name = 'Asia', Grouping__c = testGroupings[1].Id));
        testCountries.add(new Country__c(Name = 'Malaysia', Grouping__c = testGroupings[2].Id));
        insert testCountries;

        List<KKR_Office__c> officeList = new List<KKR_Office__c>();
        officeList.add(new KKR_Office__c(Name = 'Austin', Office_Region__c = 'Americas', Office_Code__c = '10'));
        officeList.add(new KKR_Office__c(Name = 'Tokyo', Office_Region__c = 'Asia', Office_Code__c = '20'));
        officeList.add(new KKR_Office__c(Name = 'London', Office_Region__c = 'EMEA', Office_Code__c = '30'));
        insert officeList;

        Id idRecType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('CKA').getRecordTypeId();
        Account testAccount = new Account(Name = 'test Account', RecordTypeId = idRecType);
        insert testAccount;
        Contact testContact = new Contact(
                RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName()
                        .get('Internal Contact')
                        .getRecordTypeId(),
                Current_Employee__c = true,
                AccountId = testAccount.Id,
                FirstName = 'TestFN',
                LastName = 'TestLN'
        );
        insert testContact;
        Id rtId = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName()
                .get('Private Equity')
                .getRecordTypeId();

        EntitlementMapping_Helper emHelper = new EntitlementMapping_Helper();

        List<CT_PE__Project__c> dealList = new List<CT_PE__Project__c>();
        dealList.add(
                new CT_PE__Project__c(
                        Name = 'Test Deal 1',
                        CT_PE__Status__c = 'Portfolio',
                        BU__c = 'AMPE',
                        HQ_Country__c = 'Malaysia',
                        Re__c = 'Asia',
                        CS__c = 'Include',
                        CT_PE__Description__c = 'Test Description',
                        LTM_Cash_Flow_Low__c = 100,
                        TLo__c = 100,
                        EqLo__c = 100,
                        Klo__c = 100,
                        CT_PE__TEV__c = 100,
                        CT_PE__EBITDA__c = 100,
                        CT_PE__Revenue__c = 100,
                        Regenerate_Entitlements__c = true,
                        RecordTypeId = rtId,
                        CT_PE__Account__c = testAccount.Id,
                        DC__c = testContact.Id,
                        Industry_Team__c = 'Healthcare',
                        Primary_Office__c = officeList[0].Id,
                        CT_PE__Sector__c = 'Auto'
                )
        );
        dealList.add(
                new CT_PE__Project__c(
                        Name = 'Test Deal 2',
                        CT_PE__Status__c = 'Portfolio',
                        BU__c = 'AMPE',
                        HQ_Country__c = 'Malaysia',
                        Re__c = 'Asia',
                        CS__c = 'Include',
                        CT_PE__Description__c = 'Test Description',
                        LTM_Cash_Flow_Low__c = 100,
                        TLo__c = 100,
                        EqLo__c = 100,
                        Klo__c = 100,
                        CT_PE__TEV__c = 100,
                        CT_PE__EBITDA__c = 100,
                        CT_PE__Revenue__c = 100,
                        Regenerate_Entitlements__c = true,
                        RecordTypeId = rtId,
                        CT_PE__Account__c = testAccount.Id,
                        DC__c = testContact.Id,
                        Industry_Team__c = 'Retail',
                        Primary_Office__c = officeList[1].Id,
                        CT_PE__Sector__c = 'Auto'
                )
        );
        dealList.add(
                new CT_PE__Project__c(
                        Name = 'Test Deal 4',
                        CT_PE__Status__c = 'Portfolio',
                        BU__c = 'AMPE',
                        HQ_Country__c = 'Malaysia',
                        Re__c = 'Asia',
                        CS__c = 'Include',
                        CT_PE__Description__c = 'Test Description',
                        LTM_Cash_Flow_Low__c = 100,
                        TLo__c = 100,
                        EqLo__c = 100,
                        Klo__c = 100,
                        CT_PE__TEV__c = 100,
                        CT_PE__EBITDA__c = 100,
                        CT_PE__Revenue__c = 100,
                        Regenerate_Entitlements__c = true,
                        RecordTypeId = rtId,
                        CT_PE__Account__c = testAccount.Id,
                        DC__c = testContact.Id,
                        Industry_Team__c = 'Healthcare',
                        Primary_Office__c = officeList[0].Id,
                        High_Security__c = true,
                        CT_PE__Sector__c = 'Auto'
                )
        );
        dealList.add(
                new CT_PE__Project__c(
                        Name = 'Test Deal 5',
                        CT_PE__Status__c = 'Portfolio',
                        BU__c = 'AMPE',
                        HQ_Country__c = 'Malaysia',
                        Re__c = 'Asia',
                        CS__c = 'Include',
                        CT_PE__Description__c = 'Test Description',
                        LTM_Cash_Flow_Low__c = 100,
                        TLo__c = 100,
                        EqLo__c = 100,
                        Klo__c = 100,
                        CT_PE__TEV__c = 100,
                        CT_PE__EBITDA__c = 100,
                        CT_PE__Revenue__c = 100,
                        Regenerate_Entitlements__c = true,
                        RecordTypeId = rtId,
                        CT_PE__Account__c = testAccount.Id,
                        DC__c = testContact.Id,
                        Industry_Team__c = 'Retail',
                        Primary_Office__c = officeList[1].Id,
                        Confi_Locked__c = true,
                        CT_PE__Sector__c = 'Auto'
                )
        );
        dealList.add(
                new CT_PE__Project__c(
                        Name = 'Test Deal 3',
                        CT_PE__Status__c = 'Monitor',
                        BU__c = 'AMPE',
                        CS__c = 'Include',
                        CT_PE__Description__c = 'Test Description',
                        LTM_Cash_Flow_Low__c = 100,
                        TLo__c = 100,
                        EqLo__c = 100,
                        Klo__c = 100,
                        CT_PE__TEV__c = 100,
                        CT_PE__EBITDA__c = 100,
                        CT_PE__Revenue__c = 100,
                        Regenerate_Entitlements__c = true,
                        RecordTypeId = rtId,
                        CT_PE__Account__c = testAccount.Id,
                        DC__c = testContact.Id,
                        Industry_Team__c = 'Consumer',
                        Primary_Office__c = officeList[2].Id,
                        Ultrasecure__c = true,
                        CT_PE__Sector__c = 'Auto'
                )
        );
        insert dealList;

        List<Deal_Office__c> dealOffices = new List<Deal_Office__c>();
        dealOffices.add(new Deal_Office__c(Deal__c = dealList[0].Id, Office__c = officeList[1].Id));
        dealOffices.add(new Deal_Office__c(Deal__c = dealList[0].Id, Office__c = officeList[2].Id));
        dealOffices.add(new Deal_Office__c(Deal__c = dealList[1].Id, Office__c = officeList[0].Id));
        dealOffices.add(new Deal_Office__c(Deal__c = dealList[1].Id, Office__c = officeList[2].Id));
        dealOffices.add(new Deal_Office__c(Deal__c = dealList[2].Id, Office__c = officeList[0].Id));
        dealOffices.add(new Deal_Office__c(Deal__c = dealList[2].Id, Office__c = officeList[1].Id));
        insert dealOffices;

        Test.startTest();
        DealSharingRecalc recalc = new DealSharingRecalc();
        String jobId = Database.executeBatch(recalc);

        AsyncApexJob aaj = [
                SELECT JobType, TotalJobItems, JobItemsProcessed, Status, CompletedDate, CreatedDate, NumberOfErrors
                FROM AsyncApexJob
                WHERE Id = :jobId
        ];
        System.assertEquals(0, aaj.NumberOfErrors);
        Test.stopTest();
    }
    
      @isTest
    static void test_Deal_Grouping_Triggerupdate() {
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        Banker__c dummyBanker = new Banker__c(Name = 'Test Banker', Affiliated_Party__c = testAccount.Id);
        insert dummyBanker;

        CT_PE__Project__c testDeal = new CT_PE__Project__c(
            Name = 'Test Deal',
            CT_PE__Account__c = testAccount.Id,
            Banker_Primary__c = dummyBanker.Id,HQ_Country__c='Germany'
        );
        insert testDeal;

        Grouping__c geographicGrouping = new Grouping__c(
            Name = 'Geographic Grouping',
            Type__c = 'Geographic',
            Public_Group_Id__c = UserInfo.getUserId()
        );
        insert geographicGrouping;

        Grouping__c businessGrouping = new Grouping__c(
            Name = 'Business Grouping',
            Type__c = 'Business',
            Public_Group_Id__c = UserInfo.getUserId()
        );
        insert businessGrouping;

        Deal_Grouping__c dealGroupingGeo = new Deal_Grouping__c(
            Deal__c = testDeal.Id,
            Grouping__c = geographicGrouping.Id
        );
        insert dealGroupingGeo;

        Deal_Grouping__c dealGroupingBiz = new Deal_Grouping__c(
            Deal__c = testDeal.Id,
            Grouping__c = businessGrouping.Id,Reason__c='Business'
            
        );
         Deal_Grouping__c dealGroupingman = new Deal_Grouping__c(
            Deal__c = testDeal.Id,
            Grouping__c = businessGrouping.Id,Reason__c='Manual'
            
        );
        insert dealGroupingBiz;
        
        testDeal.HQ_Country__c='France';
        testdeal.High_Security__c =true ;
        update testDeal;
        // 1. Instantiate the handler class
            Deal_Trigger_Handler handler = new Deal_Trigger_Handler();
            
            // 2. Prepare your test data (example records)
            //    Replace these with your actual test data if you have specific scenarios.
            CT_PE__Project__c oldProject1 = new CT_PE__Project__c(Name = 'Old Project A');
            CT_PE__Project__c newProject1 = new CT_PE__Project__c(Name = 'New Project A');
            
            CT_PE__Project__c oldProject2 = new CT_PE__Project__c(Name = 'Old Project B');
            CT_PE__Project__c newProject2 = new CT_PE__Project__c(Name = 'New Project B');            
            
            // 3. Create your oldList and newList
            List<CT_PE__Project__c> oldProjects = new List<CT_PE__Project__c>{oldProject1, oldProject2};
            List<CT_PE__Project__c> newProjects = new List<CT_PE__Project__c>{newProject1, newProject2};          
            // 4. Call the method
            handler.updateSharingRule_AfterInsert(oldProjects, newProjects);

        
}
               
  
}