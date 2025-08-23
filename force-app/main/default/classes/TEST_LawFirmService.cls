@IsTest(SeeAllData=false)
private class TEST_LawFirmService {
    private static Law_Firm_Approval_Request__c objLawFirm;

    @TestSetup
    static void setupData() {
        Account objAccount = new Account(Name = 'Test Account');
        insert objAccount;
        Contact objGALawRecipientContact = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            Disable_Sandbox_Email_Override__c = true,
            Email = Label.GA_LawFirm_Recipients.split(';')[0]
        );
        insert objGALawRecipientContact;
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
    }

    @IsTest
    static void test_sendApprovalEmail() {
        Test.startTest();
        LawFirmService.sendApprovalEmail(
            [
                SELECT Id, Deal__c, GA_Law_Firm_Deal_Team_Notification__c
                FROM Law_Firm_Approval_Request__c
                WHERE GA_Law_Firm_Deal_Team_Notification__c = 'Submitted'
                LIMIT 1
            ]
        );
        Test.stopTest();
        objLawFirm = [SELECT Id, GA_Law_Firm_Deal_Team_Notification__c FROM Law_Firm_Approval_Request__c LIMIT 1];
        System.assertEquals('Sent', objLawFirm.GA_Law_Firm_Deal_Team_Notification__c);
    }
}