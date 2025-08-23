public with sharing class IndividualEmailResult_Trigger_Handler {
    public void populateCampaignId(List<et4ae5__IndividualEmailResult__c> lstEmailResults) {
        Set<Id> setSendDefinitionIds = new Set<Id>();
        for (et4ae5__IndividualEmailResult__c emailResult : lstEmailResults) {
            if (emailResult.et4ae5__SendDefinition__c != null) {
                setSendDefinitionIds.add(emailResult.et4ae5__SendDefinition__c);
            }
        }

        Map<Id, String> mapSendDefinition_Campaign = new Map<Id, String>();
        for (et4ae5__SendDefinition__c sendDefinition : [select Id, et4ae5__Campaigns__c from et4ae5__SendDefinition__c where Id in :setSendDefinitionIds]) {
            if (String.isNotBlank(sendDefinition.et4ae5__Campaigns__c)) {
                String campaignSubstring = sendDefinition.et4ae5__Campaigns__c.substringBetween('href="/', '">');
                mapSendDefinition_Campaign.put(sendDefinition.Id, campaignSubstring);
            }
        }


        for (et4ae5__IndividualEmailResult__c emailResult : lstEmailResults) {
            emailResult.Campaign__c = mapSendDefinition_Campaign.get(emailResult.et4ae5__SendDefinition__c);
        }
    }
    public void populateUltimateCampaignId(List<et4ae5__IndividualEmailResult__c> lstEmailResults) {
        Set<Id> setCampaignIds = new Set<Id>();
        for (et4ae5__IndividualEmailResult__c emailResult : lstEmailResults) {
            if (emailResult.Campaign__c != null) {
                setCampaignIds.add(emailResult.Campaign__c);
            }
        }

        Map<Id, Id> mapCampaign_UltimateId = new Map<Id, Id>();
        for (Campaign c : [select Id, ParentId from Campaign where Id in :setCampaignIds]) {
            if (c.ParentId != null) {
                mapCampaign_UltimateId.put(c.Id, c.ParentId);
            } else {
                mapCampaign_UltimateId.put(c.Id, c.Id);
            }
        }

        for (et4ae5__IndividualEmailResult__c emailResult : lstEmailResults) {
            emailResult.Parent_Campaign__c = mapCampaign_UltimateId.get(emailResult.Campaign__c);
        }
    }

    public void populateContactId(List<et4ae5__IndividualEmailResult__c> lstEmailResults) {
        Set<Id> setLeadIds = new Set<Id>();
        for (et4ae5__IndividualEmailResult__c emailResult : lstEmailResults) {
            if (emailResult.et4ae5__Lead__c != null) {
                setLeadIds.add(emailResult.et4ae5__Lead__c);
            }
        }

        Map<Id, Id> mapLeadId_ContactId = new Map<Id, Id>();
        for (Lead l : [SELECT Id, RIO_Contact__c FROM Lead WHERE Id IN :setLeadIds]) {
            mapLeadId_ContactId.put(l.Id, l.RIO_Contact__c);
        }

        for (et4ae5__IndividualEmailResult__c emailResult : lstEmailResults) {
            if (emailResult.et4ae5__Lead__c != null && mapLeadId_ContactId.get(emailResult.et4ae5__Lead__c) != null) {
                emailResult.et4ae5__Contact__c = mapLeadId_ContactId.get(emailResult.et4ae5__Lead__c);
            }
        }
    }
    public void handleLeadConvert(List<et4ae5__IndividualEmailResult__c> lstEmailResult) {
        Set<Id> setLeadId = new Set<Id> ();
        for(et4ae5__IndividualEmailResult__c objEmailResult : lstEmailResult) {
            if(objEmailResult.et4ae5__Lead__c!=null) {
                setLeadId.add(objEmailResult.et4ae5__Lead__c);
            }
        }
        EventLogger logger = new EventLogger(IndividualEmailResult_Trigger_Handler.class.getName(), 'handleLeadConversion');
        List<Database.LeadConvert> lstLeadConvert = new List<Database.LeadConvert>();
        try {
            LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
            for(Lead objLead : [
                SELECT Id, RIO_Contact__c, RIO_Contact__r.AccountId
                FROM Lead
                WHERE Id IN :setLeadId AND IsConverted=false
                AND RIO_Contact__c!=null
            ]) {
                Database.LeadConvert objLeadConvert = new Database.LeadConvert();
                objLeadConvert.setLeadId(objLead.Id);
                objLeadConvert.setAccountId(objLead.RIO_Contact__r.AccountId);
                objLeadConvert.setContactId(objLead.RIO_Contact__c);
                objLeadConvert.setDoNotCreateOpportunity(true);
                objLeadConvert.setConvertedStatus(convertStatus.MasterLabel);
                lstLeadConvert.add(objLeadConvert);
            }
        } catch(Exception ex) {
            logger.addExceptionLine(ex.getMessage());
            logger.writeLog();
            return;
        }
        if(lstLeadConvert.isEmpty()) return;
        List<Database.LeadConvertResult> lstLeadConvertResult = Database.convertLead(lstLeadConvert, false);
        List<String> lstError = new List<String>();
        for(Database.LeadConvertResult objLeadConvertResult : lstLeadConvertResult) {
            if(!objLeadConvertResult.isSuccess()) {
                List<String> errorMessages = new List<String>();
                for(Database.Error objError : objLeadConvertResult.getErrors()) {
                    errorMessages.add(objError.getMessage());
                }
                lstError.add(String.join(errorMessages,'\n'));
            }
        }
        if(!lstError.isEmpty()) {
            for(String errorMsg : lstError) {
                logger.addExceptionLine(errorMsg);
            }
            logger.writeLog();
        }
    }
    
    //RIO - Set Contact_Bounce__c to false if it is currently true when an IER record is updated
    public void updateContactBounceOnIER(List<et4ae5__IndividualEmailResult__c> lstEmailResult, Map<Id, et4ae5__IndividualEmailResult__c> oldMap){
        for(et4ae5__IndividualEmailResult__c emailResult : lstEmailResult) {
            et4ae5__IndividualEmailResult__c oldRecord = oldMap.get(emailResult.Id);
            // Check if any field is updated and Contact_Bounce__c is true
            if((oldRecord.Contact_Bounce__c == emailResult.Contact_Bounce__c) //&&!system.isBatch() 
                && !emailResult.equals(oldRecord) && emailResult.Contact_Bounce__c == true){
                emailResult.Contact_Bounce__c = false; // Set Contact_Bounce__c to false
            }
        }
        
    }
}