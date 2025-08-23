@isTest(SeeAllData=false)
public with sharing class TEST_Investor_Handler {

    @TestSetup
    private static void DataSetUp(){
        Account companyA = new Account(Name='Company A');
        Account companyB = new Account(Name='Company B');
        insert new List<Account>{companyA, companyB};

        CT_PE__Account_Vehicle__c investor = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=companyA.Id);
        insert investor;

        CT_PE__Finaccount__c investment = new CT_PE__Finaccount__c(CT_PE__Account__c=companyA.Id, CT_PE__Account_Vehicle__c=investor.Id);
        insert investment;

        Case inquiryObj = new Case(Investor__c =investor.id );
        insert inquiryObj;
    }
    @IsTest
    private static void TEST_onCompanyChange() {
        Test.startTest();
        List<CT_PE__Account_Vehicle__c> lstOfInvestors = new List<CT_PE__Account_Vehicle__c>();
        Account companyB = [SELECT Id,Name From Account where Name='Company B' limit 1];
        for(CT_PE__Account_Vehicle__c investor: [SELECT Id,CT_PE__Account__c,Special_Handling_Investor__c,Special_Handling_Investor_Comment__c From CT_PE__Account_Vehicle__c]){
            investor.CT_PE__Account__c = companyB.Id;
            investor.Special_Handling_Investor__c = true;
            investor.Special_Handling_Investor_Comment__c='test';
            lstOfInvestors.add(investor);
        }
        if(!lstOfInvestors.isEmpty()){
            update lstOfInvestors;
        }
        
        Test.StopTest(); 
        System.assertEquals(true, lstOfInvestors[0].Special_Handling_Investor__c, 'Result is True'); 
    }
}