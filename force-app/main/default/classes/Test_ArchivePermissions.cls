@isTest
public class Test_ArchivePermissions {
    
        @isTest
        static void testArchivePermissions() {            
        List<CT_PE__Permission__c> testPermissions = new List<CT_PE__Permission__c>();
        
        //data setup 
        Account testAccount = new Account(Name='KKR');
        insert testAccount;

        Contact groupContact = new Contact(LastName = 'Test Group Contact', AccountId=testAccount.Id, Group_Contact__c=true);
        insert groupContact;

        CT_PE__Permission__c permission1 = new CT_PE__Permission__c(CT_PE__Contact__c=groupContact.Id,
                                                                    CT_PE__Alert_Status__c='Active');
        testPermissions.add(permission1);
        insert testPermissions;
        
        //start the process    
        Test.startTest();
        ArchivePermissions archiveJob = new ArchivePermissions(testPermissions);
        System.enqueueJob(archiveJob);

        Test.stopTest();

        //Verify the values through assert statements    
        List<Deleted_Permissions__c> archivedPermissions = [SELECT Id,Active__c,Alert_on_Mailing__c,Alert_Status__c,Alerts__c,Account__c,
                                                            Company_Investor_Company_Str__c,Company_External_Id_Str__c,Company_Str__c,
                                                            Composite_Id__c,
                                                            Contact__c,
                                                            Contact_External_Id_Str__c,
                                                            Contact_ID_Str__c FROM Deleted_Permissions__c where Contact__c =:groupContact.Id];
        System.assertEquals(testPermissions.size(), archivedPermissions.size(), 'Number of archived permissions should match the number of input permissions');
            
        for (Integer i = 0; i < testPermissions.size(); i++) {
            CT_PE__Permission__c inputPermission = testPermissions[i];
            Deleted_Permissions__c archivedPermission = archivedPermissions[i];
            System.assertEquals(inputPermission.CT_PE__Active__c, archivedPermission.Active__c);
            System.assertEquals(inputPermission.Alert_on_Mailing__c, archivedPermission.Alert_on_Mailing__c);
            System.assertEquals(inputPermission.CT_PE__Alert_Status__c, archivedPermission.Alert_Status__c);
        }   
            
    }

}