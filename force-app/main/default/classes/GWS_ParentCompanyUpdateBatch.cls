/**
 * @description Batch class to update the child record's Parent Company field.
 * @author      Ravi Teja (Ness Digital Engineering)
 * @CreatedDate July 7, 2025
 * @UserStory   KS1-4300 
 */
public with sharing class GWS_ParentCompanyUpdateBatch implements Database.Batchable<sObject>, Schedulable, Database.Stateful {
    
    public String query;
    
    Set<String> setGlobalAccountIds = new Set<String>();
    Set<String> setGlobalContactIds = new Set<String>();
    Set<String> setGlobalTradeIds = new Set<String>();
    Set<String> setGlobalOpportunityIds = new Set<String>();
    Set<String> setGlobalBranchIds = new Set<String>();
    Set<String> setGlobalSalesIds = new Set<String>();
    //Set<String> setGlobalInteractionIds = new Set<String>();
    
    public String sAccountFieldApiName = 'ParentId';
    public String sContactCompanyFieldApiName = 'AccountId';
    public String sTradeCompanyFieldApiName = 'Company_Platform__c';
    public String sOpportunityCompanyFieldApiName = 'AccountId';
    public String sBranchCompanyFieldApiName = 'CT_PE__Account__c';
    public String sSalesCompanyFieldApiName = 'Company_CKA__c';
    //public String sInteractionCompanyFieldApiName = 'Primary_Company__c';
    
    public String sAccountObjectApiName = 'Account';
    public String sContactObjectApiName = 'Contact';
    public String sTradeObjectApiName = 'Trade__c';
    public String sOpportunityObjectApiName = 'Opportunity';
	public String sBranchObjectApiName = 'CT_PE__Office__c';
    public String sSalesObjectApiName = 'Sales__c';
    //public String sInteractionObjectApiName = 'CT_PE__Activity__c';
    
    public String sParentRecordTypeId = '';
    
    public GWS_ParentCompanyUpdateBatch(){
        List<RecordType> lstRecordType =[SELECT Id FROM RecordType WHERE SobjectType = 'Account' and DeveloperName = 'Parent_Company'];
        if(!lstRecordType.isEmpty()){
            sParentRecordTypeId = lstRecordType[0].Id;
        }
    }
   
    /**
     * @description START Method for batch 
     * @param BC 
     * @return  `Database.QueryLocator`
     */
    public Database.QueryLocator start(Database.BatchableContext BC){
        
        DateTime last24Hours = System.now().addHours(-24); // last 24 hours date time stamp

        query = 'SELECT Id, GWS_Object__c, GWS_Field__c, GWS_New_Value__c, GWS_Old_Value__c, GWS_Record_Id__c'
        +' FROM GWS_Audit__c WHERE CreatedDate >= :last24Hours'
        +' AND ( ( GWS_Field__c =: sAccountFieldApiName AND GWS_Object__c =: sAccountObjectApiName )' 
        +' OR ( GWS_Field__c =: sContactCompanyFieldApiName AND GWS_Object__c =: sContactObjectApiName )'
        +' OR ( GWS_Field__c =: sTradeCompanyFieldApiName AND GWS_Object__c =: sTradeObjectApiName )'
        +' OR ( GWS_Field__c =: sOpportunityCompanyFieldApiName AND GWS_Object__c =: sOpportunityObjectApiName )'
        +' OR ( GWS_Field__c =: sBranchCompanyFieldApiName AND GWS_Object__c =: sBranchObjectApiName )'
        +' OR ( GWS_Field__c =: sSalesCompanyFieldApiName AND GWS_Object__c =: sSalesObjectApiName )'
        //+' OR ( GWS_Field__c =: sInteractionCompanyFieldApiName AND GWS_Object__c =: sInteractionObjectApiName )'      
        + ' ) ORDER By CreatedDate DESC';
        
        return Database.getQueryLocator(query);
    }
    
    /**
     * @description     execute Method for batch
     * @param BC 
     * @param lstGwsAudit 
     */
    public void execute(Database.BatchableContext BC, List<GWS_Audit__c> lstGwsAudit){
        
        try{
            
            Set<String> setAccountIdsFromAccount = new Set<String>();
            
            Set<String> setAccountIds = new Set<String>();
            Set<String> setContactIds = new Set<String>();
            Set<String> setTradeIds = new Set<String>();
            Set<String> setOpportunityIds = new Set<String>();
            Set<String> setBranchIds = new Set<String>();
            Set<String> setSalesIds = new Set<String>();
            //Set<String> setInteractionIds = new Set<String>();
            
            List<Contact> lstContact = new List<Contact>();
            List<Trade__c> lstTrade = new List<Trade__c>();
            List<Opportunity> lstPipeline = new List<Opportunity>();
            List<CT_PE__Office__c> lstBranch = new List<CT_PE__Office__c>();
            List<Sales__c> lstSales = new List<Sales__c>();
            //List<CT_PE__Activity__c> lstInteraction = new List<CT_PE__Activity__c>();
            
            List<sObject> lstChildObjectToUpdate = new List<sObject>();
            
            String sContactQuery = '';
            String sTradeQuery = '';
            String sPipelineQuery = '';
            String sBranchQuery = '';
            String sSalesQuery = '';
            //String sInteractionQuery = '';
            
            for( GWS_Audit__c objGWSAudit : lstGwsAudit){
                
                if(objGWSAudit.GWS_Object__c == sAccountObjectApiName){
                    if(!setGlobalAccountIds.contains(objGWSAudit.GWS_Record_Id__c)){
                        setGlobalAccountIds.add(objGWSAudit.GWS_Record_Id__c);
                        setAccountIds.add(objGWSAudit.GWS_Record_Id__c);
                    }
                }
                
                if(objGWSAudit.GWS_Object__c == sContactObjectApiName){
                    if( objGWSAudit.GWS_New_Value__c != NULL && String.isNotBlank(objGWSAudit.GWS_New_Value__c) && !setGlobalAccountIds.contains(objGWSAudit.GWS_New_Value__c) && !setGlobalContactIds.contains(objGWSAudit.GWS_Record_Id__c) ){
                        setGlobalContactIds.add(objGWSAudit.GWS_Record_Id__c);
                        setContactIds.add(objGWSAudit.GWS_Record_Id__c);
                    }else if( objGWSAudit.GWS_Old_Value__c != NULL && String.isNotBlank(objGWSAudit.GWS_Old_Value__c) && !setGlobalAccountIds.contains(objGWSAudit.GWS_Old_Value__c) && !setGlobalContactIds.contains(objGWSAudit.GWS_Record_Id__c)  ){
                        setGlobalContactIds.add(objGWSAudit.GWS_Record_Id__c);
                        setContactIds.add(objGWSAudit.GWS_Record_Id__c);
                    }
                }
                
                if(objGWSAudit.GWS_Object__c == sTradeObjectApiName){
                    if( objGWSAudit.GWS_New_Value__c != NULL && String.isNotBlank(objGWSAudit.GWS_New_Value__c) && !setGlobalAccountIds.contains(objGWSAudit.GWS_New_Value__c) && !setGlobalTradeIds.contains(objGWSAudit.GWS_Record_Id__c) ){
                        setGlobalTradeIds.add(objGWSAudit.GWS_Record_Id__c);
                        setTradeIds.add(objGWSAudit.GWS_Record_Id__c);
                    }else if( objGWSAudit.GWS_Old_Value__c != NULL && String.isNotBlank(objGWSAudit.GWS_Old_Value__c) && !setGlobalAccountIds.contains(objGWSAudit.GWS_Old_Value__c) && !setGlobalTradeIds.contains(objGWSAudit.GWS_Record_Id__c)  ){
                        setGlobalTradeIds.add(objGWSAudit.GWS_Record_Id__c);
                        setTradeIds.add(objGWSAudit.GWS_Record_Id__c);
                    }
                }
                
                if(objGWSAudit.GWS_Object__c == sOpportunityObjectApiName){
                    if( !setGlobalAccountIds.contains(objGWSAudit.GWS_New_Value__c) && !setGlobalOpportunityIds.contains(objGWSAudit.GWS_Record_Id__c) ){
                        setGlobalOpportunityIds.add(objGWSAudit.GWS_Record_Id__c);
                        setOpportunityIds.add(objGWSAudit.GWS_Record_Id__c);
                    }else if( objGWSAudit.GWS_Old_Value__c != NULL && String.isNotBlank(objGWSAudit.GWS_Old_Value__c) && !setGlobalAccountIds.contains(objGWSAudit.GWS_Old_Value__c) && !setGlobalOpportunityIds.contains(objGWSAudit.GWS_Record_Id__c)  ){
                        setGlobalOpportunityIds.add(objGWSAudit.GWS_Record_Id__c);
                        setOpportunityIds.add(objGWSAudit.GWS_Record_Id__c);
                    }
                }
                
                if(objGWSAudit.GWS_Object__c == sBranchObjectApiName){
                    if( objGWSAudit.GWS_New_Value__c != NULL && String.isNotBlank(objGWSAudit.GWS_New_Value__c) && !setGlobalAccountIds.contains(objGWSAudit.GWS_New_Value__c) && !setGlobalBranchIds.contains(objGWSAudit.GWS_Record_Id__c) ){
                        setGlobalBranchIds.add(objGWSAudit.GWS_Record_Id__c);
                        setBranchIds.add(objGWSAudit.GWS_Record_Id__c);
                    }else if( objGWSAudit.GWS_Old_Value__c != NULL && String.isNotBlank(objGWSAudit.GWS_Old_Value__c) && !setGlobalAccountIds.contains(objGWSAudit.GWS_Old_Value__c) && !setGlobalBranchIds.contains(objGWSAudit.GWS_Record_Id__c)  ){
                        setGlobalBranchIds.add(objGWSAudit.GWS_Record_Id__c);
                        setBranchIds.add(objGWSAudit.GWS_Record_Id__c);
                    }
                }
                
                if(objGWSAudit.GWS_Object__c == sSalesObjectApiName){
                    if( !setGlobalAccountIds.contains(objGWSAudit.GWS_New_Value__c) && !setGlobalSalesIds.contains(objGWSAudit.GWS_Record_Id__c) ){
                        setGlobalSalesIds.add(objGWSAudit.GWS_Record_Id__c);
                        setSalesIds.add(objGWSAudit.GWS_Record_Id__c);
                    }else if( objGWSAudit.GWS_Old_Value__c != NULL && String.isNotBlank(objGWSAudit.GWS_Old_Value__c) && !setGlobalAccountIds.contains(objGWSAudit.GWS_Old_Value__c) && !setGlobalSalesIds.contains(objGWSAudit.GWS_Record_Id__c)  ){
                        setGlobalSalesIds.add(objGWSAudit.GWS_Record_Id__c);
                        setSalesIds.add(objGWSAudit.GWS_Record_Id__c);
                    }
                }
                
                /*
                if(objGWSAudit.GWS_Object__c == sInteractionObjectApiName){
                    if( objGWSAudit.GWS_New_Value__c != NULL && String.isNotBlank(objGWSAudit.GWS_New_Value__c) && !setGlobalAccountIds.contains(objGWSAudit.GWS_New_Value__c) && !setGlobalInteractionIds.contains(objGWSAudit.GWS_Record_Id__c) ){
                        setGlobalInteractionIds.add(objGWSAudit.GWS_Record_Id__c);
                        setInteractionIds.add(objGWSAudit.GWS_Record_Id__c);
                    }else if( objGWSAudit.GWS_Old_Value__c != NULL && String.isNotBlank(objGWSAudit.GWS_Old_Value__c) && !setGlobalAccountIds.contains(objGWSAudit.GWS_Old_Value__c) && !setGlobalInteractionIds.contains(objGWSAudit.GWS_Record_Id__c)  ){
                        setGlobalInteractionIds.add(objGWSAudit.GWS_Record_Id__c);
                        setInteractionIds.add(objGWSAudit.GWS_Record_Id__c);
                    }
                }
				*/

            }
            
            if( !setAccountIds.isEmpty() ){
                sContactQuery = 'SELECT Id, GWS_Parent_Company__c, AccountId, Account.ParentId FROM Contact WHERE ( Account.Parent.RecordTypeId =: sParentRecordTypeId OR Account.ParentId = NULL ) AND AccountId IN: setAccountIds';
                sTradeQuery = 'SELECT Id, Parent_Company__c, Company_Platform__c, Company_Platform__r.ParentId FROM Trade__c WHERE ( Company_Platform__r.Parent.RecordTypeId =: sParentRecordTypeId OR Company_Platform__r.ParentId = NULL ) AND Company_Platform__c IN: setAccountIds';
                sPipelineQuery = 'SELECT Id, AccountId, GWS_Parent_Company__c, Account.ParentId FROM Opportunity WHERE ( Account.Parent.RecordTypeId =: sParentRecordTypeId OR Account.ParentId = NULL ) AND AccountId IN: setAccountIds';
                sBranchQuery = 'SELECT Id, CT_PE__Account__c, GWS_Parent_Company__c, CT_PE__Account__r.ParentId FROM CT_PE__Office__c WHERE ( CT_PE__Account__r.Parent.RecordTypeId =: sParentRecordTypeId OR CT_PE__Account__r.ParentId = NULL ) AND CT_PE__Account__c IN: setAccountIds';
                sSalesQuery = 'SELECT Id, Company_CKA__c, Parent_Company__c, Company_CKA__r.ParentId FROM Sales__c WHERE ( Company_CKA__r.Parent.RecordTypeId =: sParentRecordTypeId OR Company_CKA__r.ParentId = NULL ) AND Company_CKA__c IN: setAccountIds';
                //sInteractionQuery = 'SELECT Id, Primary_Company__c, GWS_Parent_Company__c, Primary_Company__r.ParentId FROM CT_PE__Activity__c WHERE ( Primary_Company__r.Parent.RecordTypeId =: sParentRecordTypeId OR Primary_Company__r.ParentId = NULL ) AND Primary_Company__c IN: setAccountIds';
            }
            
            if(!setContactIds.isEmpty()){
                if(String.isNotBlank(sContactQuery)){
                    sContactQuery = 'SELECT Id, GWS_Parent_Company__c, AccountId, Account.ParentId FROM Contact WHERE ( Account.Parent.RecordTypeId =: sParentRecordTypeId OR Account.ParentId = NULL ) AND ( AccountId IN: setAccountIds OR Id IN: setContactIds) ';
                }else{
                    sContactQuery = 'SELECT Id, GWS_Parent_Company__c, AccountId, Account.ParentId FROM Contact WHERE ( Account.Parent.RecordTypeId =: sParentRecordTypeId OR Account.ParentId = NULL ) AND Id IN: setContactIds';
                }
            }
            
            if(!setTradeIds.isEmpty()){
                if(String.isNotBlank(sTradeQuery)){
                    sTradeQuery = 'SELECT Id, Parent_Company__c, Company_Platform__c, Company_Platform__r.ParentId FROM Trade__c WHERE ( Company_Platform__r.Parent.RecordTypeId =: sParentRecordTypeId OR Company_Platform__r.ParentId = NULL ) AND ( Company_Platform__c IN: setAccountIds OR Id IN: setTradeIds ) ';
                }else{
                    sTradeQuery = 'SELECT Id, Parent_Company__c, Company_Platform__c, Company_Platform__r.ParentId FROM Trade__c WHERE ( Company_Platform__r.Parent.RecordTypeId =: sParentRecordTypeId OR Company_Platform__r.ParentId = NULL ) AND Id IN: setTradeIds';
                }
            }
            
            if(!setOpportunityIds.isEmpty()){
                if(String.isNotBlank(sPipelineQuery)){
                    sPipelineQuery = 'SELECT Id, AccountId, GWS_Parent_Company__c, Account.ParentId FROM Opportunity WHERE ( Account.Parent.RecordTypeId =: sParentRecordTypeId OR Account.ParentId = NULL ) AND ( AccountId IN: setAccountIds OR Id IN: setOpportunityIds )';
                }else{
                    sPipelineQuery = 'SELECT Id, AccountId, GWS_Parent_Company__c, Account.ParentId FROM Opportunity WHERE ( Account.Parent.RecordTypeId =: sParentRecordTypeId OR Account.ParentId = NULL ) AND Id IN: setOpportunityIds';
                }
            }
            
            if(!setBranchIds.isEmpty()){
                if(String.isNotBlank(sBranchQuery)){
                    sBranchQuery = 'SELECT Id, CT_PE__Account__c, GWS_Parent_Company__c, CT_PE__Account__r.ParentId FROM CT_PE__Office__c WHERE ( CT_PE__Account__r.Parent.RecordTypeId =: sParentRecordTypeId OR CT_PE__Account__r.ParentId = NULL ) AND ( CT_PE__Account__c IN: setAccountIds OR Id IN: setBranchIds )';
                }else{
                    sBranchQuery = 'SELECT Id, CT_PE__Account__c, GWS_Parent_Company__c, CT_PE__Account__r.ParentId FROM CT_PE__Office__c WHERE ( CT_PE__Account__r.Parent.RecordTypeId =: sParentRecordTypeId OR CT_PE__Account__r.ParentId = NULL ) AND Id IN: setBranchIds';
                }
            }
            
            if(!setSalesIds.isEmpty()){
                if(String.isNotBlank(sSalesQuery)){
                    sSalesQuery = 'SELECT Id, Company_CKA__c, Parent_Company__c, Company_CKA__r.ParentId FROM Sales__c WHERE ( Company_CKA__r.Parent.RecordTypeId =: sParentRecordTypeId OR Company_CKA__r.ParentId = NULL ) AND ( Company_CKA__c IN: setAccountIds OR Id IN: setSalesIds )';
                }else{
                    sSalesQuery = 'SELECT Id, Company_CKA__c, Parent_Company__c, Company_CKA__r.ParentId FROM Sales__c WHERE ( Company_CKA__r.Parent.RecordTypeId =: sParentRecordTypeId OR Company_CKA__r.ParentId = NULL ) AND Id IN: setSalesIds';
                }
            }
            
            /*
            if(!setInteractionIds.isEmpty()){
                if(String.isNotBlank(sInteractionQuery)){
                    sInteractionQuery = 'SELECT Id, Primary_Company__c, GWS_Parent_Company__c, Primary_Company__r.ParentId FROM CT_PE__Activity__c WHERE ( Primary_Company__r.Parent.RecordTypeId =: sParentRecordTypeId OR Primary_Company__r.ParentId = NULL ) AND ( Primary_Company__c IN: setAccountIds OR Id IN: setInteractionIds )';
                }else{
                    sInteractionQuery = 'SELECT Id, Primary_Company__c, GWS_Parent_Company__c, Primary_Company__r.ParentId FROM CT_PE__Activity__c WHERE ( Primary_Company__r.Parent.RecordTypeId =: sParentRecordTypeId OR Primary_Company__r.ParentId = NULL ) AND Id IN: setInteractionIds';
                }
            }
			*/

            if(String.isNotBlank(sContactQuery)){
                lstContact = Database.Query(sContactQuery);
            }
            
            if(String.isNotBlank(sTradeQuery)){
                lstTrade = Database.Query(sTradeQuery);
            }
            
            if(String.isNotBlank(sPipelineQuery)){
                lstPipeline = Database.Query(sPipelineQuery);
            }
            
            if(String.isNotBlank(sBranchQuery)){
                lstBranch = Database.Query(sBranchQuery);
            }
            
            if(String.isNotBlank(sSalesQuery)){
                lstSales = Database.Query(sSalesQuery);
            }
            
            /*
            if(String.isNotBlank(sInteractionQuery)){
                lstInteraction = Database.Query(sInteractionQuery);
            }
			*/
            
            for( Contact objContact : lstContact ){
                lstChildObjectToUpdate.add(new Contact(Id=objContact.Id, GWS_Parent_Company__c= objContact.Account.ParentId));  
            }
            
            for( Trade__c objTrade : lstTrade ){
                lstChildObjectToUpdate.add(new Trade__c(Id=objTrade.Id, Parent_Company__c= objTrade.Company_Platform__r.ParentId));  
            }
            
            for( Opportunity objPipepline : lstPipeline ){
                lstChildObjectToUpdate.add(new Opportunity(Id=objPipepline.Id, GWS_Parent_Company__c= objPipepline.Account.ParentId));  
            }
            
            for( CT_PE__Office__c objBranch : lstBranch ){
                lstChildObjectToUpdate.add(new CT_PE__Office__c(Id=objBranch.Id, GWS_Parent_Company__c= objBranch.CT_PE__Account__r.ParentId));  
            }
            
            for( Sales__c objSale : lstSales ){
                lstChildObjectToUpdate.add(new Sales__c(Id=objSale.Id, Parent_Company__c= objSale.Company_CKA__r.ParentId));  
            }
            
            /*
            for( CT_PE__Activity__c objInteraction : lstInteraction ){
                lstChildObjectToUpdate.add(new CT_PE__Activity__c(Id=objInteraction.Id, GWS_Parent_Company__c= objInteraction.Primary_Company__r.ParentId));  
            }
			*/
            
            Database.SaveResult[] lstSavedResult = new Database.SaveResult[]{};
            if(!lstChildObjectToUpdate.isEmpty()){
                //Partial Update
                lstSavedResult = Database.UPDATE(lstChildObjectToUpdate, false);
            }
            
            String completeExceptionMessage = '';
            
            Map<String, Set<String>> mapObjectToFailedMessages = new Map<String, Set<String>>();
            
            Map<String, Set<String>> mapExceptionToRecordIds = new  Map<String, Set<String>>();
            
            Set<String> setObjectsFailed = new Set<String>();
            
            Set<String> setExceptions = new Set<String>();
            
            for(Integer i=0;i<lstChildObjectToUpdate.size();i++){
                
                 if (lstSavedResult.get(i).isSuccess()){
                    //System.debug('Successfull records updated: ' + lstSavedResult.get(i).getId() );
                 }else if (!lstSavedResult.get(i).isSuccess()){
                    // DML operation failed
                    Database.Error error = lstSavedResult.get(i).getErrors().get(0);
                    Id recordId = lstChildObjectToUpdate.get(i).Id;
                    String objectName = recordId.getSObjectType().getDescribe().getName();
                    String failedDML = '';
                       
                    if(!error.getFields().isEmpty()){
                       failedDML += '| Fields:' + error.getFields();
                    }
                     
                    failedDML += '| Error Message:' +  error.getMessage();
                     
                     setExceptions.add(failedDML);
                     
                      failedDML = 'Object:' + objectName  + failedDML;
                     
                     if(!mapExceptionToRecordIds.containsKey(failedDML)){
                         mapExceptionToRecordIds.put(failedDML, new Set<String>());
                     }
                     
                     
                     mapExceptionToRecordIds.get(failedDML).add(recordId);
                     
                     setObjectsFailed.add(objectName);
                     
                    if(!mapObjectToFailedMessages.containsKey(objectName)){
                        mapObjectToFailedMessages.put(objectName, new Set<String>());
                    }
                    mapObjectToFailedMessages.get(objectName).add(failedDML);
                 }
            
            }
            
            if(!setObjectsFailed.isEmpty()){
                completeExceptionMessage = 'Exception occured for below records:';
                
                for( String objectName : setObjectsFailed){
                    completeExceptionMessage += '\n'+ objectName + ':[\n';
                    for( String sException : setExceptions){
                        String key = 'Object:' + objectName + sException;
                        if( mapExceptionToRecordIds.containsKey( key ) ){
                            completeExceptionMessage += 'Ids: ' +  mapExceptionToRecordIds.get(key )  + sException + '\n';
                        }
                        
                    }
                    completeExceptionMessage += ']';
                }
                
                
            }
            
            if(String.isNotBlank(completeExceptionMessage)){
				GWS_ExceptionHandler.logExceptionForBatch(completeExceptionMessage, 'GWS_ParentCompanyUpdateBatch', 'BatchApex', 'DML Exception');
            }
            
            
        } catch (Exception ex) {
            GWS_ExceptionHandler.logException(ex,'GWS_ParentCompanyUpdateBatch','Apex Controller');
        }
        
        
    }
    
    /**
     * @description Finish method for batch
     * @param BC 
     */
    public void finish(Database.BatchableContext BC){
        
    }
    
    /**
     * @description Schedulable class method
     * @param sc  
     */
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new GWS_ParentCompanyUpdateBatch(), 200);
    }
}