public with sharing class Batch_NGTCustomIterable implements Iterable<Object> {
    DateTime LAST_N_HOUR = DateTime.now().addHours(-4);
    public Batch_NGTCustomIterable() {}
    public Batch_NGTCustomIterable(Integer hours) {
        if (hours != null) {
            LAST_N_HOUR = DateTime.now().addHours(hours);
        }
    }

    public Iterator<Object> iterator() {
        //DateTime currentTime = DateTime.now();
        //DateTime LAST_N_HOUR = currentTime.addHours(-4);
        String recordTypeName = 'Company';
        List<Object> extAccounts = ExternalObjectQuery.records([SELECT Id,ExternalId,Polaris_Company__c,CT_PE_Website_Domain_Match_Name_c__c,Name__c,BillingCountry__c FROM Account__x WHERE (CreatedDate__c>=:LAST_N_HOUR OR LastModifiedDate__c>=:LAST_N_HOUR) AND RT_Name__c=:recordTypeName AND Polaris_Company__c=null]);
        
        return new Batch_NGTCustomIterator(extAccounts);
    }
}