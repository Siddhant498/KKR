@isTest
public class TestDataFactory {
    public static List<Account__x> createExAccount() {
        List<Account__x> mockRecords = new List<Account__x>();
        /*mockRecords.add(new Account__x(ExternalId='J0001',Name__c='Jack1',Website__c='google.com',BillingCountry__c='USA'));
        mockRecords.add(new Account__x(ExternalId='J0002',Name__c='Jack2',BillingCountry__c='USA'));
        mockRecords.add(new Account__x(ExternalId='J0003',Name__c='Jack3',Website__c='google.com'));
        mockRecords.add(new Account__x(ExternalId='J0004',Website__c='google.com',BillingCountry__c='USA'));
        mockRecords.add(new Account__x(ExternalId='J0005',Name__c='Jack5'));
        mockRecords.add(new Account__x(ExternalId='J0006',Website__c='google.com'));
        mockRecords.add(new Account__x(ExternalId='J0007',BillingCountry__c='USA'));*/
        mockRecords.add(new Account__x(Name__c='Jack1',Website__c='google.com',BillingCountry__c='USA'));
        mockRecords.add(new Account__x(Name__c='Jack2',BillingCountry__c='USA'));
        mockRecords.add(new Account__x(Name__c='Jack3',Website__c='google.com'));
        mockRecords.add(new Account__x(Website__c='google.com',BillingCountry__c='USA'));
        mockRecords.add(new Account__x(Name__c='Jack5'));
        mockRecords.add(new Account__x(Website__c='google.com'));
        
        return mockRecords;
    }
    
    public static List<Account__x> createExAccountBatch() {
        string JsonStr = '[{"attributes":{"type":"Account__x","url":"/services/data/v56.0/sobjects/Account__x/x0018J00001AQr4fQAD"},"Id":"x0018J00001AQr4fQAD","ExternalId":"0018J00001AQr4fQAD","Name__c":"Jack6","BillingCountry__c":"United States","RT_Name__c":"Company"},{"attributes":{"type":"Account__x","url":"/services/data/v56.0/sobjects/Account__x/x0019J00002AQr4fQAD"},"Id":"x0019J00002AQr4fQAD","ExternalId":"0019J00002AQr4fQAD","Name__c":"Jack7","CT_PE_Website_Domain_Match_Name_c__c":"google.com","Website__c":"google.com","RT_Name__c":"Company"},{"attributes":{"type":"Account__x","url":"/services/data/v56.0/sobjects/Account__x/x0020J00003AQr4fQAD"},"Id":"x0020J00003AQr4fQAD","ExternalId":"0019J00003AQr4fQAD","Name__c":"Jack8","RT_Name__c":"Company"}]';
       	List<Account__x> mockRecords =   (List<Account__x>)System.JSON.deserialize(JsonStr, List<Account__x>.class);
        //List<Account__x> mockRecords = new List<Account__x>();
        mockRecords.add(new Account__x(Name__c='Jack6',BillingCountry__c='United States',RT_Name__c='Company'));
        mockRecords.add(new Account__x(Name__c='Jack7',Website__c='google.com',RT_Name__c='Company'));
        mockRecords.add(new Account__x(Name__c='Jack8',RT_Name__c='Company'));
        System.debug('Mock Records: ' + mockRecords);
        return mockRecords;
    }
    
    public static List<Account> createAccount(Integer count,Boolean isInsert){
        List<Account> lstAcc = new List<Account>();
        for(Integer i=0;i<count;i++){
            Account objAcc = new Account(name='Test Account'+string.valueOf(i+1));
            objAcc.HQ_Country__c = 'United States';
            lstAcc.add(objAcc);
        }
        
        if(isInsert){
            insert lstAcc;
        }
        
        return lstAcc;
    }

    /**
     * @description To create test contact
     * @param acc 
     * @param isInsert 
     * @return  `Contact`
     */
    public static Contact createContact(Account acc,Boolean isInsert){
        Contact con = new Contact();
        con.AccountId = acc.Id;
        con.Email = 'Random'+Math.random()+'@test.com';
        con.LastName = 'Contact';
        con.FirstName = 'Test';
        if(isInsert) {
            insert con;
        }
        return con;
    }

    /**
     * @description             To Create Investor account
     * @param investorNumber 
     * @param accountId 
     * @return  `CT_PE__Account_Vehicle__c`
     */
    public static CT_PE__Account_Vehicle__c createInvestorAccount(String investorNumber,String accountId){
        CT_PE__Account_Vehicle__c obj = new CT_PE__Account_Vehicle__c();
        obj.CT_PE__Account__c = accountId;
        obj.Name = 'Investor Account'+investorNumber;
        obj.IRIS_ID__c = investorNumber;
        return obj;
    }

    /**
     * @description                     To Create Financia account
     * @param accountId 
     * @param accountVehicleId 
     * @return  `CT_PE__Finaccount__c`
     */
    public static CT_PE__Finaccount__c createFinAccount(String accountId, String accountVehicleId){
        CT_PE__Finaccount__c obj = new CT_PE__Finaccount__c(); 
        obj.CT_PE__Account__c = accountId;
        obj.CT_PE__Account_Vehicle__c = accountVehicleId;
        return obj;
    }

    /**
     * @description             To create financial account transaction
     * @param finAccountId 
     * @param amount 
     * @return  `CT_PE__Finaccount_Transaction__c`
     */
    public static CT_PE__Finaccount_Transaction__c createFinAccountTransaction(String finAccountId, Integer amount){
        CT_PE__Finaccount_Transaction__c tran = new CT_PE__Finaccount_Transaction__c();
        tran.CT_PE__Finaccount__c = finAccountId;
        tran.CT_PE__Amount__c = amount;
        insert tran;
        return tran;
    }

    // public static List<CT_PE_Activity_c__x> createInteraction(){
    //     List<CT_PE_Activity_c__x> mockRecords = new List<CT_PE_Activity_c__x>();
    //     mockRecords.add(new CT_PE_Activity_c__x(CT_PE_Type_c__c='Call',Name__c='TestCall1'));
    //     mockRecords.add(new CT_PE_Activity_c__x(CT_PE_Type_c__c='Meeting',Name__c='TestMeeting1'));
    //     mockRecords.add(new CT_PE_Activity_c__x(CT_PE_Type_c__c='Email',Name__c='TestEmail1'));
    //     return mockRecords;
    // }

    public static List<CT_PE_Activity_Note_c__x> createInteractionMeetingNotes(){
        string JsonStr = '[{"attributes":{"type":"CT_PE_Activity_Note_c__x","url":"/services/data/v56.0/sobjects/CT_PE_Activity_Note_c__x/x0976000001e1nTAAQ"},"Id":"x0976000001e1nTAAQ","ExternalId":"a0776000001d2nTAAQ","Name__c":"JacksonCall1","CT_PE_Author_Email_c__c":"j@j.com"},{"attributes":{"type":"CT_PE_Activity_Note_c__x","url":"/services/data/v56.0/sobjects/CT_PE_Activity_Note_c__x/x0976000000VUVPAA4"},"Id":"x0976000000VUVPAA4","ExternalId":"a077600000VOUVPAA4","Name__c":"JacksonEmail1","CT_PE_Author_Email_c__c":"k@k.com","Note__c":"Test Note"}]';
       	List<CT_PE_Activity_Note_c__x> mockRecords = (List<CT_PE_Activity_Note_c__x>)System.JSON.deserialize(JsonStr, List<CT_PE_Activity_Note_c__x>.class);
        mockRecords.add(new CT_PE_Activity_Note_c__x(CT_PE_Author_Email_c__c='j@j.com',Note__c='<p><span style="font-size: 14px;">RedAwning - Catch-up Meeting - 2023.02.01</span></p>'));
        return mockRecords;
    }
    /**
     * @description To create test Territory Split data
     * @Comment added below method for KS1-3068
     * @param opp 
     * @param channel
     * @param territory
     * @param isInsert 
     * @return  `Pipeline_Regional_Split__c`
     */
    public static Pipeline_Regional_Split__c createTerritorySplit(opportunity opp,string channel, string territory, Boolean isInsert){
        Pipeline_Regional_Split__c terSplit = new Pipeline_Regional_Split__c();
        terSplit.Pipeline__c = opp.Id;
        terSplit.Sales_Channel__c = channel;
        terSplit.Territory__c = territory;
        if(isInsert) {
            insert terSplit;
        }
        return terSplit;
    }

    /**
     * @description  To create test KCS Account Vehicle data (KCS Investor)
     * @param companyId 
     * @return  `KCS_Account_Vehicle__c`
     */
    public static KCS_Account_Vehicle__c createInvestor(String companyId) {
        KCS_Account_Vehicle__c kav = new KCS_Account_Vehicle__c();
        kav.name = 'Test Account Vehicle';
        kav.KCS_Company__c = companyId;
        insert kav;
        return kav;
    }

    /**
     * @description         To create KCS Investment
     * @param investorId 
     * @param companyId 
     * @return  `KCS_Investment__c`
     */
    public static KCS_Investment__c createInvesment(String investorId, String companyId) {
        KCS_Investment__c invest = new KCS_Investment__c();
        invest.KCS_Account_Vehicle__c = investorId;
        invest.KCS_Company__c = companyId;
        insert invest;
        return invest;
    }

    /**
     * @description  To create test KCS Product Data 
     * @Comment added below method for KS1-3207
     * @return  `KCS_Fund_Product__c`
     */
    public static KCS_Fund_Product__c createKCSProduct() {
        KCS_Fund_Product__c prod = new KCS_Fund_Product__c();
        prod.name = 'Test Product';
        prod.KCS_Cross_Sell_Category__c = 'CPS';
        insert prod;
        return prod;
    }

    /**
     * @description  To create test KCS Fund Vehicle Data 
     * @Comment added below method for KS1-3207
     * @return  `KCS_Fund_Vehicle__c`
     */
    public static KCS_Fund_Vehicle__c createKCSFund() {
        KCS_Fund_Vehicle__c fund = new KCS_Fund_Vehicle__c();
        fund.Name = 'Test Fund';
        insert fund;
        return fund;
    }

    /**
     * @description  To create test KCS Investment Data 
     * @Comment added below method for KS1-3207
     * @return  `KCS_Investment__c`
     */
    public static KCS_Investment__c createKCSInvestment() {
        KCS_Investment__c investment = new KCS_Investment__c();
        List<Account> acc = createAccount(1,true);
        KCS_Fund_Product__c prod = createKCSProduct();
        KCS_Account_Vehicle__c investor = createInvestor(acc[0].Id);
        KCS_Fund_Vehicle__c fund = createKCSFund();
        investment.KCS_Company__c = acc[0].Id;
        investment.KCS_Fund_Product__c = prod.Id;
        investment.KCS_Account_Vehicle__c = investor.Id;
        investment.KCS_Fund_Vehicle__c = fund.Id;
        insert investment;
        return investment;
    }

    /**
     * @description             To Create test opportunity
     * @param accountId 
     * @param productId 
     * @return  `Opportunity`
     */
    public static Opportunity createOpportunity(String accountId, String productId) {
        Opportunity opp = new Opportunity();
        opp.Name = 'Test Opportunity';
        opp.AccountId = accountId;
        opp.CloseDate = System.Today();
        opp.StageName = 'Qualifying (0%)';
        opp.KCS_Product__c = productId;
        insert opp;
        return opp;
    }

    /**
     * @description                 To Create test KCS Activity Data
     * @param opportunityId 
     * @param productId 
     * @return  `KCS_Activity__c`
     */
    public static KCS_Activity__c createInteraction(String opportunityId, String productId) {
        KCS_Activity__c kcsActivity = new KCS_Activity__c();
        kcsActivity.Name = 'Test Call';
        kcsActivity.KCS_Append_to_Subject__c = 'Test Call';
        kcsActivity.KCS_ActivityDate__c = System.now().addMinutes(-2);
        kcsActivity.KCS_Meeting_Type__c = 'Meeting';
        kcsActivity.KCS_Country__c = 'United States';
        kcsActivity.KCS_Meeting_Format__c = 'Group Meeting (In Person)';
        kcsActivity.KCS_Primary_Pipeline__c = opportunityId;
        kcsActivity.KCS_Primary_Product__c = productId;
        insert kcsActivity;
        return kcsActivity;
    }

    /**
     * @description          To Create test Event Data
     * @param opportunityId 
     * @param interactionId 
     * @return  `Event`
     */
    public static Event createEvent(String opportunityId, String interactionId) {
        Event event = new Event();
        event.Subject = 'Test Event';
        event.StartDateTime = System.now();
        event.EndDateTime = System.now();
        event.Activity_Extension__c = interactionId;
        event.WhatId = opportunityId;
        insert event;
        return event;
    }
    
    
    /**
     * @description  To create test KCS Sales Data 
     * @Comment added below method for KS1-3418 & KS1-3419
     * @return  `Sales__c`
     */
    public static Sales__c createSales(){
        Sales__c sales = new Sales__c();
        List<Account> account = createAccount(1,true);
        KCS_Fund_Product__c product = createKCSProduct();
        sales.Related_Pipeline__c = createOpportunity(account[0].Id, product.Id).Id;
        sales.KCS_Product__c = product.Id;
        sales.Company_CKA__c = account[0].Id;
        sales.CompositeKey__c = 'INSTI_EPISODIC__123456678123asd';
        insert sales;
        return sales;
    }
    
    
    /**
     * @description  To create test KCS Sales Credit Data 
     * @Comment added below method for KS1-3418 & KS1-3419
     * @return  `Sales_Credit__c`
     */
    public static Sales_Credit__c createSalesCredit(Id salesId, Id contactId, String salesChannel, String territory){
        Sales_Credit__c salesCredit = new Sales_Credit__c();
        salesCredit.Sales__c = salesId;
        salesCredit.RM__c = contactId;
        salesCredit.Sales_Channel__c = salesChannel;
        salesCredit.Territory__c = territory;
        insert salesCredit;
        return salesCredit;
    }
    
    /**
     * @description  To create test KCS User Data 
     * @Comment added below method for KS1-3554 and KS1-3543
     * @param profileName
     * @param profileId
     * @return  `User`
     */
    public static User createUser(String profileName,String profileId){
        User u = new User(
            ProfileId = profileId,
            FirstName = 'Test',
            LastName = 'User',
            Username = 'test.user' + Math.random() + '@test.com',
            Email = 'test' + Math.random() + '@kkr.com',
            Alias = 'test',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            isActive = true
        );
        insert u;
        return u;
    }

    /**
     * @description  To create test KCS Account Data 
     * @Comment added below method for KS1-3554 and KS1-3543
     * @param count
     * @param isInsert
     * @return  `List<Account>`
     */
    public static List<Account> createTestAccount(Integer count,Boolean isInsert){
        List<Account> lstAcc = new List<Account>();
        for(Integer i=0;i<count;i++){
            Account objAcc = new Account(name='Test Account'+string.valueOf(i+1));
            objAcc.HQ_Country__c = 'United States';
            objAcc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('CKA').getRecordTypeId();
            lstAcc.add(objAcc);
        }
        
        if(isInsert){
            insert lstAcc;
        }
        
        return lstAcc;
    }

    /**
     * @description  To create test KCS AccountTeamMember Data 
     * @Comment added below method for KS1-3554 and KS1-3543
     * @param acc
     * @param userId
     * @param teamMemberRole
     * @param secondaryRole 
     * @param isInsert 
     * @return  `AccountTeamMember`
     */
    public static AccountTeamMember createAccountTeamMember(Account acc,string userId, string teamMemberRole, string secondaryRole,Boolean isInsert){
        AccountTeamMember atm = new AccountTeamMember();
        atm.AccountId = acc.Id;
        atm.UserId = userId;
        atm.TeamMemberRole = teamMemberRole;
        atm.KCS_Secondary_Role__c = secondaryRole;
         
        if(isInsert) {
            insert atm;
        }
        return atm;
    }

    /**
     * @description  To create test KKR Relationship Data 
     * @Comment added below method for KS1-3612
     * @return  `KKR Relationships`
     */
    public static KKR_Relationship__c createKKRRelationship(Account account, Contact contact){
        KKR_Relationship__c kkrRelationship = new KKR_Relationship__c();
        kkrRelationship.KCS_Company__c = account.Id;
        kkrRelationship.KCS_Client_Contact__c = contact.Id;
        kkrRelationship.KKR_Contact__c = contact.Id;
        kkrRelationship.KCS_Relationship_Type__c = 'Direct';
        insert kkrRelationship;
        return kkrRelationship;
    }
     /**
     * @description To create test GWS_Audit__c Data
     * @param objectName 
     * @param fieldName
     * @param newValue
     * @param oldValue
     * @param recordId
     * @return  `GWS_Audit__c`
     */
    public static GWS_Audit__c createAudit(String objectName, String fieldName, String newValue, String oldValue, String recordId) {
    GWS_Audit__c audit = new GWS_Audit__c(
        GWS_Object__c = objectName,
        GWS_Field__c = fieldName,
        GWS_New_Value__c = newValue,
        GWS_Old_Value__c = oldValue,
        GWS_Record_Id__c = recordId
    );
        insert audit;
        return audit;
	}

    
}