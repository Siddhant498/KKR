@isTest
public class TEST_REST_MunichRE {	
    @TestSetup
    static void setupData() {
        Id dealRecordType = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Real Estate Equity V2').getRecordTypeId();
        Account company = new Account(Name='TestAccount');
        insert company;
        CT_PE__Project__c deal = new CT_PE__Project__c();
        deal.RecordtypeId = dealRecordType;
        deal.Name = 'TestDeal';
        deal.CT_PE__Account__c = company.Id;
        insert deal;
        Deal_Aux__c dealaux = new Deal_Aux__c(Deal__c = deal.id);
        insert dealaux;
    }
    @isTest static void testupdatedate(){
        String testdeal = [SELECT id FROM CT_PE__Project__c LIMIT 1].id.toString();
        System.assert(testdeal != null);
        
        Test.startTest();
        String whatisresponse = REST_MunichRE_REE.saveMunichREReport(testdeal,'2024-04-09 16:40:15.727252');
        Test.stopTest();
        
        DateTime confirmdate = [SELECT Munich_RE_Report_Availability__c FROM Deal_Aux__c LIMIT 1].Munich_RE_Report_Availability__c;
        String actualTime = '2024-04-09 16:40:15.727252';
        Datetime assertTime = (Datetime)(actualTime.contains('T')?(Datetime)JSON.deserialize('"' + actualTime + '"' ,Datetime.class) : DateTime.valueof(actualTime));
        System.assertEquals(assertTime, confirmdate);
    }
}