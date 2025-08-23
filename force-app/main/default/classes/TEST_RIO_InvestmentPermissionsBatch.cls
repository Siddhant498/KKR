@isTest(seeAllData = false)
public class TEST_RIO_InvestmentPermissionsBatch {
    
    @testSetup
    static void setupTestData() {
        Account acc = new Account(Name='KKR', CKA_ID__c='1');
        insert acc;
        
        Contact testContact = new Contact(FirstName='Test',LastName = 'Test Contact',AccountId=acc.Id);
        insert testContact;
        
        CT_PE__Account_Vehicle__c accountVehicle = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=acc.Id, IRIS_ID__c='123');
        insert accountVehicle;
        
        CT_PE__Fund_Vehicle__c fundVehicle = new CT_PE__Fund_Vehicle__c(Name='Fund1',PCMS_ID__c='456');
        insert fundVehicle;
        
        CT_PE__Finaccount__c investment = new CT_PE__Finaccount__c(CT_PE__Account__c=acc.Id, CT_PE__Account_Vehicle__c=accountVehicle.Id, CT_PE__Fund_Vehicle__c=fundVehicle.Id);
        insert investment;
        
       	List<String> permissionIds = System.Label.InternalSetPermissionsIds.split(';');
        String permissionTypeId = permissionIds[0].trim();
        
        CT_PE__Permission__c permission = new CT_PE__Permission__c(
            CT_PE__Account__c = acc.Id,
            CT_PE__Account_Vehicle__c = accountVehicle.Id,
            CT_PE__Permission_Type__c = permissionTypeId,
            CT_PE__Contact__c = testContact.Id,
            CT_PE__Status__c = 'Active'
        );
        insert permission;
    }
    
    @isTest
    static void testBatchWithPermissions(){
        CT_PE__Finaccount__c investment = [SELECT Id FROM CT_PE__Finaccount__c LIMIT 1];
        Test.startTest();
        Database.executeBatch(new RIO_InvestmentPermissionsBatch(new set<Id>{ investment.Id }));
        Test.stopTest();
        
    }
    
}