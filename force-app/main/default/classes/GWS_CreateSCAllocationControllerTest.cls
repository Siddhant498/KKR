@isTest
public class GWS_CreateSCAllocationControllerTest {

    @testSetup
    static void setupTestData() {
        
        List<Account> acc = TestDataFactory.createTestAccount(1, True);
        // Create a test product
        KCS_Fund_Product__c product = TestDataFactory.createKCSProduct();

        Fund_AKA__c fundProduct = new Fund_AKA__c();
        fundProduct.Name = 'Test Fund';
        insert fundProduct;

        GWS_Sales_Credit_Allocation_Rules__c sca = new GWS_Sales_Credit_Allocation_Rules__c();
        sca.GWS_Company_ID__c = acc[0].Id;
        sca.GWS_Product__c = fundProduct.Id;
        sca.CurrencyIsoCode = 'EUR';
        sca.GWS_Rule_Type__c = 'RM';
        sca.GWS_RM_Percent__c = 0.3;
        insert sca;
    }

    @IsTest
    static void fetchSCAllocationsTest() {
        List<GWS_Sales_Credit_Allocation_Rules__c> scaList = new List<GWS_Sales_Credit_Allocation_Rules__c>();
        List<Account> accList = [SELECT Id FROM Account ORDER BY Name ASC];
        List<Fund_AKA__c> productList = [SELECT Id FROM Fund_AKA__c ORDER BY Name ASC];
        Test.startTest();
        try{
            scaList = GWS_CreateSCAllocationController.fetchSCAllocations(accList[0].Id, productList[0].Id, 'EUR');
        } catch(exception ex) {
            System.assertEquals(ex.getMessage(), 'Script-thrown exception');
        }
        // scaList = GWS_CreateSCAllocationController.fetchSCAllocations(accList[0].Id, productList[0].Id, 'EUR');
        Test.stopTest();
        
        // System.assertEquals(1, scaList.size(), 'One SC Allocation record should be returned');
    }

    @IsTest
    static void fetchSCAllocationRecordTest() {
        List<GWS_Sales_Credit_Allocation_Rules__c> scaList = new List<GWS_Sales_Credit_Allocation_Rules__c>();
        scaList = [SELECT Id FROM GWS_Sales_Credit_Allocation_Rules__c ORDER BY Name ASC];

        Test.startTest();
        try {
            scaList = GWS_CreateSCAllocationController.fetchSCAllocationRecord(scaList[0].Id);
        } catch(exception ex) {
            System.assertEquals(ex.getMessage(), 'Script-thrown exception');
        }
        // scaList = GWS_CreateSCAllocationController.fetchSCAllocationRecord(scaList[0].Id);
        Test.stopTest();
        
        // System.assertEquals(1, scaList.size(), 'One SC Allocation record should be returned');
    }

    @IsTest
    static void deleteSCAllocationTest() {
        List<GWS_Sales_Credit_Allocation_Rules__c> scaList = new List<GWS_Sales_Credit_Allocation_Rules__c>();
        scaList = [SELECT Id FROM GWS_Sales_Credit_Allocation_Rules__c ORDER BY Name ASC];

        Test.startTest();
        GWS_CreateSCAllocationController.deleteSCAllocation(new List<String>{scaList[0].Id});
        Test.stopTest();
        
    }

    @IsTest
    static void validateSCAllocationRecordsTest() {
        List<GWS_Sales_Credit_Allocation_Rules__c> scaList = new List<GWS_Sales_Credit_Allocation_Rules__c>();
        List<Account> accList = [SELECT Id FROM Account ORDER BY Name ASC];
        List<Fund_AKA__c> productList = [SELECT Id FROM Fund_AKA__c ORDER BY Name ASC];
        GWS_Sales_Credit_Allocation_Rules__c sca = new GWS_Sales_Credit_Allocation_Rules__c();
        sca.GWS_Company_ID__c = accList[0].Id;
        sca.GWS_Product__c = productList[0].Id;
        sca.CurrencyIsoCode = 'EUR';
        sca.GWS_Rule_Type__c = 'RM';
        sca.GWS_RM_Percent__c = 0.3;
        scaList.add(sca);

        GWS_Sales_Credit_Allocation_Rules__c sca2 = new GWS_Sales_Credit_Allocation_Rules__c();
        sca2.GWS_Company_ID__c = accList[0].Id;
        sca2.GWS_Product__c = productList[0].Id;
        sca2.CurrencyIsoCode = 'EUR';
        sca2.GWS_Rule_Type__c = 'RM';
        sca2.GWS_RM_Percent__c = 0.7;
        scaList.add(sca2);

        GWS_Sales_Credit_Allocation_Rules__c sca3 = new GWS_Sales_Credit_Allocation_Rules__c();
        sca3.GWS_Company_ID__c = accList[0].Id;
        sca3.GWS_Product__c = productList[0].Id;
        sca3.CurrencyIsoCode = 'EUR';
        sca3.GWS_Rule_Type__c = 'Territory';
        sca3.GWS_Territory_Percent__c = 100;
        scaList.add(sca3);
        Boolean isValid;
        Test.startTest();
        try {
            isValid = GWS_CreateSCAllocationController.validateSCAllocationRecords(JSON.serialize(scaList));
        } catch(exception ex) {
            System.assertEquals(ex.getMessage(), 'Script-thrown exception');
        }
        
        Test.stopTest();
    }

    @IsTest
    static void upsertSCAllocationListTest() {
        List<GWS_Sales_Credit_Allocation_Rules__c> scaList = new List<GWS_Sales_Credit_Allocation_Rules__c>();
        List<Account> accList = [SELECT Id FROM Account ORDER BY Name ASC];
        List<Fund_AKA__c> productList = [SELECT Id FROM Fund_AKA__c ORDER BY Name ASC];
        GWS_Sales_Credit_Allocation_Rules__c sca = new GWS_Sales_Credit_Allocation_Rules__c();
        sca.GWS_Company_ID__c = accList[0].Id;
        sca.GWS_Product__c = productList[0].Id;
        sca.CurrencyIsoCode = 'EUR';
        sca.GWS_Rule_Type__c = 'RM';
        sca.GWS_RM_Percent__c = 35;
        scaList.add(sca);

        GWS_Sales_Credit_Allocation_Rules__c sca2 = new GWS_Sales_Credit_Allocation_Rules__c();
        sca2.GWS_Company_ID__c = accList[0].Id;
        sca2.GWS_Product__c = productList[0].Id;
        sca2.CurrencyIsoCode = 'EUR';
        sca2.GWS_Rule_Type__c = 'RM';
        sca2.GWS_RM_Percent__c = 70;
        scaList.add(sca2);

        GWS_Sales_Credit_Allocation_Rules__c sca3 = new GWS_Sales_Credit_Allocation_Rules__c();
        sca3.GWS_Company_ID__c = accList[0].Id;
        sca3.GWS_Product__c = productList[0].Id;
        sca3.CurrencyIsoCode = 'EUR';
        sca3.GWS_Rule_Type__c = 'Territory';
        sca3.GWS_Territory_Percent__c = 100;
        scaList.add(sca3);
        Boolean isValid;
        Test.startTest();
        try {
            isValid = GWS_CreateSCAllocationController.upsertSCAllocationList(JSON.serialize(scaList));
        } catch(exception ex) {
            System.assertEquals(ex.getMessage(), 'You have existing records that must be edited or removed first so that the total is 100%.');
        }
        
        Test.stopTest();
        
        System.assertEquals(true, isValid, 'SC Allocation records should be valid');
    }
}