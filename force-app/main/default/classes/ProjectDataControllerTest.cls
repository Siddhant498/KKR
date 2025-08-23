@isTest
public class ProjectDataControllerTest {
    @testSetup
    static void setupTestData() {
        // Get the RecordType Id (assuming Real_Estate_Equity_V2 exists)
        Id recordTypeId = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByDeveloperName()
            .get('Real_Estate_Equity_V2').getRecordTypeId();

        // Create test Project record
        CT_PE__Project__c testProject = new CT_PE__Project__c(
            RecordTypeId = recordTypeId,
            Was_ESG_Gating_issues_list_checked__c = 'Yes',
            Was_ESG_Attested_to__c = false,
            CT_PE__Status__c = 'Active Evaluation',
            BU__c = 'Infrastructure',
            Impact_Diligence_Stage__c = 'First Pass'
        );
        insert testProject;

        // Create related Deal_Aux__c record
        Deal_Aux__c dealAux = new Deal_Aux__c(
            Deal__c = testProject.Id,
            GatingListExposure__c = 'Yes',
            RepRiskReviewed__c = 'No',
            ClimateFrameworkAssessed__c = 'Yes',
            Conforms_With_EU_PAB__c = 'No',
            EUClimateTransition__c = 'Yes',
            Sustainability_Due_Dilligence_Status__c = 'In Progress',
            Third_Party_Review_Complete__c = 'No'
        );
        insert dealAux;
    }
    
    @isTest
    static void testGetProjectData() {
        CT_PE__Project__c project = [SELECT Id FROM CT_PE__Project__c LIMIT 1];
        
        Test.startTest();
        Map<String, Object> result = ProjectDataController.getProjectData(project.Id);
        Test.stopTest();
        
        // Assert main project fields
        System.assertEquals('Yes', result.get('Was_ESG_Gating_issues_list_checked__c'));
        System.assertEquals(false, result.get('Was_ESG_Attested_to__c'));
        System.assertEquals('Active Evaluation', result.get('CT_PE__Status__c'));
        System.assertEquals('Infrastructure', result.get('BU__c'));
        System.assertEquals('First Pass', result.get('Impact_Diligence_Stage__c'));
        System.assertEquals('Real_Estate_Equity_V2', result.get('recordTypeDeveloperName'));

        // Assert Deal_Aux__c data
        Map<String, Object> dealAuxData = (Map<String, Object>)result.get('dealAuxData');
        System.assertNotEquals(null, dealAuxData, 'dealAuxData should not be null');
        System.assertEquals('Yes', dealAuxData.get('GatingListExposure__c'));
        System.assertEquals('No', dealAuxData.get('RepRiskReviewed__c'));
        System.assertEquals('Yes', dealAuxData.get('ClimateFrameworkAssessed__c'));
        System.assertEquals('No', dealAuxData.get('Conforms_With_EU_PAB__c'));
        System.assertEquals('Yes', dealAuxData.get('EUClimateTransition__c'));
        System.assertEquals('In Progress', dealAuxData.get('Sustainability_Due_Dilligence_Status__c'));
        System.assertEquals('No', dealAuxData.get('Third_Party_Review_Complete__c'));
    }

    @isTest
    static void testGetProjectDataWithoutDealAux() {
        // Create a project without Deal_Aux__c record
        Id recordTypeId = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByDeveloperName()
            .get('Real_Estate_Equity_V2').getRecordTypeId();
            
        CT_PE__Project__c projectWithoutDealAux = new CT_PE__Project__c(
            RecordTypeId = recordTypeId,
            Was_ESG_Gating_issues_list_checked__c = 'Yes'
        );
        insert projectWithoutDealAux;
        
        Test.startTest();
        Map<String, Object> result = ProjectDataController.getProjectData(projectWithoutDealAux.Id);
        Test.stopTest();
        
        // Verify dealAuxData exists with empty values
        Map<String, Object> dealAuxData = (Map<String, Object>)result.get('dealAuxData');
        System.assertNotEquals(null, dealAuxData, 'dealAuxData should not be null');
        System.assertEquals('', dealAuxData.get('GatingListExposure__c'));
        System.assertEquals('', dealAuxData.get('RepRiskReviewed__c'));
    }
}