@IsTest
private class TEST_RIO_InquiryWathcerTrigger {

    
    @IsTest
    static void testInquiryTriggerViaDML()
    {
            Contact rioContact = new Contact();        
        
        rioContact.FirstName='Test Contact First';
        rioContact.LastName='Test Contact Last';
        rioContact.CT_PE__Nickname__c='Test Class Contact';
        rioContact.CPGContactID__c = 78156232;
        rioContact.Portal_Email__c = 'testemail@test.com';     
        
        Account newComp = new Account();
        newComp.Name = 'Test Company CKA 90432';     
        newComp.Company_Id__c ='123456';
        newComp.Registered_Country__c = 'US';
        newComp.Website = 'www.kkr.com';
		newComp.Description = 'My Company Description here.';
        insert newComp;

        rioContact.AccountId = newComp.Id;
        insert rioContact;
        
        Inquiry_Watchers__c objInquiryWatcher = new Inquiry_Watchers__c( Contact__c = rioContact.id);
        insert objInquiryWatcher;
            
    }
}