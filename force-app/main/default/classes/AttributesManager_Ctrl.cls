/********************************************************************************
 * @author          : Duy Tran (duy.tran@investorflow.com)
 * @createdDate     : 05-11-2022
 * @lastModified     : 03-10-2023 (anand.vijayakumar@investorflow.com)
 * @testClass       : TEST_AttributesManager_Ctrl
 * @description     : controller for the Aura component attributesManager
 ********************************************************************************/

public with sharing class AttributesManager_Ctrl {
    private static final String USER_DEFINED_LABEL = 'User Defined Campaign';
    private static final String USER_DEFINED_RECORDTYPE = 'User Defined';
    private static Map<String,String> response;

    @AuraEnabled
    public static Map<String,String> getAttributes_Contact(Map<String,String> params) {
/*  Editable Logic
                Type = 'Fund - Investor'
        1. SELECT AccountId FROM Contact WHERE Id = :params.get('recordId')
           SELECT CT_PE__Account__c, CT_PE__Related_Account__c FROM CT_PE__Relationship__c
                WHERE CT_PE__Account__c = :record.AccountId OR CT_PE__Related_Account__c = :record.AccountId
        2. SELECT CT_PE__Fund_Vehicle__c FROM CT_PE__Finaccount__c WHERE CT_PE__Account__c IN (<1>)
        3. SELECT Contact_Attribute_Type__c FROM Fund_Attribute__c WHERE Fund__c IN (<2>)
        4. SELECT Contact_Attribute_Type__c FROM Company_Attribute__c WHERE Company__c = :record.AccountId

                Type = 'Fund - Prospect'
*/
        response = new Map<String,String>();
		//03-June-2024: Commented KCS_Contact_Country__c and added Country__c as per KS1-1292
        if (String.isNotBlank(params.get('recordId'))) {
            Contact record = [
                SELECT
                        Id,
                        Name,
                        AccountId,
                        Account.Name,
                        Email,
                        Portal_Email__c,
                        Account.HQ_Country__c,
                        Contact_Id__c,
                		Country__c,
                        MailingCountry
                		//KCS_Contact_Country__c
                FROM Contact
                WHERE Id = :params.get('recordId')
            ];
            response.put('contactJSON', JSON.serialize(record));
        //**************************New Changes Ks1-604*************************
			//Id accId = record.AccountId;
			List<Attribute_Group__c> parentArrGrpLis = [SELECT Id 
				FROM Attribute_Group__c 
				WHERE Parent__r.Name = 'KKR Annual Meeting LP Invitees']; // KS1-4344 : Replace KKR Meeting Correspondence to KKR Annual Meeting LP Invitees
            Map<String,Boolean> conAttrTypeMap = new Map<String,Boolean>();
            for(Contact_Attribute_Type__c conAttTyp : [SELECT Id
            FROM Contact_Attribute_Type__c 
            WHERE Attribute_Group__c IN : parentArrGrpLis]){
                conAttrTypeMap.put(String.valueOf(conAttTyp.Id), true);
            }
            
			Map<String,Boolean> fundContactAttrTypes = new Map<String,Boolean>();
            for (AggregateResult ar : [
                SELECT Contact_Attribute_Type__c
                FROM Fund_Attribute__c
                WHERE Active__c = TRUE
                AND KCS_Product__c IN (
                        SELECT KCS_Product__c
                        FROM Sales__c 
                        WHERE Company_CKA__c =: record.AccountId
                )AND Contact_Attribute_Type__r.Attribute_Group__c IN : parentArrGrpLis AND Contact_Attribute_Type__r.Usage__c = 'Fund - Investor'
                GROUP BY Contact_Attribute_Type__c
            ]) {
                fundContactAttrTypes.put(String.valueOf(ar.get('Contact_Attribute_Type__c')), true);
            }
            Map<String,Boolean> fundProspectContactAttrTypes = new Map<String,Boolean>();
            for(Contact_Attribute_Type__c prosConAttr : [Select Id, KCS_Prospect__c From Contact_Attribute_Type__c
            Where Id In : fundContactAttrTypes.keySet() AND KCS_Prospect__c != null]){
                fundProspectContactAttrTypes.put(String.valueOf(prosConAttr.KCS_Prospect__c), true);
            
            }
            //response.put('fundProspectContactAttrTypesJSon', JSON.serialize(fundProspectContactAttrTypes));
			response.put('fundContactAttrTypesJSON', JSON.serialize(fundContactAttrTypes));
            //response.put('conAttrTypeMap', JSON.serialize(conAttrTypeMap));
		//******************************New Changes End here**********************
            Set<Id> accIds = new Set<Id>();
            accIds.add(record.AccountId);
            for (CT_PE__Relationship__c rel : [
                SELECT
                        CT_PE__Account__c,
                        CT_PE__Related_Account__c
                FROM CT_PE__Relationship__c
                WHERE CT_PE__Account__c = :record.AccountId
                OR CT_PE__Related_Account__c = :record.AccountId
            ]) {
                accIds.add(rel.CT_PE__Account__c);
                accIds.add(rel.CT_PE__Related_Account__c);
            }

            Map<String,Boolean> fundInvestorAttributes = new Map<String,Boolean>();
            for (AggregateResult ar : [
                SELECT
                        Contact_Attribute_Type__c
                FROM Fund_Attribute__c
                WHERE Contact_Attribute_Type__r.Usage__c = 'Fund - Investor'
                AND Active__c = TRUE
                AND Fund__c IN (
                        SELECT CT_PE__Fund_Vehicle__c
                        FROM CT_PE__Finaccount__c
                        WHERE CT_PE__Account__c IN :accIds
                )
                GROUP BY Contact_Attribute_Type__c
            ]) {
                fundInvestorAttributes.put(String.valueOf(ar.get('Contact_Attribute_Type__c')), true);
            }

            Map<String,Boolean> fundProspectAttributes = new Map<String,Boolean>();
            for (AggregateResult ar : [
                SELECT
                        Contact_Attribute_Type__c
                FROM Fund_Attribute__c
                WHERE Contact_Attribute_Type__r.Usage__c = 'Fund - Prospect'
                AND Active__c = TRUE
                AND Fund__c IN (
                        SELECT
                                CT_PE__Fund_Vehicle__c
                        FROM CT_PE__Finaccount__c
                        WHERE CT_PE__Account__c NOT IN :accIds
                )
                GROUP BY Contact_Attribute_Type__c
            ]) {
                fundProspectAttributes.put(String.valueOf(ar.get('Contact_Attribute_Type__c')), true);
            }

            for (Company_Attribute__c ca : [
                SELECT
                        Contact_Attribute_Type__c,
                        Contact_Attribute_Type__r.Usage__c
                FROM Company_Attribute__c
                WHERE Company__c = :record.AccountId
                AND Active__c = TRUE
            ]) {
                if (ca.Contact_Attribute_Type__r.Usage__c == 'Fund - Investor') {
                    fundInvestorAttributes.put(String.valueOf(ca.Contact_Attribute_Type__c), true);
                }
                if (ca.Contact_Attribute_Type__r.Usage__c == 'Fund - Prospect') {
                    fundProspectAttributes.remove(String.valueOf(ca.Contact_Attribute_Type__c));
                }
            }
            response.put('fundInvestorAttributesJSON', JSON.serialize(fundInvestorAttributes));
            response.put('fundProspectAttributesJSON', JSON.serialize(fundProspectAttributes));

            Map<Id,Contact_Attribute__c> existingConAttrMap = new Map<Id,Contact_Attribute__c>();
            Map<Id,Contact_Attribute__c> existingActiveConAttrMap = new Map<Id,Contact_Attribute__c>();
            Set<Id> kcsProductSet = new Set<Id>();
            for (Contact_Attribute__c ca : [
                SELECT
                        Id,
                        Contact_Attribute_Type__c,
                        Active__c, Override__c,
                        Contact_Attribute_Type__r.Name,
                        Contact_Attribute_Type__r.Unsubscribed_Contact_Attribute_Type__c,
                        Contact_Attribute_Type__r.Unsubscribed_Contact_Attribute_Type__r.Active__c,
                        Contact_Attribute_Type__r.KCS_Prospect__c
                FROM Contact_Attribute__c
                WHERE Contact__c = :record.Id
                AND Contact_Attribute_Type__c <> NULL
            ]) {
                existingConAttrMap.put(ca.Contact_Attribute_Type__c, ca);
                // If the record is active, add it to the active map and the KCS products set
                if (ca.Active__c) {
                    existingActiveConAttrMap.put(ca.Contact_Attribute_Type__c, ca);
                    if (ca.Contact_Attribute_Type__r.KCS_Prospect__c != null) {
                        kcsProductSet.add(ca.Contact_Attribute_Type__r.KCS_Prospect__c);
                    }
                }
                /*if(ca.Contact_Attribute_Type__r.KCS_Prospect__c != null){
                    kcsProductSet.add(ca.Contact_Attribute_Type__r.KCS_Prospect__c);
                }*/ //add this part in existingActiveConAttrMap loop.
            }

            for (String kcsProductId : kcsProductSet) {
                // Check if the ID is present in the existingConAttrMap
                if (existingActiveConAttrMap.containsKey(kcsProductId)) {
                // Remove the entry from existingConAttrMap
                existingActiveConAttrMap.remove(kcsProductId);
                }
                if(!fundProspectContactAttrTypes.containsKey(kcsProductId)){
                    fundProspectContactAttrTypes.put(kcsProductId, true);
                }
                if(!conAttrTypeMap.containsKey(kcsProductId)){
                    conAttrTypeMap.put(kcsProductId, true);
                }
            }
            response.put('fundProspectContactAttrTypesJSon', JSON.serialize(fundProspectContactAttrTypes));
            response.put('conAttrTypeMap', JSON.serialize(conAttrTypeMap));
            response.put('existingConAttrMapJSON', JSON.serialize(existingConAttrMap));
            response.put('existingActiveConAttrMapJSON', JSON.serialize(existingActiveConAttrMap));
        }

        Id userDefinedRT = Schema.SObjectType.Contact_Attribute_Type__c.getRecordTypeInfosByName().get(USER_DEFINED_RECORDTYPE).getRecordTypeId();
        List<Contact_Attribute_Type__c> attrList = [
            SELECT
                    Id,
                    Name,
                    Description__c,
                    Usage__c, Active__c,
                    Attribute_Group__c,
                    Attribute_Group__r.Name,
                    Attribute_Group__r.Parent__c,
                    Attribute_Group__r.Parent__r.Name,
                    Attribute_Id__c,
                    Unsubscribed_Contact_Attribute_Type__c,
                    Unsubscribed_Contact_Attribute_Type__r.Active__c
            FROM Contact_Attribute_Type__c
            WHERE Attribute_Group__c <> NULL
            AND Active__c = TRUE
            AND RecordTypeId != :userDefinedRT
            ORDER BY Sort_Order__c ASC NULLS LAST, Name ASC
        ]; // KS1-4343 : Added Attriute_Group__c fields to the query.
        for (Contact_Attribute_Type__c udCat : [
            SELECT
                    Id,
                    Name,
                    Description__c,
                    Usage__c,
                    Active__c,
                    Attribute_Group__c,
                    Attribute_Group__r.Name,
                    Attribute_Group__r.Parent__c,
                    Attribute_Group__r.Parent__r.Name,
                    Attribute_Id__c,
                    Unsubscribed_Contact_Attribute_Type__c,
                    Unsubscribed_Contact_Attribute_Type__r.Active__c
            FROM Contact_Attribute_Type__c
            WHERE Attribute_Group__c <> NULL
                AND Active__c = TRUE
                AND RecordTypeId = :userDefinedRT
            ORDER BY Sort_Order__c ASC NULLS LAST, Name ASC
        ]) { // KS1-4343 : Added Attriute_Group__c fields to the query.
            attrList.add(udCat);
        }
        response.put('attrListJSON', JSON.serialize(attrList));

        Set<Id> attrGroupIdSet = new Set<Id>();
        for (Contact_Attribute_Type__c attr : attrList) {
            attrGroupIdSet.add(attr.Attribute_Group__c);
        }
        attrGroupIdSet.remove(null);
        response.put('attrGroupIdsJSON', JSON.serialize(attrGroupIdSet));

        return response;
    }

    @AuraEnabled
    public static Map<String,String> getAttributeGroups(Map<String,String> params) {
        response = new Map<String,String>();
        Boolean hasIcon = false;
        //List<Id> orderedGroups = new List<Id>();
        Set<Id> recordIds = (Set<Id>)JSON.deserialize(params.get('recordIdsJSON'), Set<Id>.class);
        Map<Id,Attribute_Group__c> attrGroupMap = new Map<Id,Attribute_Group__c>();
        for (Attribute_Group__c ag : [
            SELECT
                    Id,
                    Name,
                    Description__c,
                    Parent__c,
                    Sort_Order__c,
                    Icon__c,
                    Parent__r.Name
            FROM Attribute_Group__c
            WHERE Id IN :recordIds
            AND Name != :USER_DEFINED_LABEL
        ]) { // KS1-4343 : Added Parent__r.Name field to the query.
            attrGroupMap.put(ag.Id, ag);
            if (String.isNotBlank(ag.Icon__c)) {
                hasIcon = true;
            }
        }

        recordIds = new Set<Id>();
        for (Attribute_Group__c ag : attrGroupMap.values()) {
            recordIds.add(ag.Parent__c);
        }
        recordIds.remove(null);
        while (!recordIds.isEmpty()) {
            Set<Id> tempIds = new Set<Id>();
            for (Attribute_Group__c ag : [
                SELECT
                        Id,
                        Name,
                        Description__c,
                        Parent__c,
                        Sort_Order__c,
                        Icon__c,
                        Parent__r.Name
                FROM Attribute_Group__c
                WHERE Id IN :recordIds
            ]) { // KS1-4343 : Added Parent__r.Name field to the query.
                attrGroupMap.put(ag.Id, ag);
                tempIds.add(ag.Parent__c);
                if (String.isNotBlank(ag.Icon__c)) {
                    hasIcon = true;
                }
            }
            tempIds.remove(null);
            recordIds = tempIds;
        }

        // Get fully sorted list
        List<Id> orderedGroups = new List<Id>();
        for (Attribute_Group__c ag : [
            SELECT Id FROM Attribute_Group__c WHERE Id IN :attrGroupMap.keySet()
            ORDER BY Sort_Order__c ASC NULLS LAST, Name ASC
        ]) {
            orderedGroups.add(ag.Id);
        }

        List<Attribute_Group__c> userDefinedList = [
            SELECT
                    Id,
                    Name,
                    Description__c,
                    Parent__c,
                    Sort_Order__c,
                    Icon__c
            FROM Attribute_Group__c
            WHERE Name = :USER_DEFINED_LABEL
        ];
        if (userDefinedList != null && !userDefinedList.isEmpty()) {
            Attribute_Group__c ag = userDefinedList[0];
            attrGroupMap.put(ag.Id, ag);
            orderedGroups.add(ag.Id); //Always add User Defined to the end
            if (String.isNotBlank(ag.Icon__c)) {
                hasIcon = true;
            }
        }

        if (hasIcon) {
            for (Attribute_Group__c ag : attrGroupMap.values()) {
                if (String.isBlank(ag.Icon__c)) {
                    ag.Icon__c = 'standard:shipment';
                }
            }
        }

        response.put('orderedGroupsJSON', JSON.serialize(orderedGroups));
        response.put('attrGroupMapJSON', JSON.serialize(attrGroupMap));

        List<PermissionSetAssignment> overridePSAList = [
            SELECT
                    Id,
                    PermissionSetId,
                    PermissionSet.Name,
                    PermissionSet.ProfileId,
                    PermissionSet.Profile.Name,
                    AssigneeId, Assignee.Name
            FROM PermissionSetAssignment
            WHERE (PermissionSet.Label = 'CPGC Admin' OR PermissionSet.Name = 'CPGC_Admin')
            AND  (AssigneeId = :UserInfo.getUserId() OR PermissionSet.ProfileId = :UserInfo.getProfileId())
        ];
        if (overridePSAList != null && !overridePSAList.isEmpty()) {
            response.put('hasOverrideAccess', 'true');
        }

        return response;
    }

    @AuraEnabled
    public static Map<String,String> saveContactAttributes(Map<String,String> params) {
        response = new Map<String,String>();

        Map<String,String> newIdMap = new Map<String,String>();
        List<Contact_Attribute__c> caList1 = (List<Contact_Attribute__c>)JSON.deserialize(params.get('caList1JSON'),List<Contact_Attribute__c>.class);
        List<Contact_Attribute__c> caList2 = (List<Contact_Attribute__c>)JSON.deserialize(params.get('caList2JSON'),List<Contact_Attribute__c>.class);

        for (Contact_Attribute__c ca : caList1) {
            if (ca.Id == null) {
                newIdMap.put(ca.CompositeKey__c, 'Missing Id');
            }
        }
        for (Contact_Attribute__c ca : caList2) {
            if (ca.Id == null) {
                newIdMap.put(ca.CompositeKey__c, 'Missing Id');
            }
        }

        CT_UI.Common_Database.secureUpsert2(caList1);
        CT_UI.Common_Database.secureUpsert2(caList2);

        for (Contact_Attribute__c ca : caList1) {
            if (newIdMap.get(ca.CompositeKey__c) != null) {
                newIdMap.put(ca.CompositeKey__c, ca.Id);
            }
        }
        for (Contact_Attribute__c ca : caList2) {
            if (newIdMap.get(ca.CompositeKey__c) != null) {
                newIdMap.put(ca.CompositeKey__c, ca.Id);
            }
        }

        response.put('newIdMapJSON', JSON.serialize(newIdMap));

        return response;
    }

    @AuraEnabled
    public static Map<String,String> saveNewUserDefinedAttribute(Map<String,String> params) {
        response = new Map<String,String>();
        Id userDefinedRT = Schema.SObjectType.Contact_Attribute_Type__c.getRecordTypeInfosByName().get(USER_DEFINED_RECORDTYPE).getRecordTypeId();
        Contact_Attribute_Type__c record = new Contact_Attribute_Type__c(
            RecordTypeId = userDefinedRT,
            Name = params.get('attrName'),
            Description__c = params.get('attrDescription'),
            Attribute_Group__c = params.get('attrGroupId'),
            Active__c = true,
            Source__c = 'CPG'
        );
        CT_UI.Common_Database.secureInsert2(record);
        response.put('recordJSON', JSON.serialize(record));
        return response;
    }

    @AuraEnabled
    public static Map<String,String> updateUserDefinedAttribute(String recordId, Boolean isActive) {
        response = new Map<String,String>();
        Contact_Attribute_Type__c udCat = new Contact_Attribute_Type__c(Id = recordId, Active__c = isActive);
        CT_UI.Common_Database.secureUpdate2(udCat);
        return response;
    }

    //Mock logic for converting prospect to investor attributes
    public static void upgradeContactAttributes(List<CT_PE__Finaccount__c> newList) {
        if (newList == null || newList.isEmpty()) return;

        /*Set<Id> fundIds = new Set<Id>();
        Set<Id> companyIds = new Set<Id>();
        for (CT_PE__Finaccount__c inv : newList) {
            fundIds.add(inv.CT_PE__Fund_Vehicle__c);
            companyIds.add(inv.CT_PE__Account__c);
        }
        fundIds.remove(null);
        companyIds.remove(null);

        List<Contact_Attribute__c> prospectTaggedList = [
            SELECT Id, Contact_Attribute_Type__r.Parent_Attribute__c
            FROM Contact_Attribute__c WHERE Contact_Attribute_Type__r.Parent_Attribute__c <> NULL
                AND Contact_Attribute_Type__r.Source__c = 'Fund - Prospect' AND Contact__r.AccountId IN :companyIds
                AND Contact_Attribute_Type__c IN (SELECT Contact_Attribute_Type__c FROM Fund_Attribute__c WHERE Fund__c IN :fundIds)
            LIMIT 10000
        ];
        for (Contact_Attribute__c ca : prospectTaggedList) {
            ca.Contact_Attribute_Type__c = ca.Contact_Attribute_Type__r.Parent_Attribute__c;
        }

        CT_UI.Common_Database.secureUpdate2(prospectTaggedList);*/
    }
}