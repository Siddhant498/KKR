public class SalesHandler {

public static void upsertContactAttr(List<Sales__c> SalesLis){
    
    Integer counter = 0;
    Set<Id> salesAccIds = new Set<Id>();
    Set<Id> salesProductIds = new Set<Id>();
    // list to add new/updated Contact_Attribute__c
    List<Contact_Attribute__c> UpdateCAsList = new List<Contact_Attribute__c>();
    //Adding related company records of sales to a set
    for(Sales__c sale : SalesLis){
        if(sale.Company_CKA__c != null){
            salesAccIds.add(sale.Company_CKA__c);
            salesProductIds.add(sale.KCS_Product__c);
        }
    }
    system.debug('salesAccIds: '+salesAccIds);
    system.debug('salesProductIds: '+salesProductIds);
    //list of child Attribute groups of parent group 'KKR Meeting Correspondence'
    List<Attribute_Group__c> parentArrGrpLis = [SELECT Id 
                                                FROM Attribute_Group__c 
                                                WHERE Parent__r.Name = 'KKR Annual Meeting LP Invitees']; // KS1-4344 : Replace KKR Meeting Correspondence to KKR Annual Meeting LP Invitees
    
    
    Set<Id> fundContactAttrTypeIds = new Set<Id>();
    Set<Id> fundProspectIds = new Set<Id>();
    Map<Id, Contact_Attribute_Type__c> eligibleInvestWithProsMap = new Map<Id, Contact_Attribute_Type__c>();
    // Fectching All eligible investor contact attribute type records
    for(Fund_Attribute__c Fund: [SELECT Contact_Attribute_Type__c, Contact_Attribute_Type__r.KCS_Prospect__c, Contact_Attribute_Type__r.Attribute_Id__c
        FROM Fund_Attribute__c
        WHERE Active__c = TRUE
        AND Contact_Attribute_Type__r.KCS_Prospect__c != null AND KCS_Product__c IN : salesProductIds AND Contact_Attribute_Type__r.Attribute_Group__c IN : parentArrGrpLis AND Contact_Attribute_Type__r.Usage__c = 'Fund - Investor'
        ]){
        fundContactAttrTypeIds.add(Fund.Contact_Attribute_Type__c);
        fundProspectIds.add(Fund.Contact_Attribute_Type__r.KCS_Prospect__c);
        eligibleInvestWithProsMap.put(Fund.Contact_Attribute_Type__r.KCS_Prospect__c, Fund.Contact_Attribute_Type__r);
    }
    system.debug('fundContactAttrTypeIds: '+fundContactAttrTypeIds);
    system.debug('fundProspectIds: '+fundProspectIds);
    system.debug('eligibleInvestWithProsMap: '+eligibleInvestWithProsMap);
    Map<String, Contact_Attribute__c> existingAllConAttrMap = new Map<String, Contact_Attribute__c>();

    // Fetch existing Contact Attribute records for Contact Attri types of KKR meeting correspondence.
    for (Contact_Attribute__c ca : [
        SELECT Id, CompositeKey__c
        FROM Contact_Attribute__c
        WHERE Contact_Attribute_Type__c IN :fundContactAttrTypeIds AND Contact__c <> NULL AND Contact__r.AccountId In : salesAccIds
    ]) {
        existingAllConAttrMap.put(String.valueOf(ca.CompositeKey__c), ca);
    }
    System.debug('---- existingAllConAttrMap size ----' + existingAllConAttrMap);
    //looping through th active Contact attributes of prospects
    for (Contact_Attribute__c ca : [
        SELECT
        Id,
        Contact_Attribute_Type__c,
        Active__c, Override__c,CompositeKey__c,
        Contact_Attribute_Type__r.Name,
        Contact_Attribute_Type__r.Attribute_Id__c,
        Contact__c, Contact__r.Contact_Id__c
        FROM Contact_Attribute__c
        WHERE Active__c = true AND Contact_Attribute_Type__c  In : fundProspectIds 
        AND Contact__r.AccountId In : salesAccIds
        AND Contact_Attribute_Type__c <> NULL AND Contact__c <> NULL
    ]) {
        
        counter++;
        if(ca.Active__c == true){
            // Deactivate the existing attribute and add to the list for update
            ca.Active__c = false;
            UpdateCAsList.add(ca);
                            
            String CompositeKey = '';
            if(eligibleInvestWithProsMap.containsKey(ca.Contact_Attribute_Type__c)){
                // Retrieve Contact_Id__c (if present) or use the Contact record Id
                String contact_Id = (ca.Contact__r.Contact_Id__c != null) ? ca.Contact__r.Contact_Id__c : ca.Contact__r.Id;
               // String contactId = String.valueOf(contact_Id);
        
                // Retrieve Attribute_Id__c from the map (if present)
                Decimal attributeId = (eligibleInvestWithProsMap.get(ca.Contact_Attribute_Type__c).Attribute_Id__c != null) 
                                        ? eligibleInvestWithProsMap.get(ca.Contact_Attribute_Type__c).Attribute_Id__c 
                                        : null;
                String attribute_Id;
                if(attributeId == null){
                    attribute_Id = String.valueOf(eligibleInvestWithProsMap.get(ca.Contact_Attribute_Type__c).Id);
                }else{
                    attribute_Id = String.valueOf(attributeId);
                }
                CompositeKey = contact_Id + '_' + attribute_Id;
                system.debug('New compositeKey: '+CompositeKey);
            }
            if(existingAllConAttrMap.containsKey(CompositeKey)){
                Contact_Attribute__c existingCA = existingAllConAttrMap.get(CompositeKey);
                existingCA.Active__c = true;
                System.debug('---- existingCA ----' + existingCA);
                UpdateCAsList.add(existingCA);
            }
            else{
                Contact_Attribute__c conAttr = new Contact_Attribute__c();
                conAttr.Name = 'ConAttrKKR'+counter;
                conAttr.Contact__c = ca.Contact__c;
                conAttr.CompositeKey__c = CompositeKey;
                conAttr.Active__c = true;
                conAttr.Contact_Attribute_Type__c = eligibleInvestWithProsMap.get(ca.Contact_Attribute_Type__c).Id;
                UpdateCAsList.add(conAttr);
            }
            
        }
    }
    system.debug('UpdateCAsList: '+UpdateCAsList);
    if(UpdateCAsList.size() > 0){
        try{
            upsert UpdateCAsList;
        }catch (Exception ex) {
            KCSExceptionHandler.logException(ex, 'SalesHandler', 'Apex Controller');
            System.debug('Error performing upsert: ' + ex.getStackTraceString());
    }
    }    
}

}