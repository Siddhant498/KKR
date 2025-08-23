@isTest
private class TEST_BatchApex_PWPZipCodeToContacts {
    static testMethod void testme(){
        Id FAContact = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('FA Contact').getRecordTypeId();
        
        list<Account> accList = new List<Account>();
        Account acc = new Account();
        acc.Name = 'test1231';
        acc.CKA_ID__c = '8301';
        acc.GWS_Account__c = 'IBD';
        accList.add(acc);
        
        Account acc1 = new Account();
        acc1.Name = 'test12341';
        acc1.GWS_Account__c = 'Wirehouse';
        acc1.CKA_ID__c = '83011';
        accList.add(acc1);

        insert accList;
        
        
        list<contact> conList = new List<contact>();
        Contact con1 = new Contact();
        con1.LastName='Test1';
        con1.Email='Tes1t@test.com';
        con1.MailingPostalCode='12341';
        con1.Generalist_RM__c = null;
        con1.Division__c = 'Southeast';
        con1.PWP_Focus_Coverage__c = null;
        con1.Territory__c = '106426';    
        con1.RecordtypeId = FAContact;
        con1.AccountId = accList[0].id;
        conList.add(con1);

     	
        Contact con3 = new Contact();
        con3.LastName='Test7';
        con3.Email='Test7@test.com';
        con3.MailingPostalCode='12342';
        con3.Generalist_RM__c = null;
        con3.Division__c = 'East';
        con3.PWP_Focus_Coverage__c = null;
        con3.Territory__c = '106426';    
        con3.RecordtypeId = FAContact;
        con3.AccountId = accList[1].id;
        conList.add(con3);

        insert conList;
        
        
        list<PWP_National_Sales_by_Coverage__c> listpwp = new list<PWP_National_Sales_by_Coverage__c>();
        PWP_National_Sales_by_Coverage__c pwp = new PWP_National_Sales_by_Coverage__c();
        pwp.Name = 'test3';
        pwp.PWP_Postal_Code__c = '12341_IBD';
        listpwp.add(pwp);
        
        PWP_National_Sales_by_Coverage__c pwp1 = new PWP_National_Sales_by_Coverage__c();
        pwp1.Name = 'test4';
        pwp1.PWP_Postal_Code__c = '123491';
        // pwp1.PWP_Auto_Number__c = 'PWP-50000';
        listpwp.add(pwp1);
        
        PWP_National_Sales_by_Coverage__c pwp2 = new PWP_National_Sales_by_Coverage__c();
        pwp2.Name = 'test5';
        pwp2.PWP_Postal_Code__c = '12342';
        listpwp.add(pwp2);
        
        insert listpwp;
        
        Test.startTest();
        BatchApex_PWPZipCodeToContacts ba= new BatchApex_PWPZipCodeToContacts();
        Id jobid= Database.executeBatch(ba,5);
                
    }
    
}