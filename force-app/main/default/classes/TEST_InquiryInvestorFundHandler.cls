@isTest(seeAllData=false)
public class TEST_InquiryInvestorFundHandler {
    private static Account objAccount;
    private static Contact objContact;
    private static CT_PE__Account_Vehicle__c objInvestor;
    private static CT_PE__Fund_Vehicle__c objFund;
    private static Case objInquiry;
    
    @TestSetup
    static void setupData() {
        Id idRecType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('CKA').getRecordTypeId();
        objAccount = new Account(Name='Test Account', RecordTypeId=idRecType, CKA_ID__c='1');
        insert objAccount;
        CT_PE__Fund__c objFundProduct = new CT_PE__Fund__c(Name='Test Fund Product');
        insert objFundProduct;
        objInvestor = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=objAccount.Id, IRIS_ID__c='123');
        insert objInvestor;
        objContact = new Contact(FirstName='Test', LastName='Contact 1', AccountId=objAccount.Id, Investor__c=objInvestor.Id, Contact_Id__c='1');
        insert objContact;
        objFund = new CT_PE__Fund_Vehicle__c(Name='Test Fund', PCMS_ID__c='456');
        insert objFund;
        objInquiry =  new Case(Subject='Test Case',ContactId=objContact.Id);
        insert objInquiry;
    }
    
    private static void getData() {
        objAccount = [SELECT Id, Name, CKA_ID__c FROM Account LIMIT 1];
        objContact = [SELECT Id, FirstName, LastName, AccountId, Investor__c FROM Contact LIMIT 1];
        objInvestor = [SELECT Id, Name, IRIS_Id__c, CT_PE__Account__c FROM CT_PE__Account_Vehicle__c LIMIT 1];
        objFund = [SELECT Id, Name, PCMS_ID__c FROM CT_PE__Fund_Vehicle__c LIMIT 1];
        objInquiry = [SELECT Id,ContactId FROM Case LIMIT 1];
    }
    @IsTest
    static void testpopulateFundInvestor() {
        getData();
        Inquiry_Investor_Fund__c innFund = new Inquiry_Investor_Fund__c(Fund_ID__c = '456',Investor_Id__c='123',Inquiry__c=objInquiry.Id);
        insert innFund;
        innFund.Fund_ID__c='457';
        update innFund;
        
    }

}