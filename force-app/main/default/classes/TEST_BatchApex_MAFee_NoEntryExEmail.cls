@IsTest(SeeAllData=false)
private class TEST_BatchApex_MAFee_NoEntryExEmail {
    private static CT_PE__Project__c objDeal;

    @TestSetup
    static void setupData() {
        Account objAccount = new Account(Name = 'Test Account');
        insert objAccount;
        Contact objGADocRecipientContact = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            Disable_Sandbox_Email_Override__c = true,
            Email = Label.MA_Fee_Reminder.split(';')[0]
        );
        insert objGADocRecipientContact;
        Contact objGADocRecipientContact2 = new Contact(
                FirstName = 'Test',
                LastName = 'Contact 2',
                Disable_Sandbox_Email_Override__c = true,
                Email = Label.MA_Fee_Reminder.split(';')[1],
                Current_Employee__c = true
        );
        insert objGADocRecipientContact2;
        objDeal = new CT_PE__Project__c(
            CT_PE__Account__c = objAccount.Id,
            CT_PE__Status__c = 'Ex-Portfolio',
            MA_Fee_Status__c = 'Fee Required',
            Name = 'Test Project'
        );
        insert objDeal;
        CT_PE__Project_Team_Member__c teamMember = new CT_PE__Project_Team_Member__c(
                CT_PE__Project__c=objDeal.Id,
                CT_PE__Team_Member__c=objGADocRecipientContact2.Id
        );
        insert teamMember;
        CT_PE__System_Batch_Job__c systemBatchJob = new CT_PE__System_Batch_Job__c(
            CT_PE__Active__c = true,
            Name = BatchApex_MAFee_NoEntryExEmail.class.getName()
        );
        insert systemBatchJob;
    }

    @IsTest
    static void test_sendReminderEmail() {
        BatchApex_MAFee_NoEntryExEmail batchApex = new BatchApex_MAFee_NoEntryExEmail();
        batchApex.SystemBatchJobName = BatchApex_MAFee_NoEntryExEmail.class.getName();
        
        objDeal = [SELECT ID, Date_of_Divestiture__c, CT_PE__Status__c, MA_Fee_Status__c FROM CT_PE__Project__c LIMIT 1];
        objDeal.Date_of_Divestiture__c = System.today().addDays(-3);
        objDeal.MA_Fee_Status__c = 'Fee Required';
        update objDeal;
        System.debug('DEAL UPDATED=================================================');
        
        Test.startTest();
        Database.executeBatch(batchApex);
        Test.stopTest();
       
        objDeal = [SELECT ID, Date_Closed__c, CT_PE__Status__c, MA_Fee_Status__c FROM CT_PE__Project__c LIMIT 1];
        System.assertEquals('3 Day Reminder Sent', objDeal.MA_Fee_Status__c);
    }
}