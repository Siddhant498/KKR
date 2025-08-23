@isTest
private class TEST_RIO_InquiryDistributorTrigger {

    @IsTest
    static void testDistributorTriggerViaDML()
    { 
              Additional_Watchers__c objAddionalWathcers = new Additional_Watchers__c(Name='Test',Email__c='test@test.com'); 
              insert objAddionalWathcers;
              Inquiry_Distributors__c objInquiryDistributors = new Inquiry_Distributors__c(Additional_Watchers__c=objAddionalWathcers.id); 
              insert objInquiryDistributors;
        }
    
}