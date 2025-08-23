trigger InquiryInvestorFundTrigger on Inquiry_Investor_Fund__c (before insert, before update) {
    
    InquiryInvestorFundHandler InquiryInvestorFundHandler = new InquiryInvestorFundHandler();
    
    //=========================================================================
    // INSERT
    //=========================================================================
    if(Trigger.isInsert){
        if(Trigger.isBefore){
            InquiryInvestorFundHandler.populateFundInvestor(trigger.new, null);
            
        }
        
    }
    
    //=========================================================================
    // UPDATE
    //=========================================================================    
    if(Trigger.isUpdate){
        if(Trigger.isBefore){
            InquiryInvestorFundHandler.populateFundInvestor(trigger.new, trigger.oldMap);
            
        }
        
    }

}