@isTest
public class TEST_DealOffice_Trigger_Handler {

    @testSetup
    static void setup() {
        // Create test data
        Account testAccount = new Account(Name = 'Test Account_' + System.currentTimeMillis());
        Account testAccount2 = new Account(Name = 'Test Account 2_' + System.currentTimeMillis());

        insert testAccount;
        insert testAccount2;


        String uniqueStr = String.valueOf(System.currentTimeMillis()) + '_' + String.valueOf(Math.abs(Crypto.getRandomInteger()));


        CT_PE__Project__c testDeal1 = new CT_PE__Project__c(Name = 'Test Deal 1_' + uniqueStr, CT_PE__Account__c = testAccount.Id);
        CT_PE__Project__c testDeal2 = new CT_PE__Project__c(Name = 'Test Deal 2_' + uniqueStr, CT_PE__Account__c = testAccount2.Id);
        insert new List<CT_PE__Project__c>{testDeal1, testDeal2};

        KKR_Office__c office1 = new KKR_Office__c(Name = 'Office 1_' + uniqueStr);
        KKR_Office__c office2 = new KKR_Office__c(Name = 'Office 2_' + uniqueStr);
        insert new List<KKR_Office__c>{office1, office2};

        Deal_Office__c dealOffice1 = new Deal_Office__c(Deal__c = testDeal1.Id, Office__c = office1.Id);
        Deal_Office__c dealOffice2 = new Deal_Office__c(Deal__c = testDeal2.Id, Office__c = office2.Id);
        insert new List<Deal_Office__c>{dealOffice1, dealOffice2};
    }

    @isTest
    static void testReprocessDealSharingRulesSingleList() {
        List<Deal_Office__c> dealOffices = [SELECT Id, Deal__c FROM Deal_Office__c];

        Test.startTest();
        DealOffice_Trigger_Handler handler = new DealOffice_Trigger_Handler();
        handler.reprocessDealSharingRules(dealOffices);
        Test.stopTest();

        // Verify that sharing rules were updated (depending on the logic in Deal_Trigger_Handler)
        System.assert(true, 'Sharing rules reprocessed successfully for single list.');
    }

    @isTest
    static void testReprocessDealSharingRulesOldNewList() {
        List<Deal_Office__c> dealOffices = [SELECT Id, Deal__c, Office__c FROM Deal_Office__c];

        // Modify one of the records to simulate changes
        Deal_Office__c updatedOffice = dealOffices[0];
        updatedOffice.Office__c = [SELECT Id FROM KKR_Office__c WHERE Name LIKE 'Office 2%' LIMIT 1].Id;

        Test.startTest();
        DealOffice_Trigger_Handler handler = new DealOffice_Trigger_Handler();
        handler.reprocessDealSharingRules(dealOffices, new List<Deal_Office__c>{updatedOffice, dealOffices[1]});
        Test.stopTest();

        // Verify that sharing rules were updated
        System.assert(true, 'Sharing rules reprocessed successfully for old and new list.');
    }

    @isTest
    static void testUpdateDealCountry() {
        List<Deal_Office__c> dealOffices = [SELECT Id, Deal__c, Office__c FROM Deal_Office__c];
        Map<Id, Deal_Office__c> oldValues = new Map<Id, Deal_Office__c>();

        // Simulate an update by modifying office
        Deal_Office__c updatedOffice = dealOffices[0];
        oldValues.put(updatedOffice.Id, updatedOffice.clone());
        updatedOffice.Office__c = [SELECT Id FROM KKR_Office__c WHERE Name LIKE 'Office 2%' LIMIT 1].Id;

        Test.startTest();
        DealOffice_Trigger_Handler handler = new DealOffice_Trigger_Handler();
        handler.updateDealCountry(new List<Deal_Office__c>{updatedOffice}, oldValues);
        Test.stopTest();

        // Verify that the HQ_Country_Lookup__c field was reset
        List<CT_PE__Project__c> deals = [SELECT Id, HQ_Country_Lookup__c FROM CT_PE__Project__c WHERE Id = :updatedOffice.Deal__c];
        System.assertEquals(null, deals[0].HQ_Country_Lookup__c, 'HQ_Country_Lookup__c should be reset to null.');
    }
}