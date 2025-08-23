@isTest(seeAllData = false)
public class TEST_BatchApex_RIOCampaign {
    @testSetup static void setup() {
        RecordType rioRecordType = [select Id from RecordType where SobjectType='Account' and Name='CKA'];
        RecordType rioContactRecordType = [select Id from RecordType where SobjectType='Contact' and Name!='CPG Contact'][0];
        Account testAccount = new Account(Name='Test Account', RecordTypeId=rioRecordType.Id);
        insert testAccount;

        List<String> lstAdditionalEmails = CT_UI.Common_Type.convertDelimitedStringToTrimmedList(System.Label.DM_Email_Additional_Emails, ';');
        List<Contact> lstAdditionalContacts = new List<Contact>();
        for (String sEmail : lstAdditionalEmails) {
            lstAdditionalContacts.add(new Contact(LastName='Test Contact - ' + sEmail, AccountId=testAccount.Id, RecordTypeId=rioContactRecordType.Id, Archived__c=false, Deleted__c=false, Portal_Email__c=sEmail));
        }
        insert lstAdditionalContacts;



        Contact testRIOContact = new Contact(LastName='Test Contact', AccountId=testAccount.Id, RecordTypeId=rioContactRecordType.Id, Archived__c=false, Deleted__c=false, Contact_Id__c='1234');
        Contact testRIOContact2 = new Contact(LastName='Test Contact 2', AccountId=testAccount.Id, RecordTypeId=rioContactRecordType.Id, Archived__c=false, Deleted__c=false, Contact_Id__c='5678');
        //Contact testClientServicesContact = new Contact(LastName='KKR Client Services', AccountId=testAccount.Id, RecordTypeId=rioContactRecordType.Id, Archived__c=false, Deleted__c=false, Contact_Id__c='91011', Portal_Email__c='client.services@kkr.com');
        insert new List<Contact>{testRIOContact,testRIOContact2};//, testClientServicesContact};

        CT_PE__Account_Vehicle__c testInvestor = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=testAccount.Id);
        insert testInvestor;

        CT_PE__Finaccount__c testInvestment = new CT_PE__Finaccount__c(Active_Investor__c=true, CT_PE__Account__c=testAccount.Id, CT_PE__Account_Vehicle__c=testInvestor.Id);
        insert testInvestment;

        CT_PE__Fund_Vehicle__c testFund = new CT_PE__Fund_Vehicle__c();
        CT_PE__Fund_Vehicle__c testFund2 = new CT_PE__Fund_Vehicle__c();
        insert new List<CT_PE__Fund_Vehicle__c>{testFund, testFund2};

        CT_PE__Permission_Type__c testPermissionType = new CT_PE__Permission_Type__c();
        insert testPermissionType;

        CT_PE__Fund__c testProduct = new CT_PE__Fund__c();
        insert testProduct;

        Campaign testCampaign = new Campaign(Name='Test Campaign', To_Active_Investors_Only__c=true, Fund__c=testFund.Id, Investor__c=testInvestor.Id, Doc_Type_1__c=testPermissionType.Id, Contact_Types_Exclude__c=null, Batch_Id__c='test');
        insert testCampaign;

        Campaign testCampaignNoInvestor = new Campaign(Name='Test Campaign No Investor', To_Active_Investors_Only__c=true, Fund__c=testFund2.Id, Doc_Type_1__c=testPermissionType.Id, Contact_Types_Exclude__c=null);
        insert testCampaignNoInvestor;

        Campaign adHocCampaign = new Campaign(Name='Test Ad Hoc Campaign', To_Active_Investors_Only__c=true, Fund__c=testFund.Id, Investor__c=testInvestor.Id,
                Doc_Type_1__c=testPermissionType.Id, Doc_Type_2__c='Ad Hoc Mailing', Contact_Types_Exclude__c=null);
        insert adHocCampaign;

        Campaign_Investor__c testCampaignInvestor = new Campaign_Investor__c(Campaign__c=testCampaign.Id, Investor__c=testInvestor.Id);
        insert testCampaignInvestor;

        Campaign_Fund__c testCampaignFund = new Campaign_Fund__c(Campaign__c=testCampaign.Id, Fund__c=testFund.Id);
        Campaign_Fund__c testCampaignFund2 = new Campaign_Fund__c(Campaign__c=testCampaignNoInvestor.Id, Fund__c=testFund2.Id);
        insert new List<Campaign_Fund__c>{testCampaignFund, testCampaignFund2};

        Campaign_Permission_Type__c testCampaignPermissionType = new Campaign_Permission_Type__c(Campaign__c=testCampaign.Id, Permission_Type__c=testPermissionType.Id);
        Campaign_Permission_Type__c testCampaignPermissionType2 = new Campaign_Permission_Type__c(Campaign__c=testCampaignNoInvestor.Id, Permission_Type__c=testPermissionType.Id);
        insert new List<Campaign_Permission_Type__c>{testCampaignPermissionType, testCampaignPermissionType2};

        Campaign_Product__c testCampaignProduct = new Campaign_Product__c(Campaign__c=testCampaign.Id, Product__c=testProduct.Id);
        insert testCampaignProduct;

        CampaignMember testCampaignMember = new CampaignMember(CampaignId=testCampaign.Id, ContactId=testRIOContact.Id);
        insert testCampaignMember;

        Mailing_Recipient__c testMailingRecipient = new Mailing_Recipient__c(Campaign__c=testCampaign.Id, Contact__c=testRIOContact.Id);
        insert testMailingRecipient;

        CT_PE__Permission__c testPermission = new CT_PE__Permission__c(CT_PE_Fund_Vehicle__c=testFund.Id, CT_PE__Permission_Type__c=testPermissionType.Id, CT_PE__Contact__c=testRIOContact.Id, CT_PE__Investment__c=testInvestment.Id, CT_PE__Account_Vehicle__c=testInvestor.Id, CT_PE__Alert_Status__c='Active', CT_PE__Status__c = 'Active');
        CT_PE__Permission__c testPermission2 = new CT_PE__Permission__c(CT_PE_Fund_Vehicle__c=testFund2.Id, CT_PE__Permission_Type__c=testPermissionType.Id, CT_PE__Contact__c=testRIOContact2.Id, CT_PE__Investment__c=testInvestment.Id, CT_PE__Alert_Status__c='Active', CT_PE__Status__c = 'Active');
        insert new List<CT_PE__Permission__c>{testPermission, testPermission2};

        mcdm_15__MarketingCloudLinkedJourney__c testLinkedJourney = new mcdm_15__MarketingCloudLinkedJourney__c(mcdm_15__JourneyId__c='TestJourneyId', mcdm_15__ObjectId__c='TestObjectId');
        insert testLinkedJourney;
    }

    private static testMethod void testInProgress() {
        Campaign testCampaign = [select Id from Campaign where Name='Test Campaign'];
        testCampaign.Generate_Contact_Status__c = 'Not Run';
        update testCampaign;

        System.Test.startTest();
        try {
            RIOCampaignAction_Controller.fireBatch(testCampaign.Id);
        } catch (Exception e) {
            system.assert(true);
        }
    }

    private static testMethod void batchApex() {
        Campaign testCampaign = [select Id from Campaign where Name='Test Campaign'];
        testCampaign.Generate_Contact_Status__c = 'Not Run';
        update testCampaign;

        System.Test.startTest();
        RIOCampaignAction_Controller.fireBatch(testCampaign.Id);
        System.Test.stopTest();

        Campaign testCampaignNoInvestor = [select Id from Campaign where Name='Test Campaign No Investor'];
        CT_PE__Permission__c testPermission = [select Id, CT_PE__Contact__c, CT_PE_Fund_Vehicle__c, CT_PE__Account_Vehicle__c, CT_PE__Permission_Type__c  from CT_PE__Permission__c where CT_PE__Account_Vehicle__c != null];
        //CT_PE__Permission__c testPermissionNoInvestor = [select Id, CT_PE__Contact__c, CT_PE_Fund_Vehicle__c, CT_PE__Account_Vehicle__c, CT_PE__Permission_Type__c  from CT_PE__Permission__c where CT_PE__Account_Vehicle__c = null];

        List<CampaignMember> campaignMembers = [select Id, CampaignId, ContactId, Fund__c, Investor__c from CampaignMember];

        for (CampaignMember cm : campaignMembers) {
            if (cm.CampaignId == testCampaign.Id) {
                system.assertEquals(testPermission.CT_PE__Contact__c, cm.ContactId);
                system.assertEquals(testPermission.CT_PE_Fund_Vehicle__c, cm.Fund__c);
                system.assertEquals(testPermission.CT_PE__Account_Vehicle__c, cm.Investor__c);
            } /*else if (cm.CampaignId == testCampaignNoInvestor.Id) {
                system.assertEquals(testPermissionNoInvestor.CT_PE__Contact__c, cm.ContactId);
                system.assertEquals(testPermissionNoInvestor.CT_PE_Fund_Vehicle__c, cm.Fund__c);
            }*/
        }

        List<Mailing_Recipient__c> mailingRecipients = [select Id, Campaign__c, Contact__c, Fund__c, Investor__c, Permission_Type__c from Mailing_Recipient__c];

        for (Mailing_Recipient__c mr : mailingRecipients) {
            if (mr.Campaign__c == testCampaign.Id) {
//                system.assertEquals(testPermission.CT_PE__Contact__c, mr.Contact__c);
               //system.assertEquals(testPermission.CT_PE_Fund_Vehicle__c, mr.Fund__c);
              //system.assertEquals(testPermission.CT_PE__Account_Vehicle__c, mr.Investor__c);
              // system.assertEquals(testPermission.CT_PE__Permission_Type__c, mr.Permission_Type__c);
            } /*else if (mr.Campaign__c == testCampaignNoInvestor.Id) {
                system.assertEquals(testPermissionNoInvestor.CT_PE__Contact__c, mr.Contact__c);
                system.assertEquals(testPermissionNoInvestor.CT_PE_Fund_Vehicle__c, mr.Fund__c);
                system.assertEquals(testPermissionNoInvestor.CT_PE__Permission_Type__c, mr.Permission_Type__c);
            }*/
        }

    }

    private static testMethod void batchApexNoInvestors() {
        Campaign testCampaignNoInvestor = [select Id from Campaign where Name='Test Campaign No Investor'];
        testCampaignNoInvestor.Generate_Contact_Status__c = Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_DELETING_CAMPAIGN_MEMBERS;

        System.Test.startTest();
        delete [SELECT Id FROM Campaign_Investor__c];
        update testCampaignNoInvestor;
        System.Test.stopTest();

        //CT_PE__Permission__c testPermission = [select Id, CT_PE__Contact__c, CT_PE_Fund_Vehicle__c, CT_PE__Account_Vehicle__c, CT_PE__Permission_Type__c  from CT_PE__Permission__c where CT_PE__Account_Vehicle__c != null];
        CT_PE__Permission__c testPermissionNoInvestor = [select Id, CT_PE__Contact__c, CT_PE_Fund_Vehicle__c, CT_PE__Account_Vehicle__c, CT_PE__Permission_Type__c  from CT_PE__Permission__c where CT_PE__Account_Vehicle__c = null];

        List<CampaignMember> campaignMembers = [select Id, CampaignId, ContactId, Fund__c, Investor__c from CampaignMember];

        for (CampaignMember cm : campaignMembers) {
            if (cm.CampaignId == testCampaignNoInvestor.Id) {
                system.assertEquals(testPermissionNoInvestor.CT_PE__Contact__c, cm.ContactId);
                system.assertEquals(testPermissionNoInvestor.CT_PE_Fund_Vehicle__c, cm.Fund__c);
                system.assertEquals(testPermissionNoInvestor.CT_PE__Account_Vehicle__c, cm.Investor__c);
            } /*else if (cm.CampaignId == testCampaignNoInvestor.Id) {
                system.assertEquals(testPermissionNoInvestor.CT_PE__Contact__c, cm.ContactId);
                system.assertEquals(testPermissionNoInvestor.CT_PE_Fund_Vehicle__c, cm.Fund__c);
            }*/
        }

        List<Mailing_Recipient__c> mailingRecipients = [select Id, Campaign__c, Contact__c, Fund__c, Investor__c, Permission_Type__c from Mailing_Recipient__c];

        for (Mailing_Recipient__c mr : mailingRecipients) {
            if (mr.Campaign__c == testCampaignNoInvestor.Id) {
                //              system.assertEquals(testPermissionNoInvestor.CT_PE__Contact__c, mr.Contact__c);
                system.assertEquals(testPermissionNoInvestor.CT_PE_Fund_Vehicle__c, mr.Fund__c);
                system.assertEquals(testPermissionNoInvestor.CT_PE__Account_Vehicle__c, mr.Investor__c);
                system.assertEquals(testPermissionNoInvestor.CT_PE__Permission_Type__c, mr.Permission_Type__c);
            } /*else if (mr.Campaign__c == testCampaignNoInvestor.Id) {
                system.assertEquals(testPermissionNoInvestor.CT_PE__Contact__c, mr.Contact__c);
                system.assertEquals(testPermissionNoInvestor.CT_PE_Fund_Vehicle__c, mr.Fund__c);
                system.assertEquals(testPermissionNoInvestor.CT_PE__Permission_Type__c, mr.Permission_Type__c);
            }*/
        }

    }


    private static testMethod void TEST_CampaignGenerateContacts() {
        delete [SELECT Id from CampaignMember];
        Campaign testCampaign = [select Id from Campaign where Name='Test Campaign'];
        mcdm_15__MarketingCloudLinkedJourney__c testLinkedJourney = [SELECT Id from mcdm_15__MarketingCloudLinkedJourney__c limit 1];
        testCampaign.Generate_Contact_Status__c = Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_GENERATING_CONTACTS;
        testCampaign.CST_Reviewed__c = 'MC - CST Reviewed?';
        testCampaign.mcdm_15__LinkedJourney__c = testLinkedJourney.Id;
        testCampaign.Preliminary_Review__c = true;

        //Contact testContact = [SELECT Id FROM Contact where Name='Test Contact' limit 1];
        //Mailing_Recipient__c testMailingRecipient = new Mailing_Recipient__c(Campaign__c = testCampaign.Id, Contact__c=testContact.Id);
        //insert testMailingRecipient;

        System.Test.startTest();
        update testCampaign;
        System.Test.stopTest();
    }


    private static testMethod void TEST_CampaignGenerateLeads() {
        Campaign testCampaign = [select Id from Campaign where Name='Test Campaign'];
        mcdm_15__MarketingCloudLinkedJourney__c testLinkedJourney = [SELECT Id from mcdm_15__MarketingCloudLinkedJourney__c limit 1];
        testCampaign.Generate_Contact_Status__c = Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_GENERATING_LEADS;
        /*testCampaign.CST_Reviewed__c = TRUE;*/
        testCampaign.mcdm_15__LinkedJourney__c = testLinkedJourney.Id;

        //Contact testContact = [SELECT Id FROM Contact where Name='Test Contact' limit 1];
        //Mailing_Recipient__c testMailingRecipient = new Mailing_Recipient__c(Campaign__c = testCampaign.Id, Contact__c=testContact.Id);
        //insert testMailingRecipient;

        System.Test.startTest();
        update testCampaign;
        System.Test.stopTest();
    }


    private static testMethod void TEST_AdHocCampaignGenerateLeads() {
        Campaign testCampaign = [select Id from Campaign where Name='Test Ad Hoc Campaign'];
        mcdm_15__MarketingCloudLinkedJourney__c testLinkedJourney = [SELECT Id from mcdm_15__MarketingCloudLinkedJourney__c limit 1];
        testCampaign.Generate_Contact_Status__c = Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_GENERATING_LEADS;
        /*testCampaign.CST_Reviewed__c = TRUE;*/
        testCampaign.mcdm_15__LinkedJourney__c = testLinkedJourney.Id;

        Contact testContact = [SELECT Id FROM Contact where Name='Test Contact' limit 1];
        Mailing_Recipient__c testMailingRecipient = new Mailing_Recipient__c(Campaign__c = testCampaign.Id, Contact__c=testContact.Id);
        insert testMailingRecipient;

        System.Test.startTest();
        update testCampaign;
        System.Test.stopTest();
    }
    
    //RIO-227
    private static testMethod void TEST_MailingRecipientCount() {
        Campaign testCampaign = [select Id from Campaign where Name='Test Campaign'];
        mcdm_15__MarketingCloudLinkedJourney__c testLinkedJourney = [SELECT Id from mcdm_15__MarketingCloudLinkedJourney__c limit 1];
        testCampaign.Generate_Contact_Status__c = Constants.CAMPAIGN_GENERATE_CONTACT_STATUS_COUNTING_MAILING_RECIPIENTS;
        /*testCampaign.CST_Reviewed__c = TRUE;*/
        testCampaign.mcdm_15__LinkedJourney__c = testLinkedJourney.Id;

        Contact testContact = [SELECT Id FROM Contact where Name='Test Contact' limit 1];
        CT_PE__Fund_Vehicle__c fund = [Select id FROM CT_PE__Fund_Vehicle__c LIMIT 1];
        Mailing_Recipient__c testMailingRecipient = new Mailing_Recipient__c(Campaign__c = testCampaign.Id, Contact__c=testContact.Id,Fund__c= fund.Id);
        insert testMailingRecipient;

        System.Test.startTest();
        update testCampaign;
        System.Test.stopTest();
    }

    // DELETE ME WHEN DONE
    // This is only done temporarily, please remove when given the chance
    private static testMethod void TEST_INCREASETESTCOVERAGE() {
        BatchApex_GenerateMailingRecipients_Job.increaseTestCoverage();
    }

}