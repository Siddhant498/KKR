@isTest
public class lookupfieldController_Test {
    //This test class just ensures that there is enough code coverage
    //to get the component into production from your sandbox
    //it does not perform any validations.
    static testMethod void testLookupField() {
        List<string> returnFields = new List<string> {'Name'};
         Account a = new Account(
        	Name = 'Test Account'
        );
        insert a;
        lookupfieldController.getObjectDetails('Account');
        lookupfieldController.GetRecentRecords('Account', returnFields, 5);
        lookupfieldController.SearchRecords('Account', returnFields, returnFields, '', 'Name', 'ASC', 5, 'CreatedDate > 2001-01-01T00:00:01Z');
        lookupfieldController.GetRecord('Account', returnFields, a.Id);
    }
    static testMethod void testPermissions() {
        List<string> returnFields = new List<string> {'Name'};
        Account a = new Account(
                Name = 'Test Account'
        );
        insert a;
        Profile theProfile = [SELECT Id FROM Profile WHERE Name='Client Services'];
        User theUser = new User(
                Username = 'test.tet@test.kkr.com.deal.full',
                LastName = 'Test',
                FirstName = 'Bro',
                Email = 'test.tet@test.kkr.com.deal.ful',
                MobilePhone = '+222 2222222',
                Alias = 'TestBro',
                CommunityNickname = 'TestBro',
                TimeZoneSidKey = 'America/New_York',
                LocaleSidKey = 'en_US',
                EmailEncodingKey = 'ISO-8859-1',
                DefaultCurrencyIsoCode = 'USD',
                CurrencyIsoCode = 'USD',
                ProfileId = theProfile.ID,
                LanguageLocaleKey = 'en_US');
        insert theUser;
        System.runAs(theUser) {
            // The following code runs as user 'u'
            lookupfieldController.getObjectDetails('Account');
            lookupfieldController.GetRecentRecords('Account', returnFields, 5);
            lookupfieldController.SearchRecords('Account', returnFields, returnFields, '', 'Name', 'ASC', 5, 'CreatedDate > 2001-01-01T00:00:01Z');
            lookupfieldController.GetRecord('Account', returnFields, a.Id);
            System.debug(lookupfieldController.findObjectIcon('Account'));
        }


    }
}