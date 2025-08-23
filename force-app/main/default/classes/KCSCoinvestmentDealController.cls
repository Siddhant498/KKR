public with sharing class KCSCoinvestmentDealController{
   // Method to fetch lookup search result   
    @AuraEnabled(cacheable=true)
    public static list<sObject> fetchLookupData(string searchKey) {    
        List < Markets_Hub_Deals__x > returnList = new List < Markets_Hub_Deals__x > ();

        string sWildCardText = '%' + searchKey + '%';
        string sQuery = 'Select Id,Name__c From Markets_Hub_Deals__x Where Name__c Like : sWildCardText order by CreatedDate__c DESC LIMIT 5';
        for (Markets_Hub_Deals__x obj: database.query(sQuery)) {
            returnList.add(obj);
        }
        return returnList;
    }
    
    // Method to fetch lookup default value 
    @AuraEnabled
    public static sObject fetchDefaultRecord(string recordId, String objectApiName ) {
        /*string sRecId = recordId;
        string coInvestId;
        Opportunity opp = [SELECT KCS_Coinvestment_Deal_Name__c FROM Opportunity WHERE Id = :sRecId LIMIT 1];
        coInvestId = opp.KCS_Coinvestment_Deal_Name__c;
        string sQuery = 'Select Id,Name__c From Markets_Hub_Deals__x Where Id = : coInvestId LIMIT 1';
        for (Markets_Hub_Deals__x obj: database.query(sQuery)) {
			return obj;            
        }
        return null;*/

    String coInvestId;
    
    if (objectApiName == 'Opportunity') {
        Opportunity opp = [SELECT KCS_Coinvestment_Deal_Name__c FROM Opportunity WHERE Id = :recordId LIMIT 1];
        coInvestId = opp.KCS_Coinvestment_Deal_Name__c;
    } else if (objectApiName == 'Sales__c') {
        Sales__c sale = [SELECT Kcs_Co_Investment_Deal__c FROM Sales__c WHERE Id = :recordId LIMIT 1];
        coInvestId = sale.Kcs_Co_Investment_Deal__c;
    } else {
        return null; 
    }

    if (coInvestId != null) {
        //return [SELECT Id, Name__c FROM Markets_Hub_Deals__x WHERE Id = :coInvestId LIMIT 1];
         for (Markets_Hub_Deals__x obj: [SELECT Id, Name__c FROM Markets_Hub_Deals__x WHERE Id = :coInvestId LIMIT 1]) {
			return obj;            
        }
        
    }
    return null;
    }

    @AuraEnabled
    public static void updateRecordField(Id recordId, String SelectedRecordId) {
        // Perform the necessary update to the record
        // Assuming the object is CustomObject__c and the field to update is CustomField__c
        if (!hasPermissionToUpdate()) {
            throw new AuraHandledException('You do not have permission to update records.');
        }
        if(SelectedRecordId == null){
            throw new AuraHandledException('Please Select Co-Investement Deal Name');
        }
        Opportunity record = [SELECT Id, KCS_Coinvestment_Deal_Name__c FROM Opportunity WHERE Id = :recordId LIMIT 1];

        // Update the desired field
        if(SelectedRecordId != null){
             
             record.KCS_Coinvestment_Deal_Name__c = SelectedRecordId;  // Set this to the desired new value
            If(!test.isRunningTest()){
                 record.KCS_Co_Investment_Deal_Name_Reporting__c = [Select Id,Name__c From Markets_Hub_Deals__x Where Id =: SelectedRecordId].Name__c; //Set Co-Invest Deal Name
            }
            // Perform the update
            try{
                update record;
            }catch (Exception e) {
            	KCSExceptionHandler.logException(e,'KCSCoinvestmentDealController','Apex Controller');
            	system.debug('An error occurred: ' + e.getMessage());
        	}
            
        }
       
    }
    private static Boolean hasPermissionToUpdate() {
        String profileName = [SELECT Profile.Name FROM User WHERE Id = :UserInfo.getUserId()].Profile.Name;
        List<PermissionSetAssignment> lstKCS_AdminAssigned = [SELECT Id, AssigneeId FROM PermissionSetAssignment where PermissionSet.Name = 'KCS_Admin' AND AssigneeId = :UserInfo.getUserId() ];
        Set<String> allowedProfiles = new Set<String>{'System Administrator', 'KCS-RM','KCS-Product Strategy'};
        return allowedProfiles.contains(profileName) || !lstKCS_AdminAssigned.isEmpty();
    }
    
}