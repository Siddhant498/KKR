public with sharing class KcsApprovalProcessController {
    @AuraEnabled(cacheable=false)
    public static boolean approvalProc(String recordId, String reason, List<String> selectedRecId) {
        List<Contact_Attribute__c> listConAttToInsert = new List<Contact_Attribute__c>();
        List<Contact_Attribute__c> existingConAttList = new List<Contact_Attribute__c>();
        Integer counter = 0;
        boolean errorFlag = false;
        String contactId;
        Map<Id, String> mapOfContactAttributeType = new Map<Id, String>();
        Contact contactRecord = [SELECT Contact_Id__c FROM Contact WHERE Id = :recordId];
        List<Contact_Attribute_Type__c> listContAttrType = [SELECT Id, Attribute_Id__c FROM Contact_Attribute_Type__c WHERE Id IN :selectedRecId];

        if (contactRecord != null) {
            //contactId = contactRecord.Contact_Id__c;
            contactId = (contactRecord.Contact_Id__c != null) ? contactRecord.Contact_Id__c : contactRecord.Id;
        } else {
            System.debug('Contact record not found.');
        }
        if(!listContAttrType.isEmpty() && listContAttrType.size() > 0){
            for (Contact_Attribute_Type__c contactAttrTypeRecord : listContAttrType) {
                Decimal mapValueDecimal = contactAttrTypeRecord.Attribute_Id__c;
                String mapValueString;
                if(mapValueDecimal == null){
                    mapValueString = String.valueOf(contactAttrTypeRecord.Id);
                } else {
                    mapValueString = String.valueOf(contactAttrTypeRecord.Attribute_Id__c);
                }
                //String mapValueString = String.valueOf(mapValueDecimal);
                mapOfContactAttributeType.put(contactAttrTypeRecord.Id, mapValueString);
            }
        }
        Map<String, Contact_Attribute__c> existingAllConAttrMap = new Map<String, Contact_Attribute__c>();

        // Fetch existing Contact Attribute records for selected Contact Attri types of a Contact.
        for (Contact_Attribute__c ca : [
            SELECT Id, CompositeKey__c
            FROM Contact_Attribute__c
            WHERE Contact_Attribute_Type__c IN :selectedRecId AND Contact__c =: recordId
        ]) {
            existingAllConAttrMap.put(String.valueOf(ca.CompositeKey__c), ca);
            System.debug('existingAllConAttrMap---->'+existingAllConAttrMap);
        }
        If(!selectedRecId.isEmpty() && selectedRecId.size() > 0 && String.isNotBlank(reason)){
            for(String selId: selectedRecId){
                counter++;
                String mapValue = mapOfContactAttributeType.get(selId);
                Contact_Attribute__c conAttr = new Contact_Attribute__c();
                conAttr.Name = 'ConAttrKKR'+counter;
                conAttr.CompositeKey__c = contactId+'_'+mapValue;
                conAttr.Contact__c = recordId;
                conAttr.Contact_Attribute_Type__c = selId;
                conAttr.KCS_Override_Reason__c = reason;
                if(existingAllConAttrMap.containsKey(conAttr.CompositeKey__c)){
                    existingConAttList.add(existingAllConAttrMap.get(conAttr.CompositeKey__c));
                }else{
                    listConAttToInsert.add(conAttr);
                }
                
            }

        }
        
        try {
            If(!listConAttToInsert.isEmpty() && listConAttToInsert.size() > 0){
                Insert listConAttToInsert;
            }
            
        } catch (Exception e) {
            KCSExceptionHandler.logException(e,'KcsApprovalProcessController','Apex Controller');
            system.debug('An error occurred: ' + e.getMessage());
        }
        //Database.Insert(listConAttToInsert, false);
        //Insert listConAttToInsert;
        List<Id> listInsertedConAttIds = new List<Id>();
        //add all existing contact attributes to inserted list to trigger approval process.
        if(!existingConAttList.isEmpty()){
            listConAttToInsert.addAll(existingConAttList);
        }
        // Get all the records that are already in approval processes
        Set<Id> alreadyInApprovalProcess = new Set<Id>();
        List<ProcessInstance> activeProcesses = [SELECT TargetObjectId FROM ProcessInstance WHERE TargetObjectId IN :listConAttToInsert AND Status = 'Pending'];

        for (ProcessInstance pi : activeProcesses) {
            alreadyInApprovalProcess.add(pi.TargetObjectId);
        }

        for (Contact_Attribute__c conAtt : listConAttToInsert) {
            if (conAtt.Id != null && !alreadyInApprovalProcess.contains(conAtt.Id)) {
                listInsertedConAttIds.add(conAtt.Id);
            }
        }   
      
        If(!listInsertedConAttIds.isEmpty() && listInsertedConAttIds.size() > 0 && String.isNotBlank(reason)){
            for(Id recordAttId:listInsertedConAttIds){
                Approval.ProcessSubmitRequest req1 = new Approval.ProcessSubmitRequest();
                req1.setComments(reason);
                req1.setObjectId(recordAttId);
                req1.setProcessDefinitionNameOrId('KCS_Contact_Attribute_Process_V1');
                req1.setSkipEntryCriteria(true);
                Approval.ProcessResult result = Approval.process(req1);
                system.debug('Success'+result.isSuccess());
                if(!result.isSuccess()){
                    errorFlag = true;
                }
    
            }

        }
        
        return errorFlag;



    }
}