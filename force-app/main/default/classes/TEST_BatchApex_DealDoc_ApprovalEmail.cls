@IsTest(SeeAllData=false)
private class TEST_BatchApex_DealDoc_ApprovalEmail {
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
        CT_PE__Project__c objDeal = new CT_PE__Project__c(
            CT_PE__Account__c = objAccount.Id,
            Name = 'Test Project',
            Re__c = 'United States'
        );
        insert objDeal;
        objDealDocument = new Deal_Document__c(
            Deal__c = objDeal.Id,
            File_ID__c = 'https://invalid.invalid.invalid/',
                GA_Doc_Approval_Email_Status__c = 'Submitted',
                Type__c='Term Sheet'
        );
        insert objDealDocument;
        CT_PE__System_Batch_Job__c systemBatchJob = new CT_PE__System_Batch_Job__c(
            CT_PE__Active__c = true,
            Name = BatchApex_DealDoc_ApprovalEmail.class.getName()
        );
        insert systemBatchJob;
    }

    @IsTest
    static void test_sendApprovalEmail() {
        BatchApex_DealDoc_ApprovalEmail batchApex = new BatchApex_DealDoc_ApprovalEmail();
        batchApex.SystemBatchJobName = BatchApex_DealDoc_ApprovalEmail.class.getName();
        Test.startTest();
        Database.executeBatch(batchApex);
        Test.stopTest();
        objDealDocument = [SELECT Id, GA_Doc_Approval_Email_Status__c FROM Deal_Document__c LIMIT 1];
        System.assertEquals('Sent', objDealDocument.GA_Doc_Approval_Email_Status__c);
    }
}