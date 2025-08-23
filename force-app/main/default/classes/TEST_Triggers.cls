@isTest(SeeAllData=false)
public class TEST_Triggers {

    private static testMethod void Test_MailingRecipient_Trigger() {
        Campaign testCampaign = new Campaign(Name='Test Campaign');
        insert testCampaign;

        Mailing_Recipient__c mailingRecipient = new Mailing_Recipient__c(Campaign__c=testCampaign.Id);

        insert mailingRecipient;
        update mailingRecipient;
    }

    private static testMethod void Test_CampaignMember_Trigger() {
        Campaign testCampaign = new Campaign(Name='Test Campaign');
        insert testCampaign;

        Account testAccount = new Account(Name='Test Account');
        insert testAccount;

        Contact testContact = new Contact(LastName='Test Contact', AccountId=testAccount.Id);
        insert testContact;

        CampaignMember testCampaignMember = new CampaignMember(
                CampaignId=testCampaign.Id,
                ContactId=testContact.Id
        );

        insert testCampaignMember;
        update testCampaignMember;
    }

    private static testMethod void Test_FundsImpacted_Trigger() {
        Case inquiry = new Case();
        insert inquiry;

        CT_PE__Fund_Vehicle__c fund = new CT_PE__Fund_Vehicle__c();
        insert fund;

        Funds_Impacted__c fundsImpacted = new Funds_Impacted__c(
                CT_PE_Investor_Request__c = inquiry.Id,
                CT_PE_Fund__c = fund.Id
        );

        insert fundsImpacted;
        update fundsImpacted;
        delete fundsImpacted;
    }

    private static testMethod void Test_InvestorsImpacted_Trigger() {
        Case inquiry = new Case();
        insert inquiry;

        Account acc = new Account(Name='Test Account');
        insert acc;

        CT_PE__Account_Vehicle__c investor = new CT_PE__Account_Vehicle__c(CT_PE__Account__c = acc.Id);
        insert investor;

        Investors_Impacted__c investorsImpacted = new Investors_Impacted__c(
                CT_PE_Investor_Request__c = inquiry.Id,
                CT_PE_Investor__c = investor.Id
        );

        insert investorsImpacted;
        update investorsImpacted;
        delete investorsImpacted;
    }

    @IsTest
    private static void TEST_RootCause_Trigger() {
        Root_Cause__c objRootCause = new Root_Cause__c(Name='Test');
        Test.startTest();
        insert objRootCause;
        update objRootCause;
        delete objRootCause;
        Test.stopTest();
    }

    private static testMethod void Test_ContactChangeRequest_Trigger() {
        Account testAccount = new Account(Name='Test Account');
        insert testAccount;

        Contact testContact = new Contact(LastName='Test Contact', AccountId=testAccount.Id);
        insert testContact;

        Contact_Change_Request__c ccr = new Contact_Change_Request__c(Contact__c=testContact.Id);
        insert ccr;
        update ccr;
        delete ccr;
    }

    private static testMethod void Test_Fund_Grouping_Trigger() {
        CT_PE__Fund_Vehicle__c testFund = new CT_PE__Fund_Vehicle__c();
        insert testFund;

        Fund_Group__c fundGroup = new Fund_Group__c();
        insert fundGroup;

        Fund_Grouping__c fg = new Fund_Grouping__c(Fund__c=testFund.Id, Fund_Group__c=fundGroup.Id);
        insert fg;
        update fg;
        delete fg;
    }

    private static testMethod void Test_LPACInvestors_Trigger() {
        CT_PE__Permission_Type__c pt = new CT_PE__Permission_Type__c(Migration_Id__c='20051');
        insert pt;

        LPAC_Membership__c lpacMembership = new LPAC_Membership__c();
        insert lpacMembership;

        LPAC_Investors__c lpacInvestors = new LPAC_Investors__c(LPAC_Membership__c=lpacMembership.Id);
        insert lpacInvestors;
        update lpacInvestors;
        delete lpacInvestors;
    }

    private static testMethod void Test_FOFControl_Trigger() {
        CT_PE__Fund_Vehicle__c fund = new CT_PE__Fund_Vehicle__c();
        insert fund;

        FoF_Control__c foFControl = new FoF_Control__c(Post_to_Fund__c=fund.Id, Prompt_Fund__c=fund.Id);
        insert foFControl;
        update foFControl;
        delete foFControl;
    }

    private static testMethod void Test_BulkActionItem_Trigger() {
        CT_PE__Bulk_Action__c bulkAction = new CT_PE__Bulk_Action__c();
        insert bulkAction;

        CT_PE__Bulk_Action_Item__c bai = new CT_PE__Bulk_Action_Item__c(CT_PE__Bulk_Action__c=bulkAction.Id);
        insert bai;
        update bai;
        delete bai;
    }

    private static testMethod void Test_WealthTeam_Trigger() {
        Wealth_Team__c wealthTeam = new Wealth_Team__c();
        insert wealthTeam;
        update wealthTeam;
        delete wealthTeam;
    }

    private static testMethod void Test_BooksOut_Trigger() {
        Books_Out__c booksOut = new Books_Out__c();
        insert booksOut;
        update booksOut;
        delete booksOut;
    }

    private static testMethod void Test_Branch_Trigger() {
        Account acc = new Account(Name='Test Account');
        insert acc;
        CT_PE__Office__c branch = new CT_PE__Office__c(CT_PE__Account__c=acc.Id);
        insert branch;
        update branch;
        delete branch;
    }
    
    private static testMethod void Test_LeadRM_Trigger() {
        Account testAccount = new Account(Name='Test Account');
        insert testAccount;
        Contact internalContact = new Contact(
            RecordTypeId=Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Internal_Contact').getRecordTypeId(),
            LastName='Internal',
            AccountId=testAccount.Id,
            CT_PE__Employee_User__c=UserInfo.getUserId()
        );
        insert internalContact;
        Opportunity opp = new Opportunity(Name = 'Test',StageName = 'Prospecting',CloseDate = Date.today());
        insert opp;
        Lead_RM__c objLeadRM = new Lead_RM__c(Pipeline__c=opp.Id,RM__c=internalContact.Id);
        insert objLeadRM;
        update objLeadRM;
        delete objLeadRM;
    }
    private static testMethod void Test_Sales_Trigger() {
        // Added On 10/04/2025 Insert Custom Setting
        KCS_Setting__c setting = new KCS_Setting__c();
		setting.Name = 'sales_trigger';
		setting.Enable__c = true;
		insert setting;
        Sales__c sale = new Sales__c();
        insert sale;
        update sale;
        delete sale;
    }
    private static testMethod void Test_SalesCredit_Trigger() {
        Sales_Credit__c salecredit = new Sales_Credit__c();
        insert salecredit;
        update salecredit;
        delete salecredit;
    }
    private static testMethod void Test_Trade_Trigger() {
        Trade__c trade = new Trade__c();
        insert trade;
        update trade;
        delete trade;
        undelete trade;
    }
}