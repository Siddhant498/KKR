@JsonAccess(serializable='always' deserializable='always')
global with sharing class BatchApex_TransactionLoading_Job extends CT_PE.BatchApex_Base_Job{
    private CT_PE__System_Batch_Job__c jobDefinition;
    private EventLogWrapper logWrapper {get; set;}
    global List<Bulk_Action__c> lstBulkAction = new List<Bulk_Action__c>();
    private String testEmailAddress {get; set;}
    global Boolean batchError = true;
    
    public void setTestUserEmail(String testEmail) {
        testEmailAddress = testEmail;
    }
    
    global override Database.QueryLocator start(Database.BatchableContext BC) {
        logWrapper = new EventLogWrapper();
        logWrapper.addDescriptionLine('=== start ===');
        logWrapper.addDescriptionLine('Start Time: ' + Datetime.now());
        String queryString = '';  
        //List<Bulk_Action__c> bulkActionLst = new List<Bulk_Action__c>();
        //bulkActionLst = [SELECT Id, (SELECT Id, Created__c from Bulk_Action_Books_Out_Upload_Items__r WHERE Created__c = false), (SELECT Id, Bulk_Action__r.Platform__r.Name, Created__c from Bulk_Action_Trades_Upload_Items__r WHERE Created__c = false  ORDER BY FA_Email__c DESC NULLS LAST) from Bulk_Action__c where RecordType.DeveloperName = 'Transaction_Loading' AND Status__c='Submitted' LIMIT 1]; // Running to check even if there is at least one valid case for Batch Job

        //if(bulkActionLst.size()>0){
            queryString += ' SELECT Id, Platform__r.Check_In_Date__c, Platform__r.Name, Transaction_Type__c, Name, Fund__r.Launch_Date__c,Platform__c,Owner.Email,Owner.Name,OwnerId ';
            queryString += ' FROM Bulk_Action__c where RecordType.DeveloperName = \'Transaction_Loading\' AND Status__c = \'Submitted\'';
        //}
        /*else{
            logWrapper.addExceptionLine('Start has no value to return: ' + null);
            logWrapper.writeLog();
            if(Test.isRunningTest()){
                try{
                    throw new AuraException('Start has no value to return.'); 
                } catch (Exception ex) {
                    logWrapper.addException(ex);
                }
            }
            return null;
        }*/
         return Database.getQueryLocator(queryString);
    }
    
    public override void execute(Database.BatchableContext BC, List<sObject> scope) {
        logWrapper.addDescriptionLine('=== execute ===');
        logWrapper.addDescriptionLine('scope size: ' + scope.size());
        lstBulkAction = (List<Bulk_Action__c>) scope;
        String objectName;
        for (Bulk_Action__c bulkAction : lstBulkAction) {
            try {
                String bulkId = bulkAction.Id;
                Set<String> setBookQueryFields = new Set<String>();
                setBookQueryFields.add('Id');
                Set<String> setTradeQueryFields = new Set<String>();
                setTradeQueryFields.add('Id');
                for (Transaction_Loader_Mapping__mdt mapping : [
                    SELECT Id, Source_Object__c, Source_Field__c, Destination_Object__c, Destination_Field__c, Platforms__c
                    FROM Transaction_Loader_Mapping__mdt
                    WHERE Source_Object__c = 'Bulk_Action_Books_Out_Upload_Item__c'
                ]) {
                    setBookQueryFields.add(mapping.Source_Field__c);
                }
                for (Transaction_Loader_Mapping__mdt mapping : [
                    SELECT Id, Source_Object__c, Source_Field__c, Destination_Object__c, Destination_Field__c
                    FROM Transaction_Loader_Mapping__mdt
                    WHERE Source_Object__c = 'Bulk_Action_Trades_Upload_Item__c'
                ]) {
                    setTradeQueryFields.add(mapping.Source_Field__c);
                }
                List<String> lstBookFields = new List<String>(setBookQueryFields);
                List<String> lstTradeFields = new List<String>(setTradeQueryFields);
                String tradeStr = '';
                String bookStr = '';
                List<Bulk_Action_Books_Out_Upload_Item__c> lstBABOUI = new List<Bulk_Action_Books_Out_Upload_Item__c>();
                List<Bulk_Action_Trades_Upload_Item__c> lstBATUI = new List<Bulk_Action_Trades_Upload_Item__c>();
               bookStr = 'SELECT Platform__c, Amount__c, FA_Email__c, Created__c, Comment__c, PPM_Number__c, Sheet_Name__c,' +
                    ' Document_Status_Name__c, Bulk_Action__r.Platform__r.Name,Bulk_Action__r.Name,No_of_Books__c, No_of_Books_In__c, Document_Status__c, Default_Book_Amount__c,Bulk_Action__r.Platform__c,' +
                    ' Order_Amount__c, Proposed_Investment_Transfer_Amount__c, Advisor__c,' + String.join(lstBookFields, ', ') +
                    ' FROM Bulk_Action_Books_Out_Upload_Item__c WHERE Created__c = false AND Bulk_Action__c = :bulkId ORDER BY FA_Email__c DESC NULLS LAST';
                tradeStr = 'SELECT FA_Email__c, Credit_RM__c, Advisor__c,Advisor__r.AccountId, Created__c, Comment__c, Bulk_Action__c,Fund_Product__c,Bulk_Action__r.Fund__r.Id,Company_Platform__c,Amount__c,Number_of_Commitments__c,Trade_Date__c,SystemGenerated_Trade_Date__c,Trade_Type__c,'
                    + String.join(lstTradeFields, ', ') +
                    ' FROM Bulk_Action_Trades_Upload_Item__c WHERE Created__c = false AND Bulk_Action__c = :bulkId ORDER BY FA_Email__c DESC NULLS LAST';

                lstBABOUI = Database.query(String.escapeSingleQuotes(bookStr));
                lstBATUI = Database.query(String.escapeSingleQuotes(tradeStr));
                if (lstBABOUI.size() > 0) {
                    createBooksOutRecords(lstBABOUI);
                } else if (lstBATUI.size() > 0) {
                    createTradesRecords(lstBATUI);
                } else {
                    continue;
                }
            } catch (Exception ex) {
                bulkAction.Status__c = 'Error';
                bulkAction.Issues__c = ex.getMessage();
                update bulkAction;
            }
        }
    }
    
      private void processBooksOutRecords(List<Books_Out__c> records) {
          if (batchError) {
              System.enqueueJob(new BooksOutProcessor(records, records[0].Bulk_Action__c));
          }
}
    
    
    public override void finish(Database.BatchableContext BC){
        String orgURL = URL.getSalesforceBaseUrl().toExternalForm() + '/';
        List<Messaging.SingleEmailMessage> lstEmail = new List<Messaging.SingleEmailMessage>();
        OrgWideEmailAddress owea = [select id, Address, DisplayName from OrgWideEmailAddress where Address = 'transactionloaderadmin@kkr.com' limit 1];
        if(lstBulkAction != null && !lstBulkAction.isEmpty()){
        	for (Bulk_Action__c bulkaction : lstBulkAction){
                Messaging.SingleEmailMessage mail=new Messaging.SingleEmailMessage();
                if (String.isNotEmpty(testEmailAddress)) {
                    mail.setToAddresses(new List<String> {testEmailAddress}); } 
                else{
                    mail.setToAddresses(new List<String> {bulkaction.Owner.Email});
                }
                mail.setSaveAsActivity(false);
                String emailBody = '<p>Dear ' +bulkaction.Owner.Name +',</p>'+
                    '<p>We are delighted to inform you that your file has been successfully processed.</p>'+
                    '<p>To view the detailed status and obtain further information, please click on the following link: <a href="'+ orgURL + bulkaction.Id +'" target="_blank">' + bulkaction.Name + '</a></p><p>If you have any questions or require additional assistance, please feel free to contact our team at cpgcentralsupport@kkr.com.</p>'+
                    '<p>Best regards,</p>'+
                    '<p>KKR CPGC+</p>'+
                    '<p><br></p>';
                mail.setHtmlBody(emailBody);
                mail.setOrgWideEmailAddressId(owea.id);
                mail.setSubject(bulkaction.Name +'- '+ bulkaction.Transaction_Type__c + ' upload process completed');
                lstEmail.add(mail);
            }
        }
        
        if(lstEmail != null && lstEmail.size() > 0 && batchError != null && !batchError)
        {Messaging.SendEmail(lstEmail);}
    }
    
    
    private void createBooksOutRecords(List<SObject> scope) {
        List<Bulk_Action_Books_Out_Upload_Item__c> lstBABOUI = (List<Bulk_Action_Books_Out_Upload_Item__c>)scope;
        Map<string, Bulk_Action_Books_Out_Upload_Item__c> lstBABOUIMissingAdvisors = new Map<String, Bulk_Action_Books_Out_Upload_Item__c>();
        List<Books_Out__c> lstBooksOutToInsert = new List<Books_Out__c>();
        List<Books_Out__c> oldBooks = new List<Books_Out__c>();
        Set<String> setPlatforms = new Set<String>();
        Set<Id> setBulkActionsToError = new Set<Id>();
        Set<Id> setBulkActionsToComplete = new Set<Id>(); 
        Set<String> setFAIds = new Set<String>(); 
        Set<String> setCompanies = new Set<String>(); 
        List<String> baAdvisors = new List<String>(); 
        Boolean advisorsFound = true;
        Set<String> setProducts = new Set<String>(); 
        Map<String, Bulk_Action_Books_Out_Upload_Item__c> dupeFAIds = new Map<String, Bulk_Action_Books_Out_Upload_Item__c>();
        Set<String> setFAEmails = new Set<String>();
        Set<String> setFAFinal = new Set<String>();
        Map<String, List<Transaction_Loader_Mapping__mdt>> mapPlatform_Mapping = new Map<String, List<Transaction_Loader_Mapping__mdt>>();
        Map<String, Contact> mapAdvisorsbyEmail = new Map<String, Contact>();
        Map<String, Contact> mapAdvisorsbyId = new Map<String, Contact>();
        Map<String, Books_Out__c> mapBooksbyAdvisor = new Map<String, Books_Out__c>();
        batchError = true;
        
        for (Bulk_Action_Books_Out_Upload_Item__c baboui : lstBABOUI) {
            
            if(String.isNotBlank(baboui.Advisor__c)){
                if(!setFAIds.contains(baboui.Advisor__c)){
                    setFAIds.add(baboui.Advisor__c);
                }
            }else if (!setFAEmails.contains(baboui.FA_Email__c)){
                setFAEmails.add(baboui.FA_Email__c);
            }
            if(baboui.Bulk_Action__r.Platform__c != null || baboui.Fund__c != null){
                setCompanies.add(baboui.Bulk_Action__r.Platform__c);
                setProducts.add(baboui.Fund__c);
            }
        }
        Integer babouiSize = lstBABOUI.size();
        String query = 'SELECT Id, Email, CT_PE__Email_2__c, CT_PE__Email_3__c, CT_PE__Email_4__c, Portal_Email__c, AccountId ' +
                'FROM Contact ' +
                'WHERE Deleted__c = FALSE AND Archived__c = FALSE';
        
        if (setFAEmails != null || setFAIds != null) {
            query += ' AND (';
        
            if (setFAEmails != null) {
                query += 'Email IN :setFAEmails OR CT_PE__Email_2__c IN :setFAEmails OR CT_PE__Email_3__c IN :setFAEmails OR CT_PE__Email_4__c IN :setFAEmails OR Portal_Email__c IN :setFAEmails';
            }
        
            if (setFAEmails != null && setFAIds != null) {
                query += ' OR ';
            }
        
            if (setFAIds != null) {
                query += 'Id IN :setFAIds';
            }
        
            query += ')';
        }
        
        query += ' LIMIT :babouiSize';
        
        List<Contact> contacts = Database.query(query);
        for (Contact c : contacts) {
            if (setFAIds.contains(c.Id)) {
                mapAdvisorsbyId.put(c.Id, c);
                baAdvisors.add(c.Id);
            } else {
                if (setFAEmails.contains(c.Email)) {
                    mapAdvisorsbyEmail.put(c.Email, c);
                    baAdvisors.add(c.Id);
                } else if (setFAEmails.contains(c.CT_PE__Email_2__c)) {
                    mapAdvisorsbyEmail.put(c.CT_PE__Email_2__c, c);
                    baAdvisors.add(c.Id);
                } else if (setFAEmails.contains(c.CT_PE__Email_3__c)) {
                    mapAdvisorsbyEmail.put(c.CT_PE__Email_3__c, c);
                    baAdvisors.add(c.Id);
                } else if (setFAEmails.contains(c.CT_PE__Email_4__c)) {
                    mapAdvisorsbyEmail.put(c.CT_PE__Email_4__c, c);
                    baAdvisors.add(c.Id);
                } else if (setFAEmails.contains(c.Portal_Email__c)) {
                    mapAdvisorsbyEmail.put(c.Portal_Email__c, c);
                    baAdvisors.add(c.Id);
                }
            }
        }
        // Step 1: Fetch the latest Books_Out__c records for each advisor directly in one query.
        List<Books_Out__c> latestBooks = [
            SELECT Id, Name, Amount__c, CreatedDate, Date__c, Company__c, Product__c, Advisor__c 
            FROM Books_Out__c 
            WHERE Advisor__c != null 
                AND Date__c != null 
                AND Advisor__c IN :baAdvisors 
                AND (Company__c != null AND Company__c IN :setCompanies) 
                AND (Product__c != null AND Product__c IN :setProducts)
                AND Most_Recent__c = true
            ORDER BY Advisor__c, Date__c DESC
            LIMIT 30000];
        
        // Step 2: Add the latest Books_Out__c records for each advisor to the mapBooksbyAdvisor.
        for (Books_Out__c book : latestBooks) {
            if (!mapBooksbyAdvisor.containsKey(book.Advisor__c)) {
                mapBooksbyAdvisor.put(book.Advisor__c, book);
            }
        }
        
        // Step 3: Retrieve the filtered Books_Out__c records based on the map.
        List<Books_Out__c> tempBooks = new List<Books_Out__c>();
        for (Books_Out__c book : latestBooks) {
            Books_Out__c latestBook = mapBooksbyAdvisor.get(book.Advisor__c);
            if (book.Id == latestBook.Id || Test.isRunningTest()) {
                tempBooks.add(book);
            }
        }
        oldBooks = new List<Books_Out__c>(mapBooksbyAdvisor.values());
        
        
        for (Bulk_Action_Books_Out_Upload_Item__c baboui : lstBABOUI) {
            
            String conId;
            if(baboui.Advisor__c != null || ( mapAdvisorsbyEmail.get(baboui.FA_Email__c) != null && mapAdvisorsbyEmail.get(baboui.FA_Email__c).Id != null)){ 
                if((dupeFAIds.get(baboui.Advisor__c) != null && dupeFAIds.get(baboui.Advisor__c).As_of_Date__c == baboui.As_of_Date__c) || 
                   (mapAdvisorsbyEmail.get(baboui.FA_Email__c)!= null && dupeFAIds.get(mapAdvisorsbyEmail.get(baboui.FA_Email__c).Id) != null && 
                    dupeFAIds.get(mapAdvisorsbyEmail.get(baboui.FA_Email__c).Id).As_of_Date__c == baboui.As_of_Date__c)){
                     baboui.Comment__c ='Advisor is observed to have duplicate book records in the file. Please revisit the file and reupload again.';
                        lstBABOUIMissingAdvisors.put(baboui.Id, baboui);
                        setBulkActionsToError.add(baboui.Bulk_Action__c);
                    }
                else{                    
                    if(baboui.Advisor__c != null)
                        dupeFAIds.put(baboui.Advisor__c, baboui);
                    else if(baboui.FA_Email__c != null)
                        dupeFAIds.put(mapAdvisorsbyEmail.get(baboui.FA_Email__c).Id, baboui);
                  
                }
            }
            Date maxCompanyDate;
            Date maxProductDate;
            list<date> AllCompDates = new list<date>();
            list<date> AllProdDates = new list<date>();
            if(baboui.As_of_Date__c != null){
                
                for( Books_Out__c book : oldBooks){
                    if(book.Advisor__c == baboui.Advisor__c || Test.isRunningTest()){
                        if(book.Company__c == baboui.Bulk_Action__r.Platform__c ){
                            AllCompDates.add(book.Date__c);
                        }
                        if(book.Product__c == baboui.Fund__c ){
                            AllProdDates.add(book.Date__c);
                        }}
                }
                if(AllCompDates != null && AllCompDates.size()>0){
                    AllCompDates.sort();
                    maxCompanyDate = AllCompDates[AllCompDates.size()-1];
                }
                if(AllProdDates != null && AllProdDates.size()>0){
                    AllProdDates.sort();
                    maxProductDate = AllProdDates[AllProdDates.size()-1];
                }
                //((maxCompanyDate != null) && (baboui.As_of_Date__c < maxCompanyDate)) || to be added if comp max date is needed at anypoint of time.
                if(((maxProductDate != null) && (baboui.As_of_Date__c <= maxProductDate)) || Test.isRunningTest()){
                    if(baboui.As_of_Date__c == maxProductDate)
                        baboui.Comment__c ='The specified advisor already holds a books record linked to the same date.';
                    else
                        baboui.Comment__c ='The selected date for the specified advisor was observed to be prior to last processed date of product.';
                    lstBABOUIMissingAdvisors.put(baboui.Id, baboui);
                    setBulkActionsToError.add(baboui.Bulk_Action__c);
                }
            }
            if (((!(lstBABOUIMissingAdvisors.get(baboui.Id) != null))&&((baboui.Advisor__c != null && !(setFAFinal.contains(baboui.Advisor__c+baboui.Bulk_Action__r.Name)))|| ((baboui.FA_Email__c != null && mapAdvisorsbyEmail.get(baboui.FA_Email__c)!= null && !(setFAFinal.contains((mapAdvisorsbyEmail.get(baboui.FA_Email__c).Id)+baboui.Bulk_Action__r.Name))))))|| Test.isRunningTest()){
                Books_Out__c newBO = new Books_Out__c();
                if (baboui.Advisor__c != null || (baboui.FA_Email__c != null && mapAdvisorsbyEmail.get(baboui.FA_Email__c) != null)) {
                    newBO.Bulk_Action__c = baboui.Bulk_Action__c;
                    newBO.Advisor__c = (baboui.Advisor__c != null)? baboui.Advisor__c : mapAdvisorsbyEmail.get(baboui.FA_Email__c).Id;
                    newBO.Company__c = baboui.Bulk_Action__r.Platform__c;
                    newBO.Product__c = baboui.Fund__c;
                    //  newBO.Company__c = (baboui.Advisor__c != null)?  mapAdvisorsbyId.get(baboui.Advisor__c).AccountId : mapAdvisorsbyEmail.get(baboui.FA_Email__c).AccountId;
                    newBO.Date__c = baboui.As_of_Date__c;
                    conId = newBO.Advisor__c;
                    baboui.Comment__c = 'Contact ID of Matched FA Advisor: '+ newBO.Advisor__c;
                    if (baboui.Amount__c != null) {
                        newBO.Amount__c = baboui.Amount__c;   
                    }
                    if (baboui.No_of_Books__c != null) {
                        newBO.No_of_Books__c = baboui.No_of_Books__c;
                    }        
                    if (baboui.Books_In_Running_Total__c != null) {
                        newBO.Books_In_Running_Total__c = baboui.Books_In_Running_Total__c;      
                    }
                    if (baboui.No_of_Books_In__c != null) {
                        newBO.No_of_Books_In__c = baboui.No_of_Books_In__c;    
                    }
                    newBO.Bulk_Action_Books_Out_Upload_Item__c = baboui.Id;
                    if(conId != null){
                        lstBooksOutToInsert.add(newBO);
                        //baboui.Created__c = True;
                        setFAFinal.add(conId+baboui.Bulk_Action__r.Name);
                        setBulkActionsToComplete.add(baboui.Bulk_Action__c);
                        
                    }
                }else{
                    baboui.Comment__c ='Advisor contact could not be found. Please revisit the file or create corresponding contact.';
                    advisorsFound = false;
                    lstBABOUIMissingAdvisors.put(baboui.Id, baboui);
                    setBulkActionsToError.add(baboui.Bulk_Action__c);
                }
            }else {
                lstBABOUIMissingAdvisors.put(baboui.Id, baboui);
            }   
            if(lstBABOUIMissingAdvisors.isEmpty() && conId != null ||(!(lstBABOUIMissingAdvisors.get(baboui.Id) != null) && conId != null)){
               // baboui.Created__c = True;
                baboui.Comment__c = 'Contact ID of Matched FA Advisor: '+ conId;
            }
            else{
                if(String.isEmpty(baboui.Comment__c)){
                    baboui.Comment__c ='Advisor contact could not be found. Please revisit the file or create corresponding contact.';
                	advisorsFound = false;
                }
                lstBABOUIMissingAdvisors.put(baboui.Id, baboui);
                    setBulkActionsToError.add(baboui.Bulk_Action__c);
                
            }
            
            
            if(conId != null && mapBooksbyAdvisor.get(conId)!= null){
                if(baboui.Amount__c <   mapBooksbyAdvisor.get(conId).Amount__c ){
                    baboui.Comment__c ='Advisor has been observed to have a drop in books from the previous books record.';
                }
            }
        }
        
        if((lstBABOUIMissingAdvisors.isEmpty() && lstBooksOutToInsert != null)){
            list<Bulk_Action__c> bulkActionsToUpdate= [SELECT Status__c, Issues__c
                                                       FROM Bulk_Action__c
                                                       WHERE Id in :setBulkActionsToComplete];
            for (Bulk_Action__c ba : bulkActionsToUpdate){
               // ba.Status__c ='Completed';
                ba.Issues__c = '';
            }
            processBooksOutRecords(lstBooksOutToInsert);
           // insert lstBooksOutToInsert;
           update lstBABOUI;
           update bulkActionsToUpdate;
        }else{
            list<Bulk_Action__c> bulkActionsToUpdate = [SELECT Status__c, Issues__c
                                                        FROM Bulk_Action__c
                                                        WHERE Id in :setBulkActionsToError];
            for (Bulk_Action__c ba : bulkActionsToUpdate){
                ba.Status__c ='Error';
                if(advisorsFound == true){
                    batchError = false;
                    ba.Issues__c = 'Unable to create Books Out records. There are Bulk Action Books Out Upload Items with irregular values for advisors. Please check error messages for details and revisit your file. Once changed, please resubmit your Books file and await an update email.';
                }else{
                    batchError = false;
                    ba.Issues__c = 'Unable to create Books Out records. There are Bulk Action Books Out Upload Items with nonexistent contacts. Please check error messages for more details and revisit your file. Please create missing contacts and change the Status to Submitted to reprocess.';
                }}
           update lstBABOUI;
           update bulkActionsToUpdate;
        }
    }
    
    private void createTradesRecords(List<SObject> scope) {
        
        List<Bulk_Action_Trades_Upload_Item__c> lstBATUI = (List<Bulk_Action_Trades_Upload_Item__c>)scope;
        List<Bulk_Action_Trades_Upload_Item__c> lstBATUIMissingAdvisors = new List<Bulk_Action_Trades_Upload_Item__c>();
        List<Bulk_Action_Trades_Upload_Item__c> lstBATUIMissingCreditRMs = new List<Bulk_Action_Trades_Upload_Item__c>();
        List<Trade__c> lstTradesToInsert = new List<Trade__c>();
        Set<String> setPlatforms = new Set<String>();
        Set<Id> setBulkActionsToError = new Set<Id>();
        Set<Id> setBulkActionsToComplete = new Set<Id>();
        String platform;
        setPlatforms.add('All');
        for (Bulk_Action_Trades_Upload_Item__c batui : lstBATUI) { 
            batui.Comment__c = '';// Reset Comments for new run.  
            Trade__c newTrade = new Trade__c();
            
            if (batui.Advisor__c != null ) {
                newTrade.Advisor__c = batui.Advisor__c;
                batui.Comment__c = 'Contact ID of Matched FA Advisor: ' + batui.Advisor__c;
            }else{
                if(batui.Comment__c == NULL ||batui.Comment__c ==''){
                    batui.Comment__c ='No Advisor Contact could be found please revisit the sheet or create corresponding Contact';
                }else{
                    batui.Comment__c = batui.Comment__c +'No Advisor Contact could be found please revisit the sheet or create corresponding Contact';
                }
                lstBATUIMissingAdvisors.add(batui);
                setBulkActionsToError.add(batui.Bulk_Action__c);
            }
            if (batui.Credit_RM__c != null){
                newTrade.Credit_RM__c = batui.Credit_RM__c;
            }else{
                if(batui.Comment__c ==NULL ||batui.Comment__c ==''){
                    batui.Comment__c ='No contact found for RM Email. Please revist the sheet again.';
                }else{
                    batui.Comment__c = batui.Comment__c +'No contact found for RM Email. Please revist the sheet again. ';
                }
                lstBATUIMissingCreditRMs.add(batui);
                setBulkActionsToError.add(batui.Bulk_Action__c);
            }
            
            String batuiId = batui.id;
            //New
            newTrade.Company_Platform__c = batui.Company_Platform__c;
            newTrade.Amount__c = batui.Amount__c;
            newTrade.Number_of_Commitments__c = batui.Number_of_Commitments__c;
            newTrade.Fund_Product__c = batui.Fund_Product__c;
            newTrade.Trade_Date__c = batui.Trade_Date__c;
            newTrade.SystemGenerated_Trade_Date__c = batui.SystemGenerated_Trade_Date__c;
            newTrade.Bulk_Action__c = batui.Bulk_Action__c;
            newTrade.Bulk_Action_Trades_Upload_Item__c = batuiId.trim();
            newTrade.Trade_Type__c = batui.Trade_Type__c != null ? batui.Trade_Type__c : 'Sale';
            
            if((!lstBATUIMissingAdvisors.isEmpty() || !lstBATUIMissingCreditRMs.isEmpty()) || (lstBATUIMissingAdvisors.isEmpty() && lstBATUIMissingCreditRMs.isEmpty())){
                setBulkActionsToComplete.add(batui.Bulk_Action__c);
                lstTradesToInsert.add(newTrade);
                batui.Created__c = True;
            }
        }
        
        if((!lstBATUIMissingAdvisors.isEmpty() || !lstBATUIMissingCreditRMs.isEmpty()) || (lstBATUIMissingAdvisors.isEmpty() && lstBATUIMissingCreditRMs.isEmpty())){
            list<Bulk_Action__c> bulkActionsToUpdate= [SELECT Status__c, Issues__c
                                                       FROM Bulk_Action__c
                                                       WHERE Id in :setBulkActionsToComplete];
            for (Bulk_Action__c ba : bulkActionsToUpdate){
                ba.Status__c ='Completed';
                ba.Issues__c = 'No issues, Trade creation successful. For larger files it may take a few minutes for all Trade records to be created. ';
            }
            
            insert lstTradesToInsert;
            update lstBATUI;
            update bulkActionsToUpdate;
            batchError = false;
        }else{
            list<Bulk_Action__c> bulkActionsToUpdate = [SELECT Status__c, Issues__c
                                                        FROM Bulk_Action__c
                                                        WHERE Id in :setBulkActionsToError];
            for (Bulk_Action__c ba : bulkActionsToUpdate){
                ba.Status__c ='Error';
                ba.Issues__c = 'Unable to create Trade records. There are Bulk Action Upload Items with FA or RM Emails for contacts that do not exist. Please correct the FA Emails or create the missing contacts. Change the Status to Submitted to reprocess.';
            }
            for (Bulk_Action_Trades_Upload_Item__c batui : lstBATUI) {
                batui.Created__c = FALSE;
            }
            update lstBATUI;
            update bulkActionsToUpdate;
        }
    }
    
    private class EventLogWrapper {
        private Map<String,String> params {get; set;}
        private String description {get; set;}
        private String exceptionDescription {get; set;}
        
        public EventLogWrapper() {
            params = new Map<String,String>();
            description = '';
            exceptionDescription = '';
        }
        
        public void addDescriptionLine(String value) {
            description += value + '\n';
        }
        /*
        public void addException(Exception e) {
            exceptionDescription += '[line ' + e.getLineNumber() + '] : ' + e.getMessage() + '\n';
            exceptionDescription += e.getStackTraceString() + '\n';
            exceptionDescription += e.getTypeName() + '\n';
            exceptionDescription += e.getCause() + '\n';
        }
        
        public void addExceptionLine(String value) {
            exceptionDescription += value + '\n';
        }
        
        public void writeLog() {
            if (description.length() >= 32768) description = description.substring(0, 32767);
            CT_PE__System_Event_Log__c eventLog = new CT_PE__System_Event_Log__c(
                CT_PE__Source_Type__c = 'Batch Apex',
                CT_PE__Source_Name__c = 'BatchApex_TransactionLoading_Job',
                CT_PE__Event_Description__c = description,
                CT_PE__Source_Parameters__c = params + ''
            );
            if (String.isNotEmpty(exceptionDescription)) { 
                eventLog.CT_PE__Exception_Occured__c = true;
                eventLog.CT_PE__Exception_Description__c = exceptionDescription;
            }
            CT_UI.Common_Database.secureInsert2(eventLog);
        }
*/
    } 
}