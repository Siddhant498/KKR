public with sharing class KCSMarketsHubCallNotesCtrl {
    @AuraEnabled(cacheable=true)
    public static Map<String, Object> getMarketsHubCallNotes(Id accountId, Integer limitSize, Integer offset) {
    Map<String, Object> result = new Map<String, Object>();
    //Get Company Id of current account
    String CompanyId = [select Company_Id__c  from Account WHERE Id =:accountId LIMIT 1].Company_Id__c;
    
    if (String.isBlank(CompanyId)) {
            // Handle the scenario where CompanyId is blank
            throw new AuraHandledException('No records found.');
    }
    //Total number of records for this account
    Integer totalRecords = [SELECT COUNT() 
                                FROM Markets_Hub_Call_Note__x 
                                WHERE KCS_Company__c = :CompanyId 
                                AND KCS_CPG_Id__c = NULL];
								
    List<Markets_Hub_Call_Note__x> orders =  KCSObjectManager.records([
            SELECT  Id, ExternalId, KCS_Note_Date__c, KCS_Call_Note_Detail__c, KCS_CPG_ID__c
            FROM Markets_Hub_Call_Note__x 
            WHERE KCS_Company__c = :CompanyId AND KCS_CPG_ID__c = null ORDER BY KCS_CreatedDate__c DESC
                                                 LIMIT :limitSize OFFSET :offset
        ]);
        if (orders.isEmpty()) {
            // Handle the scenario where no records are found
            throw new AuraHandledException('No records found.');
        }
    
        List<OrderWrapper> orderWrappers = new List<OrderWrapper>();
        for (Markets_Hub_Call_Note__x order : orders) {
            orderWrappers.add(new OrderWrapper(order));
        }
        result.put('totalRecords', totalRecords);
        result.put('records', orderWrappers);
        
        return result;
    }

    public class OrderWrapper {
        @AuraEnabled public String ExternalId;
        @AuraEnabled public Date KCSNoteDate;
        @AuraEnabled public String KCSCallNoteDetail;
        @AuraEnabled public String CPG_ID;
        @AuraEnabled public String ID;
		

        public OrderWrapper(Markets_Hub_Call_Note__x order) {
            this.ExternalId = order.ExternalId;
            this.KCSNoteDate = order.KCS_Note_Date__c;
            this.KCSCallNoteDetail = order.KCS_Call_Note_Detail__c;
            this.CPG_ID = order.KCS_CPG_ID__c;
			this.ID = order.id;
        }
    }

    
}