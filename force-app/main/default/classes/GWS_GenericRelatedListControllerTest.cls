@isTest
public class GWS_GenericRelatedListControllerTest{
    
    @isTest
    static void testExecuteSOQL(){
        // Create sample data
        GWS_Audit__c audit = new GWS_Audit__c( GWS_Field__c	 = 'Test Audit');
        insert audit;
        // Build SOQL query
        String query = 'SELECT Id, Name FROM GWS_Audit__c WHERE Id = \'' +audit.Id + '\'';
        // Call the method
        List<Sobject> result = GWS_GenericRelatedListController.executeSOQL(query);
        // Validate results
        System.assertNotEquals(null, result, 'Query result should not be null');
        System.assertEquals(1, result.size(), 'Should return 1 record');
        System.assertEquals(audit.Id, result[0].Id);
    }
    @isTest
    static void testGetFieldLabels(){
        // Prepare parameters
        
        String objectApiName = 'GWS_Audit__c';
        String fieldApiNames = 'Name, GWS_Field__c';
        // Call the method
        Map<String, String> fieldLabels = GWS_GenericRelatedListController.getFieldLabels(objectApiName, fieldApiNames);
        System.debug('Field Labels: '+fieldLabels);
        // Validate results
        System.assertEquals(2, fieldLabels.size(), 'Should return 2 field labels');
        System.assert(fieldLabels.containsKey('Name'),'Missing: Name');
        System.assert(fieldLabels.containsKey('GWS_Field__c'),'Missing: GWS_Field__c');
        
    }
    
}