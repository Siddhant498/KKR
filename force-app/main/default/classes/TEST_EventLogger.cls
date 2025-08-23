@IsTest
private class TEST_EventLogger {
    @IsTest
    private static void test_writeLog() {
        EventLogger objLogger = new EventLogger('Test Class', TEST_EventLogger.class.getName());
        Test.startTest();
        objLogger.addDescription('Test ');
        objLogger.addDescriptionLine('Description Line');
        objLogger.addExceptionLine('Exception Line');
        objLogger.addException(new TypeException('Test Type Exception'));
        objLogger.addParam('param1', 'test');
        objLogger.setParam('test1234');
        objLogger.writeLog();
        Test.stopTest();
        List<CT_PE__System_Event_Log__c> lstEventLog = [
            SELECT Id
            FROM CT_PE__System_Event_Log__c
            LIMIT 1
        ];
        System.assertEquals(1, lstEventLog.size());
    }
}