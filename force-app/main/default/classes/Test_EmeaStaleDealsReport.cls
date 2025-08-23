@isTest(SeeAllData=true)
public class Test_EmeaStaleDealsReport {
    static testMethod void testdoGet() {
        //test data
        //get deal record id for europe
        Id dealRecordType = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Europe').getRecordTypeId();
        //create company for deal
        Account company = new Account(Name='TestAccount');
        insert company;
        //create deal
        CT_PE__Project__c deal = new CT_PE__Project__c();
        deal.Deal_Stage__c = 'Binding Bids';
        deal.RecordtypeId = dealRecordType;
        deal.Name = 'TestDeal';
        deal.Re__c = 'Europe';
        deal.CT_PE__Status__c = 'Priority';
        deal.BU__c = 'Euro PE';
        deal.Industry_Team__c = 'Infrastructure';
        deal.CT_PE__Account__c = company.Id;
        deal.EqLo__c = 5;
        //set last modified date
        Date myDate = Date.newinstance(2018, 2, 17);
        Time myTime = Time.newInstance(8, 0, 0, 0);
        DateTime dt1 = DateTime.newInstanceGMT(myDate, myTime);
        deal.LastModifiedDate=dt1;
        deal.CreatedDate=dt1;
        //insert deal;
        //Test.setCreatedDate(deal.Id, dt1);
        string dealJSON=JSON.serialize(deal);
        CT_PE__Project__c dealdeal = (CT_PE__Project__c) JSON.deserialize(dealJSON, CT_PE__Project__c.class);
        insert dealdeal;
        system.debug([select Id, CreatedDate, LastModifiedDate, Deal_Stage__c from CT_PE__Project__c where Id=:dealdeal.Id]);
        //create link
        Link__c link = new Link__c();
        link.Name='EMEA_Stale_Deals_Report';
        link.URL__c='testURL.com';
        insert link;
        //test job
      	String CRON_EXP = '0 0 0 3 9 ? 2022';
        Test.startTest();
        String jobId = System.schedule('EMEAStaleDealsReport', CRON_EXP, new EmeaStaleDealsReport());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP,ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        System.assertEquals('2022-09-03 00:00:00', String.valueOf(ct.NextFireTime));
        //run class
        EmeaStaleDealsReport.SendEmailIfNecessary();
        Test.stopTest();
    }
}