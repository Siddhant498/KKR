public class Capstone_Alumni_Attribute_Assignment {

    @InvocableMethod(label='Get Alumni Attributes' description='return a list of alumni attributes')
    public static List<ReturnVariables> getAttributes(List<InputVariables> inputVariables) {
        
        // Define output list to match the size of inputVariables
        List<ReturnVariables> returnvarslist = new List<ReturnVariables>();
        
        for (InputVariables inputVar : inputVariables) {
            List<Contact_Attribute__c> return_attributes = new List<Contact_Attribute__c>();
            
            // Get input variables
            List<Contact> alumni_contacts = inputVar.alumniContacts;
            Id triggering_contact_id = inputVar.triggering_contact_id;
            
            // Get Triggering Contact's Attributes
            List<Contact_Attribute__c> triggering_contact_attributes = [
                SELECT id, 
                       contact_attribute_type__c, 
                       contact__c,
                       contact_attribute_type__r.active__c,
                       contact_attribute_type__r.recordtype.developername,
                       active__c,
                       compositekey__c
                FROM contact_attribute__c
                WHERE contact__c = :triggering_contact_id 
                  AND contact_attribute_type__r.active__c = true 
                  AND active__c = true 
                  AND contact_attribute_type__r.recordtype.developername = 'Capstone'
            ];
            
            // Helper lists
            List<Contact_Attribute__c> attr_helper = new List<Contact_Attribute__c>();
            Set<String> unique_composite = new Set<String>();
            
            // Loop through each Alumni Contact
            for (Contact alum : alumni_contacts) {
                List<Contact_Attribute__c> alum_attributes = [
                    SELECT id,
                           name,
                           Contact_Attribute_Type__c,
                           contact__c,
                           active__c,
                           contact_attribute_type__r.active__c,
                           contact_attribute_type__r.recordtype.developername,
                           compositekey__c
                    FROM contact_attribute__c 
                    WHERE contact__c = :alum.id 
                      AND contact_attribute_type__r.active__c = true 
                      AND active__c = true 
                      AND contact_attribute_type__r.recordtype.developername = 'Capstone'
                ];
                
                for (Contact_Attribute__c attr : alum_attributes) {
                    attr_helper.add(new Contact_Attribute__c(
                        contact__c = triggering_contact_id,
                        compositekey__c = triggering_contact_id + '_' + attr.Contact_Attribute_Type__c,
                        contact_attribute_type__c = attr.Contact_Attribute_Type__c,
                        active__c = true
                    ));
                }
            }
            
            List<Contact_Attribute__c> filtered_attributes = new List<Contact_Attribute__c>();
            for (Contact_Attribute__c ca : attr_helper) {
                if (!unique_composite.contains(ca.compositekey__c)) {
                    unique_composite.add(ca.compositekey__c);
                    filtered_attributes.add(ca);
                }
            }
            
            Set<String> keysToRemoveSet = new Set<String>();
            for (Contact_Attribute__c cca : triggering_contact_attributes) {
                keysToRemoveSet.add(cca.compositekey__c);
            }
            
            for (Contact_Attribute__c record : filtered_attributes) {
                if (!keysToRemoveSet.contains(record.CompositeKey__c)) {
                    return_attributes.add(record);
                }    
            }
            
            // Add results to the return list for this input variable
            ReturnVariables returnvars = new ReturnVariables();
            returnvars.attributes2create = return_attributes;
            returnvarslist.add(returnvars);
        }
        
        return returnvarslist;
    }
    
    public class InputVariables {
        @InvocableVariable
        public List<Contact> alumniContacts;
        @InvocableVariable
        public Id triggering_contact_id;
    }
    
    public class ReturnVariables{
        @InvocableVariable
        public List<Contact_Attribute__c> attributes2create;
    }
}