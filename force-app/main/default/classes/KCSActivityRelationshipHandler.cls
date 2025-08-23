public class KCSActivityRelationshipHandler {
    
    public class RelatedRecordsWrapper {
        @AuraEnabled
        public List<Account> relatedAccounts { get; set; }
        @AuraEnabled
        public List<Opportunity> relatedOpportunities { get; set; }
        @AuraEnabled
        public List<Contact> externalContacts { get; set; }
        @AuraEnabled
        public List<Contact> internalContacts { get; set; }
        @AuraEnabled
        public List<KCS_Fund_Product__c> relatedFundProducts { get; set; }
        
        public RelatedRecordsWrapper() {
            relatedAccounts = new List<Account>();
            relatedOpportunities = new List<Opportunity>();
            externalContacts = new List<Contact>();
            internalContacts = new List<Contact>();
            relatedFundProducts = new List<KCS_Fund_Product__c>();
        }
    }
    @AuraEnabled(cacheable=true)
    public static RelatedRecordsWrapper queryTaskRelationships(Id recordId) {
        RelatedRecordsWrapper wrapper = new RelatedRecordsWrapper();
        
        try
        {
            //Changing task to event every where
            // Query tasks related to the recordId via custom lookup field
            List<Event> relatedEvents = [SELECT Id,AccountId, WhatId, WhoId, What.Type FROM Event WHERE Activity_Extension__c = :recordId];
            
            Set<Id> accountIds = new Set<Id>();
            Set<Id> opportunityIds = new Set<Id>();
            Set<Id> contactIds = new Set<Id>();
            Set<Id> fundProductIds = new Set<Id>();
            
            // Segregate the results
            for (Event t : relatedEvents) {
                if (t.WhatId != null) {
                    if (String.valueOf(t.WhatId).startsWith('001')) {
                        accountIds.add(t.WhatId);
                    } else if (String.valueOf(t.WhatId).startsWith('006')) {
                        opportunityIds.add(t.WhatId);
                     }else if(t.What.Type == 'KCS_Fund_Product__c' ){
                        System.debug('FUnd Product----------');
                        fundProductIds.add(t.WhatId);
                    }
                }
                if (t.WhoId != null){
                    if (String.valueOf(t.WhoId).startsWith('003')) {
                        contactIds.add(t.WhoId);
                     }
                }
            }
            
            // Retrieve the respective record lists
            if (!accountIds.isEmpty()) {
                wrapper.relatedAccounts = [SELECT Id, Name FROM Account WHERE Id IN :accountIds];
            }
            if (!opportunityIds.isEmpty()) {
                wrapper.relatedOpportunities = [SELECT Id, Name FROM Opportunity WHERE Id IN :opportunityIds];
            }
            if (!contactIds.isEmpty()) {
                for(Contact Con: [Select Id,Name, RecordType.Name From Contact Where Id In : contactIds]){
                    if(con.RecordType.Name == 'CPG Contact' || con.RecordType.Name == 'External Contact' || con.RecordType.Name == 'FA Contact'){
                        wrapper.externalContacts.add(con);
                    }else if(con.RecordType.Name == 'Internal Contact'){
                        wrapper.internalContacts.add(con);
                    }
                }
            }
            if (!fundProductIds.isEmpty()) {
                wrapper.relatedFundProducts = [SELECT Id, Name FROM KCS_Fund_Product__c WHERE Id IN :fundProductIds];
            }
        }catch (Exception e) {
          KCSExceptionHandler.logException(e,'KCSActivityRelationshipHandler','Apex Controller'); 
        }

        return wrapper;
    }
}