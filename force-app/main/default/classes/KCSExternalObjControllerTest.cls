@IsTest
public class KCSExternalObjControllerTest {
    @IsTest
    public static void testExternalObj() {
        Boolean exceptionThrown = false;
        Test.startTest();
        String recordtypeIdCKA =Schema.SObjectType.Account.getRecordTypeInfosByName().get('CKA').getRecordTypeId();
        Account acc = new Account();
        acc.Name = 'Testing';
        acc.CPGC_Institution_Type__c = '104027';
        acc.HQ_Country__c = 'United States';
        acc.Company_Id__c = '95984';
        acc.RecordTypeId = recordtypeIdCKA;
        Insert acc;
        
        List<Markets_Hub_Order__x> orders = new List<Markets_Hub_Order__x>();

    	Markets_Hub_Order__x order = new Markets_Hub_Order__x(KCS_Status__c = '11- Do Not Call',KCS_low__c = 10,KCS_High__c = 20,KCS_Final__c = 30,KCS_Order_USD__c = 100);
 
    	orders.add(order);

   		KCSObjectManager.setMock(new KCSMockInterfaceOverride(orders));
		KCSMockInterface mockInterface = new KCSMockInterface();
		List<SObject> result = mockInterface.passThrough(orders);
    	
        
        
        try{
            KCSExternalObjController.getRelatedContacts(acc.Id);
            KCSExternalObjController.getColumnConfigs();
        }catch (Exception e) {
            exceptionThrown = true;
            // Optionally, assert the type or message of the exception
           System.assertEquals('Script-thrown exception', e.getMessage());
        }
        
        Test.stopTest();
        
    }

}