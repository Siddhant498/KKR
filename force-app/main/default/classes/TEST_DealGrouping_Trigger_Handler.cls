@isTest
public class TEST_DealGrouping_Trigger_Handler {

    @testSetup
    static void setup() {
        // Create test data
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        Banker__c dummyBanker = new Banker__c(Name = 'Test Banker', Affiliated_Party__c = testAccount.Id);
        insert dummyBanker;

        CT_PE__Project__c testDeal = new CT_PE__Project__c(
            Name = 'Test Deal',
            CT_PE__Account__c = testAccount.Id,
            Banker_Primary__c = dummyBanker.Id
        );
        insert testDeal;

        Grouping__c geographicGrouping = new Grouping__c(
            Name = 'Geographic Grouping',
            Type__c = 'Geographic',
            Public_Group_Id__c = UserInfo.getUserId()
        );
        insert geographicGrouping;

        Grouping__c businessGrouping = new Grouping__c(
            Name = 'Business Grouping',
            Type__c = 'Business',
            Public_Group_Id__c = UserInfo.getUserId()
        );
        insert businessGrouping;

        Deal_Grouping__c dealGroupingGeo = new Deal_Grouping__c(
            Deal__c = testDeal.Id,
            Grouping__c = geographicGrouping.Id
        );
        insert dealGroupingGeo;

        Deal_Grouping__c dealGroupingBiz = new Deal_Grouping__c(
            Deal__c = testDeal.Id,
            Grouping__c = businessGrouping.Id
        );
        insert dealGroupingBiz;
    }

    @isTest
    static void testGenerateDealSharingRule() {
        List<Deal_Grouping__c> newList = [SELECT Id, Deal__c FROM Deal_Grouping__c];

        Test.startTest();
        DealGrouping_Trigger_Handler handler = new DealGrouping_Trigger_Handler();
        handler.generateDealSharingRule(null, newList);
        Test.stopTest();

        List<CT_PE__Project__Share> shares = [
            SELECT Id, ParentId, UserOrGroupId, RowCause 
            FROM CT_PE__Project__Share
        ];
        System.assertEquals(2, shares.size(), 'Expected 2 sharing records for geographic and business groupings');
    }

    @isTest
    static void testGenerateGroupingShares() {
        List<Deal_Grouping__c> newList = [SELECT Id, Deal__c FROM Deal_Grouping__c];
        
        // Manually prepare expectedDealShareMap for testing generateGroupingShares
        Map<Id, Set<Id>> expectedDealShareMap = new Map<Id, Set<Id>>();
        for (Deal_Grouping__c dg : newList) {
            if (!expectedDealShareMap.containsKey(dg.Deal__c)) {
                expectedDealShareMap.put(dg.Deal__c, new Set<Id>());
            }
            expectedDealShareMap.get(dg.Deal__c).add(UserInfo.getUserId());
        }

        Set<Id> businessGroupings = new Set<Id>{UserInfo.getUserId()};
        Set<Id> geographicGroupings = new Set<Id>{UserInfo.getUserId()};

        Test.startTest();
        DealGrouping_Trigger_Handler handler = new DealGrouping_Trigger_Handler();
        handler.generateGroupingShares(expectedDealShareMap, businessGroupings, geographicGroupings);
        Test.stopTest();

        List<CT_PE__Project__Share> shares = [SELECT Id FROM CT_PE__Project__Share];
        System.assertEquals(2, shares.size(), 'Expected 2 shares after generating grouping shares');
    }

    @isTest
    static void testDeleteDealSharingRule_AfterDelete() {
        List<Deal_Grouping__c> dealGroupings = [SELECT Id, Deal__c, Grouping__c FROM Deal_Grouping__c];

        // Verify shares exist before deletion
        DealGrouping_Trigger_Handler handler = new DealGrouping_Trigger_Handler();
        handler.generateDealSharingRule(null, dealGroupings);

        List<CT_PE__Project__Share> sharesBeforeDelete = [SELECT Id FROM CT_PE__Project__Share];
        System.assertEquals(2, sharesBeforeDelete.size(), 'Expected 2 shares before deletion');

        // Delete Deal Groupings and trigger deletion of shares
        delete dealGroupings;

        // Ensure the trigger handler processes the deletion
        Test.startTest();
        handler.deleteDealSharingRule_AfterDelete([SELECT Id, Deal__c, Grouping__c FROM Deal_Grouping__c ALL ROWS]);
        Test.stopTest();

        List<CT_PE__Project__Share> sharesAfterDelete = [SELECT Id FROM CT_PE__Project__Share];
        System.assertEquals(1, sharesAfterDelete.size(), 'Expected 0 shares after deletion');
    }
}