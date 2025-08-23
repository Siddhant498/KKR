@isTest(seeAllData=false)
public class TEST_Deal_Override_Controller {
    @isTest
    static void TEST_determineAllowNewDealsFromTab() {
        system.assertEquals(false, Deal_Override_Controller.determineAllowNewDealsFromTab());
    }

    @isTest
    static void TEST_setDealMessage() {
        system.assertNotEquals('', Deal_Override_Controller.setDealMessage());
    }
}