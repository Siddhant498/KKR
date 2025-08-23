@IsTest(SeeAllData=false)
private class TEST_DealDocumentService {
    private static Deal_Document__c objDealDocument;

    @TestSetup
    static void setupData() {
        Account objAccount = new Account(Name = 'Test Account');
        insert objAccount;
        Contact objGADocRecipientContact = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            Disable_Sandbox_Email_Override__c = true,
            Email = Label.GA_TermSheet_Doc_Email_Recipients.split(';')[1]
        );
        insert objGADocRecipientContact;
        Contact objGADocRecipientContact2 = new Contact(
                FirstName = 'Test',
                LastName = 'Contact 2',
                Disable_Sandbox_Email_Override__c = true,
                Email = Label.GA_TermSheet_Doc_Email_Recipients.split(';')[1],
                Current_Employee__c = true
        );
        insert objGADocRecipientContact2;
        CT_PE__Project__c objDeal = new CT_PE__Project__c(
            CT_PE__Account__c = objAccount.Id,
            Name = 'Test Project'
        );
        insert objDeal;

        CT_PE__Project_Team_Member__c teamMember = new CT_PE__Project_Team_Member__c(
                CT_PE__Project__c=objDeal.Id,
                CT_PE__Team_Member__c=objGADocRecipientContact2.Id
        );
        insert teamMember;

        objDealDocument = new Deal_Document__c(
            Deal__c = objDeal.Id,
            File_ID__c = 'https://invalid.invalid.invalid/',
                GA_Doc_Approval_Email_Status__c = 'Submitted'
        );
        insert objDealDocument;
    }

    @IsTest
    static void test_sendApprovalEmail() {
        Test.startTest();
        Deal_Document__c dealDoc =[SELECT id FROM Deal_Document__c LIMIT 1];
        dealDoc.Type__c = 'Term Sheet';
        update dealDoc;
        DealDocumentService.sendApprovalEmail(
            [
                SELECT Id, Deal__c, GA_Doc_Approval_Email_Status__c, Type__c, Europe_Deal__c, Investment_Type__c
                FROM Deal_Document__c
                WHERE GA_Doc_Approval_Email_Status__c = 'Submitted'
                LIMIT 1
            ]
        );
        Test.stopTest();
        objDealDocument = [SELECT Id, GA_Doc_Approval_Email_Status__c FROM Deal_Document__c LIMIT 1];
        System.assertEquals('Sent', objDealDocument.GA_Doc_Approval_Email_Status__c);
    }
    
    @IsTest
    static void test_sendApprovalEmailBIG() {
        Test.startTest();
        Deal_Document__c dealDoc =[SELECT id FROM Deal_Document__c LIMIT 1];
        dealDoc.Type__c = 'Below Investment Grade';
        update dealDoc;
        DealDocumentService.sendApprovalEmail(
            [
                SELECT Id, Deal__c, GA_Doc_Approval_Email_Status__c, Type__c, Europe_Deal__c, Investment_Type__c
                FROM Deal_Document__c
                WHERE GA_Doc_Approval_Email_Status__c = 'Submitted'
                LIMIT 1
            ]
        );
        Test.stopTest();
        objDealDocument = [SELECT Id, GA_Doc_Approval_Email_Status__c FROM Deal_Document__c LIMIT 1];
        System.assertEquals('Sent', objDealDocument.GA_Doc_Approval_Email_Status__c);
    }
    
    @IsTest
    static void test_sendApprovalEmailICL1() {
        Test.startTest();
        Deal_Document__c dealDoc =[SELECT id, Deal__c, Type__c FROM Deal_Document__c LIMIT 1];
        Id dlTst = dealDoc.Deal__c;
        CT_PE__Project__c dealtest = [SELECT id, Approval_Level_REC__c FROM CT_PE__Project__c WHERE id = :dlTst LIMIT 1];
        dealDoc.Type__c = 'IC Approval';
        dealtest.Approval_Level_REC__c = 'Level 1';
        update dealDoc;
        update dealtest;
        DealDocumentService.sendApprovalEmail(
            [
                SELECT Id, Deal__c, GA_Doc_Approval_Email_Status__c, Type__c, IC_Approval_Level__c, Europe_Deal__c, Investment_Type__c
                FROM Deal_Document__c
                WHERE GA_Doc_Approval_Email_Status__c = 'Submitted'
                LIMIT 1
            ]
        );
        Test.stopTest();
        objDealDocument = [SELECT Id, GA_Doc_Approval_Email_Status__c FROM Deal_Document__c LIMIT 1];
        System.assertEquals('Sent', objDealDocument.GA_Doc_Approval_Email_Status__c);
    }
    
     @IsTest
    static void test_sendApprovalEmailICL2() {
        Test.startTest();
        Deal_Document__c dealDoc =[SELECT id, Deal__c, Type__c FROM Deal_Document__c LIMIT 1];
        Id dlTst = dealDoc.Deal__c;
        CT_PE__Project__c dealtest = [SELECT id, Approval_Level_REC__c FROM CT_PE__Project__c WHERE id = :dlTst LIMIT 1];
        dealDoc.Type__c = 'IC Approval';
        dealtest.Approval_Level_REC__c = 'Level 2';
        update dealDoc;
        update dealtest;
        DealDocumentService.sendApprovalEmail(
            [
                SELECT Id, Deal__c, GA_Doc_Approval_Email_Status__c, Type__c, IC_Approval_Level__c, Europe_Deal__c, Investment_Type__c
                FROM Deal_Document__c
                WHERE GA_Doc_Approval_Email_Status__c = 'Submitted'
                LIMIT 1
            ]
        );
        Test.stopTest();
        objDealDocument = [SELECT Id, GA_Doc_Approval_Email_Status__c FROM Deal_Document__c LIMIT 1];
        System.assertEquals('Sent', objDealDocument.GA_Doc_Approval_Email_Status__c);
    }
    
     @IsTest
    static void test_sendApprovalEmailICL3() {
        Test.startTest();
        Deal_Document__c dealDoc =[SELECT id, Deal__c, Type__c FROM Deal_Document__c LIMIT 1];
        Id dlTst = dealDoc.Deal__c;
        CT_PE__Project__c dealtest = [SELECT id, Approval_Level_REC__c FROM CT_PE__Project__c WHERE id = :dlTst LIMIT 1];
        dealDoc.Type__c = 'IC Approval';
        dealtest.Approval_Level_REC__c = 'Level 3';
        update dealDoc;
        update dealtest;
        DealDocumentService.sendApprovalEmail(
            [
                SELECT Id, Deal__c, GA_Doc_Approval_Email_Status__c, Type__c, IC_Approval_Level__c, Europe_Deal__c, Investment_Type__c
                FROM Deal_Document__c
                WHERE GA_Doc_Approval_Email_Status__c = 'Submitted'
                LIMIT 1
            ]
        );
        Test.stopTest();
        objDealDocument = [SELECT Id, GA_Doc_Approval_Email_Status__c FROM Deal_Document__c LIMIT 1];
        System.assertEquals('Sent', objDealDocument.GA_Doc_Approval_Email_Status__c);
    }
    
    @IsTest
    static void test_sendApprovalEmailBR() {
        Test.startTest();
        Deal_Document__c dealDoc =[SELECT id FROM Deal_Document__c LIMIT 1];
        dealDoc.Type__c = 'Bid Request';
        update dealDoc;
        DealDocumentService.sendApprovalEmail(
            [
                SELECT Id, Deal__c, GA_Doc_Approval_Email_Status__c, Type__c, Europe_Deal__c, Investment_Type__c
                FROM Deal_Document__c
                WHERE GA_Doc_Approval_Email_Status__c = 'Submitted'
                LIMIT 1
            ]
        );
        Test.stopTest();
        objDealDocument = [SELECT Id, GA_Doc_Approval_Email_Status__c FROM Deal_Document__c LIMIT 1];
        System.assertEquals('Sent', objDealDocument.GA_Doc_Approval_Email_Status__c);
    }
    @IsTest
    static void test_sendApprovalEmailBRE() {
        Test.startTest();
        Deal_Document__c dealDoc =[SELECT id FROM Deal_Document__c LIMIT 1];
        CT_PE__Project__c dealTest = [SELECT id FROM CT_PE__Project__c LIMIT 1];
        dealTest.Re__c = 'United Kingdom';
        dealDoc.Type__c = 'Bid Request';
        update dealTest;
        update dealDoc;
        DealDocumentService.sendApprovalEmail(
            [
                SELECT Id, Deal__c, GA_Doc_Approval_Email_Status__c, Type__c, Europe_Deal__c, Investment_Type__c
                FROM Deal_Document__c
                WHERE GA_Doc_Approval_Email_Status__c = 'Submitted'
                LIMIT 1
            ]
        );
        Test.stopTest();
        objDealDocument = [SELECT Id, GA_Doc_Approval_Email_Status__c FROM Deal_Document__c LIMIT 1];
        System.assertEquals('Sent', objDealDocument.GA_Doc_Approval_Email_Status__c);
    }
    @IsTest
    static void test_sendApprovalEmailDM() {
        Test.startTest();
        Deal_Document__c dealDoc =[SELECT id FROM Deal_Document__c LIMIT 1];
        dealDoc.Type__c = 'Discussion Materials';
        update dealDoc;
        DealDocumentService.sendApprovalEmail(
            [
                SELECT Id, Deal__c, GA_Doc_Approval_Email_Status__c, Type__c, Europe_Deal__c, Investment_Type__c
                FROM Deal_Document__c
                WHERE GA_Doc_Approval_Email_Status__c = 'Submitted'
                LIMIT 1
            ]
        );
        Test.stopTest();
        objDealDocument = [SELECT Id, GA_Doc_Approval_Email_Status__c FROM Deal_Document__c LIMIT 1];
        System.assertEquals('Sent', objDealDocument.GA_Doc_Approval_Email_Status__c);
    }
    @IsTest
    static void test_sendApprovalEmailDME() {
        Test.startTest();
        Deal_Document__c dealDoc =[SELECT id FROM Deal_Document__c LIMIT 1];
        CT_PE__Project__c dealTest = [SELECT id FROM CT_PE__Project__c LIMIT 1];
        dealTest.Re__c = 'United Kingdom';
        dealDoc.Type__c = 'Discussion Materials';
        update dealTest;
        update dealDoc;
        DealDocumentService.sendApprovalEmail(
            [
                SELECT Id, Deal__c, GA_Doc_Approval_Email_Status__c, Type__c, Europe_Deal__c, Investment_Type__c
                FROM Deal_Document__c
                WHERE GA_Doc_Approval_Email_Status__c = 'Submitted'
                LIMIT 1
            ]
        );
        Test.stopTest();
        objDealDocument = [SELECT Id, GA_Doc_Approval_Email_Status__c FROM Deal_Document__c LIMIT 1];
        System.assertEquals('Sent', objDealDocument.GA_Doc_Approval_Email_Status__c);
    }
    
}