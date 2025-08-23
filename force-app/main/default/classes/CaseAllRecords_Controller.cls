public class CaseAllRecords_Controller {

    @AuraEnabled
    public static void createAllInvestors(String recordId) {
        Case recordCase = [select Id, AccountId from Case where Id = :recordId limit 1];
        List<CT_PE__Account_Vehicle__c> lstInvestors = [select Id from CT_PE__Account_Vehicle__c where CT_PE__Account__c = :recordCase.AccountId];

        Set<Id> setInvestorIds = new Set<Id>();
        for (CT_PE__Account_Vehicle__c investor : lstInvestors) {
            setInvestorIds.add(investor.Id);
        }

        Set<Id> setAlreadyCreatedInvestors = new Set<Id>();
        for (Investors_Impacted__c investorsImpacted : [select Id, CT_PE_Investor__c from Investors_Impacted__c where CT_PE_Investor_Request__c = :recordId and CT_PE_Investor__c in :setInvestorIds]) {
            setAlreadyCreatedInvestors.add(investorsImpacted.CT_PE_Investor__c);
        }

        List<Investors_Impacted__c> lstNewInvestorsImpacted = new List<Investors_Impacted__c>();
        for (CT_PE__Account_Vehicle__c investor : lstInvestors) {
            if (!setAlreadyCreatedInvestors.contains(investor.Id)) {
                lstNewInvestorsImpacted.add(new Investors_Impacted__c(CT_PE_Investor_Request__c=recordId, CT_PE_Investor__c=investor.Id));
                setAlreadyCreatedInvestors.add(investor.Id);
            }
        }

        insert lstNewInvestorsImpacted;
    }

    @AuraEnabled
    public static void createAllFunds(String recordId) {
        Case recordCase = [select Id,Investor__c, AccountId,(select id from tasks ) from Case where Id = :recordId limit 1];
        List<Funds_Impacted__c> lstNewFundsImpacted = new List<Funds_Impacted__c>();
		List<CT_PE__Finaccount__c> lstInvestments =null;      
        if(recordCase.tasks!=null && recordCase.tasks.size()!=0  ){
            if(recordCase.Investor__c !=null){
				lstInvestments = [select id ,  CT_PE__Fund_Vehicle__c from CT_PE__Finaccount__c where CT_PE__Account_Vehicle__c =: recordCase.Investor__c and CT_PE__Fund_Vehicle__c != null];            
        	}
        }else{
			lstInvestments = [select Id, CT_PE__Fund_Vehicle__c from CT_PE__Finaccount__C where CT_PE__Account__c = :recordCase.AccountId and CT_PE__Fund_Vehicle__c != null];
        }		
		if(!lstInvestments.isEmpty()){
			Set<Id> setFundIds = new Set<Id>();
			for (CT_PE__Finaccount__c investment : lstInvestments) {
				setFundIds.add(investment.CT_PE__Fund_Vehicle__c);
			}
			Set<Id> setAlreadyCreatedFunds = new Set<Id>();
			for (Funds_Impacted__c investorsImpacted : [select Id, CT_PE_Fund__c from Funds_Impacted__c where CT_PE_Investor_Request__c = :recordId and CT_PE_Fund__c in :setFundIds]) {
				setAlreadyCreatedFunds.add(investorsImpacted.CT_PE_Fund__c);
			}
			for (CT_PE__Finaccount__c investment : lstInvestments) {
				if (!setAlreadyCreatedFunds.contains(investment.CT_PE__Fund_Vehicle__c)) {
					lstNewFundsImpacted.add(new Funds_Impacted__c(CT_PE_Investor_Request__c=recordId, CT_PE_Fund__c=investment.CT_PE__Fund_Vehicle__c));
					setAlreadyCreatedFunds.add(investment.CT_PE__Fund_Vehicle__c);
				}
            }
            insert lstNewFundsImpacted;		
		}        
    }
}