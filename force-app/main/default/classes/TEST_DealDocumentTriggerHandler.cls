@IsTest
private class TEST_DealDocumentTriggerHandler {
    private static CT_PE__Project__c objDeal;
    private static Deal_Document__c objDealDocument;
    private static Contact objGADocRecipientContact;
    private static Contact userContact;

    @TestSetup
    static void setupData(){
        Account objAccount = new Account(Name='Test Account');
        insert objAccount;
        objGADocRecipientContact = new Contact(FirstName='Test', LastName='Contact', Disable_Sandbox_Email_Override__c=true);
        userContact = new Contact(LastName='TestContact', CT_PE__Employee_User__c=UserInfo.getUserId());
        insert new List<Contact>{objGADocRecipientContact, userContact};
        CT_PE__Project__c objDeal = new CT_PE__Project__c(CT_PE__Account__c=objAccount.Id, Name='Test Project');
        insert objDeal;
        CT_PE__Project_Team_Member__c newdlTeam = new CT_PE__Project_Team_Member__c(CT_PE__Project__c=objDeal.id, CT_PE__Team_Member__c=userContact.id);
        insert newdlTeam;
        objDealDocument = new Deal_Document__c(Deal__c=objDeal.Id);
        insert objDealDocument;
    }

    @IsTest
    static void test_sendApprovalEmail() {
        initData();
        objDealDocument.Type__c= 'Below Investment Grade';
        objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'New';
        List<Contact> contactlist = [SELECT id FROM Contact];
        Test.startTest();
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_SEC_BIG_Doc_Email_Recipients.split(';')[1];
            update contactlist[i];
        }
        system.debug('Label.GA_SEC_BIG_Doc_Email_Recipients.split(\';\')[1]: ' + Label.GA_SEC_BIG_Doc_Email_Recipients.split(';')[1]);
        system.debug('Contacts: ' + [select Id, Email from Contact]);
        update objDealDocument;
        objDealDocument.Approval_Status__c = 'Pending';
        objDealDocument.Most_Recent_Approver__c = 'Automated Process';
		update objDealDocument;
        objDealDocument.Approval_Status__c = 'Approved';
        update objDealDocument;
        System.assertEquals(1, Limits.getEmailInvocations(),  ' An email should be sent');
        Test.stopTest();
        // Assert emails have been sent
    }
    
    @IsTest
    static void test_sendApprovalEmailSASBBIG() {
        initData();
        objDeal.IT_REC__c = 'Securities – SASB (BIG + Non Control)';
        objDealDocument.Type__c= 'Below Investment Grade';
        objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'New';
        List<Contact> contactlist = [SELECT id FROM Contact];
        Test.startTest();
        update objDeal;
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_SEC_BIG_Doc_Email_Recipients.split(';')[1];
            update contactlist[i];
        }
        system.debug('Label.GA_SEC_BIG_Doc_Email_Recipients.split(\';\')[1]: ' + Label.GA_SEC_BIG_Doc_Email_Recipients.split(';')[1]);
        system.debug('Contacts: ' + [select Id, Email from Contact]);
        update objDealDocument;
        objDealDocument.Approval_Status__c = 'Pending';
        objDealDocument.Most_Recent_Approver__c = 'Automated Process';
		update objDealDocument;
        objDealDocument.Approval_Status__c = 'Approved';
        update objDealDocument;
        System.assertEquals(1, Limits.getEmailInvocations(),  ' An email should be sent');
        Test.stopTest();
        // Assert emails have been sent
    }
    
    @IsTest
    static void test_mostRecentApproverDealTeamEmailTS() {
        initData();
        objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'Rejected';
        objDealDocument.Rejected_By__c = 'test';
        objDealDocument.Type__c = 'Term Sheet';
        List<Contact> contactlist = [SELECT id FROM Contact];
        system.debug('contactList: ' + contactlist);
        Test.startTest();
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_SEC_BIG_Doc_Email_Recipients.split(';')[1];
            update contactlist[i];
        }
        objDeal.RecordTypeid = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Real Estate Credit - Direct Lending').getRecordTypeId();
        system.debug('objDealDocument.Approval_Status__c: ' + objDealDocument.Approval_Status__c);
        update objDeal;
        update objDealDocument;
        Test.stopTest();
        // Assert emails have been sent
        System.assertEquals(0, Limits.getEmailInvocations(),  ' An email should be sent');
    }
    @IsTest
    static void test_mostRecentApproverDealTeamEmailTSE() {
        initData();
        objDeal.Re__c = 'United Kingdom';
        objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'Rejected';
        objDealDocument.Rejected_By__c = 'test';
        objDealDocument.Type__c = 'Term Sheet';
        List<Contact> contactlist = [SELECT id FROM Contact];
        system.debug('contactList: ' + contactlist);
        Test.startTest();
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_SEC_BIG_Doc_Email_Recipients.split(';')[1];
            update contactlist[i];
        }
        objDeal.RecordTypeid = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Real Estate Credit - Direct Lending').getRecordTypeId();
        system.debug('objDealDocument.Approval_Status__c: ' + objDealDocument.Approval_Status__c);
        update objDeal;
        update objDealDocument;
        Test.stopTest();
        // Assert emails have been sent
        System.assertEquals(0, Limits.getEmailInvocations(),  ' An email should be sent');
    }
    
    @IsTest
    static void test_mostRecentApproverDealTeamEmailBIG() {
        initData();
        objDeal.IT_REC__c = 'Securities – SASB (BIG + Non Control)';
        objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'Rejected';
        objDealDocument.Rejected_By__c = 'test';
        objDealDocument.Type__c = 'Below Investment Grade';
        List<Contact> contactlist = [SELECT id FROM Contact];
        system.debug('contactList: ' + contactlist);
        Test.startTest();
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_SEC_BIG_Doc_Email_Recipients.split(';')[1];
            update contactlist[i];
        }
        objDeal.RecordTypeid = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Real Estate Credit - Securities').getRecordTypeId();
        system.debug('objDealDocument.Approval_Status__c: ' + objDealDocument.Approval_Status__c);
        update objDeal;
        update objDealDocument;
        Test.stopTest();
        // Assert emails have been sent
        System.assertEquals(0, Limits.getEmailInvocations(),  ' An email should be sent');
    }
    @IsTest
    static void test_mostRecentApproverDealTeamEmailIG() {
        initData();
        objDeal.IT_REC__c = 'Securities – SASB (BIG + Non Control)';
        objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'Rejected';
        objDealDocument.Rejected_By__c = 'test';
        objDealDocument.Type__c = 'Investment Grade';
        List<Contact> contactlist = [SELECT id FROM Contact];
        system.debug('contactList: ' + contactlist);
        Test.startTest();
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_SEC_BIG_Doc_Email_Recipients.split(';')[1];
            update contactlist[i];
        }
        objDeal.RecordTypeid = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Real Estate Credit - Securities').getRecordTypeId();
        system.debug('objDealDocument.Approval_Status__c: ' + objDealDocument.Approval_Status__c);
        update objDeal;
        update objDealDocument;
        Test.stopTest();
        // Assert emails have been sent
        System.assertEquals(0, Limits.getEmailInvocations(),  ' An email should be sent');
    }
    @IsTest
    static void test_mostRecentApproverDealTeamEmailBIGSASB() {
        initData();
        objDeal.IT_REC__c = 'Securities – SASB (Control / First Loss)';
        objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'Rejected';
        objDealDocument.Rejected_By__c = 'test';
        objDealDocument.Type__c = 'Below Investment Grade';
        List<Contact> contactlist = [SELECT id FROM Contact];
        system.debug('contactList: ' + contactlist);
        Test.startTest();
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_SEC_BIG_Doc_Email_Recipients.split(';')[1];
            update contactlist[i];
        }
        objDeal.RecordTypeid = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Real Estate Credit - Securities').getRecordTypeId();
        system.debug('objDealDocument.Approval_Status__c: ' + objDealDocument.Approval_Status__c);
        update objDeal;
        update objDealDocument;
        Test.stopTest();
        // Assert emails have been sent
        System.assertEquals(0, Limits.getEmailInvocations(),  ' An email should be sent');
    }
    
    @IsTest
    static void test_mostRecentApproverDealTeamEmailBR() {
        initData();
        objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'Rejected';
        objDealDocument.Rejected_By__c = 'test';
        objDealDocument.Type__c = 'Bid Request';
        List<Contact> contactlist = [SELECT id FROM Contact];
        system.debug('contactList: ' + contactlist);
        Test.startTest();
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_SEC_BIG_Doc_Email_Recipients.split(';')[1];
            update contactlist[i];
        }
        objDeal.RecordTypeid = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Real Estate Credit - Direct Lending').getRecordTypeId();
        system.debug('objDealDocument.Approval_Status__c: ' + objDealDocument.Approval_Status__c);
        update objDeal;
        update objDealDocument;
        Test.stopTest();
        // Assert emails have been sent
        System.assertEquals(0, Limits.getEmailInvocations(),  ' An email should be sent');
    }
    @IsTest
    static void test_mostRecentApproverDealTeamEmailBRE() {
        initData();
        objDeal.Re__c = 'United Kingdom';
        objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'Rejected';
        objDealDocument.Rejected_By__c = 'test';
        objDealDocument.Type__c = 'Bid Request';
        List<Contact> contactlist = [SELECT id FROM Contact];
        system.debug('contactList: ' + contactlist);
        Test.startTest();
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_SEC_BIG_Doc_Email_Recipients.split(';')[1];
            update contactlist[i];
        }
        objDeal.RecordTypeid = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Real Estate Credit - Direct Lending').getRecordTypeId();
        system.debug('objDealDocument.Approval_Status__c: ' + objDealDocument.Approval_Status__c);
        update objDeal;
        update objDealDocument;
        Test.stopTest();
        // Assert emails have been sent
        System.assertEquals(0, Limits.getEmailInvocations(),  ' An email should be sent');
    }
    
    @IsTest
    static void test_mostRecentApproverDealTeamEmailDM() {
        initData();
        objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'Rejected';
        objDealDocument.Rejected_By__c = 'test';
        objDealDocument.Type__c = 'Discussion Materials';
        List<Contact> contactlist = [SELECT id FROM Contact];
        system.debug('contactList: ' + contactlist);
        Test.startTest();
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_SEC_BIG_Doc_Email_Recipients.split(';')[1];
            update contactlist[i];
        }
        objDeal.RecordTypeid = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Real Estate Credit - Direct Lending').getRecordTypeId();
        system.debug('objDealDocument.Approval_Status__c: ' + objDealDocument.Approval_Status__c);
        update objDeal;
        update objDealDocument;
        Test.stopTest();
        // Assert emails have been sent
        System.assertEquals(0, Limits.getEmailInvocations(),  ' An email should be sent');
    }
    @IsTest
    static void test_mostRecentApproverDealTeamEmailDME() {
        initData();
        objDeal.Re__c = 'United Kingdom';
        objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'Rejected';
        objDealDocument.Rejected_By__c = 'test';
        objDealDocument.Type__c = 'Discussion Materials';
        List<Contact> contactlist = [SELECT id FROM Contact];
        system.debug('contactList: ' + contactlist);
        Test.startTest();
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_SEC_BIG_Doc_Email_Recipients.split(';')[1];
            update contactlist[i];
        }
        objDeal.RecordTypeid = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Real Estate Credit - Direct Lending').getRecordTypeId();
        system.debug('objDealDocument.Approval_Status__c: ' + objDealDocument.Approval_Status__c);
        update objDeal;
        update objDealDocument;
        Test.stopTest();
        // Assert emails have been sent
        System.assertEquals(0, Limits.getEmailInvocations(),  ' An email should be sent');
    }

    
    @IsTest
    static void test_mostRecentApproverDealTeamEmailIC() {
        initData();
        objDeal.Approval_Level_REC__c = 'Level 1';
        objDeal.RecordTypeid = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Real Estate Credit - Direct Lending').getRecordTypeId();
        objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'Rejected';
        objDealDocument.Rejected_By__c = 'test';
        objDealDocument.Type__c = 'IC Approval';
        List<Contact> contactlist = [SELECT id FROM Contact];
        system.debug('contactList: ' + contactlist);
        Test.startTest();
        update objDeal;
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_IC_Level_1_Email.split(';')[1];
            update contactlist[i];
        }
        system.debug('objDealDocument.Approval_Status__c: ' + objDealDocument.Approval_Status__c);
        update objDealDocument;
        Test.stopTest();
        // Assert emails have been sent
        System.assertEquals(0, Limits.getEmailInvocations(),  ' An email should be sent');
    }

    @IsTest
    static void test_sendApprovalEmailIG() {
        initData();
        objDealDocument.Type__c= 'Investment Grade';
        objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'Approved';
        List<Contact> contactlist = [SELECT id FROM Contact];
        Test.startTest();
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_SEC_IG_Doc_Email_Recipients.split(';')[1];
            update contactlist[i];
        }
        system.debug('Label.GA_SEC_BIG_Doc_Email_Recipients.split(\';\')[1]: ' + Label.GA_SEC_IG_Doc_Email_Recipients.split(';')[1]);
        system.debug('Contacts: ' + [select Id, Email from Contact]);
        update objDealDocument;
        System.assertEquals(1, Limits.getEmailInvocations(),  ' An email should be sent');
        Test.stopTest();
        // Assert emails have been sent
    }
    
    @IsTest
    static void test_sendApprovalEmailTS() {
        initData();
        objDealDocument.Type__c= 'Term Sheet';
        objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'Approved';
        List<Contact> contactlist = [SELECT id FROM Contact];
        Test.startTest();
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_TermSheet_Doc_Email_Recipients.split(';')[1];
            update contactlist[i];
        }
        system.debug('Label.GA_SEC_BIG_Doc_Email_Recipients.split(\';\')[1]: ' + Label.GA_TermSheet_Doc_Email_Recipients.split(';')[1]);
        system.debug('Contacts: ' + [select Id, Email from Contact]);
        update objDealDocument;
        System.assertEquals(1, Limits.getEmailInvocations(),  ' An email should be sent');
        Test.stopTest();
        // Assert emails have been sent
    }
    @IsTest
    static void test_sendApprovalEmailTSE() {
        initData();
        objDeal.Re__c = 'United Kingdom';
        objDealDocument.Type__c= 'Term Sheet';
        objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'Approved';
        List<Contact> contactlist = [SELECT id FROM Contact];
        Test.startTest();
        update objDeal;
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_TermSheet_Doc_Email_Recipients.split(';')[1];
            update contactlist[i];
        }
        system.debug('Label.GA_SEC_BIG_Doc_Email_Recipients.split(\';\')[1]: ' + Label.GA_TermSheet_Doc_Email_Recipients.split(';')[1]);
        system.debug('Contacts: ' + [select Id, Email from Contact]);
        update objDealDocument;
        System.assertEquals(1, Limits.getEmailInvocations(),  ' An email should be sent');
        Test.stopTest();
        // Assert emails have been sent
    }
    
    @IsTest
    static void test_sendApprovalEmailBR() {
        initData();
        objDealDocument.Type__c= 'Bid Request';
        objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'Approved';
        List<Contact> contactlist = [SELECT id FROM Contact];
        Test.startTest();
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_BidRequest_Doc_Email_Recipients.split(';')[1];
            update contactlist[i];
        }
        system.debug('Label.GA_SEC_BIG_Doc_Email_Recipients.split(\';\')[1]: ' + Label.GA_BidRequest_Doc_Email_Recipients.split(';')[1]);
        system.debug('Contacts: ' + [select Id, Email from Contact]);
        update objDealDocument;
        System.assertEquals(1, Limits.getEmailInvocations(),  ' An email should be sent');
        Test.stopTest();
        // Assert emails have been sent
    }
    
    @IsTest
    static void test_sendApprovalEmailBRE() {
        initData();
        objDeal.Re__c = 'United Kingdom';
        objDealDocument.Type__c= 'Bid Request';
        objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'Approved';
        List<Contact> contactlist = [SELECT id FROM Contact];
        Test.startTest();
        update objDeal;
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_BidRequest_Doc_Email_Recipients.split(';')[1];
            update contactlist[i];
        }
        system.debug('Label.GA_SEC_BIG_Doc_Email_Recipients.split(\';\')[1]: ' + Label.GA_BidRequest_Doc_Email_Recipients.split(';')[1]);
        system.debug('Contacts: ' + [select Id, Email from Contact]);
        update objDealDocument;
        System.assertEquals(1, Limits.getEmailInvocations(),  ' An email should be sent');
        Test.stopTest();
        // Assert emails have been sent
    }
    
    @IsTest
    static void test_sendApprovalEmailDM() {
        initData();
        objDealDocument.Type__c= 'Discussion Materials';
        objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'Approved';
        List<Contact> contactlist = [SELECT id FROM Contact];
        Test.startTest();
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_BidRequest_Doc_Email_Recipients.split(';')[1];
            update contactlist[i];
        }
        system.debug('Label.GA_SEC_BIG_Doc_Email_Recipients.split(\';\')[1]: ' + Label.GA_BidRequest_Doc_Email_Recipients.split(';')[1]);
        system.debug('Contacts: ' + [select Id, Email from Contact]);
        update objDealDocument;
        System.assertEquals(1, Limits.getEmailInvocations(),  ' An email should be sent');
        Test.stopTest();
        // Assert emails have been sent
    }
    @IsTest
    static void test_sendApprovalEmailDME() {
        initData();
        objDeal.Re__c = 'United Kingdom';
        objDealDocument.Type__c= 'Discussion Materials';
        objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'Approved';
        List<Contact> contactlist = [SELECT id FROM Contact];
        Test.startTest();
        update objDeal;
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_BidRequest_Doc_Email_Recipients.split(';')[1];
            update contactlist[i];
        }
        system.debug('Label.GA_SEC_BIG_Doc_Email_Recipients.split(\';\')[1]: ' + Label.GA_BidRequest_Doc_Email_Recipients.split(';')[1]);
        system.debug('Contacts: ' + [select Id, Email from Contact]);
        update objDealDocument;
        System.assertEquals(1, Limits.getEmailInvocations(),  ' An email should be sent');
        Test.stopTest();
        // Assert emails have been sent
    }
    
    @IsTest
    static void test_sendApprovalEmailIC() {
        initData();
        objDeal.Approval_Level_REC__c = 'Level 1';
        objDealDocument.Type__c= 'IC Approval';
        objDeal.Re__c = 'United States';
        objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'Approved';
        List<Contact> contactlist = [SELECT id FROM Contact];
        Test.startTest();
        update objDeal;
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_IC_Level_1_Email.split(';')[1];
            update contactlist[i];
        }
        system.debug('Label.GA_SEC_BIG_Doc_Email_Recipients.split(\';\')[1]: ' + Label.GA_IC_Level_1_Email.split(';')[1]);
        system.debug('Contacts: ' + [select Id, Email from Contact]);
        update objDealDocument;
        System.assertEquals(1, Limits.getEmailInvocations(),  ' An email should be sent');
        Test.stopTest();
        // Assert emails have been sent
    }
    
    @IsTest
    static void test_sendApprovalEmailICE() {
        initData();
        objDeal.Approval_Level_REC__c = 'Level 1';
        objDealDocument.Type__c= 'IC Approval';
        objDeal.Re__c = 'United Kingdom';
        objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'Approved';
        List<Contact> contactlist = [SELECT id FROM Contact];
        Test.startTest();
        update objDeal;
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_IC_Level_1_Email.split(';')[1];
            update contactlist[i];
        }
        system.debug('Label.GA_SEC_BIG_Doc_Email_Recipients.split(\';\')[1]: ' + Label.GA_IC_Level_1_Email.split(';')[1]);
        system.debug('Contacts: ' + [select Id, Email from Contact]);
        update objDealDocument;
        System.assertEquals(1, Limits.getEmailInvocations(),  ' An email should be sent');
        Test.stopTest();
        // Assert emails have been sent
    }
    
    @IsTest
    static void test_sendApprovalEmailIC2() {
        initData();
        objDeal.Approval_Level_REC__c = 'Level 2';
        objDealDocument.Type__c= 'IC Approval';
		objDeal.Re__c = 'United States';
    	objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'Approved';
        List<Contact> contactlist = [SELECT id FROM Contact];
        Test.startTest();
        update objDeal;
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_IC_Level_1_Email.split(';')[1];
            update contactlist[i];
        }
        system.debug('Label.GA_SEC_BIG_Doc_Email_Recipients.split(\';\')[1]: ' + Label.GA_IC_Level_1_Email.split(';')[1]);
        system.debug('Contacts: ' + [select Id, Email from Contact]);
        update objDealDocument;
        System.assertEquals(1, Limits.getEmailInvocations(),  ' An email should be sent');
        Test.stopTest();
        // Assert emails have been sent
    }
    
    @IsTest
    static void test_sendApprovalEmailIC2E() {
        initData();
        objDeal.Approval_Level_REC__c = 'Level 2';
        objDealDocument.Type__c= 'IC Approval';
		objDeal.Re__c = 'United Kingdom';
    	objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'Approved';
        List<Contact> contactlist = [SELECT id FROM Contact];
        Test.startTest();
        update objDeal;
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_IC_Level_1_Email.split(';')[1];
            update contactlist[i];
        }
        system.debug('Label.GA_SEC_BIG_Doc_Email_Recipients.split(\';\')[1]: ' + Label.GA_IC_Level_1_Email.split(';')[1]);
        system.debug('Contacts: ' + [select Id, Email from Contact]);
        update objDealDocument;
        System.assertEquals(1, Limits.getEmailInvocations(),  ' An email should be sent');
        Test.stopTest();
        // Assert emails have been sent
    }
    
    @IsTest
    static void test_sendApprovalEmailIC3() {
        initData();
        objDeal.Approval_Level_REC__c = 'Level 3';
        objDeal.Re__c = 'United Kingdom';
        objDealDocument.Type__c= 'IC Approval';
        objDealDocument.File_ID__c = 'https://invalid.invalid.invalid/';
        objDealDocument.Approval_Status__c = 'Approved';
        List<Contact> contactlist = [SELECT id FROM Contact];
        Test.startTest();
        update objDeal;
        for (Integer i = 0;i<contactlist.size();i++){
            contactlist[i].Email = Label.GA_IC_Level_1_Email.split(';')[1];
            update contactlist[i];
        }
        system.debug('Label.GA_SEC_BIG_Doc_Email_Recipients.split(\';\')[1]: ' + Label.GA_IC_Level_1_Email.split(';')[1]);
        system.debug('Contacts: ' + [select Id, Email from Contact]);
        update objDealDocument;
        System.assertEquals(1, Limits.getEmailInvocations(),  ' An email should be sent');
        Test.stopTest();
        // Assert emails have been sent
    }

    static void initData() {
        objDeal = [SELECT Id FROM CT_PE__Project__c WHERE Name='Test Project' LIMIT 1];
        objDealDocument = [SELECT Id, Deal__c FROM Deal_Document__c WHERE Deal__r.Name='Test Project' LIMIT 1];
    }
}