@isTest
public class EngagementDealControllerTest {

    @isTest
    static void testGetEngagementDeals() {
        // Step 1: Set up test data for Engagement__c
        Engagement__c engagement = new Engagement__c(Name = 'Test Engagement');
        insert engagement;

        // Step 2: Set up test data for Deal__c (CT_PE__Project__c - not an external object)
        CT_PE__Project__c deal = new CT_PE__Project__c(Name = 'Test Deal', CT_PE__Status__c = 'Active Evaluation');
        insert deal;

        // Step 3: Set up test data for Engagement_Deal__c
        Engagement_Deal__c engagementDeal = new Engagement_Deal__c(
            Engagement__c = engagement.Id, 
            Deal__c = deal.Id, 
            NGT_Deal__c = null, 
            Markets_Hub_Deal__c = null
        );
        insert engagementDeal;

        // Step 4: Test the controller method
        Test.startTest();
        List<Engagement_Deal__c> result = EngagementDealController.getEngagementDeals(engagement.Id);
        Test.stopTest();

        // Step 5: Assert the result contains the correct data
        System.assertEquals(result.size(), 1, 'There should be 1 engagement deal in the result');

        // Assert the Deal__r relationship was populated
        Engagement_Deal__c resultEd = result[0];

        // Check if Deal__r is populated (non-null)
        System.assertNotEquals(resultEd.Deal__r, null, 'Deal__r should be populated');
        
        
    }
}