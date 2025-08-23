@IsTest(SeeAllData=false)
private class TEST_BatchApex_KGIFollowUp {
    private static CT_PE__Project__c objDeal;

    @TestSetup
    static void setupData() {
        Account objAccount = new Account(Name = 'Test Account');
        insert objAccount;

        Contact objKGIRecipientContact = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            Disable_Sandbox_Email_Override__c = true,
            Email = 'test@invalidkkr.com'
        );
        insert objKGIRecipientContact;

        Contact objKGIRecipientContact2 = new Contact(
            FirstName = 'Test',
            LastName = 'Contact 2',
            Disable_Sandbox_Email_Override__c = true,
            Email = 'test1@invalidkkr.com',
            Current_Employee__c = true
        );
        insert objKGIRecipientContact2;

        objDeal = new CT_PE__Project__c(
            CT_PE__Account__c = objAccount.Id,
            CT_PE__Status__c = 'Portfolio',
            Name = 'Test Project'
        );
        insert objDeal;
        CT_PE__Project_Team_Member__c teamMember = new CT_PE__Project_Team_Member__c(
            CT_PE__Project__c = objDeal.Id,
            CT_PE__Team_Member__c = objKGIRecipientContact2.Id
        );
        insert teamMember;
        Deal_Aux__c objDealAux = new Deal_Aux__c(
            Deal__c = objDeal.Id
        );
        insert objDealAux;
        CT_PE__System_Batch_Job__c systemBatchJob = new CT_PE__System_Batch_Job__c(
            CT_PE__Active__c = true,
            Name = BatchApex_KGIFollowUpEmail.class.getName()
        );
        insert systemBatchJob;
    }

    @IsTest
    static void test_sendReminderEmail() {
        CT_PE__Project__c deal = [ 
            SELECT Id 
            FROM CT_PE__Project__c 
            LIMIT 1 
        ];
        List<Deal_Aux__c> dealAuxList = [
            SELECT Id, Deal__c, KGI_Follow_Up__c, KGI_Follow_Up_Email_Sent__c, KGI_Follow_Up_Email_Date__c 
            FROM Deal_Aux__c 
            WHERE Deal__c = :deal.Id 
            LIMIT 1
        ];
        System.assertNotEquals(0, dealAuxList.size(), 'Deal_Aux__c record should exist for the deal');

        Deal_Aux__c dealAux = dealAuxList[0];

        dealAux.KGI_Follow_Up__c = 'Ongoing Monitoring';
        dealAux.KGI_Follow_Up_Email_Sent__c = null;
        dealAux.KGI_Follow_Up_Email_Date__c = Date.today();
        update dealAux;

        Test.startTest();
        Database.executeBatch(new BatchApex_KGIFollowUpEmail());
        Test.stopTest();

        Deal_Aux__c updatedDealAux = [ 
            SELECT KGI_Follow_Up_Email_Sent__c 
            FROM Deal_Aux__c 
            WHERE Id = :dealAux.Id 
            LIMIT 1 
        ];

        System.assertEquals(Date.today(), updatedDealAux.KGI_Follow_Up_Email_Sent__c, 'Email Sent Date should match today.');
    }
}