@IsTest(SeeAllData=false)
private class TEST_MAFeeService {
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
            CT_PE__Status__c = 'Completed',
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
    }

    @IsTest
    static void test_sendReminderEmail() {
        Test.startTest();
        MAFeeService.sendReminderEmail(
            [
                SELECT Id, Deal__c, MA_Fee_Reminder_Email__c, Status__c
                FROM M_A_Fee__c
                WHERE MA_Fee_Reminder_Email__c = ''
                LIMIT 1
            ],3
        );
        objMAFee = [SELECT Id, MA_Fee_Reminder_Email__c FROM M_A_Fee__c LIMIT 1];
        System.assertEquals('3 Day Sent', objMAFee.MA_Fee_Reminder_Email__c);
        MAFeeService.sendReminderEmail(
            [
                SELECT Id, Deal__c, MA_Fee_Reminder_Email__c, Status__c
                FROM M_A_Fee__c
                WHERE MA_Fee_Reminder_Email__c = '3 Day Sent'
                LIMIT 1
            ],7
        );
        objMAFee = [SELECT Id, MA_Fee_Reminder_Email__c FROM M_A_Fee__c LIMIT 1];
        System.assertEquals('7 Day Sent', objMAFee.MA_Fee_Reminder_Email__c);
        delete objMAFee;
        MAFeeService.sendNoEntryEmail(
            [
                SELECT Id, CT_PE__Status__c, MA_Fee_Status__c
                FROM CT_PE__Project__c
                WHERE MA_Fee_Status__c = ''
                LIMIT 1
            ],3
        );
        objDeal = [SELECT ID, MA_Fee_Status__c, CT_PE__Status__c FROM CT_PE__Project__c LIMIT 1];
        System.assertEquals('3 Day Reminder Sent', objDeal.MA_Fee_Status__c);
        MAFeeService.sendNoEntryEmail(
            [
                SELECT Id, CT_PE__Status__c, MA_Fee_Status__c
                FROM CT_PE__Project__c
                WHERE MA_Fee_Status__c = '3 Day Reminder Sent'
                LIMIT 1
            ],7
        );
        objDeal = [SELECT ID, MA_Fee_Status__c, CT_PE__Status__c FROM CT_PE__Project__c LIMIT 1];
        System.assertEquals('7 Day Reminder Sent', objDeal.MA_Fee_Status__c);
        MAFeeService.sendNoEntryEmail(
            [
                SELECT Id, CT_PE__Status__c, MA_Fee_Status__c
                FROM CT_PE__Project__c
                WHERE MA_Fee_Status__c = '7 Day Reminder Sent'
                LIMIT 1
            ],14
        );
        objDeal = [SELECT ID, MA_Fee_Status__c, CT_PE__Status__c FROM CT_PE__Project__c LIMIT 1];
        System.assertEquals('14 Day Reminder Sent', objDeal.MA_Fee_Status__c);
        Test.stopTest();
    }
}