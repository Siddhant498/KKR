public with sharing class Investment_Handler {
    public static void maintainTotalCommitmentFields(List<CT_PE__Finaccount__c> newList, Map<Id, CT_PE__Finaccount__c> oldMap){
        for(CT_PE__Finaccount__c investment:newList){
            if(oldMap == null || oldMap.get(investment.Id).Total_Commit_LCY__c != investment.Total_Commit_LCY__c){
                if(oldMap != null){
                    investment.Previous_Total_Commitment_LCY__c = oldMap.get(investment.Id).Total_Commit_LCY__c;
                } else {
                    investment.Previous_Total_Commitment_LCY__c = investment.Total_Commit_LCY__c;
                }

                investment.Commitment_Update_Date__c = System.today();
            }
        }
    }
}