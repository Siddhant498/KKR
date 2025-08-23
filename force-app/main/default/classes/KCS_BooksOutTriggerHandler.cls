/**
 * @description Trigger on BooksOut object.
 * @author      Ness Digital Engineering
 * @CreatedDate July 24, 2025
 * @UserStory   PLUSS-4443 
 */
public with sharing class KCS_BooksOutTriggerHandler implements Queueable {
    
    private List<Books_Out__c> lstBooksOutNew;
    private Map<Id, Books_Out__c> mapOldBooksOut;
    private Map<Id, Books_Out__c> mapNewBookOut;

    public KCS_BooksOutTriggerHandler(list<Books_Out__c> lstBooksOutNew, Map<Id, Books_Out__c> mapOldBooksOut, Map<Id, Books_Out__c> mapNewBookOut){
        this.lstBooksOutNew = lstBooksOutNew;
        this.mapOldBooksOut = mapOldBooksOut;
        this.mapNewBookOut = mapNewBookOut;
    }
    
    /**
     * @description To update the pipeline on Books record 
     * @param QC 
     */
    public void execute(QueueableContext QC){
        
        set<Id> setBooksCompanyIds = new set<Id>();
        set<Id> setBooksAdvisorIds = new set<Id>();
        set<Id> setBooksProductIds = new set<Id>();
        Set<Id> setBookIdsForOpptyCrtEpisodic = new Set<Id>();
        Set<Id> setBookIdsForOpptyCrtDemocratized = new Set<Id>();
        Set<Id> setDemocratizedAdvisorId = new Set<Id>();
        Set<Id> setDemocratizedProductId = new Set<Id>();
        Set<Id> setDemocratizedCompanyId = new Set<Id>();
        Set<String> setOpportunityKeyIdentifier = new Set<String>();
        Set<String> setDemocratizedOpportunityKeyIdentifier = new Set<String>();
        Set<Id> setBookIdsForOpptyCrt = new Set<Id>();
        
        Map<String, List<Id>> mapCompanyAdvisorProductIdsTolstBooksIds = new Map<String, List<Id>>();
        Map<Id, Id> mapFundProductToFundAka = new Map<Id, Id>();
        Map<Id, Books_Out__c> mapBooksToUpdate = new Map<Id, Books_Out__c>();
        
        List<Opportunity> lstPipelines = new List<Opportunity>();
        List<Books_Out__c> lstBooksForOpportunityCreation = new List<Books_Out__c>();
        
        
        
        Id financialAdvisorRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('FA_Opportunity').getRecordTypeId();   

        for(Books_Out__c objBookOut : lstBooksOutNew ){
                
            if( ( objBookOut.Advisor__c != NULL && String.isNotBlank(objBookOut.Advisor__c) && objBookOut.Product__c != NULL && String.isNotBlank(objBookOut.Product__c) ) && ( ( mapOldBooksOut != NULL && objBookOut.Advisor__c != mapOldBooksOut.get(objBookOut.Id).Advisor__c && objBookOut.Product__c != mapOldBooksOut.get(objBookOut.Id).Product__c ) || ( mapOldBooksOut == NULL ) ) && ( objBookOut.Fund_Type__c == 'Democratized' || objBookOut.Fund_Type__c == 'Episodic') ){
                
                setBooksCompanyIds.add(objBookOut.Company__c);
                
                setBooksAdvisorIds.add(objBookOut.Advisor__c);
                    
                setBooksProductIds.add(objBookOut.Product__c);
                
                String keyIdentifier = ''+objBookOut.Company__c + objBookOut.Advisor__c + objBookOut.Product__c;
                
                if(!mapCompanyAdvisorProductIdsTolstBooksIds.containsKey(keyIdentifier)){
                    mapCompanyAdvisorProductIdsTolstBooksIds.put(keyIdentifier, new List<Id>() );
                }
                mapCompanyAdvisorProductIdsTolstBooksIds.get(keyIdentifier).add(objBookOut.Id);
            }
                
        }

        List<Fund_AKA__c> lstFundAKA = [SELECT Id, Fund_Product__c FROM Fund_AKA__c WHERE Fund_Product__c IN: setBooksProductIds ];
        System.debug('lstFundAKA: ' + lstFundAKA);
        
        for( Fund_AKA__c objFundAKA : lstFundAKA ){
            mapFundProductToFundAka.put( objFundAKA.Fund_Product__c, objFundAKA.Id );
        }
        
        List<Books_Out__c> booksOutCompany = [SELECT id,Company__r.Name,Company__c,Amount__c,No_of_Books__c, Advisor__r.AccountId, Net_Change_Amount__c FROM Books_Out__c WHERE (Company__r.Name = 'UBS Wealth Management' OR Company__r.Name = 'UBS Financial Services Inc.') AND Amount__c = null AND Id IN: lstBooksOutNew ];
        System.debug('booksOutCompany: ' + booksOutCompany); 
    	
        for(Books_Out__c objbook : booksOutCompany){
            Integer iNumberOfBooks = objbook.No_of_Books__c != NULL ? (Integer)objbook.No_of_Books__c : 0;
            mapBooksToUpdate.put(objbook.Id, new Books_Out__c(Id=objbook.Id, Amount__c=(iNumberOfBooks * 25000)));
        }

        List<Opportunity> lstPipeline = [ SELECT Id, Primary_Advisor__c, CT_PE__Fund__c, AccountId, Created_Date__c FROM Opportunity where Primary_Advisor__c =: setBooksAdvisorIds and CT_PE__Fund__c =: setBooksProductIds and RecordTypeId =: financialAdvisorRecordTypeId and IsClosed = FALSE AND AccountId =: setBooksCompanyIds ORDER BY LastModifiedDate DESC ];
        System.debug('lstPipeline: ' + lstPipeline); 
        
        System.debug('mapCompanyAdvisorProductIdsTolstBooksIds: ' + mapCompanyAdvisorProductIdsTolstBooksIds);
        
        if( !lstPipeline.isEmpty() ){
            for( Opportunity objOpportunity : lstPipeline ){
                String sKeyIdentifier = ''+objOpportunity.AccountId + objOpportunity.Primary_Advisor__c + objOpportunity.CT_PE__Fund__c;
                
                System.debug('sKeyIdentifier:: ' + sKeyIdentifier);
                
                if(setOpportunityKeyIdentifier.contains(sKeyIdentifier)){
                    continue;
                }
                setOpportunityKeyIdentifier.add(sKeyIdentifier);
                
                if( mapCompanyAdvisorProductIdsTolstBooksIds.containsKey(sKeyIdentifier) ){
                    for( Id objBooksId : mapCompanyAdvisorProductIdsTolstBooksIds.get(sKeyIdentifier) ){
                        
                        if( objOpportunity.Created_Date__c > mapNewBookOut.get(objBooksId).Date__c ){
                            System.debug('objOpportunity.Created_Date__c > mapNewBookOut.get(objBooksId).Date__c: ' + objOpportunity.Created_Date__c + '---' + mapNewBookOut.get(objBooksId).Date__c );
                            continue;
                        }
                        
                        if(mapNewBookOut.get(objBooksId).FA_Opportunity__c != NULL ){
                            System.debug('mapNewBookOut.get(objBooksId).FA_Opportunity__c');
                            continue;
                        }
                        if(mapBooksToUpdate.containsKey(objBooksId)){
                            Books_Out__c objBook = mapBooksToUpdate.get(objBooksId);
                            objBook.FA_Opportunity__c = objOpportunity.Id;
                            mapBooksToUpdate.put(objBooksId, objBook);
                            System.debug('objBook.FA_Opportunity__c = objOpportunity.Id 1');
                        }else{
                            mapBooksToUpdate.put( objBooksId, new Books_Out__c(Id =objBooksId, FA_Opportunity__c = objOpportunity.Id ) );
                            System.debug('objBook.FA_Opportunity__c = objOpportunity.Id 2');
                        }                
                    }
                }
                
            }
        }
        
        System.debug('setOpportunityKeyIdentifier: ' + setOpportunityKeyIdentifier);
        
        for(String keyOfMapCompanyAdvisorProductIdsTolstBooksId : mapCompanyAdvisorProductIdsTolstBooksIds.keySet() ){
            if( !setOpportunityKeyIdentifier.contains(keyOfMapCompanyAdvisorProductIdsTolstBooksId) ){
                for( Id objBookId : mapCompanyAdvisorProductIdsTolstBooksIds.get(keyOfMapCompanyAdvisorProductIdsTolstBooksId) ){
                    if( mapNewBookOut.get(objBookId).Net_Change__c > 0 && mapNewBookOut.get(objBookId).Fund_Type__c == 'Episodic' ){
                        System.debug('mapNewBookOut.get(objBookId).Net_Change__c > 0 && mapNewBookOut.get(objBookId).Fund_Type__c == Episodic');
                        setBookIdsForOpptyCrtEpisodic.add(objBookId);
                    }else if( mapNewBookOut.get(objBookId).Fund_Type__c == 'Democratized' ){
                        setDemocratizedAdvisorId.add(mapNewBookOut.get(objBookId).Advisor__c);
                        setDemocratizedProductId.add(mapNewBookOut.get(objBookId).Product__c);
                        setDemocratizedCompanyId.add(mapNewBookOut.get(objBookId).Company__c);
                        System.debug('mapNewBookOut.get(objBookId).Fund_Type__c == Democratized');
                    }
                }
            }
        }
        
        List<Opportunity> lstDemocratizedPipeline = [ SELECT Id, Primary_Advisor__c, CT_PE__Fund__c, AccountId, Created_Date__c FROM Opportunity where Primary_Advisor__c =: setDemocratizedAdvisorId and CT_PE__Fund__c =: setDemocratizedProductId and RecordTypeId =: financialAdvisorRecordTypeId AND AccountId =: setDemocratizedCompanyId ORDER BY LastModifiedDate DESC ];
        
        if( !lstDemocratizedPipeline.isEmpty() ){
            for( Opportunity objOpportunity : lstDemocratizedPipeline ){
                String sKeyIdentifier = ''+objOpportunity.AccountId + objOpportunity.Primary_Advisor__c + objOpportunity.CT_PE__Fund__c;
                if(!setOpportunityKeyIdentifier.contains(sKeyIdentifier)){
                    setDemocratizedOpportunityKeyIdentifier.add(sKeyIdentifier);
                }
            }
            System.debug('setDemocratizedOpportunityKeyIdentifier: ' + setDemocratizedOpportunityKeyIdentifier);
        }
        
        for(String keyOfMapCompanyAdvisorProductIdsTolstBooksId : mapCompanyAdvisorProductIdsTolstBooksIds.keySet() ){
            if( !setDemocratizedOpportunityKeyIdentifier.contains(keyOfMapCompanyAdvisorProductIdsTolstBooksId) && !setOpportunityKeyIdentifier.contains(keyOfMapCompanyAdvisorProductIdsTolstBooksId) ){
                for( Id objBookId : mapCompanyAdvisorProductIdsTolstBooksIds.get(keyOfMapCompanyAdvisorProductIdsTolstBooksId) ){
                    if( mapNewBookOut.get(objBookId).Net_Change__c != NULL && mapNewBookOut.get(objBookId).Net_Change__c > 0 && mapNewBookOut.get(objBookId).Fund_Type__c == 'Democratized' ){
                        setBookIdsForOpptyCrtDemocratized.add(objBookId);
                    }
                }
            }
        }
        
        System.debug('setBookIdsForOpptyCrtDemocratized: ' + setBookIdsForOpptyCrtDemocratized);
        
        setBookIdsForOpptyCrt.addAll(setBookIdsForOpptyCrtEpisodic);
        setBookIdsForOpptyCrt.addAll(setBookIdsForOpptyCrtDemocratized);
        
        if(!setBookIdsForOpptyCrt.isEmpty()){
            lstBooksForOpportunityCreation = [ SELECT Id, Advisor__r.AccountId, Product__r.Name, Advisor__r.Account.Name, Advisor__r.FirstName, Advisor__r.LastName FROM Books_Out__c WHERE Id IN: setBookIdsForOpptyCrt ];
        }    
        
        System.debug('lstBooksForOpportunityCreation: ' + lstBooksForOpportunityCreation);
        
        Date dateToday = Date.today();
        String sDateToday = dateToday.year() + '-' + dateToday.month() + '-' + dateToday.day();
        for( Books_Out__c objBook : lstBooksForOpportunityCreation ){
            
            //String sCompositeId = mapNewBookOut.get(objBook.Id).Advisor__c + '|'+ objBook.Advisor__r.AccountId + '|' + mapNewBookOut.get(objBook.Id).Product__c + '|' + sDateToday;

            //System.debug('sCompositeId: ' + sCompositeId);
            
            String sOpportunityName = objBook.Product__r.Name + ' - ' + ( objBook.Advisor__r.AccountId != NULL ? objBook.Advisor__r.Account.Name : '' ) + ' - ' + objBook.Advisor__r.FirstName + ' ' + objBook.Advisor__r.LastName;
            
            sOpportunityName = sOpportunityName.length() < 120 ? sOpportunityName : sOpportunityName.substring(0, 120);
    
            Opportunity objOpportunity = new Opportunity(
            	AccountId = objBook.Advisor__r.AccountId,
                Amount = mapNewBookOut.get(objBook.Id).Net_Change_Amount__c,
                Books_As_of_Date__c = mapNewBookOut.get(objBook.Id).Date__c,
                CT_PE__Fund__c = mapNewBookOut.get(objBook.Id).Product__c,
                CloseDate = Date.today().addDays(365),
                Creator_System_User__c = 'System',
                Fund_AKA__c = mapFundProductToFundAka.get(mapNewBookOut.get(objBook.Id).Product__c),
                Name = sOpportunityName,
                Primary_Advisor__c = mapNewBookOut.get(objBook.Id).Advisor__c,
                RecordTypeId = financialAdvisorRecordTypeId,
                StageName = 'Qualified Interest/Books Out (40%)',
                Type = 'New'
                //Composite_Id__c = sCompositeId
            );
            
            lstPipelines.add(objOpportunity);
            
        }
        
        if(!lstPipelines.isEmpty()){
            INSERT lstPipelines;
        }
        
        System.debug('lstPipelines: ' + lstPipelines);
        
        for(Integer i=0; i<lstBooksForOpportunityCreation.size();i++ ){
            
            Books_Out__c objBook = new Books_Out__c();
            if(mapBooksToUpdate.containsKey(lstBooksForOpportunityCreation[i].Id)){
                objBook = mapBooksToUpdate.get(lstBooksForOpportunityCreation[i].Id);
            }else{
                objBook = new Books_Out__c(Id = lstBooksForOpportunityCreation[i].Id );
            }
            objBook.FA_Opportunity__c = lstPipelines[i].Id;
            mapBooksToUpdate.put(objBook.Id, objBook);
            
        }
        
        System.debug('mapBooksToUpdate: ' + mapBooksToUpdate);
        
        if(!mapBooksToUpdate.values().isEmpty()){
            update mapBooksToUpdate.values();
        }
    }
}