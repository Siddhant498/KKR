@isTest
public class Test_RIOFlagFalseContactCleanup {
    
    @isTest
    public static void testRIOFlagFalseContactCleanup() {
    
        Profile cs = [SELECT Id FROM Profile WHERE Name = 'Client Services'];
        
        User u = new User();
        u.Username = 'Test11198@test.com';
        u.LastName = 'Test1115';
        u.Email = 'test11198@kkr.com.invalid';
        u.Alias = 'test11';
        u.TimeZoneSidKey = 'GMT';
        u.LocaleSidKey = 'en_GB';
        u.EmailEncodingKey = 'UTF-8';
        u.ProfileId = cs.Id;
        u.LanguageLocaleKey = 'en_US';
        insert u;
        
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = 'LPAC_Contact_permission_set'];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = u.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        
        System.runAs(u) {
        
        List<Contact> conList = new List<Contact>();
        
        String accRecId = [SELECT Id FROM RecordType WHERE sObjectType = 'Account' AND Name = 'CKA' LIMIT 1].Id;  
        Account cpgCompany = new Account();
        cpgCompany.CKA_ID__c = '1327982';
        cpgCompany.Company_Id__c = '1327982';
        cpgCompany.Name = 'Test 1327982';
        cpgCompany.RecordTypeId = accRecId;
        insert cpgCompany;
        
        CT_PE__Fund__c prod = new CT_PE__Fund__c();
        prod.Name = 'Test Product 3127943';
        prod.Is_Active__c = true;
        prod.Appian_ID__c = '3127943';
        prod.Asset_Sub_Class__c = 'Infra';
        prod.CT_PE__Class__c = 'Real Assets';
        prod.CT_PE__Type__c = 'Flagship';    
        insert prod;
        
        CT_PE__Account_Vehicle__c newInvestor = new CT_PE__Account_Vehicle__c();
        newInvestor.Discretionary_Type__c = 'KKR';
        newInvestor.Entity_Id__c = '543534';
        newInvestor.Legal_Name__c = 'New Investor 123';
        newInvestor.KKR_Entity__c = true;
        newInvestor.Investor_Type__c = 'LP';
        newInvestor.Accredited_Investor__c = true;
        newInvestor.Discretionary_Investor__c = true;
        newInvestor.Officers__c = true;
        newInvestor.Qualified_Purchaser__c = true;
        newInvestor.Name = 'New Investor 123';
        newInvestor.Is_Active__c = true;
        newInvestor.IRIS_ID__c = '5489432';
        newInvestor.CT_PE__Account__c = cpgCompany.Id;    
        insert newInvestor;
        
        
        CT_PE__Fund_Vehicle__c newFund = new CT_PE__Fund_Vehicle__c();
        newFund.Appian_ID__c = '2137934';
        newFund.PCMS_ID__c = '1231235';
        newFund.Name = 'Test Fund 123';
        newFund.CT_PE__Short_Name__c = 'Short Name';
        newFund.Vehicle_Type__c = 'Main Vehicle';
        newFund.AKA_Name_s__c = 'Aka name';
        newFund.CPG_ID__c = '1237342';
        newFund.Commitment_Currency__c = 'USD';
        newFund.Is_Active__c = true;
        insert newFund;
        
        
        CT_PE__Finaccount__c newInv = new CT_PE__Finaccount__c();
        newInv.CT_PE__Account_Vehicle__c = newInvestor.Id;
        newInv.CT_PE__Fund_Vehicle__c = newFund.Id;
        newInv.CT_PE__Account__c = newInvestor.CT_PE__Account__c;    
        insert newInv;
        
        Contact con = new Contact();
        con.LastName = 'RIO';
        con.AccountId = cpgCompany.Id;
        insert con;
        conList.add(con);
        
        
        CT_PE__Permission_Type__c newPermType = new CT_PE__Permission_Type__c();
        newPermType.Name = 'LPAC';
        newPermType.Migration_Id__c = '20051';
        INSERT newPermType;
        
        LPAC_Membership__c lpac = new LPAC_Membership__c();
        lpac.Contact__c = con.Id;
        lpac.Role__c = 'Member';
        lpac.Fund_Product__c = prod.Id;
        insert lpac;
        
        LPAC_Investment__c newInvst = new LPAC_Investment__c();
        newInvst.LPAC_Membership__c = lpac.Id;
        newInvst.Investment__c = newInv.Id;
        insert newInvst;
        
        Interested_Parties__c inp = new Interested_Parties__c();
        inp.Contact__c = con.Id;
        inp.LPAC_Membership__c = lpac.Id;
        insert inp;
        
        
        Contact_Association__c conAssc = new Contact_Association__c();
        conAssc.Individual_Contact__c = con.Id;
        insert conAssc;
        
        System.test.startTest();
        RIOFlagFalseContactCleanup rioFlgClss = new RIOFlagFalseContactCleanup(conList);
        System.enqueueJob(rioFlgClss);
        System.test.stopTest();
    }
    }
    
}