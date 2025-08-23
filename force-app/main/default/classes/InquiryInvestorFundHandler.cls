public class InquiryInvestorFundHandler {
    // This Method is to Populate the Fund__c and Investment_Vehicle__c on InquiryInvestorFund 
    // By Getting PCMS_ID__c IRIS_ID__c from Fund and Investor
    public void populateFundInvestor(List<Inquiry_Investor_Fund__c> lstInquiries, Map<Id, Inquiry_Investor_Fund__c> oldMapInquiries){
        Set<string> fundIdSet = new Set<string>();
        Set<string> investorIdSet = new Set<string>();
        
        for(Inquiry_Investor_Fund__c inqRec : lstInquiries){
            if(String.isBlank(inqRec.Fund_ID__c)){
                inqRec.Fund__c = null;
            }
            else if(String.isNotBlank(inqRec.Fund_ID__c) && 
               (oldMapInquiries == NULL || (oldMapInquiries != NULL && inqRec.Fund_ID__c != oldMapInquiries.get(inqRec.Id)?.Fund_ID__c))){
                fundIdSet.add(inqRec.Fund_ID__c);
            }
            
            if(String.isBlank(inqRec.Investor_Id__c)){
                inqRec.Investment_Vehicle__c = null;
            }
            else if(String.isNotBlank(inqRec.Investor_Id__c) &&
               (oldMapInquiries == NULL || (oldMapInquiries != NULL && inqRec.Investor_Id__c != oldMapInquiries.get(inqRec.Id)?.Investor_Id__c))){
                investorIdSet.add(inqRec.Investor_Id__c);
            }            
            
        }
        
        if(!fundIdSet.isEmpty() || !investorIdSet.isEmpty()){
            Map<String,Id> fundsMap = new Map<String,Id>();
            Map<String,Id> investorMap = new Map<String,Id>();
        	
            if(!fundIdSet.isEmpty()){
                for(CT_PE__Fund_Vehicle__c fundRecord : [Select Id,PCMS_ID__c FROM CT_PE__Fund_Vehicle__c WHERE PCMS_ID__c IN :fundIdSet]) {
                    fundsMap.put(fundRecord.PCMS_ID__c, fundRecord.Id);
                }
            }
            if(!investorIdSet.isEmpty()){
                for(CT_PE__Account_Vehicle__c invRecord : [Select Id,IRIS_ID__c FROM CT_PE__Account_Vehicle__c WHERE IRIS_ID__c IN :investorIdSet]) {
                    investorMap.put(invRecord.IRIS_ID__c, invRecord.Id);
                }
            }
            
            for(Inquiry_Investor_Fund__c inqRec : lstInquiries){
                if(inqRec.Fund_ID__c != NULL && fundsMap.containsKey(inqRec.Fund_ID__c)){
                    inqRec.Fund__c = fundsMap.get(inqRec.Fund_ID__c);
                }
                if(inqRec.Investor_Id__c != NULL && investorMap.containsKey(inqRec.Investor_Id__c)){
                    inqRec.Investment_Vehicle__c = investorMap.get(inqRec.Investor_Id__c);
                }                
            }            
        }
    }    

}