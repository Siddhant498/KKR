@isTest(SeeAllData=false)
public class TEST_CaseAllRecords {

    @testSetup static void setup() {
        Account caseAccount = new Account(Name = 'Test Account');
        Account notCaseAccount = new Account(Name='Test Account 2');
        insert new List<Account>{caseAccount, notCaseAccount};

        Case recordCase = new Case(AccountId=caseAccount.Id);
        insert recordCase;

        CT_PE__Account_Vehicle__c investor1 = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=caseAccount.Id);
        CT_PE__Account_Vehicle__c investor2 = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=caseAccount.Id);
        CT_PE__Account_Vehicle__c investor3 = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=notCaseAccount.Id);
        insert new List<CT_PE__Account_Vehicle__c>{investor1, investor2, investor3};

        CT_PE__Fund_Vehicle__c fund1 = new CT_PE__Fund_Vehicle__c();
        insert fund1;

        insert new CT_PE__Finaccount__c(CT_PE__Account__c=caseAccount.Id, CT_PE__Account_Vehicle__c=investor1.Id, CT_PE__Fund_Vehicle__c=fund1.Id);
    }

    public static testMethod void TEST_AllFunds() {
        Case recordCase = [select Id from Case limit 1];
        CaseAllRecords_Controller.createAllFunds(recordCase.Id);

        List<Funds_Impacted__c> fundsImpacted = [select Id from Funds_Impacted__c];
        system.assertEquals(1, fundsImpacted.size());
    }

    
    public static testMethod void TEST_AllInvestors() {
        Case recordCase = [select Id from Case limit 1];
        CaseAllRecords_Controller.createAllInvestors(recordCase.Id);

        List<Investors_Impacted__c> investorsImpacted = [select Id from Investors_Impacted__c];
        system.assertEquals(2, investorsImpacted.size());

        Account caseAccount = [select Id from Account where Name = 'Test Account'];
        CT_PE__Account_Vehicle__c newInvestor = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=caseAccount.Id);
        insert newInvestor;

        CaseAllRecords_Controller.createAllInvestors(recordCase.Id);
        investorsImpacted = [select Id from Investors_Impacted__c];
        system.assertEquals(3, investorsImpacted.size());
    }
}