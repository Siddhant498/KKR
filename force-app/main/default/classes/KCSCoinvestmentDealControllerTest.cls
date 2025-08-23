@IsTest
public class KCSCoinvestmentDealControllerTest  {
	@IsTest
    public static void testCoInvestment() {
        Opportunity testOpportunity = new Opportunity(Name = 'Test Opportunity', StageName = 'Prospecting', CloseDate = Date.today(),KCS_Coinvestment_Deal_Name__c = '12345');
        insert testOpportunity;
        string Search = 'Resolute Capital - Project R';
        string Selectid = 'xyawsd';
        KCSCoinvestmentDealController.fetchLookupData(Search);
        KCSCoinvestmentDealController.fetchDefaultRecord(testOpportunity.Id, 'Opportunity');
        KCSCoinvestmentDealController.updateRecordField(testOpportunity.Id,Selectid);
        //ks1-2592
        KCS_Setting__c setting = new KCS_Setting__c();
		setting.Name = 'sales_trigger';
		setting.Enable__c = true;
		insert setting;
        Account acc = new Account(Name='Test Account');
        insert acc;
        Sales__c sal = new Sales__c(Related_Pipeline__c = testOpportunity.Id);
        insert sal;
         KCSCoinvestmentDealController.fetchDefaultRecord(sal.Id, 'Sales__c');    
    }
}