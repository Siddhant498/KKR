@IsTest(SeeAllData=false)
private class TEST_BatchApex_MAFee_ReminderEmail {
    private static M_A_Fee__c objMAFee;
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
            CT_PE__Status__c = 'Portfolio',
            Name = 'Test Project'
        );
        insert objDeal;
        CT_PE__Project_Team_Member__c teamMember = new CT_PE__Project_Team_Member__c(
                CT_PE__Project__c=objDeal.Id,
                CT_PE__Team_Member__c=objGADocRecipientContact2.Id
        );
        insert teamMember;
        objMAFee = new M_A_Fee__c(
            Deal__c = objDeal.Id,
            Status__c = 'Pending',
            MA_Fee_Reminder_Email__c = ''
        );
        insert objMAFee;
        CT_PE__System_Batch_Job__c systemBatchJob = new CT_PE__System_Batch_Job__c(
            CT_PE__Active__c = true,
            Name = BatchApex_MAFee_ReminderEmail.class.getName()
        );
        insert systemBatchJob;
    }

    @IsTest
    static void test_sendReminderEmail() {
        BatchApex_MAFee_ReminderEmail batchApex = new BatchApex_MAFee_ReminderEmail();
        batchApex.SystemBatchJobName = BatchApex_MAFee_ReminderEmail.class.getName();
        
        BatchApex_MAFee_ReminderEmail7 batchApex7 = new BatchApex_MAFee_ReminderEmail7();
        batchApex7.SystemBatchJobName = BatchApex_MAFee_ReminderEmail7.class.getName();
        
        objDeal = [SELECT ID, Date_Closed__c, CT_PE__Status__c FROM CT_PE__Project__c LIMIT 1];
        objDeal.Date_Closed__c = System.today().addDays(-4);
        update objDeal;
        
        Test.startTest();
        Database.executeBatch(batchApex);
        Test.stopTest();
        
        objMAFee = [SELECT Id, Status__c, MA_Fee_Reminder_Email__c FROM M_A_Fee__c LIMIT 1];
        System.assertEquals('3 Day Sent', objMAFee.MA_Fee_Reminder_Email__c);
    }
}