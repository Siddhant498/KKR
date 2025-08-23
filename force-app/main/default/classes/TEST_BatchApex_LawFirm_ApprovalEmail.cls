@IsTest(SeeAllData=false)
private class TEST_BatchApex_LawFirm_ApprovalEmail {
    private static Law_Firm_Approval_Request__c objLawFirm;

    @TestSetup
    static void setupData() {
        Account objAccount = new Account(Name = 'Test Account');
        insert objAccount;
        Contact objGALawFirmRecipientContact = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            Disable_Sandbox_Email_Override__c = true,
            Email = Label.GA_LawFirm_Recipients.split(';')[0]
        );
        insert objGALawFirmRecipientContact;
        CT_PE__Project__c objDeal = new CT_PE__Project__c(
            CT_PE__Account__c = objAccount.Id,
            Name = 'Test Project'
        );
        insert objDeal;
        objLawFirm = new Law_Firm_Approval_Request__c(
            Deal__c = objDeal.Id,
            GA_Law_Firm_Deal_Team_Notification__c = 'Submitted'
        );
        insert objLawFirm;
        CT_PE__System_Batch_Job__c systemBatchJob = new CT_PE__System_Batch_Job__c(
            CT_PE__Active__c = true,
            Name = BatchApex_LawFirm_ApprovalEmail.class.getName()
        );
        insert systemBatchJob;
    }

    @IsTest
    static void test_sendApprovalEmail() {
        BatchApex_LawFirm_ApprovalEmail batchApex = new BatchApex_LawFirm_ApprovalEmail();
        batchApex.SystemBatchJobName = BatchApex_LawFirm_ApprovalEmail.class.getName();
        Test.startTest();
        Database.executeBatch(batchApex);
        Test.stopTest();
        objLawFirm = [SELECT Id, GA_Law_Firm_Deal_Team_Notification__c FROM Law_Firm_Approval_Request__c LIMIT 1];
        System.assertEquals('Sent', objLawFirm.GA_Law_Firm_Deal_Team_Notification__c);
    }
}