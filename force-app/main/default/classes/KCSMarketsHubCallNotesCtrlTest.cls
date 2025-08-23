@IsTest
public class KCSMarketsHubCallNotesCtrlTest {
    @IsTest
    public static void testMarketsHub() {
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

        
        List<Markets_Hub_Call_Note__x> orders = new List<Markets_Hub_Call_Note__x>();

    	Markets_Hub_Call_Note__x order = new Markets_Hub_Call_Note__x(ExternalId = 'a050V0000149eRIQAY',KCS_Call_Note_Detail__c = 'Test');
 
    	orders.add(order);

   		KCSObjectManager.setMock(new KCSMockInterfaceOverride(orders));
		KCSMockInterface mockInterface = new KCSMockInterface();
		List<SObject> result = mockInterface.passThrough(orders);
    	
        
        
        try{
            KCSMarketsHubCallNotesCtrl.getMarketsHubCallNotes(acc.Id,1,1);
        }catch (Exception e) {
            exceptionThrown = true;
            // Optionally, assert the type or message of the exception
           System.assertEquals('Script-thrown exception', e.getMessage());
        }
        
        Test.stopTest();
        
    }

}