public with sharing class ProjectDataController {
    @AuraEnabled(cacheable=true)
    public static Map<String, Object> getProjectData(Id recordId) {
        // Debug statement
        System.debug('Looking for Project and nested Deal_Aux__c records for project: ' + recordId);
        
        // Query the necessary fields including RecordType.DeveloperName and related Deal_Aux__c records
        CT_PE__Project__c project = [
            SELECT 
                Was_ESG_Gating_issues_list_checked__c, 
                Was_ESG_Attested_to__c,
                Status_REE__c,
                CT_PE__Status__c,
                BU__c,
                Impact_Diligence_Stage__c,
                RecordType.DeveloperName,
                (SELECT 
                    Id,
                    GatingListExposure__c,
                    RepRiskReviewed__c,
                    ClimateFrameworkAssessed__c,
                    Conforms_With_EU_PAB__c,
                    EUClimateTransition__c,
                    Sustainability_Due_Dilligence_Status__c,
                    Third_Party_Review_Complete__c
                 FROM Deal_Aux__r)  // Use the correct relationship name here
            FROM CT_PE__Project__c
            WHERE Id = :recordId
            LIMIT 1
        ];

       
       
        // Prepare the result as a map
        Map<String, Object> result = new Map<String, Object>();
        result.put('Was_ESG_Gating_issues_list_checked__c', project.Was_ESG_Gating_issues_list_checked__c);
        result.put('Was_ESG_Attested_to__c', project.Was_ESG_Attested_to__c);
        result.put('Status_REE__c', project.Status_REE__c);
        result.put('CT_PE__Status__c', project.CT_PE__Status__c);
        result.put('BU__c', project.BU__c);
        result.put('Impact_Diligence_Stage__c', project.Impact_Diligence_Stage__c);
        result.put('recordTypeDeveloperName', project.RecordType.DeveloperName);
        
        // Always initialize dealAuxData map
        Map<String, Object> dealAuxData = new Map<String, Object>();
        
        // Add Deal_Aux__c data to the result if available
        if (!project.Deal_Aux__r.isEmpty()) {
            Deal_Aux__c dealAux = project.Deal_Aux__r[0];
            
            // Add each field to the map
            dealAuxData.put('GatingListExposure__c', dealAux.GatingListExposure__c);
            dealAuxData.put('RepRiskReviewed__c', dealAux.RepRiskReviewed__c);
            dealAuxData.put('ClimateFrameworkAssessed__c', dealAux.ClimateFrameworkAssessed__c);
            dealAuxData.put('Conforms_With_EU_PAB__c', dealAux.Conforms_With_EU_PAB__c);
            dealAuxData.put('EUClimateTransition__c', dealAux.EUClimateTransition__c);
            dealAuxData.put('Sustainability_Due_Dilligence_Status__c', dealAux.Sustainability_Due_Dilligence_Status__c);
            dealAuxData.put('Third_Party_Review_Complete__c', dealAux.Third_Party_Review_Complete__c);
        } else {
            // If no Deal_Aux__c records found, add explicit empty values
            dealAuxData.put('GatingListExposure__c', '');
            dealAuxData.put('RepRiskReviewed__c', '');
            dealAuxData.put('ClimateFrameworkAssessed__c', '');
            dealAuxData.put('Conforms_With_EU_PAB__c', '');
            dealAuxData.put('EUClimateTransition__c', '');
            dealAuxData.put('Sustainability_Due_Dilligence_Status__c', '');
            dealAuxData.put('Third_Party_Review_Complete__c', '');
        }
        
        // Always add dealAuxData to result
        result.put('dealAuxData', dealAuxData);
        
        // Debug the final result
        System.debug('Final result map: ' + result);
        
        return result;
    }
}