public class ActionItemsTriggerHandler {
    public void generateDealActionItemReports(List<Action_Item__c> aiList) {
        Set<Id> dealIds = new Set<Id>();
        for (Action_Item__c ai : aiList) {
            dealIds.add(ai.Deal__c);
        }
        
        List<CT_PE__Project__c> updateDealList = new List<CT_PE__Project__c>();
        for (CT_PE__Project__c deal : [
            SELECT Id, current_action_items_for_report__c, previous_action_items_for_report__c,
            	(SELECT Id, Name, Deal_Current_Action_Item__c, Deal_Previous_Action_Item__c, Action_Item__c, Responsibility__c 
             	FROM Next_Steps__r WHERE ShowonReport__c = TRUE)
            FROM CT_PE__Project__c WHERE Id IN :dealIds
        ]) {
            String currentReport = '';
            String previousReport = '';
            integer countCurrentAI = 1;
            integer countPreviousAI = 1;
            if (deal.Next_Steps__r != null) {
                for (Action_Item__c ai : deal.Next_Steps__r) {
                	if (ai.Deal_Current_Action_Item__c != null) {
                        currentReport += countCurrentAI + ')' + ai.Action_Item__c + '-' + ai.Responsibility__c + '\n';
                    	countCurrentAI++;
                    }
                    if (ai.Deal_Previous_Action_Item__c != null) {
                    	previousReport += countPreviousAI + ')' + ai.Action_Item__c + '\n';
                        countPreviousAI++;
                	}
	            }
            }
            
            updateDealList.add(new CT_PE__Project__c(
                Id = deal.Id,
            	current_action_items_for_report__c = currentReport,
                previous_action_items_for_report__c = previousReport
            ));
        }
        
        CT_UI.Common_Database.secureUpdate2(updateDealList);
        
        /* OLD CODE
        for (Action_Item__c ai :actionItemsModified){
            String currentActionItemsForReport = '';
            String previousActionItemsForReport = '';
            integer counterForCurrentActionItems = 0;
            integer counterForPreviousActionItems = 0;
            Map<Id,Action_Item__c> actionItemsForDeal = new Map<Id,Action_Item__c>(
                [select Name,Id,Deal_Current_Action_Item__c,Deal_Previous_Action_Item__c,Action_Item__c,Responsibility__c from Action_Item__c where Deal__c = :ai.Deal__c and ShowonReport__c = true]);
            for(Id actionItemName : actionItemsForDeal.keySet()){
                Action_Item__c forUpdate = actionItemsForDeal.get(actionItemName);
                if(forUpdate.Deal_Current_Action_Item__c != null){
                    currentActionItemsForReport = currentActionItemsForReport + ++counterForCurrentActionItems + ')' + forUpdate.Action_Item__c + '-' + forUpdate.Responsibility__c + '\n';
                }
                if(forUpdate.Deal_Previous_Action_Item__c != null){
                    previousActionItemsForReport = previousActionItemsForReport + ++counterForPreviousActionItems + ')' + forUpdate.Action_Item__c + '\n';
                }
            }
            CT_PE__Project__c dealForUpdate = [Select current_action_items_for_report__c, previous_action_items_for_report__c from CT_PE__Project__c where Id = :ai.Deal__c];
            dealForUpdate.current_action_items_for_report__c = currentActionItemsForReport;
            dealForUpdate.previous_action_items_for_report__c = previousActionItemsForReport;
            
            update dealForUpdate;
        }
		*/
    }
}