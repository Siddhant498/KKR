@IsTest(SeeAllData=false)
private class Test_BatchApex_REEDeadReminderEmail {
    
    @TestSetup
    static void setupData() {
        // Create test Account
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        
        // Create test Contacts with appropriate roles
        Contact analystContact = new Contact(
            FirstName = 'Test',
            LastName = 'Analyst',
            Title = 'Analyst',
            Disable_Sandbox_Email_Override__c = true,
            Email = 'analyst@invalidkkr.com',
            Current_Employee__c = true
        );
        
        Contact associateContact = new Contact(
            FirstName = 'Test',
            LastName = 'Associate',
            Title = 'Associate',
            Disable_Sandbox_Email_Override__c = true,
            Email = 'associate@invalidkkr.com',
            Current_Employee__c = true
        );
        
        List<Contact> contacts = new List<Contact>{analystContact, associateContact};
        insert contacts;
        
        // Create Project (Deal)
        CT_PE__Project__c testDeal = new CT_PE__Project__c(
            CT_PE__Account__c = testAccount.Id,
            CT_PE__Status__c = 'Portfolio',
            Name = 'Test Project'
        );
        insert testDeal;
        
        // Create Project Team Members
        List<CT_PE__Project_Team_Member__c> teamMembers = new List<CT_PE__Project_Team_Member__c>{
            new CT_PE__Project_Team_Member__c(
                CT_PE__Project__c = testDeal.Id,
                CT_PE__Team_Member__c = analystContact.Id
            ),
            new CT_PE__Project_Team_Member__c(
                CT_PE__Project__c = testDeal.Id,
                CT_PE__Team_Member__c = associateContact.Id
            )
        };
        insert teamMembers;
        
        // Create Deal_Aux__c record
        Deal_Aux__c dealAux = new Deal_Aux__c(
            Deal__c = testDeal.Id,
            Dead_Deal_Process_Reminder__c = null,
            Dead_Deal_Email_REE__c = null
        );
        insert dealAux;
        
        // Create System Batch Job record if needed
        CT_PE__System_Batch_Job__c systemBatchJob = new CT_PE__System_Batch_Job__c(
            CT_PE__Active__c = true,
            Name = BatchApex_REEDeadReminderEmail.class.getName()
        );
        insert systemBatchJob;
    }
    
    @IsTest
    static void testDeadDealReminderEmail() {
        // Get Deal_Aux__c record and update to trigger email
        List<Deal_Aux__c> dealAuxList = [
            SELECT Id, Deal__c, Dead_Deal_Process_Reminder__c, Dead_Deal_Email_REE__c
            FROM Deal_Aux__c
            LIMIT 1
        ];
        System.assertNotEquals(0, dealAuxList.size(), 'Deal_Aux__c record should exist');
        
        Deal_Aux__c dealAux = dealAuxList[0];
        
        // Set reminder date to today and ensure email sent field is null
        dealAux.Dead_Deal_Email_REE__c = Date.today();
        dealAux.Dead_Deal_Process_Reminder__c = null;
        update dealAux;
        
        // Start test context to reset limits and collect async operations
        Test.startTest();
        
        // Execute the batch
        Database.executeBatch(new BatchApex_REEDeadReminderEmail());
        
        // Stop the test context to process async operations
        Test.stopTest();
        
        // Verify the email was sent by checking if the field was updated
        Deal_Aux__c updatedDealAux = [
            SELECT Dead_Deal_Process_Reminder__c
            FROM Deal_Aux__c
            WHERE Id = :dealAux.Id
            LIMIT 1
        ];
        
        System.assertEquals(Date.today(), updatedDealAux.Dead_Deal_Process_Reminder__c, 
            'The Dead_Deal_Process_Reminder__c field should be updated to today\'s date after email is sent');
    }
    
}