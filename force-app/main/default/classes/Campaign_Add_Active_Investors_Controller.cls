public class Campaign_Add_Active_Investors_Controller {
    @AuraEnabled
    public static Integer addActiveInvestors(Id campaignId) {
        Set<Id> setFundIds = new Set<Id>();
        for (Campaign_Fund__c campaignFund : [select Id, Fund__c from Campaign_Fund__c where Campaign__c=:campaignId]) {
            setFundIds.add(campaignFund.Fund__c);
        }

        List<Campaign_Investor__c> lstCampaignInvestorsToInsert = new List<Campaign_Investor__c>();
        if (setFundIds.size() > 0) {
            Set<Id> setAlreadyAddedInvestors = new Set<Id>();
            for (Campaign_Investor__c campaignInvestor : [select Id, Investor__c from Campaign_Investor__c where Campaign__c=:campaignId]) {
                setAlreadyAddedInvestors.add(campaignInvestor.Investor__c);
            }

            for (CT_PE__Finaccount__c investment : [select Id, CT_PE__Account_Vehicle__c from CT_PE__Finaccount__c where Active_Investor__c = true and CT_PE__Account_Vehicle__c not in :setAlreadyAddedInvestors and CT_PE__Fund_Vehicle__c in :setFundIds]) {
                if (setAlreadyAddedInvestors.add(investment.CT_PE__Account_Vehicle__c)) {
                    lstCampaignInvestorsToInsert.add(new Campaign_Investor__c(Campaign__c=campaignId, Investor__c=investment.CT_PE__Account_Vehicle__c));
                }
            }

            if (lstCampaignInvestorsToInsert.size() > 0) {
                insert lstCampaignInvestorsToInsert;
            }
        }

        update new Campaign(Id=campaignId, To_Active_Investors_Only__c=true);

        return lstCampaignInvestorsToInsert.size();

    }

}