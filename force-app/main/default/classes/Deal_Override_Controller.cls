/**
 * Created by bradmosharo on 2/28/19.
 */

public class Deal_Override_Controller {
    @AuraEnabled
    public static boolean determineAllowNewDealsFromTab(){
        boolean dealsAllowed;

        Id userId = UserInfo.getUserId();
        dealsAllowed = [SELECT Allow_New_Deal_from_Tab__c FROM User WHERE Id =: userId LIMIT 1].Allow_New_Deal_from_Tab__c;
        system.debug('User Id: '+userId+' Deals allowed? '+dealsAllowed);
        return dealsAllowed;
    }

    @AuraEnabled
    public static String setDealMessage(){
        String dealMessage = 'Please search for a company first before creating a deal.';

        for (User u : [SELECT Id, Profile.Name from User where Id = :UserInfo.getUserId()]) {
            if (u.Profile.Name == 'Investment Professional - Real Estate V2' || u.Profile.Name == 'Investment Professional - Real Estate V2 (External)' || u.Profile.Name == 'Investment Professional - Real Estate V2 (Asia)') {
                dealMessage = 'Please select the \'+\' button on the top right and create either a Standalone Investment, Add On, or Platform deal. ';
            }
        }

        return dealMessage;
    }
}