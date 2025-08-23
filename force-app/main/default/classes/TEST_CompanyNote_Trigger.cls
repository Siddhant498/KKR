@IsTest
private class TEST_CompanyNote_Trigger {

    @IsTest
    static void testCompanyNoteTrigger() {
        User u = new User(
                ProfileId = [SELECT Id FROM Profile WHERE Name = 'Investment Professional - EMEA PE - NEW'].Id,
                LastName = 'last',
                Email = 'puser000@amaaaaamama.com',
                Username = 'puser000@amamaaaama.com' + System.currentTimeMillis(),
                CompanyName = 'TEST',
                Title = 'title',
                Alias = 'alias',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                LocaleSidKey = 'en_US'
        );
        insert u;

        System.runAs(u) {
            Account a = new Account();
            a.Name = 'Test Company';
            insert a;

            CT_PE__Project__c project = new CT_PE__Project__c();
            project.RecordTypeId = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Europe').getRecordTypeId();
            project.CT_PE__Account__c = a.Id;
            project.Deal_Stage__c = 'Early Diligence';
            project.EqLo__c = 1;
            insert project;

            Company_Note__c note = new Company_Note__c();
            note.Company__c = a.Id;
            note.Notes__c = 'Test Note';
            insert note;

            Note__c dealNote = [SELECT Id, Deal__c, Notes__c, Company__c FROM Note__c WHERE Deal__c = :project.Id];
            System.assertNotEquals(null, dealNote, 'TEST ERROR: No Notes Created from Company Note');
            System.assertEquals(project.Id, dealNote.Deal__c, 'TEST ERROR: Deal not associated correctly with retrieved Note');
            System.assertEquals(a.Id, dealNote.Company__c, 'TEST ERROR: Company not associated correctly with retrieved Note');
            System.assertEquals(note.Notes__c, dealNote.Notes__c, 'TEST ERROR: Note content not properly passing to Deal Note');
        }


    }
}