/* Bhargava V Ness Digital created for PLUS- 4300 JULY-02-2025.
 * 
  This is to be called form lwc componet to get the LWC data. 
  */

@isTest
private class GWS_LWCConfigcontrollerTest {
    /**
     * Test setup: Inserts a test Account record for use in queries.
     */
    @testSetup
    static void setup() {
        // Insert test Account data for query results
        Account acc = new Account(Name = 'Test Account');
        insert acc;
    }

    /**
     * Tests getLwcdata with valid config and parameters (user mode).
     * Expects one Account record to be returned.
     */
    @isTest
    static void testGetLwcdata_UserMode() {
        Map<String, String> params = new Map<String, String>{
            'AccountName' => 'Test Account'
        };
        Test.startTest();
        List<SObject> results = GWS_LWCConfigcontroller.getLwcdata('GWSSales01', params);
        Test.stopTest();
        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(1, results.size(), 'Should return one Account record');
        System.assertEquals('Test Account', (String)results[0].get('Name'));
    }

    /**
     * Tests getLwcdata with a non-existent config name.
     * Expects an empty list to be returned.
     */
    @isTest
    static void testGetLwcdata_NoConfig() {
        List<SObject> results = GWS_LWCConfigcontroller.getLwcdata('NonExistentConfig', new Map<String, String>());
        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(0, results.size(), 'Should return empty list for missing config');
    }

    /**
     * Tests getLwcdata with valid config but empty parameters.
     * Expects an empty list if the placeholder is not replaced.
     */
    @isTest
    static void testGetLwcdata_EmptyParams() {
        List<SObject> results = GWS_LWCConfigcontroller.getLwcdata('TestConfig', new Map<String, String>());
        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(0, results.size(), 'Should return empty list if placeholder not replaced');
    }

    /**
     * Tests getLwcdata with null config name and parameters to simulate exception handling.
     * Expects an empty list to be returned.
     */
    @isTest
    static void testGetLwcdata_Exception() {
        List<SObject> results = GWS_LWCConfigcontroller.getLwcdata(null, null);
        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(0, results.size(), 'Should return empty list on exception');
    }
}