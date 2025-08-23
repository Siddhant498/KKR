public with sharing class LPACHandler {
    private static final String STR_LPAC_PERMISSION_TYPE_MIGRATION_ID = '20051';

    public void populateLPACMembershipName(List<LPAC_Membership__c> lstNew) {
        for(LPAC_Membership__c objNew : lstNew) {
            objNew.Name = objNew.Name_Formula__c;
        }
    }

    public String getPermissionKey(String strLPACMembershipId, String strInvestmentId, String strAccountId, String strInvestorId, String strFundId, String strContactId) {
        return strLPACMembershipId + '|' + strInvestmentId + '|' + strAccountId + '|' + strInvestorId + '|' +  strFundId + '|' + strContactId;
    }

    public CT_PE__Permission__c buildPermission(String strLPACMembershipId, String strInvestmentId, String strAccountId, String strInvestorId, String strFundId, String strContactId, String strPermissionTypeId) {
        return new CT_PE__Permission__c(
                LPAC_Membership__c = strLPACMembershipId,
                CT_PE__Investment__c = strInvestmentId,
                CT_PE__Account__c = strAccountId,
                CT_PE__Account_Vehicle__c = strInvestorId,
                CT_PE_Fund_Vehicle__c = strFundId,
                CT_PE__Contact__c = strContactId,
                CT_PE__Permission_Type__c = strPermissionTypeId,
                CT_PE__Alert_Status__c = 'Active',
                CT_PE__Status__c = 'Active'
        );
    }

    public void updatePermissions(Set<Id> setLPACMembershipId) {
        CT_PE__Permission_Type__c objPermTypeLPAC = [SELECT Id FROM CT_PE__Permission_Type__c WHERE Migration_Id__c = :STR_LPAC_PERMISSION_TYPE_MIGRATION_ID LIMIT 1];

        // Get LPAC Investments
        Map<Id, List<LPAC_Investment__c>> mapMembershipInvestment = new Map<Id, List<LPAC_Investment__c>>();
        for(LPAC_Investment__c objLPACInvestment : [
                SELECT LPAC_Membership__c, Investment__c, Investment__r.CT_PE__Account__c,
                        Investment__r.CT_PE__Account_Vehicle__c, Investment__r.CT_PE__Fund_Vehicle__c
                FROM LPAC_Investment__c
                WHERE LPAC_Membership__c IN :setLPACMembershipId
        ]) {
            if(mapMembershipInvestment.get(objLPACInvestment.LPAC_Membership__c)==null) mapMembershipInvestment.put(objLPACInvestment.LPAC_Membership__c, new List<LPAC_Investment__c>());
            mapMembershipInvestment.get(objLPACInvestment.LPAC_Membership__c).add(objLPACInvestment);
        }

        // Get LPAC Membership Contacts
        Map<Id, Set<Id>> mapMembershipContactId = new Map<Id, Set<Id>>();
        for(LPAC_Membership__c objLPACMembership : [SELECT Id, Contact__c FROM LPAC_Membership__c WHERE Id IN :setLPACMembershipId]) {
            if(mapMembershipContactId.get(objLPACMembership.Id)==null) mapMembershipContactId.put(objLPACMembership.Id, new Set<Id>());
            mapMembershipContactId.get(objLPACMembership.Id).add(objLPACMembership.Contact__c);
        }
        for(Interested_Parties__c objInterestedParties : [
                SELECT LPAC_Membership__c, Contact__c
                FROM Interested_Parties__c
                WHERE LPAC_Membership__c IN :setLPACMembershipId
        ]) {
            mapMembershipContactId.get(objInterestedParties.LPAC_Membership__c).add(objInterestedParties.Contact__c);
        }

        // Query existing LPAC permissions
        Map<String, CT_PE__Permission__c> mapExistingPermission = new Map<String, CT_PE__Permission__c>();
        List<CT_PE__Permission__c> lstDuplicatePermission = new List<CT_PE__Permission__c>();
        for(CT_PE__Permission__c objPermission : [
                SELECT Id, LPAC_Membership__c, CT_PE__Investment__c, CT_PE__Account__c, CT_PE__Account_Vehicle__c,
                        CT_PE_Fund_Vehicle__c, CT_PE__Contact__c
                FROM CT_PE__Permission__c
                WHERE CT_PE__Permission_Type__c = :objPermTypeLPAC.Id
                AND LPAC_Membership__c IN :setLPACMembershipId
        ]) {
            String key = getPermissionKey(
                    objPermission.LPAC_Membership__c,
                    objPermission.CT_PE__Investment__c,
                    objPermission.CT_PE__Account__c,
                    objPermission.CT_PE__Account_Vehicle__c,
                    objPermission.CT_PE_Fund_Vehicle__c,
                    objPermission.CT_PE__Contact__c
            );
            if(mapExistingPermission.get(key)==null) {
                mapExistingPermission.put(key, objPermission);
            } else {
                lstDuplicatePermission.add(objPermission);
            }
        }
        if(!lstDuplicatePermission.isEmpty()) delete lstDuplicatePermission;


        // Build LPAC permissions for upsert
        Map<String, CT_PE__Permission__c> mapUpsertPermission = new Map<String, CT_PE__Permission__c>();
        for(Id idLPACMembership : mapMembershipContactId.keySet()) {
            for(Id idContact : mapMembershipContactId.get(idLPACMembership)) {
                if (mapMembershipInvestment.get(idLPACMembership) == null) continue;
                for (LPAC_Investment__c objLPACInvestment : mapMembershipInvestment.get(idLPACMembership)) {
                    String key = getPermissionKey(
                            idLPACMembership,
                            objLPACInvestment.Investment__c,
                            objLPACInvestment.Investment__r.CT_PE__Account__c,
                            objLPACInvestment.Investment__r.CT_PE__Account_Vehicle__c,
                            objLPACInvestment.Investment__r.CT_PE__Fund_Vehicle__c,
                            idContact
                    );
                    mapUpsertPermission.put(key, buildPermission(
                            idLPACMembership,
                            objLPACInvestment.Investment__c,
                            objLPACInvestment.Investment__r.CT_PE__Account__c,
                            objLPACInvestment.Investment__r.CT_PE__Account_Vehicle__c,
                            objLPACInvestment.Investment__r.CT_PE__Fund_Vehicle__c,
                            idContact,
                            objPermTypeLPAC.Id
                    ));
                    if (mapExistingPermission.get(key) != null) mapUpsertPermission.get(key).Id = mapExistingPermission.get(key).Id;
                }
            }
        }
        // Get permission to delete by excluding new upsert permissions from existing list
        for(String key : mapExistingPermission.keySet()) {
            if(mapUpsertPermission.containsKey(key)) mapExistingPermission.remove(key);
        }
        delete mapExistingPermission.values();
        database.upsert(mapUpsertPermission.values(), false);
        //upsert mapUpsertPermission.values();
    }

    public void deletePermission(Set<Id> setLPACMembershipId) {
        delete [SELECT Id FROM CT_PE__Permission__c WHERE LPAC_Membership__c IN :setLPACMembershipId];
    }

    public void syncPermission(List<SObject> lstNew, Map<Id, SObject> mapOld) {
        Set<Id> setLPACMembershipIdForSync = new Set<Id>();
        if(lstNew==null) {
            for(SObject objOld : mapOld.values()) {
                SObjectType objType = objOld.Id.getSobjectType();
                if(objType == LPAC_Membership__c.SObjectType) {
                    setLPACMembershipIdForSync.add(objOld.Id);
                } else if (objType == LPAC_Investment__c.SObjectType || objType == Interested_Parties__c.SObjectType) {
                    setLPACMembershipIdForSync.add(String.valueOf(objOld.get('LPAC_Membership__c')));
                }
            }
        } else {
            for(SObject objNew : lstNew) {
                SObject objOld = mapOld?.get(objNew.Id);
                SObjectType objType = objNew.Id.getSobjectType();
                if(objType == LPAC_Membership__c.SObjectType) {
                    if(objOld==null || ((LPAC_Membership__c)objNew).Contact__c!=((LPAC_Membership__c)objOld).Contact__c) {
                        setLPACMembershipIdForSync.add(objNew.Id);
                    }
                } else if(objType == LPAC_Investment__c.SObjectType) {
                    if(objOld==null || ((LPAC_Investment__c)objNew).Investment__c != ((LPAC_Investment__c)objOld).Investment__c) {
                        setLPACMembershipIdForSync.add( ((LPAC_Investment__c)objNew).LPAC_Membership__c );
                    }
                } else if(objType == Interested_Parties__c.SObjectType) {
                    if(objOld==null || ((Interested_Parties__c)objNew).Contact__c != ((Interested_Parties__c)objOld).Contact__c) {
                        setLPACMembershipIdForSync.add( ((Interested_Parties__c)objNew).LPAC_Membership__c );
                    }
                }
            }
        }
        if(!setLPACMembershipIdForSync.isEmpty()) updatePermissions(setLPACMembershipIdForSync);
    }
    
     //RIO CHANGES (FECS-8412) : This method populates the Interested_Parties field on Contact when Related Interested_Parties are inserted or deleted.
    public void populateInterestedPartyOnContact(List<Interested_Parties__c> newRecList, List<Interested_Parties__c> OldRecList){
        Set<Id> contactIdsToUpdate = new Set<Id>();
        Map<Id, List<String>> contactToInterestedPartiesMap = new Map<Id, List<String>>();
        
        if(newRecList != NULL || OldRecList != NULL){
            List<Interested_Parties__c> allInterestedPartiesRec = new List<Interested_Parties__c>();
            //After Insert : Collect the Contact IDs related to the Interested_Parties__c records
            if(newRecList != NULL){
                allInterestedPartiesRec.addAll(newRecList);
            }
            //After Delete : Collect the Contact IDs related to the Interested_Parties__c records
            if(OldRecList != NULL){
                allInterestedPartiesRec.addAll(OldRecList);
            }
            
            for(Interested_Parties__c ipRec : allInterestedPartiesRec){
                contactIdsToUpdate.add(ipRec.Contact__c);
                if(!contactToInterestedPartiesMap.containsKey(ipRec.Contact__c)) {
                    contactToInterestedPartiesMap.put(ipRec.Contact__c, new List<String>());
                }
                contactToInterestedPartiesMap.get(ipRec.Contact__c).add(ipRec.Name);
                
            }
            
       }
       
       //Append or remove the corresponding Name field from the Interested_Parties object to Interested_Parties field on the Contact record.
        if(!contactIdsToUpdate.isEmpty()){
            List<Contact> contactsToUpdate = [SELECT Id, Interested_Parties__c FROM Contact WHERE Id IN :contactIdsToUpdate];
            for(Contact conRec : contactsToUpdate){
                if(contactToInterestedPartiesMap.containsKey(conRec.Id)) {
                    List<String> interestedPartyNames = contactToInterestedPartiesMap.get(conRec.Id);
                    String existingInterestedParties = conRec.Interested_Parties__c;
                    if(newRecList != NULL){
                        if(!interestedPartyNames.isEmpty()){
                            if(String.isNotBlank(existingInterestedParties)){
                                existingInterestedParties += ';' + String.join(interestedPartyNames, ';');
                            } else{
                                existingInterestedParties = String.join(interestedPartyNames, ';');
                            }
                        }
                    } else if(OldRecList != NULL){
                        if(!interestedPartyNames.isEmpty() && String.isNotBlank(existingInterestedParties)) {
                            for(String name : interestedPartyNames){
                                existingInterestedParties = existingInterestedParties.replace(name, '');
                            }
                            existingInterestedParties = existingInterestedParties.replace(';;', ';').replaceFirst(';', '').trim();
                        }
                    }
                    conRec.Interested_Parties__c = existingInterestedParties;
                }
                
            }
            update contactsToUpdate;
            
        }
        
    }  
    
}