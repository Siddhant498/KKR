@isTest
public class RealEstateEquitySchedulerTest {
    @isTest
    static void testScheduler() {
        Test.startTest();
        String jobId = System.schedule('Test Real Estate Equity Sync',
            '0 0 23 * * ?',
            new RealEstateEquityScheduler());
        Test.stopTest();
        
        // Verify the job was scheduled
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered 
                         FROM CronTrigger 
                         WHERE Id = :jobId];
        System.assertNotEquals(null, ct);
        System.assertEquals('0 0 23 * * ?', ct.CronExpression);
    }
}