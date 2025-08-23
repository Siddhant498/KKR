public class Inquiry_Handler {
    // FECS-3645
    public void closedInquiryAutomation(Map<Id, Case> mapOld, List<Case> lstInquiries) {
        // Inquiry exists in RIO with Record Type = "Investor Request"
        Id investorRequestId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName()
            .get('Investor_Request')
            .getRecordTypeId();
        for (Case c : lstInquiries) {
            if (c.RecordTypeId == investorRequestId) {
                // Inquiry's Classified? = TRUE AND Inquiry's Status = "Resolved"
                if (c.Classified__c && c.Status == Constants.CASE_STATUS_RESOLVED) {
                    // RIO automatically sets Inquiry Status = "Closed"
                    c.Status = Constants.CASE_STATUS_CLOSED;
                } else if (!c.Classified__c && c.Status == Constants.CASE_STATUS_CLOSED) {
                    // When Inquiry Status = "Closed" and isClassified? = FALSE the Inquiry Status updates to "Resolved"
                    c.Status = Constants.CASE_STATUS_RESOLVED;
                }
            }
        }
    }

    // FECS-3955
    public void createImpactedRecords(List<Case> lstNew, Map<Id, Case> mapOld) {
        Map<String, Funds_Impacted__c> mapFundsImpacted = new Map<String, Funds_Impacted__c>();
        Map<String, Investors_Impacted__c> mapInvestorsImpacted = new Map<String, Investors_Impacted__c>();
        Set<Id> setFundsImpactedInquiryId = new Set<Id>();
        Set<Id> setFundsImpactedFundId = new Set<Id>();
        Set<Id> setInvestorsImpactedInquiryId = new Set<Id>();
        Set<Id> setInvestorsImpactedInvestorId = new Set<Id>();
        for (Case objNew : lstNew) {
            Case objOld = mapOld?.get(objNew.Id);
            if (objNew.Fund__c != null && (objOld == null || objNew.Fund__c != objOld.Fund__c)) {
                setFundsImpactedInquiryId.add(objNew.Id);
                setFundsImpactedFundId.add(objNew.Fund__c);
                mapFundsImpacted.put(
                    objNew.Id +
                    '|' +
                    objNew.Fund__c,
                    new Funds_Impacted__c(CT_PE_Investor_Request__c = objNew.Id, CT_PE_Fund__c = objNew.Fund__c)
                );
            }
            system.debug('objNew.Investor__c: ' +objNew.Investor__c);
            if (objNew.Investor__c != null && (objOld == null || objNew.Investor__c != objOld.Investor__c)) {
                setInvestorsImpactedInquiryId.add(objNew.Id);
                setInvestorsImpactedInvestorId.add(objNew.Investor__c);
                mapInvestorsImpacted.put(
                    objNew.Id +
                    '|' +
                    objNew.Investor__c,
                    new Investors_Impacted__c(
                        CT_PE_Investor_Request__c = objNew.Id,
                        CT_PE_Investor__c = objNew.Investor__c
                    )
                );
            }
        }
        // If already existing record for Funds Impacted, remove from map to insert
        if (!setFundsImpactedInquiryId.isEmpty() && !setFundsImpactedFundId.isEmpty()) {
            for (Funds_Impacted__c objFundsImpacted : [
                SELECT Id, CT_PE_Investor_Request__c, CT_PE_Fund__c
                FROM Funds_Impacted__c
                WHERE
                    CT_PE_Investor_Request__c IN :setFundsImpactedInquiryId
                    AND CT_PE_Fund__c IN :setFundsImpactedFundId
            ]) {
                mapFundsImpacted.remove(
                    objFundsImpacted.CT_PE_Investor_Request__c +
                    '|' +
                    objFundsImpacted.CT_PE_Fund__c
                );
            }
        }
        system.debug('setInvestorsImpactedInquiryId: ' + setInvestorsImpactedInquiryId);
        system.debug('setInvestorsImpactedInvestorId: ' + setInvestorsImpactedInvestorId);
        // If already existing record for Investors Impacted, remove from map to insert
        if (!setInvestorsImpactedInquiryId.isEmpty() && !setInvestorsImpactedInvestorId.isEmpty()) {
            for (Investors_Impacted__c objInvestorsImpacted : [
                SELECT Id, CT_PE_Investor_Request__c, CT_PE_Investor__c
                FROM Investors_Impacted__c
                WHERE
                    CT_PE_Investor_Request__c IN :setInvestorsImpactedInquiryId
                    AND CT_PE_Investor__c IN :setInvestorsImpactedInvestorId
            ]) {
                mapInvestorsImpacted.remove(
                    objInvestorsImpacted.CT_PE_Investor_Request__c +
                    '|' +
                    objInvestorsImpacted.CT_PE_Investor__c
                );
            }
        }
        if (!mapFundsImpacted.isEmpty()) {
            insert mapFundsImpacted.values();
        }
        if (!mapInvestorsImpacted.isEmpty()) {
            insert mapInvestorsImpacted.values();
        }
    }
	
	//RIO(FECS-10621)
    public void convertRecordType(List<Case> lstOfNewCases){
        id inq_InvReqId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Investor_Request').getRecordTypeId();
        id inq_PortSelfServId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Portal_Self_Service').getRecordTypeId();
        id inq_InvReqChildId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Investor_Request_Child').getRecordTypeId();
        
        Set<Id> parentCaseId = new Set<Id>();
        List<Case> casesToUpdate = new List<Case>();
        for(case caseRec: lstOfNewCases){
            if(caseRec.RecordTypeId != NULL && caseRec.RecordTypeId == inq_InvReqId && caseRec.ParentId != NULL){
                parentCaseId.add(caseRec.ParentId);
                casesToUpdate.add(caseRec);
            }
        }
        
        if(!parentCaseId.isEmpty()){
            Map<Id,Case> parentCases = new Map<Id,Case>([Select id,CaseNumber,RecordTypeId,Status
                                                         FROM Case 
                                                         Where Id IN: parentCaseId AND RecordTypeId =: inq_PortSelfServId]);
            if(parentCases != NULL){
                for(Case caseRec : casesToUpdate){
                    if(parentCases!= NULL && parentCases.containsKey(caseRec.ParentId)){
                        system.debug('InsideBeforeInsertandUpdate');
                        caseRec.RecordTypeId = inq_InvReqChildId;
                        caseRec.Status = parentCases.get(caseRec.ParentId).Status;
                    }
                }  
            }
            
        }
        
    }
    
    //RIO(FECS-10621) -> ToUpdate the status
    public void updateChildInquiryStatus(List<Case> lstOfNewCases,Map<Id, Case> mapOfOldCases){
        id inq_PortSelfServId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Portal_Self_Service').getRecordTypeId();
        Set<Id> parentCaseId = new Set<Id>();
        List<Case> filteredParentCases = new List<Case>();
        List<Case> casesToUpdate = new List<Case>();        
        Map<Id, List<Case>> parentToChildmap = new Map<Id,List<Case>>();
        for(Case caseRec: lstOfNewCases){
            if(caseRec.RecordTypeId == inq_PortSelfServId & caseRec.Status != mapOfOldCases.get(caseRec.Id).Status){
                parentCaseId.add(caseRec.Id);
                filteredParentCases.add(caseRec);
            }
        }
        if(parentCaseId.isEmpty()){
            return;
        }
        //Query Child cases based on parent case IDs
        Map<Id, List<Case>> childCasesMap = new Map<Id, List<Case>>();
        system.debug('Test@@@@1 ' +[SELECT Id, Status, ParentId, Parent.Status FROM Case WHERE ParentId IN :parentCaseId]);
        for (Case childCase : [SELECT Id, Status, ParentId, Parent.Status FROM Case WHERE ParentId IN :parentCaseId]){
            system.debug('Test@@@@2 ' +childCase);
            if (!childCasesMap.containsKey(childCase.ParentId)) {
                childCasesMap.put(childCase.ParentId, new List<Case>());
            }
            childCasesMap.get(childCase.ParentId).add(childCase);
        }
        system.debug('Test@@@@3 ' +filteredParentCases);
        // Update child cases based on parent case status
        for (Case parentCase : filteredParentCases) {
            List<Case> childCases = childCasesMap.get(parentCase.Id);
            if (childCases != null) {
                for (Case childCase : childCases) {
                    system.debug('Test@@@@4 ' +childCase);
                    childCase.Status = parentCase.Status;
                    system.debug('Test@@@@5 ' +childCase.Status);
                    casesToUpdate.add(childCase);
                }
                
            }
        }
        system.debug('Test@@@@6 ' +casesToUpdate.size());
        if(!casesToUpdate.isEmpty()){
            update casesToUpdate;system.debug('Test@@@@7 ' +casesToUpdate);
        }
    }
       /****************************************************************************
    @@@Method Name: UpdateSpecialHandlingInvestor
    @@@Inputs : lstOfInquiries
    @@@Purpose : This is used to populate Special Handling investor
    *****************************************************************************/
	 public void UpdateSpecialHandlingInvestor(List<Case> lstOfInquiries,Map<Id,Case> oldInquiries){
        set<Id> setOfInvestors = new set<Id>();
        Map<Id,Boolean> mapOfInvestors = new Map<Id,Boolean>();
        try{
            if(oldInquiries == null){
                for(Case caseObj:lstOfInquiries){
                    if(caseObj.Investor__c != null){
                        setOfInvestors.add(caseObj.Investor__c);
                    }
                }
                
            }else{
                for(Case caseObj:lstOfInquiries){
                    Case oldInquiry = oldInquiries.get(caseObj.Id);
                    if(caseObj.Investor__c != oldInquiry.Investor__c){
                        setOfInvestors.add(caseObj.Investor__c);
                    }
                }
            }
            if(!setOfInvestors.isEmpty()){
                for(CT_PE__Account_Vehicle__c accVehicle:[SELECT Id,Special_Handling_Investor__c FROM CT_PE__Account_Vehicle__c Where Id IN : setOfInvestors]){
                    mapOfInvestors.put(accVehicle.Id,accVehicle.Special_Handling_Investor__c);
                }
            }
            if(!mapOfInvestors.isEmpty()){
                for(Case caseObj:lstOfInquiries){
                    if(mapOfInvestors.containsKey(caseObj.Investor__c)){
                        caseObj.Special_Handling_Investor__c = mapOfInvestors.get(caseObj.Investor__c);
                    }
                }
            }
        }catch(Exception e){
            KKRLogger KKL=New KKRLogger();
            KKL.log('Inquiry_Handler',e,'Error_Log','RIO','Method Name-UpdateSpecialHandlingInvestor','QUE');
        }
    }
    
}